"""Tests for tools/data/generate.py, on a tiny made-up ForeverDB.

Run from the repo root: python3 -m unittest discover -s tools/data/tests
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import generate  # noqa: E402

DB = {
    "meta": {"hash": "abc123", "build": "2026-12-06"},
    "item": {"8932": ["Alterac Swiss", 1]},
    "quest": {"6610": ["Clamlette Surprise", 45, 35]},
    "npc": {"483": ["Elaine Trias", "Mistress of Cheese"], "295": ["Innkeeper Farley", "Innkeeper"],
            "8125": ["Dirge Quikcleave", "Butcher"], "1430": ["Tomas", "Cook"]},
    "nfac": {"483": "A", "295": "A", "8125": "AH", "1430": "A"},
    "vend": {"8932": [483, 295]},
    "qg": {"6610": ["c8125"]},
    "prank": {"185": {"2": [1430]}},
    "spz": {"c483": {"1453": [666, 734]}, "c295": {"1429": [438, 658]}},
    "umap": {"1453": ["Stormwind City", 1415, 3, 0], "1429": ["Elwynn Forest", 1415, 3, 0]},
}


def definition(requirements):
    return {"set": "Test", "file": "test.json", "goals": [
        {"id": "g", "name": "G", "group": "Professions", "suggestWhen": {"profession": "Cooking"},
         "requirements": requirements}]}


CHEESE = {"id": "cheese", "kind": "item", "item": 8932, "quantity": 20, "purpose": "p",
          "doneWhen": {"questTurnedIn": 6610}, "sources": {"vendorsOf": 8932}}

ELAINE = {"type": "vendor", "npcId": 483, "item": 8932, "zone": "Stormwind City", "build": "1.60.1"}


def run(requirements, confirmed):
    db = generate.Db(DB)
    outputs = generate.generate(db, [definition(requirements)], confirmed)
    lua = outputs.get(generate.DATA_DIR / "Test.lua")
    return lua, outputs[generate.TO_VISIT], db


class GenerateTest(unittest.TestCase):
    def test_ships_only_confirmed_sources(self):
        lua, to_visit, _ = run([CHEESE], [ELAINE])
        self.assertIn('npc = "Elaine Trias", npcId = 483', lua)
        self.assertNotIn("Innkeeper Farley", lua)
        self.assertIn("| vendor | Innkeeper Farley | 295 | Alliance | Elwynn Forest | 43.8, 65.8 |", to_visit)

    def test_fills_names_and_faction_from_foreverdb(self):
        lua, _, _ = run([CHEESE], [ELAINE])
        self.assertIn('itemName = "Alterac Swiss"', lua)
        self.assertIn('faction = "Alliance"', lua)
        self.assertIn('clientVersion = "1.60.1"', lua)

    def test_coordinates_come_only_from_the_confirmation(self):
        lua, _, _ = run([CHEESE], [ELAINE])
        self.assertNotIn("x =", lua)
        lua, _, _ = run([CHEESE], [dict(ELAINE, x=66.6, y=73.4)])
        self.assertIn("x = 66.6, y = 73.4", lua)

    def test_leaves_out_a_requirement_with_no_confirmed_source(self):
        lua, to_visit, _ = run([CHEESE], [])
        self.assertIsNone(lua)
        self.assertIn("Elaine Trias", to_visit)

    def test_quest_givers_and_trainers(self):
        quest = {"id": "q", "kind": "quest", "quest": 6610, "purpose": "p", "sources": {"questGiversOf": 6610}}
        train = {"id": "t", "kind": "training", "trainingName": "Journeyman Cooking", "purpose": "p",
                 "doneWhen": {"skill": "Cooking"}, "sources": {"trainersOf": {"skillLine": 185, "step": 2}}}
        confirmed = [
            {"type": "questgiver", "npcId": 8125, "quest": 6610, "zone": "Tanaris", "build": "1.60.1"},
            {"type": "trainer", "npcId": 1430, "skillStep": "185:2", "zone": "Elwynn Forest", "build": "1.60.1"},
        ]
        lua, _, _ = run([quest, train], confirmed)
        self.assertIn('questName = "Clamlette Surprise"', lua)
        self.assertIn('type = "questgiver", zone = "Tanaris", faction = "Neutral"', lua)
        self.assertIn('type = "trainer", zone = "Elwynn Forest", faction = "Alliance", npc = "Tomas"', lua)

    def test_extra_sources_ship_as_written(self):
        req = dict(CHEESE, sources={"extra": [{"type": "drop", "note": "Ogres in Alterac"}]})
        lua, _, _ = run([req], [])
        self.assertIn('{ type = "drop", note = "Ogres in Alterac" }', lua)

    def test_oldest_confirmed_build_stamps_the_set(self):
        farley = {"type": "vendor", "npcId": 295, "item": 8932, "zone": "Elwynn Forest", "build": "1.60.0"}
        lua, _, _ = run([CHEESE], [ELAINE, farley])
        self.assertIn('clientVersion = "1.60.0"', lua)

    def test_snapshot_holds_only_what_was_read(self):
        _, _, db = run([CHEESE], [ELAINE])
        snap = db.snapshot()
        self.assertEqual({"8932": [483, 295]}, snap["vend"])
        self.assertNotIn("qg", snap)
        self.assertEqual("abc123", snap["meta"]["hash"])


if __name__ == "__main__":
    unittest.main()
