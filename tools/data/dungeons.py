#!/usr/bin/env python3
"""Generate Provisioner/Data/Dungeons.lua from tools/data/dungeons.json and ForeverDB.

For every dungeon and faction, the Goal lists:

- every quest ForeverDB files under the dungeon (its zone is one of the
  dungeon's `areas`), which is what the in-game Dungeon Journal lists too,
- the dungeon's `alsoQuests` (quests filed under another zone whose goal is
  in the dungeon, such as Haze of Evil) and `classQuests` (class quests
  whose goal is in the dungeon), gated by class,
- every earlier step of those quests' chains, so the Plan leads through a
  chain instead of only showing its last step. A step only shows once the
  step before it is done (gates.questsDone). Chains longer than MAX_CHAIN
  steps (raid attunements, the dungeon set quests, whole zone stories) and
  the dungeon's `noChain` quests list no earlier steps.

Quests the client doesn't have, removed or repeatable quests, and quests the
faction can't take are left out. A quest that starts inside the dungeon (its
giver has no outdoor map spot) gets a "drop" Source whose note says so, as
does a quest that starts from an item.

Blackfathom Deeps and Gnomeregan are `curatedOnly`: Forever gave their
quests new ids that ForeverDB doesn't have yet, so their `manual`
Requirements ship as written and ForeverDB only adds their class quests.

    python3 tools/data/fetch.py
    python3 tools/data/dungeons.py --db tools/data/cache/forever.json.gz
    python3 tools/data/coords.py --db tools/data/cache/forever.json.gz   # refresh spots.json

The output is still a draft: nothing in it is checked in Forever yet, so the
set keeps its UNVERIFIED-draft stamp.
"""

import argparse
import gzip
import json
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
CONFIG = ROOT / "tools" / "data" / "dungeons.json"
OUT = ROOT / "Provisioner" / "Data" / "Dungeons.lua"

ALLIANCE_RACES = 0x10000004D  # Human, Dwarf, Night Elf, Gnome, and a Forever race bit
HORDE_RACES = 0x2000000B2  # Orc, Undead, Tauren, Troll, and a Forever race bit
CLASSES = {1: "WARRIOR", 2: "PALADIN", 4: "HUNTER", 8: "ROGUE", 16: "PRIEST",
           64: "SHAMAN", 128: "MAGE", 256: "WARLOCK", 1024: "DRUID"}
NPC_FACTIONS = {"A": "Alliance", "H": "Horde", "AH": "Neutral"}

# qx columns (QuestieDB layout as ForeverDB packs it)
RACES, CLASS, PRE_ANY, PRE_ALL, KILLS, ITEMS, ZONE, SPECIAL = 0, 1, 2, 3, 7, 9, 10, 12

# A quest-class item drops only while its quest is in the log (Daniel saw
# it in game for Roc Gizzard), so it is marked questOnly.
ITEM_CLASS_QUEST = 12
# Where an objective is: at most this many zones, and this many mobs or
# objects named per zone. An item that drops from more than MAX_DROPPERS
# creatures (after dropping the rare ones) is a world drop with no zone.
MAX_ZONES, MAX_FROM, MAX_DROPPERS = 3, 3, 15

# A chain longer than this is a raid attunement, a dungeon set quest line or a
# whole zone's story: the quest still waits for the step before it, but the
# earlier steps aren't listed.
MAX_CHAIN = 11


def lua_string(s):
    return json.dumps(s, ensure_ascii=False)


class Dungeons:
    def __init__(self, db):
        self.db = db
        self.item_starts = {}
        for item, quest in db.get("start", {}).items():
            self.item_starts.setdefault(str(quest), int(item))
        self.zones_of_cache = {}

    # --- quest facts ---------------------------------------------------------

    def qx(self, q):
        x = self.db["qx"].get(str(q)) or []
        return x + [None] * (24 - len(x))

    def exists(self, q):
        q = str(q)
        x = self.db["qx"].get(q)
        return (q in self.db["quest"] and x is not None and q not in self.db["qnoclient"]
                and q not in self.db["qgone"] and q not in self.db["qreplaced"]
                and not ((self.qx(q)[SPECIAL] or 0) & 1))

    def for_faction(self, q, faction):
        races = self.qx(q)[RACES] or 0
        if races == 0:
            return True
        return bool(races & (ALLIANCE_RACES if faction == "Alliance" else HORDE_RACES))

    def name(self, q):
        return self.db["quest"][str(q)][0]

    def min_level(self, q):
        return self.db["quest"][str(q)][2]

    def prerequisites(self, q, faction):
        x = self.qx(q)
        pre = [p for p in (x[PRE_ALL] or []) if self.usable(p, faction)]
        anyof = [p for p in (x[PRE_ANY] or []) if self.usable(p, faction)]
        # Any one of these will do; a faction rarely has more than one, and
        # the first is then the usual route.
        return pre + anyof[:1]

    def usable(self, q, faction):
        return self.exists(q) and self.for_faction(q, faction)

    # --- Sources -------------------------------------------------------------

    def spot(self, key):
        for ui_map, coords in (self.db["spz"].get(key) or {}).items():
            zone = self.db["umap"].get(ui_map)
            if zone and len(coords) >= 2:
                return zone[0], round(coords[0] / 10, 1), round(coords[1] / 10, 1)
        return None

    def sources(self, q, faction, dungeon):
        out = []
        for giver in self.db["qg"].get(str(q)) or []:
            kind, gid = giver[0], int(giver[1:])
            if kind == "c":
                npc = self.db["npc"].get(str(gid))
                name = npc[0] if npc else "NPC %d" % gid
                side = NPC_FACTIONS.get(self.db["nfac"].get(str(gid)), "Neutral")
            else:
                obj = self.db["obj"].get(str(gid))
                name = obj[0] if obj else "object %d" % gid
                side = "Neutral"
            if side not in (faction, "Neutral"):
                continue
            spot = self.spot(giver)
            if not spot:
                out.append({"type": "drop", "note": "starts inside %s (%s)" % (dungeon, name)})
                continue
            zone, x, y = spot
            src = {"type": "questgiver", "zone": zone, "faction": side, "npc": name}
            if kind == "c":
                src["npcId"] = gid
            else:
                src["objectId"] = gid
            src["x"], src["y"] = x, y
            out.append(src)
        if not out and str(q) in self.item_starts:
            item = self.item_starts[str(q)]
            name = (self.db["item"].get(str(item)) or ["item %d" % item])[0]
            out.append({"type": "drop", "note": "starts from %s" % name})
        out.sort(key=lambda s: s["type"] == "drop")
        # One Source per place is enough (ForeverDB repeats object spawns).
        seen, unique = set(), []
        for s in out:
            key = (s["type"], s.get("npc"), s.get("note"), s.get("zone"))
            if key not in seen:
                seen.add(key)
                unique.append(s)
        return unique

    # --- Objectives ------------------------------------------------------------

    def zones_of(self, key):
        """The zones a creature ("c<id>") or object ("o<id>") lives in, most
        spawns first. A zone with under a quarter of the spawns of the main
        one is a stray point (often a Classic-map leftover) and is left out."""
        if key not in self.zones_of_cache:
            spots = []
            for ui_map, coords in (self.db["spz"].get(key) or {}).items():
                zone = self.db["umap"].get(ui_map)
                if zone:
                    spots.append((len(coords) // 2, zone[0]))
            spots.sort(key=lambda s: -s[0])
            top = spots[0][0] if spots else 0
            self.zones_of_cache[key] = [z for n, z in spots if n * 4 >= top]
        return self.zones_of_cache[key]

    def where(self, droppers):
        """droppers: [(key, name, chance)] -> [{"zone", "from": [names]}],
        the zones with the most droppers first."""
        if not droppers:
            return []
        best = max(c for _, _, c in droppers)
        droppers = [d for d in droppers if d[2] * 10 >= best]
        if len(droppers) > MAX_DROPPERS:
            return []
        droppers.sort(key=lambda d: -d[2])
        zones, order = {}, []
        for key, name, _ in droppers:
            for zone in self.zones_of(key):
                if zone not in zones:
                    zones[zone] = []
                    order.append(zone)
                if name not in zones[zone]:
                    zones[zone].append(name)
        order.sort(key=lambda z: -len(zones[z]))
        return [{"zone": z, "from": zones[z][:MAX_FROM]} for z in order[:MAX_ZONES]]

    def objectives(self, q):
        """The quest's kill and collect objectives that happen somewhere in
        the world: items that drop from creatures or objects, and creatures
        to kill, each with the zones where to do it. Counts come from the
        quest's objective text; nil when it doesn't say."""
        x = self.qx(q)
        text = (self.db.get("qtext", {}).get(str(q)) or {}).get("o", "")
        out = []
        for item in x[ITEMS] or []:
            info = self.db["item"].get(str(item))
            if not info:
                continue
            droppers = []
            for npc, chance in self.db.get("drop", {}).get(str(item)) or []:
                name = (self.db["npc"].get(str(npc)) or [None])[0]
                if name:
                    droppers.append(("c%d" % npc, name, chance))
            for obj, chance in self.db.get("odrop", {}).get(str(item)) or []:
                name = (self.db.get("obj", {}).get(str(obj)) or [None])[0]
                if name:
                    droppers.append(("o%d" % obj, name, chance))
            where = self.where(droppers)
            if where:
                out.append({"type": "item", "item": int(item), "itemName": info[0],
                            "count": objective_count(text, info[0]),
                            "questOnly": len(info) > 4 and info[4] == ITEM_CLASS_QUEST, "where": where})
        for npc in x[KILLS] or []:
            info = self.db["npc"].get(str(npc))
            # A friendly NPC (one with a faction) is someone to talk to, not to kill.
            if not info or str(npc) in self.db.get("nfac", {}):
                continue
            where = [{"zone": z} for z in self.zones_of("c%d" % npc)[:MAX_ZONES]]
            if where:
                out.append({"type": "kill", "npc": int(npc), "npcName": info[0],
                            "count": objective_count(text, info[0]), "where": where})
        return out

    # --- Goals -----------------------------------------------------------------

    def seeds(self, dungeon, faction):
        areas = set(dungeon["areas"])
        ids = set()
        if not dungeon.get("curatedOnly"):
            ids |= {int(q) for q, x in self.db["qx"].items() if len(x) > ZONE and x[ZONE] in areas}
            ids |= set(dungeon.get("alsoQuests", []))
        ids |= set(dungeon.get("classQuests", []))
        ids -= set(dungeon.get("skip", []))
        return sorted((q for q in ids if self.usable(q, faction)), key=lambda q: (self.min_level(q), q))

    def chain_length(self, q, faction):
        seen, todo = set(), [q]
        while todo and len(seen) <= MAX_CHAIN:
            for p in self.prerequisites(todo.pop(), faction):
                if p not in seen:
                    seen.add(p)
                    todo.append(p)
        return len(seen)

    def goal(self, dungeon, faction):
        name, slug = dungeon["name"], dungeon["slug"]
        seeds = self.seeds(dungeon, faction)
        seed_set = set(seeds)
        no_chain = set(dungeon.get("noChain", [])) | {q for q in seeds if self.chain_length(q, faction) > MAX_CHAIN}
        order, leads_to = [], {}

        def visit(q, final, depth=0):
            if q in order or depth > 25:
                if q not in seed_set and q in leads_to and final not in leads_to[q]:
                    leads_to[q].append(final)
                return
            if q not in no_chain:
                for p in self.prerequisites(q, faction):
                    if p not in seed_set:
                        leads_to.setdefault(p, [])
                        if final not in leads_to[p]:
                            leads_to[p].append(final)
                    visit(p, final, depth + 1)
            if q not in order:
                order.append(q)

        for q in seeds:
            visit(q, q)

        reqs = []
        for q in order:
            sources = self.sources(q, faction, name)
            if not sources:
                continue
            reqs.append(self.requirement(dungeon, faction, q, q in seed_set, leads_to.get(q, []), sources))
        manual = [m for m in dungeon.get("manual", []) if m["faction"] == faction]
        if not reqs and not manual:
            return None
        levels = [self.min_level(q) for q in seeds]
        return {"id": "dungeons-%s-%s" % (slug, faction.lower()), "name": name, "faction": faction,
                "levels": levels, "requirements": reqs, "manual": manual}

    def requirement(self, dungeon, faction, q, is_seed, leads_to, sources):
        name = dungeon["name"]
        x = self.qx(q)
        inside = all(s["type"] == "drop" and s["note"].startswith("starts inside") for s in sources)
        if is_seed:
            purpose = "%s quest; %s" % (name, "it starts inside the dungeon" if inside else "pick it up before you go in")
        else:
            purpose = "Earlier step of %s, a %s quest" % (
                ", ".join(self.name(f) for f in leads_to[:3]), name)
        gates = {"minLevel": self.min_level(q)}
        if x[CLASS]:
            gates["class"] = [v for k, v in CLASSES.items() if x[CLASS] & k]
            if len(gates["class"]) == 1:
                gates["class"] = gates["class"][0]
        pre = self.prerequisites(q, faction)
        if pre:
            gates["questsDone"] = pre
        req = {"id": "dungeons-%s-%s-%d" % (dungeon["slug"], faction.lower(), q), "quest": q,
               "questName": self.name(q), "purpose": purpose, "gates": gates, "sources": sources}
        objectives = self.objectives(q)
        if objectives:
            req["objectives"] = objectives
            text = (self.db.get("qtext", {}).get(str(q)) or {}).get("o")
            if text:
                req["objectiveText"] = text
        return req


def objective_count(text, name):
    """How many of name the objective text asks for: the number before it
    ("bring him 3 Roc Gizzards", "Kill 10 Rocs"), 1 when the text names it
    without a number ("slay Taragaman"), else None."""
    import re
    stem = re.escape(name[:-1] if len(name) > 3 else name)
    hit = re.search(r"(\d+)\s+(?:of\s+(?:the\s+)?)?" + stem, text, re.IGNORECASE)
    if hit:
        return int(hit.group(1))
    return 1 if re.search(stem, text, re.IGNORECASE) else None


# --- Lua output ---------------------------------------------------------------


def lua_gates(g):
    parts = []
    for key in ("minLevel", "class", "questsDone"):
        if key not in g:
            continue
        v = g[key]
        if isinstance(v, list):
            v = "{ " + ", ".join(lua_string(i) if isinstance(i, str) else str(i) for i in v) + " }"
        elif isinstance(v, str):
            v = lua_string(v)
        parts.append("%s = %s" % (key, v))
    return "{ " + ", ".join(parts) + " }"


def lua_source(s):
    keys = ["type", "zone", "faction", "npc", "npcId", "objectId", "x", "y", "note"]
    parts = []
    for k in keys:
        if k in s:
            v = s[k]
            parts.append("%s = %s" % (k, lua_string(v) if isinstance(v, str) else (
                "%.1f" % v if isinstance(v, float) else str(v))))
    return "{ " + ", ".join(parts) + " }"


def render_requirement(r):
    out = ["    {",
           "      id = %s," % lua_string(r["id"]),
           '      kind = "quest",',
           "      quest = %d," % r["quest"],
           "      questName = %s," % lua_string(r["questName"]),
           "      purpose = %s," % lua_string(r["purpose"]),
           "      gates = %s," % lua_gates(r["gates"]),
           "      sources = {"]
    out += ["        %s," % lua_source(s) for s in r["sources"]]
    out.append("      },")
    if r.get("objectives"):
        if r.get("objectiveText"):
            out.append("      objectiveText = %s," % lua_string(r["objectiveText"]))
        out.append("      objectives = {")
        out += ["        %s," % lua_objective(o) for o in r["objectives"]]
        out.append("      },")
    out.append("    },")
    return out


def lua_objective(o):
    if o["type"] == "item":
        parts = ['type = "item"', "item = %d" % o["item"], "itemName = %s" % lua_string(o["itemName"])]
    else:
        parts = ['type = "kill"', "npc = %d" % o["npc"], "npcName = %s" % lua_string(o["npcName"])]
    if o.get("count"):
        parts.append("count = %d" % o["count"])
    if o.get("questOnly"):
        parts.append("questOnly = true")
    where = []
    for w in o["where"]:
        entry = "zone = %s" % lua_string(w["zone"])
        if w.get("from"):
            entry += ", from = { %s }" % ", ".join(lua_string(n) for n in w["from"])
        where.append("{ %s }" % entry)
    parts.append("where = { %s }" % ", ".join(where))
    return "{ " + ", ".join(parts) + " }"


def render(goals, db_hash):
    lines = [
        "-- Curated data: dungeon Goals, one per dungeon per faction, listing every",
        "-- quest for the dungeon and every earlier step of its chain.",
        "--",
        "-- GENERATED by tools/data/dungeons.py from tools/data/dungeons.json and",
        "-- ForeverDB %s (GPL-3.0, see LICENSE): do not edit; change the JSON." % db_hash,
        "--",
        "-- DRAFT, NOT CHECKED IN FOREVER. Quests, chains, levels and givers come from",
        "-- ForeverDB (QuestieDB for Forever, cross-checked with other databases);",
        "-- coordinates are ForeverDB's Forever map spots. Blackfathom Deeps and",
        "-- Gnomeregan are hand-written from the Warcraft Tavern Forever quest guides,",
        "-- because Forever gave their quests new ids ForeverDB doesn't have yet.",
        "--",
        "-- Gates: minLevel is the quest's required level; questsDone is the step",
        "-- before it, so a chain step only shows once the step before it is done.",
        "-- A quest that starts inside the dungeon or from an item has a drop Source.",
        "--",
        "-- objectives: the quest's kill and collect objectives out in the world,",
        "-- with the zones (and mobs or objects) where to do them, so Provisioner can",
        "-- say so before the step is reached. count comes from the quest's objective",
        "-- text and is left out when the text gives none. questOnly marks an item",
        "-- that drops only while the quest is in the log (every quest-class item);",
        "-- such items, like kills, are only shown once the quest is in the log.",
        "-- objectiveText is the quest log's objective line.",
        "",
        "local _, ns = ...",
        "",
        "local goals = {}",
        "",
    ]
    for g in goals:
        lo, hi = min(g["levels"] or [0]), max(g["levels"] or [0])
        lines += ["goals[#goals + 1] = {",
                  "  id = %s," % lua_string(g["id"]),
                  "  name = %s," % lua_string(g["name"]),
                  '  group = "Dungeons",',
                  "  suggestWhen = { faction = %s }," % lua_string(g["faction"])]
        if g["levels"]:
            lines.append("  levelRange = { %d, %d }," % (lo, hi))
        lines.append("  requirements = {")
        for r in g["requirements"]:
            lines += render_requirement(r)
        for m in g["manual"]:
            lines += ["    {",
                      "      id = %s," % lua_string("%s-%d" % (g["id"], m["quest"])),
                      '      kind = "quest",',
                      "      quest = %d," % m["quest"],
                      "      questName = %s," % lua_string(m["questName"]),
                      "      purpose = %s," % lua_string(m["purpose"]),
                      "      gates = %s," % m["gates"],
                      "      sources = {"]
            lines += ["        " + (s if " -- " in s else s + ",") for s in m["sources"]]
            lines += ["      },", "    },"]
        lines += ["  },", "}", ""]
    lines += [
        "ns.Data.addSet({",
        '  name = "Dungeons",',
        "  -- Not checked in Forever yet. Replace with the client version (e.g.",
        '  -- "1.60.1") once every entry is checked; unchecked data doesn\'t ship.',
        '  clientVersion = "UNVERIFIED-draft",',
        "  goals = goals,",
        "})",
        "",
    ]
    return "\n".join(lines)


def manual_levels(goal):
    import re
    out = []
    for m in goal["manual"]:
        hit = re.search(r"minLevel = (\d+)", m["gates"])
        if hit:
            out.append(int(hit.group(1)))
    return out


def build(db, config):
    dungeons = Dungeons(db)
    goals = []
    for dungeon in config:
        for faction in ("Alliance", "Horde"):
            g = dungeons.goal(dungeon, faction)
            if g:
                g["levels"] = g["levels"] + manual_levels(g)
                goals.append(g)
    return goals


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--db", required=True, help="forever.json.gz from fetch.py")
    parser.add_argument("--report", action="store_true", help="print quest counts per Goal")
    args = parser.parse_args(argv)
    with gzip.open(args.db, "rt", encoding="utf-8") as f:
        db = json.load(f)
    config = json.loads(CONFIG.read_text(encoding="utf-8"))
    goals = build(db, config)
    OUT.write_text(render(goals, db.get("meta", {}).get("hash", "unknown")), encoding="utf-8", newline="\n")
    if args.report:
        for g in goals:
            print("%-45s %3d" % (g["id"], len(g["requirements"]) + len(g["manual"])))
    return 0


if __name__ == "__main__":
    sys.exit(main())
