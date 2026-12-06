# Data pipeline

Curated data in `Provisioner/Data/` is generated, not hand-written, for every
set that has a Goal definition here. (Sets without one, such as `Class.lua`,
are still hand-written drafts until they move over.)

| File | What it is | Who writes it |
| --- | --- | --- |
| `goals/<set>.json` | Goals and Requirements: what to buy, train or pick up, how many, when it's Done, gates, and where to look for Sources | a person |
| `confirmed.json` | Sources seen in the Forever client, with the client build | a person, or the in-game recorder |
| `snapshot.json` | the ForeverDB entries the last run read, so CI can replay it | `generate.py` |
| `to-visit.md` | candidate Sources nobody has confirmed yet | `generate.py` |
| `Provisioner/Data/<Set>.lua` | what the addon loads | `generate.py` |

A Source ships only when `confirmed.json` has it. ForeverDB proposes the
candidates (vendors of an item, givers of a quest, trainers of a profession
rank) and fills in names and factions; the Forever client confirms them. Zone
and coordinates come from the confirmation.

## Sources in a Requirement

```json
"sources": {
  "vendorsOf": 8932,
  "questGiversOf": 6610,
  "trainersOf": { "skillLine": 185, "step": 2 },
  "extra": [{ "type": "drop", "note": "Ogres in Alterac" }]
}
```

`step` is 1 Apprentice, 2 Journeyman, 3 Expert, 4 Artisan. `extra` Sources
ship as written (drops have no NPC to confirm).

## Confirming a Source

Add a record to `confirmed.json`:

```json
{ "type": "vendor", "npcId": 483, "item": 8932, "zone": "Stormwind City",
  "faction": "Alliance", "build": "1.60.1", "date": "2026-12-06", "by": "Daniel" }
```

A quest giver uses `"quest": <id>`, a trainer `"skillStep": "185:2"`. Add `x`
and `y` (0 to 100) to ship map coordinates. The set's `clientVersion` is the
oldest build among its confirmations.

## Running it

```sh
python3 tools/data/fetch.py                      # newest ForeverDB into tools/data/cache/
python3 tools/data/generate.py --db tools/data/cache/forever.json.gz
python3 tools/data/generate.py --check           # what CI runs: snapshot in, no diff out
python3 -m unittest discover -s tools/data/tests
```

## Licence

ForeverDB ([foreverfraddons/forever-db](https://github.com/foreverfraddons/forever-db))
is GPL-3.0, so data generated from it is too; Provisioner is GPL-3.0 (see
`LICENSE`). ForeverDB's sources and their licences are listed in its
`LICENSE-DATA.txt`.
