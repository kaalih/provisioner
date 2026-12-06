"""Checks the map coordinates of hand-written curated data against ForeverDB.

Some Sources in the hand-written data files (Dungeons.lua, Professions.lua,
RidingWeapons.lua, ...) carry coordinates taken from Classic-era databases.
Forever redrew some maps (Stormwind City, Eastern Plaguelands, Redridge
Mountains, ...), so a Classic coordinate puts the pin in the wrong place on
Forever's map. ForeverDB's `spz` lists an NPC's Forever map spots first;
extra spots after them can be Classic-map leftovers.

    python3 tools/data/coords.py --db tools/data/cache/forever.json.gz          # refresh spots.json, report
    python3 tools/data/coords.py --db tools/data/cache/forever.json.gz --fix    # also rewrite the Lua
    python3 tools/data/coords.py --check                                        # what CI runs: spots.json in, no mismatch

`spots.json` keeps the Forever spot of every NPC the data files place, so CI
can check offline.
"""

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
DATA = ROOT / "Provisioner" / "Data"
SPOTS = Path(__file__).resolve().parent / "spots.json"

# Hand-written files only: generated sets take coordinates from confirmed.json.
FILES = ["Dungeons.lua", "Professions.lua", "RidingWeapons.lua", "Class.lua"]

# How far (0-100 map units) a coordinate may sit from ForeverDB's spot.
TOLERANCE = 2.0

# { ..., zone = "Z", ..., npcId = 1, x = 1.0, y = 2.0 }
FIELDS = re.compile(
    r'(zone = "(?P<zone>[^"]+)".*?npcId = (?P<id>\d+), x = )(?P<x>[\d.]+)(, y = )(?P<y>[\d.]+)'
)
# { RANK, "Zone", A, "Name", 1, 1.0, 2.0 }  (Professions.lua)
TUPLE = re.compile(
    r'(\{ \w+, "(?P<zone>[^"]+)", \w+, "[^"]+", (?P<id>\d+), )(?P<x>[\d.]+)(, )(?P<y>[\d.]+)( \})'
)


def places(text):
    """(line number, zone, npc id, x, y, match) for every placed NPC."""
    out = []
    for number, line in enumerate(text.splitlines(), 1):
        for pattern in (FIELDS, TUPLE):
            for m in pattern.finditer(line):
                out.append((number, m.group("zone"), int(m.group("id")),
                            float(m.group("x")), float(m.group("y")), m))
    return out


def forever_spot(db, npc_id, zone):
    """ForeverDB's first spot of an NPC on the named zone's map, as (x, y) on 0-100."""
    ui_map = next((k for k, v in db["umap"].items() if v[0] == zone), None)
    coords = (db["spz"].get("c%d" % npc_id) or {}).get(ui_map)
    if not coords or len(coords) < 2:
        return None
    return coords[0] / 10, coords[1] / 10


def mismatches(text, spots):
    """Placed NPCs farther than TOLERANCE from their spot in `spots`."""
    out = []
    for number, zone, npc_id, x, y, _ in places(text):
        spot = (spots.get(str(npc_id)) or {}).get(zone)
        if spot and ((spot[0] - x) ** 2 + (spot[1] - y) ** 2) ** 0.5 > TOLERANCE:
            out.append((number, zone, npc_id, (x, y), tuple(spot)))
    return out


def fixed(text, spots):
    """The text with every mismatched coordinate replaced by its spot."""
    def repl(pattern):
        def sub(m):
            spot = (spots.get(m.group("id")) or {}).get(m.group("zone"))
            x, y = float(m.group("x")), float(m.group("y"))
            if not spot or ((spot[0] - x) ** 2 + (spot[1] - y) ** 2) ** 0.5 <= TOLERANCE:
                return m.group(0)
            tail = m.group(7) if pattern is TUPLE else ""
            return "%s%.1f%s%.1f%s" % (m.group(1), spot[0], m.group(5), spot[1], tail)
        return sub

    lines = []
    for line in text.splitlines(keepends=True):
        new = TUPLE.sub(repl(TUPLE), FIELDS.sub(repl(FIELDS), line))
        if new != line:
            new = new.replace("-- coords: Classic", "-- coords: ForeverDB")
        lines.append(new)
    return "".join(lines)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--db", help="forever.json(.gz) to refresh spots.json from")
    parser.add_argument("--fix", action="store_true", help="rewrite mismatched coordinates")
    parser.add_argument("--check", action="store_true", help="fail on any mismatch with spots.json")
    args = parser.parse_args(argv)

    texts = {name: (DATA / name).read_text(encoding="utf-8") for name in FILES}
    spots = json.loads(SPOTS.read_text(encoding="utf-8")) if SPOTS.exists() else {}
    if args.db:
        sys.path.insert(0, str(Path(__file__).resolve().parent))
        from generate import load_db

        db = load_db(args.db).tables
        spots = {}
        for text in texts.values():
            for _, zone, npc_id, _, _, _ in places(text):
                spot = forever_spot(db, npc_id, zone)
                if spot:
                    spots.setdefault(str(npc_id), {})[zone] = list(spot)
        spots = {k: spots[k] for k in sorted(spots, key=int)}
        SPOTS.write_text(json.dumps(spots, indent=1, sort_keys=True) + "\n", encoding="utf-8")

    bad = 0
    for name, text in texts.items():
        if args.fix:
            new = fixed(text, spots)
            if new != text:
                (DATA / name).write_text(new, encoding="utf-8")
                text = new
        for number, zone, npc_id, ours, spot in mismatches(text, spots):
            bad += 1
            print("%s:%d %s npc %d at %s, ForeverDB has %s" % (name, number, zone, npc_id, ours, spot))
    if args.check and bad:
        print("%d coordinate(s) disagree with tools/data/spots.json; run coords.py --fix" % bad)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
