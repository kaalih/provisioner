"""Tests for tools/data/dungeons.py: dungeon quests and their chains from ForeverDB.

Run from the repo root: python3 -m unittest discover -s tools/data/tests
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import dungeons  # noqa: E402

ALLIANCE, HORDE = 4294967373, 8589934770


def qx(races=0, cls=None, pre=None, zone=None):
    return [races, cls, pre, None, None, None, None, None, None, None, zone]


# A cut-down Sunken Temple: The God Hakkar (in the dungeon) needs a
# three-step chain done in Tanaris first; the Alliance and Horde starts of
# The Stone Circle differ; Essence of Eranikus starts inside; one class quest.
DB = {
    "quest": {
        "3520": ["Screecher Spirits", 44, 40],
        "3527": ["The Prophecy of Mosh'aru", 47, 40],
        "4787": ["The Ancient Egg", 50, 40],
        "3528": ["The God Hakkar", 53, 40],
        "3445": ["The Sunken Temple", 51, 46],
        "3380": ["The Sunken Temple", 51, 46],
        "3444": ["The Stone Circle", 51, 46],
        "3447": ["Secret of the Circle", 51, 46],
        "3373": ["The Essence of Eranikus", 55, 48],
        "8425": ["Voodoo Feathers", 52, 50],
        "9999": ["Gone Quest", 50, 40],
    },
    "qx": {
        "3520": qx(zone=440),
        "3527": qx(pre=[3520], zone=978),
        "4787": qx(pre=[3527], zone=47),
        "3528": qx(pre=[4787], zone=1417),
        "3445": qx(races=ALLIANCE, zone=357),
        "3380": qx(races=HORDE, zone=1417),
        "3444": qx(pre=[3380, 3445], zone=440),
        "3447": qx(pre=[3444], zone=1417),
        "3373": qx(zone=1417),
        "8425": qx(cls=1, zone=-81),
        "9999": qx(zone=1417),
    },
    "qg": {
        "3520": ["c8579"], "3527": ["c8579"], "4787": ["c8579"], "3528": ["c8579"],
        "3445": ["c7900"], "3380": ["c8115"], "3444": ["c7771"], "3447": ["c7771", "o148838"],
        "3373": ["o148512"], "8425": ["c7572"], "9999": ["c8579"],
    },
    "npc": {"8579": ["Yeh'kinya"], "7900": ["Angelas Moonbreeze"], "8115": ["Witch Doctor Uzer'i"],
            "7771": ["Marvon Rivetseeker"], "7572": ["Fallen Hero of the Horde"]},
    "obj": {"148838": ["Idol of Hakkar"], "148512": ["Essence Font"]},
    "nfac": {"8579": "AH", "7900": "A", "8115": "H", "7771": "AH", "7572": "AH"},
    "spz": {"c8579": {"1446": [670, 224]}, "c7900": {"1444": [318, 456]}, "c8115": {"1444": [741, 434]},
            "c7771": {"1446": [527, 459]}, "c7572": {"1435": [343, 661]}},
    "umap": {"1446": ["Tanaris"], "1444": ["Feralas"], "1435": ["Swamp of Sorrows"]},
    "qnoclient": {}, "qgone": {"9999": 1}, "qreplaced": {}, "start": {},
    "qe": {"4787": ["c7771"], "3373": ["o148512"]},
}

DUNGEON = {"slug": "sunken-temple", "name": "Sunken Temple", "areas": [1417], "classQuests": [8425]}


def by_quest(goal):
    return {r["quest"]: r for r in goal["requirements"]}


class DungeonsTest(unittest.TestCase):
    def goal(self, faction):
        return dungeons.Dungeons(DB).goal(DUNGEON, faction)

    def test_lists_every_earlier_step_of_a_chain_in_order(self):
        order = [r["quest"] for r in self.goal("Alliance")["requirements"]]
        self.assertLess(order.index(3520), order.index(3527))
        self.assertLess(order.index(3527), order.index(4787))
        self.assertLess(order.index(4787), order.index(3528))
        reqs = by_quest(self.goal("Alliance"))
        self.assertEqual(reqs[4787]["gates"]["questsDone"], [3527])
        self.assertTrue(reqs[3520]["purpose"].startswith("Earlier step of The God Hakkar"))

    def test_takes_the_factions_own_chain_start(self):
        alliance, horde = by_quest(self.goal("Alliance")), by_quest(self.goal("Horde"))
        self.assertEqual(alliance[3444]["gates"]["questsDone"], [3445])
        self.assertEqual(horde[3444]["gates"]["questsDone"], [3380])
        self.assertNotIn(3380, alliance)
        self.assertNotIn(3445, horde)

    def test_quest_starting_inside_has_a_drop_source(self):
        reqs = by_quest(self.goal("Alliance"))
        self.assertEqual(reqs[3373]["sources"][0]["type"], "drop")
        self.assertIn("starts inside Sunken Temple", reqs[3373]["sources"][0]["note"])
        # An outdoor giver comes before the in-dungeon object.
        self.assertEqual(reqs[3447]["sources"][0]["npc"], "Marvon Rivetseeker")

    def test_class_quests_are_gated_by_class(self):
        self.assertEqual(by_quest(self.goal("Horde"))[8425]["gates"]["class"], "WARRIOR")

    def test_leaves_out_removed_quests(self):
        self.assertNotIn(9999, by_quest(self.goal("Alliance")))

    def test_turn_in_is_the_quest_ender(self):
        reqs = by_quest(self.goal("Alliance"))
        self.assertEqual({"type": "turnin", "zone": "Tanaris", "faction": "Neutral", "npc": "Marvon Rivetseeker",
                          "npcId": 7771, "x": 52.7, "y": 45.9}, reqs[4787]["turnIn"])
        self.assertEqual({"type": "turnin", "npc": "Essence Font", "note": "inside Sunken Temple"}, reqs[3373]["turnIn"])
        self.assertNotIn("turnIn", reqs[3520])
        text = dungeons.render([self.goal("Alliance")], "test")
        self.assertIn('turnIn = { type = "turnin", zone = "Tanaris", faction = "Neutral", npc = "Marvon Rivetseeker", npcId = 7771, x = 52.7, y = 45.9 },', text)

    def test_renders_lua_the_addon_loads(self):
        text = dungeons.render([self.goal("Alliance")], "test")
        self.assertIn('id = "dungeons-sunken-temple-alliance-3528"', text)
        self.assertIn("gates = { minLevel = 40, questsDone = { 4787 } }", text)
        self.assertIn("levelRange = { 40, 50 }", text)


if __name__ == "__main__":
    unittest.main()
