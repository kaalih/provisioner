#!/usr/bin/env python3
"""Generate Provisioner/Data/*.lua from Goal definitions and ForeverDB.

Inputs
  tools/data/goals/*.json   hand-written Goals: what a person decides
  tools/data/confirmed.json Sources seen in the Forever client, per build
  a ForeverDB database      forever.json.gz from fetch.py, or the committed
                            tools/data/snapshot.json (only what we use)

Outputs
  Provisioner/Data/<Set>.lua  one file per Goal definition file
  tools/data/snapshot.json    the ForeverDB entries the run read (full db only)
  tools/data/to-visit.md      candidate Sources nobody has confirmed yet

A Source ships only when confirmed.json has it: ForeverDB proposes, the
Forever client confirms. Zone and coordinates come from the confirmation;
ForeverDB's are only listed in to-visit.md to help find the NPC.

  python3 tools/data/generate.py --db tools/data/cache/forever.json.gz
  python3 tools/data/generate.py --check   # CI: snapshot in, no diff out
"""

import argparse
import gzip
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
HERE = ROOT / "tools" / "data"
GOALS_DIR = HERE / "goals"
CONFIRMED = HERE / "confirmed.json"
SNAPSHOT = HERE / "snapshot.json"
TO_VISIT = HERE / "to-visit.md"
DATA_DIR = ROOT / "Provisioner" / "Data"

FACTIONS = {"A": "Alliance", "H": "Horde", "AH": "Neutral"}


class Db:
    """ForeverDB tables, recording every entry read so a snapshot of just
    those entries can be committed and replayed in CI."""

    def __init__(self, tables):
        self.tables = tables
        self.meta = tables.get("meta", {})
        self.used = {}

    def get(self, table, key):
        key = str(key)
        value = self.tables.get(table, {}).get(key)
        if value is not None:
            self.used.setdefault(table, {})[key] = value
        return value

    def snapshot(self):
        out = {t: dict(sorted(v.items())) for t, v in sorted(self.used.items())}
        out["meta"] = {"hash": self.meta.get("hash"), "build": self.meta.get("build")}
        return out


def load_db(path):
    path = Path(path)
    opener = gzip.open if path.suffix == ".gz" else open
    with opener(path, "rt", encoding="utf-8") as f:
        return Db(json.load(f))


# --- Candidates from ForeverDB -------------------------------------------


def map_spot(db, npc_id):
    """First Forever map spot of an NPC: (zone name, x, y) on 0-100, or None."""
    spots = db.get("spz", "c%d" % npc_id) or {}
    for ui_map, coords in spots.items():
        umap = db.get("umap", ui_map)
        if umap and len(coords) >= 2:
            return umap[0], coords[0] / 10, coords[1] / 10
    return None


def npc_candidate(db, source_type, npc_id):
    npc = db.get("npc", npc_id)
    spot = map_spot(db, npc_id)
    return {
        "type": source_type,
        "npcId": npc_id,
        "npc": npc[0] if npc else None,
        "faction": FACTIONS.get(db.get("nfac", npc_id) or ""),
        "zone": spot[0] if spot else None,
        "x": spot[1] if spot else None,
        "y": spot[2] if spot else None,
    }


def candidates(db, spec):
    """Candidate Sources for one Requirement's `sources` spec."""
    out = []
    if "vendorsOf" in spec:
        for npc_id in db.get("vend", spec["vendorsOf"]) or []:
            out.append(npc_candidate(db, "vendor", npc_id))
    if "questGiversOf" in spec:
        for key in db.get("qg", spec["questGiversOf"]) or []:
            if key.startswith("c"):
                out.append(npc_candidate(db, "questgiver", int(key[1:])))
    if "trainersOf" in spec:
        t = spec["trainersOf"]
        for npc_id in (db.get("prank", t["skillLine"]) or {}).get(str(t["step"]), []):
            out.append(npc_candidate(db, "trainer", npc_id))
    return out


def spec_keys(spec):
    """(type, field, value) of every kind of Source the spec asks for."""
    keys = []
    if "vendorsOf" in spec:
        keys.append(("vendor", "item", spec["vendorsOf"]))
    if "questGiversOf" in spec:
        keys.append(("questgiver", "quest", spec["questGiversOf"]))
    if "trainersOf" in spec:
        t = spec["trainersOf"]
        keys.append(("trainer", "skillStep", "%d:%d" % (t["skillLine"], t["step"])))
    return keys


def recorded_only(db, spec, confirmed, seen):
    """Candidates ForeverDB lacks but the Forever client showed (new NPCs)."""
    out = []
    for (source_type, npc_id, field, what), _ in sorted(confirmed.items(), key=lambda kv: str(kv[0])):
        if (source_type, field, what) in spec_keys(spec) and (source_type, npc_id) not in seen:
            out.append(npc_candidate(db, source_type, npc_id))
    return out


# --- Confirmations ---------------------------------------------------------


def confirmation_key(source_type, npc_id, spec):
    if source_type == "vendor":
        return ("vendor", npc_id, "item", spec["vendorsOf"])
    if source_type == "questgiver":
        return ("questgiver", npc_id, "quest", spec["questGiversOf"])
    t = spec["trainersOf"]
    return ("trainer", npc_id, "skillStep", "%d:%d" % (t["skillLine"], t["step"]))


def index_confirmed(records):
    index = {}
    for r in records:
        what = r.get("item") or r.get("quest") or r.get("skillStep")
        field = "item" if "item" in r else "quest" if "quest" in r else "skillStep"
        index[(r["type"], r["npcId"], field, what)] = r
    return index


def version_key(version):
    return tuple(int(p) for p in version.split(".") if p.isdigit())


# --- Building a data set ------------------------------------------------------


def build_set(db, definition, confirmed):
    """Returns (set table for Lua, client versions used, unconfirmed rows)."""
    goals, versions, unconfirmed = [], set(), []
    for goal in definition["goals"]:
        requirements = []
        for req in goal["requirements"]:
            spec = req.get("sources", {})
            shipped = []
            cands = candidates(db, spec)
            cands += recorded_only(db, spec, confirmed, {(c["type"], c["npcId"]) for c in cands})
            for cand in cands:
                rec = confirmed.get(confirmation_key(cand["type"], cand["npcId"], spec))
                if not rec:
                    unconfirmed.append((goal["id"], req["id"], cand))
                    continue
                versions.add(rec["build"])
                source = {"type": cand["type"], "zone": rec["zone"], "faction": rec.get("faction") or cand["faction"]
                          or ("Neutral" if rec.get("by") == "recorder" else None)}
                source["npc"] = cand["npc"] or rec.get("npc")
                source["npcId"] = cand["npcId"]
                if rec.get("x") is not None:
                    source["x"], source["y"] = rec["x"], rec["y"]
                shipped.append(source)
            shipped.extend(spec.get("extra", []))
            if not shipped:
                continue
            out = {k: v for k, v in req.items() if k != "sources"}
            if out["kind"] == "item" and "itemName" not in out:
                item = db.get("item", out["item"])
                out["itemName"] = item[0] if item else None
            if out["kind"] == "quest" and "questName" not in out:
                quest = db.get("quest", out["quest"])
                out["questName"] = quest[0] if quest else None
            out = reorder(out, ["id", "kind", "item", "itemName", "quest", "questName", "trainingName", "quantity", "purpose"])
            out["sources"] = shipped
            requirements.append(out)
        if requirements:
            g = {k: v for k, v in goal.items() if k != "requirements"}
            g["requirements"] = requirements
            goals.append(g)
    return goals, versions, unconfirmed


def reorder(d, first):
    out = {k: d[k] for k in first if k in d}
    out.update({k: v for k, v in d.items() if k not in out})
    return out


# --- Lua output ---------------------------------------------------------------


def lua_value(v, indent):
    pad = "  " * indent
    if isinstance(v, bool):
        return "true" if v else "false"
    if isinstance(v, (int, float)):
        return repr(round(v, 1)) if isinstance(v, float) else str(v)
    if isinstance(v, str):
        return json.dumps(v, ensure_ascii=False)
    if isinstance(v, list):
        if all(not isinstance(x, (dict, list)) for x in v):
            return "{ " + ", ".join(lua_value(x, 0) for x in v) + " }"
        inner = "".join("%s  %s,\n" % (pad, lua_value(x, indent + 1)) for x in v)
        return "{\n" + inner + pad + "}"
    if isinstance(v, dict):
        items = [(k, x) for k, x in v.items() if x is not None]
        if all(not isinstance(x, (dict, list)) for _, x in items) and len(items) <= 8:
            return "{ " + ", ".join("%s = %s" % (k, lua_value(x, 0)) for k, x in items) + " }"
        inner = "".join("%s  %s = %s,\n" % (pad, k, lua_value(x, indent + 1)) for k, x in items)
        return "{\n" + inner + pad + "}"
    raise TypeError("can't write %r as Lua" % (v,))


def render(definition, goals, client_version, db_hash):
    lines = [
        "-- Curated data: %s. GENERATED by tools/data/generate.py: do not edit;" % definition["set"],
        "-- change tools/data/goals/%s or tools/data/confirmed.json instead." % definition["file"],
        "--",
        "-- Every Source here was confirmed in the Forever client (confirmed.json);",
        "-- candidates came from ForeverDB %s (GPL-3.0, see LICENSE)." % db_hash,
    ]
    for note in definition.get("notes", []):
        lines.append("-- " + note if note else "--")
    lines += ["", "local _, ns = ...", "", "ns.Data.addSet(%s)" % lua_value(
        {"name": definition["set"], "clientVersion": client_version, "goals": goals}, 0), ""]
    return "\n".join(lines)


def render_to_visit(rows, db_hash):
    out = [
        "# Sources to confirm in game",
        "",
        "GENERATED by tools/data/generate.py from ForeverDB %s. These are candidate" % db_hash,
        "Sources that no one has confirmed in the Forever client yet, so they don't",
        "ship. Zone and coordinates here are ForeverDB's, to help find the NPC.",
        "",
        "| Goal | Requirement | Type | NPC | Id | Faction | Zone | x, y |",
        "| --- | --- | --- | --- | --- | --- | --- | --- |",
    ]
    for goal_id, req_id, c in rows:
        xy = "%.1f, %.1f" % (c["x"], c["y"]) if c["x"] is not None else ""
        out.append("| %s | %s | %s | %s | %d | %s | %s | %s |" % (
            goal_id, req_id, c["type"], c["npc"] or "?", c["npcId"], c["faction"] or "?", c["zone"] or "?", xy))
    return "\n".join(out) + "\n"


# --- Main -----------------------------------------------------------------------


def generate(db, definitions, confirmed_records):
    """Returns {path: text} for every output file."""
    confirmed = index_confirmed(confirmed_records)
    outputs, to_visit = {}, []
    db_hash = db.meta.get("hash") or "unknown"
    for definition in definitions:
        goals, versions, unconfirmed = build_set(db, definition, confirmed)
        to_visit.extend(unconfirmed)
        if not goals:
            continue
        client_version = min(versions, key=version_key) if versions else "none"
        path = DATA_DIR / (definition["set"] + ".lua")
        outputs[path] = render(definition, goals, client_version, db_hash)
    outputs[TO_VISIT] = render_to_visit(to_visit, db_hash)
    return outputs


def load_definitions():
    defs = []
    for path in sorted(GOALS_DIR.glob("*.json")):
        d = json.loads(path.read_text(encoding="utf-8"))
        d["file"] = path.name
        defs.append(d)
    return defs


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--db", help="forever.json.gz from fetch.py (default: the committed snapshot)")
    parser.add_argument("--check", action="store_true", help="fail if any output file would change")
    args = parser.parse_args(argv)

    db = load_db(args.db or SNAPSHOT)
    records = json.loads(CONFIRMED.read_text(encoding="utf-8"))["confirmed"]
    outputs = generate(db, load_definitions(), records)
    if args.db:
        outputs[SNAPSHOT] = json.dumps(db.snapshot(), indent=1, sort_keys=True, ensure_ascii=False) + "\n"

    stale = [p for p, text in outputs.items() if not p.exists() or p.read_text(encoding="utf-8") != text]
    if args.check:
        for p in stale:
            print("out of date: %s (run tools/data/generate.py)" % p.relative_to(ROOT))
        return 1 if stale else 0
    for p in stale:
        p.write_text(outputs[p], encoding="utf-8")
        print("wrote %s" % p.relative_to(ROOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())
