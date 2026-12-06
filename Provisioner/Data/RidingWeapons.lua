-- Curated data: Riding and Weapon skills Goals, both factions (#18).
--
-- DRAFT, NOT VERIFIED IN FOREVER. Everything here comes from Warcraft
-- Tavern's WoW Forever guides, fetched 2026-12-06:
--   https://www.warcrafttavern.com/forever/guides/riding/
--   https://www.warcrafttavern.com/forever/guides/weapon-trainers/
-- Daniel checks each entry in game (see the PR's checklist), then replaces
-- the clientVersion stamp with the client he checked it on. Until then this
-- set must not ship.

local _, ns = ...

local goals = {}

-- Racial riding trainers. Each also offers "Learning to Ride" (the free
-- first mount quest) at level 40. Any of your faction's trainers can teach
-- the universal Riding skill (assumed: the source says Forever has one
-- Riding skill, not per-race skills).
local RIDING_TRAINERS = {
  { type = "trainer", zone = "Elwynn Forest", faction = "Alliance", npc = "Randal Hunter", npcId = 4732, x = 84.3, y = 64.9 }, -- Human, Eastvale Logging Camp
  { type = "trainer", zone = "Darnassus", faction = "Alliance", npc = "Jartsam", npcId = 4753, x = 38.1, y = 16.1 }, -- Night Elf
  { type = "trainer", zone = "Dun Morogh", faction = "Alliance", npc = "Ultham Ironhorn", npcId = 4772, x = 63.7, y = 50.1 }, -- Dwarf, Amberstill Ranch
  { type = "trainer", zone = "Dun Morogh", faction = "Alliance", npc = "Binjy Featherwhistle", npcId = 7954, x = 49.2, y = 48.1 }, -- Gnome, Steelgrill's Depot
  { type = "trainer", zone = "Orgrimmar", faction = "Horde", npc = "Kildar", npcId = 4752, x = 69.4, y = 13.1 }, -- Orc
  { type = "trainer", zone = "Durotar", faction = "Horde", npc = "Xar'Ti", npcId = 7953, x = 55.3, y = 75.5 }, -- Troll, Sen'jin Village
  { type = "trainer", zone = "Mulgore", faction = "Horde", npc = "Kar Stormsinger", npcId = 3690, x = 46.8, y = 61.9 }, -- Tauren, Bloodhoof Village
  { type = "trainer", zone = "Tirisfal Glades", faction = "Horde", npc = "Velma Warnam", npcId = 4773, x = 60.2, y = 52.4 }, -- Undead, Brill
  { type = "trainer", zone = "Zephras Isle", faction = "Neutral", npc = "Genn Fairweather", npcId = 265756, x = 53.8, y = 81.3 }, -- Skyborne (High Order and Windshapers), Fairweather Stables
}

local function questGivers(trainers)
  local result = {}
  for i, source in ipairs(trainers) do
    local copy = {}
    for k, v in pairs(source) do
      copy[k] = v
    end
    copy.type = "questgiver"
    result[i] = copy
  end
  return result
end

-- Paladins and Warlocks learn riding and get their mounts through class
-- quests, so the riding trainer Requirements are for every other class.
local RIDING_CLASSES = { "DRUID", "HUNTER", "MAGE", "PRIEST", "ROGUE", "SHAMAN", "WARRIOR" }

goals[#goals + 1] = {
  id = "riding-apprentice",
  name = "Apprentice Riding",
  group = "Riding",
  requirements = {
    {
      id = "riding-apprentice-learning-to-ride",
      kind = "quest",
      quest = 97170,
      questName = "Learning to Ride",
      purpose = "Free first mount: turn it in at the mount vendor after training",
      gates = { minLevel = 40, class = RIDING_CLASSES },
      sources = questGivers(RIDING_TRAINERS),
    },
    {
      id = "riding-apprentice-train",
      kind = "training",
      trainingName = "Apprentice Riding",
      purpose = "60% mount speed at level 40 (100 gold, 10% off at Honored)",
      doneWhen = { spellKnown = 33389 },
      gates = { minLevel = 40, class = RIDING_CLASSES },
      sources = RIDING_TRAINERS,
    },
  },
}

goals[#goals + 1] = {
  id = "riding-journeyman",
  name = "Journeyman Riding",
  group = "Riding",
  requirements = {
    {
      id = "riding-journeyman-train",
      kind = "training",
      trainingName = "Journeyman Riding",
      purpose = "100% mount speed at level 60 (1000 gold, 10% off at Honored)",
      doneWhen = { spellKnown = 33392 },
      gates = { minLevel = 60, class = RIDING_CLASSES },
      -- Assumed: the same racial trainers teach Journeyman Riding.
      sources = RIDING_TRAINERS,
    },
  },
}

-- Weapon trainers.
local WEAPON_TRAINERS = {
  ["Ilyenia Moonfire"] = { type = "trainer", zone = "Darnassus", faction = "Alliance", npc = "Ilyenia Moonfire", npcId = 11866, x = 57.6, y = 46.7 }, -- Warrior's Terrace
  ["Buliwyf Stonehand"] = { type = "trainer", zone = "Ironforge", faction = "Alliance", npc = "Buliwyf Stonehand", npcId = 11865 }, -- Military Ward, same shop as Bixi; no coordinates in source
  ["Bixi Wobblebonk"] = { type = "trainer", zone = "Ironforge", faction = "Alliance", npc = "Bixi Wobblebonk", npcId = 13084, x = 62.2, y = 89.6 }, -- Timberline Arms, Military Ward
  ["Woo Ping"] = { type = "trainer", zone = "Stormwind City", faction = "Alliance", npc = "Woo Ping", npcId = 11867, x = 63.8, y = 69.0 }, -- Weller's Arsenal, Trade District
  ["Sayoc"] = { type = "trainer", zone = "Orgrimmar", faction = "Horde", npc = "Sayoc", npcId = 11868, x = 81.5, y = 19.6 }, -- Arms of Legend, Valley of Honor
  ["Hanashi"] = { type = "trainer", zone = "Orgrimmar", faction = "Horde", npc = "Hanashi", npcId = 2704 }, -- same shop as Sayoc; no coordinates in source
  ["Ansekhwa"] = { type = "trainer", zone = "Thunder Bluff", faction = "Horde", npc = "Ansekhwa", npcId = 11869, x = 40.9, y = 62.7 }, -- Thunder Bluff Weapons, Lower Rise
  ["Archibald"] = { type = "trainer", zone = "Undercity", faction = "Horde", npc = "Archibald", npcId = 11870, x = 57.3, y = 32.8 }, -- The War Quarter, inner ring
}

local function trainersFor(names)
  local result = {}
  for i, name in ipairs(names) do
    result[i] = WEAPON_TRAINERS[name]
  end
  return result
end

-- Weapon skill, the classes that can train it, and the trainers teaching it.
-- Polearms need level 20 (1 gold); the rest are level 1 (10 silver).
local WEAPON_SKILLS = {
  { "Bows", { "HUNTER", "ROGUE", "WARRIOR" }, { "Ilyenia Moonfire", "Sayoc", "Hanashi" } },
  { "Crossbows", { "HUNTER", "ROGUE", "WARRIOR" }, { "Bixi Wobblebonk", "Woo Ping", "Archibald" } },
  { "Daggers", { "DRUID", "HUNTER", "MAGE", "PRIEST", "ROGUE", "SHAMAN", "WARLOCK", "WARRIOR" }, { "Ilyenia Moonfire", "Bixi Wobblebonk", "Woo Ping", "Sayoc", "Archibald" } },
  { "Fist Weapons", { "DRUID", "HUNTER", "ROGUE", "SHAMAN", "WARRIOR" }, { "Ilyenia Moonfire", "Buliwyf Stonehand", "Sayoc" } },
  { "Guns", { "HUNTER", "ROGUE", "WARRIOR" }, { "Buliwyf Stonehand", "Ansekhwa" } },
  { "One-Handed Axes", { "HUNTER", "PALADIN", "ROGUE", "SHAMAN", "WARRIOR" }, { "Buliwyf Stonehand", "Sayoc", "Hanashi" } },
  { "One-Handed Maces", { "DRUID", "PALADIN", "PRIEST", "ROGUE", "SHAMAN", "WARRIOR" }, { "Buliwyf Stonehand", "Ansekhwa" } },
  { "One-Handed Swords", { "HUNTER", "MAGE", "PALADIN", "ROGUE", "WARLOCK", "WARRIOR" }, { "Woo Ping", "Archibald" } },
  { "Polearms", { "DRUID", "HUNTER", "PALADIN", "WARRIOR" }, { "Woo Ping", "Archibald" } },
  { "Staves", { "DRUID", "HUNTER", "MAGE", "PRIEST", "SHAMAN", "WARLOCK", "WARRIOR" }, { "Ilyenia Moonfire", "Woo Ping", "Sayoc", "Hanashi", "Ansekhwa" } },
  { "Thrown", { "HUNTER", "ROGUE", "WARRIOR" }, { "Ilyenia Moonfire", "Bixi Wobblebonk", "Sayoc", "Hanashi" } },
  { "Two-Handed Axes", { "HUNTER", "PALADIN", "SHAMAN", "WARRIOR" }, { "Buliwyf Stonehand", "Sayoc", "Hanashi" } },
  { "Two-Handed Maces", { "DRUID", "PALADIN", "SHAMAN", "WARRIOR" }, { "Buliwyf Stonehand", "Ansekhwa" } },
  { "Two-Handed Swords", { "HUNTER", "PALADIN", "WARRIOR" }, { "Woo Ping", "Archibald" } },
}

local requirements = {}
for _, entry in ipairs(WEAPON_SKILLS) do
  local skill, classes, trainers = entry[1], entry[2], entry[3]
  local gates = { class = classes }
  if skill == "Polearms" then
    gates.minLevel = 20
  end
  requirements[#requirements + 1] = {
    id = "weapons-" .. skill:lower():gsub("[^%a]+", "-"),
    kind = "training",
    trainingName = skill,
    purpose = "Train it before you find a " .. skill:lower() .. " upgrade",
    doneWhen = { skill = skill },
    gates = gates,
    sources = trainersFor(trainers),
  }
end

goals[#goals + 1] = {
  id = "weapon-skills",
  name = "Weapon skills",
  group = "Weapon skills",
  requirements = requirements,
}

ns.Data.addSet({
  name = "Riding and Weapon skills",
  clientVersion = "UNVERIFIED-draft",
  goals = goals,
})
