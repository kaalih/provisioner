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

## Recording in game

The recorder confirms Sources by playing instead of by hand:

1. In game, `/prov record` turns it on (again to turn it off; `/prov record clear`
   forgets what it has). While on, every merchant, trainer and quest giver
   window you open is saved: the NPC, its zone and faction, where you stood,
   the client build, and what it sells, teaches or offers.
2. `/reload` or log out, so the client writes SavedVariables.
3. Run `verify.py` on the account's SavedVariables file. It adds to
   `confirmed.json` every recorded NPC that is a Source for a Requirement in
   `goals/` (a vendor selling the item, a giver offering the quest, a trainer
   listing the rank), with your position as its coordinates. NPCs that
   ForeverDB doesn't know yet count too.
4. Run `generate.py` and commit.

```sh
python3 tools/data/verify.py "C:/Program Files (x86)/World of Warcraft/_forever_/WTF/Account/<ACCOUNT>/SavedVariables/Provisioner.lua"
python3 tools/data/generate.py
```

## Running it

```sh
python3 tools/data/fetch.py                      # newest ForeverDB into tools/data/cache/
python3 tools/data/generate.py --db tools/data/cache/forever.json.gz
python3 tools/data/generate.py --check           # what CI runs: snapshot in, no diff out
python3 -m unittest discover -s tools/data/tests
```

## Coordinates in hand-written files

Hand-written data files (`Dungeons.lua`, `Professions.lua`, ...) don't go
through `confirmed.json`, so `coords.py` checks their map coordinates against
ForeverDB instead. Forever redrew some maps (Stormwind City, Eastern
Plaguelands, Redridge Mountains), so a coordinate copied from a Classic
database puts the pin in the wrong place. ForeverDB lists an NPC's Forever
map spot first; any later spots can be Classic-map leftovers.

```sh
python3 tools/data/coords.py --db tools/data/cache/forever.json.gz --fix   # refresh spots.json, fix the Lua
python3 tools/data/coords.py --check                                       # what CI runs (offline)
```

`spots.json` keeps the Forever spot of every NPC these files place.

## On a Forever patch

`.github/workflows/data-check.yml` runs `patch_check.py` every day at 08:37
UTC (or by hand from the Actions tab). It downloads the newest ForeverDB,
reads the newest Forever build from wago.tools (`client-build.txt` holds the
last one seen), regenerates, and opens or updates a `data-check/update` pull
request when anything changed. On a new client build the PR lists the
confirmations recorded on an older build, so they can be re-recorded.

The repository setting "Allow GitHub Actions to create and approve pull
requests" (Settings > Actions > General) must be on for it to open the PR.

## Licence

ForeverDB ([foreverfraddons/forever-db](https://github.com/foreverfraddons/forever-db))
is GPL-3.0, so data generated from it is too; Provisioner is GPL-3.0 (see
`LICENSE`). ForeverDB's sources and their licences are listed in its
`LICENSE-DATA.txt`.
