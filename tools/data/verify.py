#!/usr/bin/env python3
"""Turn in-game recordings into confirmed Sources.

The recorder (/prov record) saves what merchants, trainers and quest givers
showed into the account's SavedVariables file, Provisioner.lua. This reads
it and adds to tools/data/confirmed.json every recorded NPC that is a Source
for a Requirement in tools/data/goals/: a vendor selling its item, a quest
giver offering its quest, a trainer listing its profession rank. Then run
generate.py to ship them.

  python3 tools/data/verify.py "<WoW>/_forever_/WTF/Account/<ACCOUNT>/SavedVariables/Provisioner.lua"
"""

import argparse
import json
import re
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

import generate  # noqa: E402

RANKS = {1: "Apprentice", 2: "Journeyman", 3: "Expert", 4: "Artisan"}

# Skill line ids (SkillLine.db2) of the professions trainers teach.
SKILL_LINES = {
    129: "First Aid", 164: "Blacksmithing", 165: "Leatherworking", 171: "Alchemy",
    182: "Herbalism", 185: "Cooking", 186: "Mining", 197: "Tailoring", 202: "Engineering",
    333: "Enchanting", 356: "Fishing", 393: "Skinning",
}


# --- SavedVariables (a Lua file of assignments to globals) --------------------

TOKEN = re.compile(r'''
    \s+ | --\[\[.*?\]\] | --[^\n]* |
    (?P<str>"(?:\\.|[^"\\])*") |
    (?P<num>-?\d+(?:\.\d+)?(?:[eE][-+]?\d+)?) |
    (?P<name>[A-Za-z_][A-Za-z_0-9]*) |
    (?P<sym>[{}\[\]=,;])
''', re.S | re.X)

ESCAPES = {"n": "\n", "t": "\t", "\\": "\\", '"': '"', "'": "'", "r": "\r"}


def tokens(text):
    pos = 0
    while pos < len(text):
        m = TOKEN.match(text, pos)
        if not m:
            raise ValueError("can't read SavedVariables at character %d" % pos)
        pos = m.end()
        for kind in ("str", "num", "name", "sym"):
            if m.group(kind) is not None:
                yield kind, m.group(kind)
                break


def unquote(s):
    body = s[1:-1]
    return re.sub(r"\\(\d{1,3}|.)", lambda m: chr(int(m.group(1))) if m.group(1).isdigit() else ESCAPES.get(m.group(1), m.group(1)), body)


class Parser:
    def __init__(self, text):
        self.toks = list(tokens(text))
        self.i = 0

    def peek(self):
        return self.toks[self.i] if self.i < len(self.toks) else (None, None)

    def take(self, value=None):
        tok = self.peek()
        if value is not None and tok[1] != value:
            raise ValueError("expected %r, found %r" % (value, tok[1]))
        self.i += 1
        return tok

    def value(self):
        kind, text = self.take()
        if kind == "str":
            return unquote(text)
        if kind == "num":
            return float(text) if re.search(r"[.eE]", text) else int(text)
        if kind == "name":
            return {"true": True, "false": False, "nil": None}[text]
        if text == "{":
            return self.table()
        raise ValueError("unexpected %r" % text)

    def table(self):
        array, mapping = [], {}
        while self.peek()[1] != "}":
            kind, text = self.peek()
            if text == "[":
                self.take("[")
                key = self.value()
                self.take("]")
                self.take("=")
                mapping[key] = self.value()
            elif kind == "name" and self.toks[self.i + 1][1] == "=":
                self.take()
                self.take("=")
                mapping[text] = self.value()
            else:
                array.append(self.value())
            if self.peek()[1] in (",", ";"):
                self.take()
        self.take("}")
        if mapping and all(isinstance(k, int) for k in mapping) and not array:
            return [mapping[k] for k in sorted(mapping)]
        if array and not mapping:
            return array
        mapping.update({i + 1: v for i, v in enumerate(array)})
        return mapping

    def globals(self):
        out = {}
        while self.i < len(self.toks):
            _, name = self.take()
            self.take("=")
            out[name] = self.value()
        return out


def read_saved_variables(text):
    return Parser(text).globals()


# --- Recordings -> confirmed records ------------------------------------------


def wanted(definitions):
    """What the Goal definitions look for: items, quests and skill steps."""
    items, quests, steps = set(), set(), set()
    for d in definitions:
        for goal in d["goals"]:
            for req in goal["requirements"]:
                spec = req.get("sources", {})
                if "vendorsOf" in spec:
                    items.add(spec["vendorsOf"])
                if "questGiversOf" in spec:
                    quests.add(spec["questGiversOf"])
                if "trainersOf" in spec:
                    steps.add((spec["trainersOf"]["skillLine"], spec["trainersOf"]["step"]))
    return items, quests, steps


def teaches(services, skill_line, step):
    prof, rank = SKILL_LINES.get(skill_line), RANKS.get(step)
    if not prof or not rank:
        return False
    for s in services:
        name, _, sub = s.partition("|")
        if name == "%s %s" % (rank, prof) or (name == prof and sub == rank):
            return True
    return False


def confirmations(recordings, definitions):
    items, quests, steps = wanted(definitions)
    out = []
    for rec in recordings.values():
        base = {"type": rec["kind"], "npcId": rec["npcId"], "npc": rec.get("npc"), "zone": rec.get("zone")}
        if rec.get("faction") in ("Alliance", "Horde"):
            base["faction"] = rec["faction"]
        if rec.get("x") is not None:
            base["x"], base["y"] = rec["x"], rec["y"]
        base["build"] = rec.get("build")
        base["buildNumber"] = rec.get("buildNumber")
        base["by"] = "recorder"
        if rec["kind"] == "vendor":
            for item in sorted(items & set(rec.get("items", []))):
                out.append(dict(base, item=item))
        elif rec["kind"] == "questgiver":
            for quest in sorted(quests & set(rec.get("quests", []))):
                out.append(dict(base, quest=quest))
        elif rec["kind"] == "trainer":
            for line, step in sorted(steps):
                if teaches(rec.get("services", []), line, step):
                    out.append(dict(base, skillStep="%d:%d" % (line, step)))
    return out


def record_key(r):
    field = "item" if "item" in r else "quest" if "quest" in r else "skillStep"
    return (r["type"], r["npcId"], field, r[field])


def merge(existing, new):
    """New recordings replace older confirmations of the same Source."""
    by_key = {record_key(r): r for r in existing}
    changed = 0
    for r in new:
        r = {k: v for k, v in r.items() if v is not None}
        if by_key.get(record_key(r)) != r:
            by_key[record_key(r)] = r
            changed += 1
    merged = sorted(by_key.values(), key=lambda r: (r["type"], r["npcId"], str(record_key(r)[3])))
    return merged, changed


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("saved_variables", help="the account's SavedVariables/Provisioner.lua")
    args = parser.parse_args(argv)

    saved = read_saved_variables(Path(args.saved_variables).read_text(encoding="utf-8"))
    recordings = (saved.get("ProvisionerDB") or {}).get("recordings") or {}
    new = confirmations(recordings, generate.load_definitions())
    doc = json.loads(generate.CONFIRMED.read_text(encoding="utf-8"))
    doc["confirmed"], changed = merge(doc["confirmed"], new)
    generate.CONFIRMED.write_text(json.dumps(doc, indent=2, ensure_ascii=False) + "\n", encoding="utf-8")
    print("%d recorded NPCs, %d Sources confirmed, %d new or changed." % (len(recordings), len(new), changed))
    return 0


if __name__ == "__main__":
    sys.exit(main())
