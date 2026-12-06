"""Tests for tools/data/verify.py: SavedVariables in, confirmed Sources out.

Run from the repo root: python3 -m unittest discover -s tools/data/tests
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import generate  # noqa: E402
import verify  # noqa: E402

SAVED = r'''
ProvisionerDB = {
	["mapMarkers"] = true,
	["recording"] = true,
	["recordings"] = {
		["vendor:483"] = {
			["kind"] = "vendor",
			["npcId"] = 483,
			["npc"] = "Elaine Trias",
			["faction"] = "Alliance",
			["zone"] = "Stormwind City",
			["x"] = 66.6,
			["y"] = 73.4,
			["build"] = "1.60.1",
			["buildNumber"] = "71309",
			["items"] = {
				8932, -- [1]
				422, -- [2]
			},
		},
		["trainer:1430"] = {
			["kind"] = "trainer",
			["npcId"] = 1430,
			["npc"] = "Tomas",
			["zone"] = "Elwynn Forest",
			["build"] = "1.60.1",
			["services"] = {
				"Cooking|Journeyman", -- [1]
				"Spider Sausage", -- [2]
			},
		},
		["questgiver:9999"] = {
			["kind"] = "questgiver",
			["npcId"] = 9999,
			["npc"] = "New Forever Cook",
			["zone"] = "Tanaris",
			["build"] = "1.60.1",
			["quests"] = { 6610 },
		},
	},
}
ProvisionerDB2 = nil
'''

DEFS = [{"set": "Test", "file": "t.json", "goals": [{"id": "g", "name": "G", "group": "Professions",
    "suggestWhen": {"profession": "Cooking"}, "requirements": [
        {"id": "cheese", "kind": "item", "item": 8932, "quantity": 20, "purpose": "p",
         "doneWhen": {"questTurnedIn": 6610}, "sources": {"vendorsOf": 8932}},
        {"id": "q", "kind": "quest", "quest": 6610, "purpose": "p", "sources": {"questGiversOf": 6610}},
        {"id": "t", "kind": "training", "trainingName": "Journeyman Cooking", "purpose": "p",
         "doneWhen": {"skill": "Cooking"}, "sources": {"trainersOf": {"skillLine": 185, "step": 2}}},
    ]}]}]


class VerifyTest(unittest.TestCase):
    def setUp(self):
        self.saved = verify.read_saved_variables(SAVED)
        self.recordings = self.saved["ProvisionerDB"]["recordings"]

    def test_reads_saved_variables(self):
        self.assertIsNone(self.saved["ProvisionerDB2"])
        self.assertEqual([8932, 422], self.recordings["vendor:483"]["items"])
        self.assertEqual(66.6, self.recordings["vendor:483"]["x"])

    def test_confirms_only_what_the_goals_look_for(self):
        found = {(r["type"], r["npcId"]): r for r in verify.confirmations(self.recordings, DEFS)}
        self.assertEqual(8932, found[("vendor", 483)]["item"])
        self.assertEqual("185:2", found[("trainer", 1430)]["skillStep"])
        self.assertEqual(6610, found[("questgiver", 9999)]["quest"])
        self.assertEqual(3, len(found))

    def test_merge_replaces_an_older_confirmation(self):
        old = [{"type": "vendor", "npcId": 483, "item": 8932, "zone": "Stormwind City", "build": "1.60.0"}]
        new = verify.confirmations(self.recordings, DEFS)
        merged, changed = verify.merge(old, new)
        self.assertEqual(3, len(merged))
        self.assertEqual(3, changed)
        elaine = [r for r in merged if r["npcId"] == 483][0]
        self.assertEqual(("1.60.1", 66.6), (elaine["build"], elaine["x"]))

    def test_generate_ships_recorded_npcs_foreverdb_lacks(self):
        db = generate.Db({"meta": {"hash": "h"}, "quest": {"6610": ["Clamlette Surprise"]}, "item": {}})
        confirmed = verify.confirmations(self.recordings, DEFS)
        outputs = generate.generate(db, [dict(DEFS[0], goals=[dict(DEFS[0]["goals"][0],
            requirements=[DEFS[0]["goals"][0]["requirements"][1]])])], confirmed)
        lua = outputs[generate.DATA_DIR / "Test.lua"]
        self.assertIn('zone = "Tanaris", faction = "Neutral", npc = "New Forever Cook", npcId = 9999', lua)


if __name__ == "__main__":
    unittest.main()
