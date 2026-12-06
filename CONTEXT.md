# Provisioner

A WoW Forever addon that tells a character what to buy, pick up, learn or keep where they are standing, because something later in their leveling will need it.

## Language

### Requirements

**Requirement**:
One thing the character must get, pick up, learn or train in order to fulfil something later, such as "20 cheese for the Cooking 300 quest".
_Avoid_: Entry, task, reminder, thing to do

**Phase**:
Where a Requirement stands in its lifecycle: Needed, Held or Done.

**Needed**:
The Phase in which the character does not yet have what the Requirement asks for, so Provisioner points to where to get it.

**Held**:
The Phase in which the character has enough of the item but its purpose is not yet fulfilled, so Provisioner stops asking them to get it and protects it from being sold.
_Avoid_: Keep (as an action or category)

**Done**:
The Phase in which the Requirement's purpose is fulfilled, so the items are released and nothing more is shown.

**Source**:
One place where a Requirement can be met: a zone, optionally narrowed to an NPC. A Requirement can have many Sources.
_Avoid_: Where, location

### Protection

**Keep warning**:
A warning shown when a Held item is about to be sold. It warns and never blocks the sale.
_Avoid_: Sell block, keep guard
