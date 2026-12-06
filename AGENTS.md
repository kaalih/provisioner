# Provisioner

## Agent skills

### Issue tracker

Issues live in this repo's GitHub Issues (kaalih/provisioner), managed with the `gh` CLI. See `docs/agents/issue-tracker.md`.

### Triage labels

Default vocabulary: `needs-triage`, `needs-info`, `ready-for-agent`, `ready-for-human`, `wontfix`. See `docs/agents/triage-labels.md`.

### Domain docs

Single-context: one `CONTEXT.md` and `docs/adr/` at the repo root, created lazily. See `docs/agents/domain.md`.

## Layout

- The addon itself (TOC and every Lua file the client loads) lives in `Provisioner/`, never the repo root: a junction from the Forever client's `Interface\AddOns\Provisioner` points at that folder. A new Lua file must also be listed in `Provisioner/Provisioner.toc`.
- `Provisioner/Core.lua` is the pure-Lua core (no WoW API); `Provisioner/Core*.lua` files such as `CoreVendor.lua` add more questions to `ns.Core` and load after it. It is the only test seam: tests go through its public functions with a snapshot, Plan state and small fixture data.
- `Provisioner/Data/` holds curated data. Game ids must come from a Forever-specific source or be checked in game; say which ids still need an in-game check.
- A data file with a Goal definition in `tools/data/goals/` is generated: edit the definition or `tools/data/confirmed.json` and run `tools/data/generate.py` (see `tools/data/README.md`), never the Lua. CI fails when they disagree.
- The other files in `Provisioner/` are the thin game layer (snapshot builder, events, UI). They are checked by hand in game, with no WoW API fakes. Every UI change checks `InCombatLockdown()` first.
- The TOC's interface number for Forever is 16001 (warcraft.wiki.gg TOC format page); issue #5 confirms it in game.

## Tests

busted on Lua 5.1 (WoW's Lua version), from the repo root: `busted`. Specs are in `spec/`, and `spec/helper.lua` loads addon files the way the client does (addon name and a shared namespace as varargs). CI runs them on every push and pull request. Daniel has no Lua or busted installed locally, so rely on CI or a cloud session.
