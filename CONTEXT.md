# Provisioner

A WoW Forever addon that tells a character what to buy, pick up, learn or keep where they are standing, because something later in their leveling will need it.

## Language

### Planning

**Goal**:
Something the player aims to do later, such as reach Cooking 300, run Deadmines or get the Felsteed. Every Requirement belongs to exactly one Goal.
_Avoid_: Objective, category, chain

**Plan**:
The set of Goals a character is going for. It starts from the Suggested Goals, and the player can change it.
_Avoid_: Profile, config, objective config

**Suggested Goals**:
The Goals Provisioner proposes from a character's class, race, faction and learned professions. Race only narrows Goals that differ by race, such as priest racial spells or shaman totem quests. A Goal the player has not touched follows the suggestion as it changes; a Goal the player has set stays as they set it.

**Goal status**:
How a Goal sits in the Plan: Tracked, Snoozed until a given level, or Untracked.
_Avoid_: Hidden, disabled

**Planned profession**:
A profession the player tracks Goals for without having learned it yet, for example a crafting profession they will switch to later. Skill requirements are not applied to its Goals, so the player can stock up before learning it.

### Requirements

**Requirement**:
One thing the character must get, pick up or train for a Goal, such as "20 cheese for the Cooking 300 quest".
_Avoid_: Entry, task, reminder, thing to do

**Requirement kind**:
What a Requirement asks for: an item (with a quantity), a quest to pick up, or a training at a trainer. What the player does follows from the kind; it is never written separately.
_Avoid_: Action

**Gate**:
A condition a Requirement needs before Provisioner shows it: a minimum level, a class, a race, a faction, a profession skill, or quests done or not done. Every gate is hard; a Planned profession skips only its own skill gate.
_Avoid_: Filter, prerequisite

**Phase**:
Where a Requirement stands: Needed, Held or Done.

**Needed**:
The character does not yet have what the Requirement asks for, so Provisioner says where to get it.

**Held**:
The character has enough of the item but the Goal it serves is not yet reached, so Provisioner stops asking them to get more.

**Done**:
The Requirement's purpose is fulfilled (quest turned in, recipe learned, rank trained), so nothing more is shown.

**Source**:
One place where a Requirement can be met: a vendor or trainer (a zone, optionally narrowed to an NPC), or a drop (a note only, with no zone). A Requirement can have many Sources.
_Avoid_: Where, location

**Shopping list**:
For one item, the sum of the quantities of all its Needed Requirements across every Goal in the Plan. Requirements for the same item add up; they never share.

### Views

**Here**:
The Needed Requirements that have a Source in the zone the character is standing in.

**Ahead**:
What a quest Requirement's objectives ask for out in the world (items to collect, creatures to kill, and the zones where), shown before the quest is reached, so a later chain step's needs are met while the player is in the right zone. Ahead covers quests not yet turned in: in the log, ready to pick up, or a later step. Before a quest is in the log, Ahead shows only items that can be gathered and kept; kills and quest-only drops wait for the quest. In a zone it counts toward Here.
_Avoid_: Lookahead, preview

### Protection

**Keep warning**:
A warning shown when an item that counts toward any Requirement that is not Done is about to be sold, whether that Requirement is Needed or Held. It warns and never blocks the sale.
_Avoid_: Sell block, keep guard
