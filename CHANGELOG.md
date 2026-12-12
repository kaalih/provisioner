# Changelog

All notable changes to Provisioner are listed here. The format follows
[Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and versions follow
[Semantic Versioning](https://semver.org/).

Add each change under **Unreleased** as it merges. When you cut a release,
rename that heading to the version and date (see "Releasing" in the README).
The release workflow uses the section whose heading matches the tag as the
GitHub Release notes.

## [Unreleased]

### Added

- Tracker (`/prov`) listing what to buy, pick up or train for the active Plan,
  starting with Cooking 300.
- Requirement kinds, gates, bank counts and marking a Requirement done.
- The Plan: Suggested Goals, Goal status and the Plan editor.
- Planned professions.
- Plan editor as a tabbed window: one tab per Goal group, Goals expand to
  show their next available Requirements with a waypoint pin, and dungeons
  are sorted by level range.
- Curated data format and a data check.
- Here: the zone banner and waypoints (TomTom when installed).
- Dungeon Goals list every quest for the dungeon, including class quests and
  quests that start inside, and every earlier step of their chains, generated
  from ForeverDB by `tools/data/dungeons.py`.
- World map markers at located Sources.
- Vendor highlights, side panel and Buy button.
- Trainer and quest giver lines.
- Item tooltips.
- Keep warning bag borders at the vendor.
- Minimap button and Settings panel.
- Here widget: an on-screen list of what to do in the current zone, with a
  pin per row for a waypoint (`/prov widget`).
- Accepted quests stay in the tracker and the Plan editor, marked Active, until
  they are turned in (they used to disappear on accept). An Active quest names
  where to turn it in, and its waypoint points there, not at the quest giver.
- Click a quest row in the tracker, the Here widget or the Plan editor to
  open the quest log on that quest. Rows for items a quest needs open the
  quest they are for. A quest not picked up yet sets a waypoint at its giver
  instead, since the quest log only holds quests you have.
- A quest that starts a chain shows how many quests follow it, such as
  "+3 quests", in the tracker, the Here widget and the Plan editor.
- Release packaging: pushing a `v*` tag builds the addon zip and attaches it to
  a GitHub Release.

### Fixed

- A weapon skill the character knows counts as trained even when the client
  names it "Swords" or "Axes" and the data says "One-Handed Swords".
- Map pins for dungeon quest givers in Stormwind City, Eastern Plaguelands
  and Redridge Mountains, and for Tinkerwiz in The Barrens, now sit where
  the NPC stands on Forever's map (they used Classic map coordinates).
- `/prov skills` and the snapshot keep only professions, the weapon skills
  the Weapon skills Goal trains, and Riding; talent lines, armor
  proficiencies and languages are dropped (#47).
- Skill lines fall back to the Classic API when `C_SkillInfo` errors or returns
  nothing, so profession Goals don't silently vanish.
- Unknown event names, a failing Settings API or a missing client function no
  longer stop the addon loading; each piece is set up on its own.
- Vendor, trainer and quest panels, bag borders and the zone banner are cleared
  after combat if their window closed during it.
- Items sold in stacks are bought one stack per call, so a Buy click can't buy
  a multiple of the stack size too many.
- Map markers and Go buttons recover if the map list wasn't ready at first use.
- The tracker scrolls instead of growing past the screen.
- Snoozed Goals and level gates wake on the level-up itself.
