"""Tests for tools/data/coords.py: hand-written coordinates against ForeverDB.

Run from the repo root: python3 -m unittest discover -s tools/data/tests
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

import coords  # noqa: E402

LUA = '''
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Brohann Caskbelly", npcId = 5384, x = 64.3, y = 20.6 }, -- coords: Classic
        { type = "questgiver", zone = "Stormwind City", faction = "Alliance", npc = "Woo Ping", npcId = 11867, x = 63.8, y = 69.0 },
  { APPRENTICE, "The Barrens", H, "Tinkerwiz", 3494, 62.6, 32.6 },
'''

# Brohann's spz: the Forever spot first, then a Classic-map leftover.
DB = {
    "umap": {"1453": ["Stormwind City", 1415, 3, 0], "1413": ["The Barrens", 1414, 3, 2]},
    "spz": {
        "c5384": {"1453": [694, 404, 642, 208]},
        "c11867": {"1453": [637, 691]},
        "c3494": {"1413": [627, 363]},
    },
}


class CoordsTest(unittest.TestCase):
    def spots(self):
        out = {}
        for _, zone, npc_id, _, _, _ in coords.places(LUA):
            out.setdefault(str(npc_id), {})[zone] = list(coords.forever_spot(DB, npc_id, zone))
        return out

    def test_finds_both_layouts(self):
        found = [(z, i, x, y) for _, z, i, x, y, _ in coords.places(LUA)]
        self.assertEqual(found, [
            ("Stormwind City", 5384, 64.3, 20.6),
            ("Stormwind City", 11867, 63.8, 69.0),
            ("The Barrens", 3494, 62.6, 32.6),
        ])

    def test_first_spot_is_forever(self):
        self.assertEqual(coords.forever_spot(DB, 5384, "Stormwind City"), (69.4, 40.4))
        self.assertIsNone(coords.forever_spot(DB, 5384, "Elwynn Forest"))

    def test_classic_coordinates_are_mismatches(self):
        bad = coords.mismatches(LUA, self.spots())
        self.assertEqual([(i, ours) for _, _, i, ours, _ in bad], [(5384, (64.3, 20.6)), (3494, (62.6, 32.6))])

    def test_fix_moves_pins_and_retags(self):
        out = coords.fixed(LUA, self.spots())
        self.assertIn("npcId = 5384, x = 69.4, y = 40.4 }, -- coords: ForeverDB", out)
        self.assertIn("npcId = 11867, x = 63.8, y = 69.0 },", out)
        self.assertIn('"Tinkerwiz", 3494, 62.7, 36.3 }', out)
        self.assertEqual(coords.mismatches(out, self.spots()), [])

    def test_shipped_data_matches_spots(self):
        self.assertEqual(coords.main(["--check"]), 0)


if __name__ == "__main__":
    unittest.main()
