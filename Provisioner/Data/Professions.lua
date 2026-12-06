-- Curated data: profession rank Goals, both factions.
--
-- DRAFT, NOT CHECKED IN GAME. clientVersion says so until Daniel checks the
-- entries against the Forever client and stamps the real version (#16).
--
-- One Goal per profession ("Alchemy ranks"): a training Requirement per rank
-- (Apprentice, Journeyman, Expert, Artisan) with the trainers that teach it.
-- Secondary professions learn Expert from a book (a training Requirement whose
-- Source is the book vendor) and Artisan from a quest, so those Goals also
-- carry the quest pickup and, for Cooking, the quest's drop items.
--
-- Sources: Warcraft Tavern's WoW Forever guides (profession trainer
-- locations with NPC ids and coordinates; the Cooking, Fishing and First Aid
-- leveling guides for books, quests and rank requirements), plus
-- forever.warcraftdb.com titles for quest and NPC ids. Values that come from
-- Classic knowledge rather than a Forever source are marked "Classic:".
-- See the PR for the full verification checklist.

local _, ns = ...

local A, H, N = "Alliance", "Horde", "Neutral"
local APPRENTICE, JOURNEYMAN, EXPERT, ARTISAN = 1, 2, 3, 4

-- Rank rules (Warcraft Tavern professions overview and leveling guides).
-- Classic: a trainer teaches its own rank and every rank below it.
local RANKS = {
  { name = "Apprentice", max = 75 },
  { name = "Journeyman", max = 150, skill = 50, level = 10 },
  { name = "Expert", max = 225, skill = 125, level = 20 },
  { name = "Artisan", max = 300, skill = 200, level = 35 },
}

local function slug(text)
  return (text:lower():gsub("[^%a]+", "-"))
end

-- A trainer row: { rank, zone, faction, npc, npcId, x, y }.
local function source(sourceType, t)
  return { type = sourceType, zone = t[2], faction = t[3], npc = t[4], npcId = t[5], x = t[6], y = t[7] }
end

local function trainersFor(trainers, rank)
  local sources = {}
  for _, t in ipairs(trainers) do
    if t[1] >= rank then
      sources[#sources + 1] = source("trainer", t)
    end
  end
  return sources
end

local function training(prof, rankIndex, sources, fields)
  local rank = RANKS[rankIndex]
  local req = {
    id = "professions-" .. slug(prof) .. "-" .. slug(rank.name),
    kind = "training",
    trainingName = rank.name .. " " .. prof,
    purpose = rank.name .. " " .. prof .. ": raises the " .. prof .. " cap to " .. rank.max,
    doneWhen = { skill = prof, max = rankIndex > APPRENTICE and rank.max or nil },
    gates = {
      profession = { name = prof, skill = rank.skill },
      minLevel = rank.level,
    },
    sources = sources,
  }
  for k, v in pairs(fields or {}) do
    req[k] = v
  end
  return req
end

local goals = {}

local function goal(prof, requirements)
  goals[#goals + 1] = {
    id = "professions-" .. slug(prof),
    name = prof .. " ranks",
    group = "Professions",
    suggestWhen = { profession = prof },
    requirements = requirements,
  }
end

-- A primary profession: every rank from its trainers. Crafting professions
-- need level 5 for Apprentice; gathering needs level 1.
local function primary(prof, apprenticeLevel, trainers)
  local requirements = {}
  for rank = APPRENTICE, ARTISAN do
    local fields = nil
    if rank == APPRENTICE then
      fields = { gates = { profession = { name = prof }, minLevel = apprenticeLevel } }
    end
    requirements[#requirements + 1] = training(prof, rank, trainersFor(trainers, rank), fields)
  end
  goal(prof, requirements)
end

primary("Alchemy", 5, {
  { APPRENTICE, "Elwynn Forest", A, "Alchemist Mallory", 1215, 39.8, 48.4 },
  { APPRENTICE, "Teldrassil", A, "Cyndra Kindwhisper", 3603, 57.6, 60.7 },
  { APPRENTICE, "Loch Modan", A, "Ghak Healtouch", 1470, 37.0, 49.3 },
  { APPRENTICE, "Zephras Isle", A, "Iaadaria Bitterwind", 253004, 66.3, 79.5 },
  { APPRENTICE, "Darnassus", A, "Milla Fairancora", 11041, 55.4, 22.9 },
  { APPRENTICE, "Zephras Isle", N, "Nyassa Swiftdraught", 257019, 43.7, 43.4 },
  { APPRENTICE, "Stormwind City", A, "Tel'Athir", 5500, 55.5, 85.4 },
  { APPRENTICE, "Zephras Isle", N, "Valiena Swiftgale", 257005, 59.3, 76.2 },
  { APPRENTICE, "Ironforge", A, "Vosur Brakthel", 1246, 67.0, 54.2 },
  { JOURNEYMAN, "Dustwallow Marsh", A, "Alchemist Narett", 4900, 64.0, 47.6 },
  { JOURNEYMAN, "Stranglethorn Vale", N, "Jaxin Chong", 2837, 28.0, 78.0 },
  { JOURNEYMAN, "Ashenvale", A, "Kylanna", 3964, 50.8, 67.1 },
  { JOURNEYMAN, "Stormwind City", A, "Lilyssia Nightbreeze", 5499, 55.5, 85.4 },
  { JOURNEYMAN, "Ironforge", A, "Tally Berryfizz", 5177, 67.2, 54.2 },
  { EXPERT, "Darnassus", A, "Ainethil", 4160, 55.5, 23.1 },
  { EXPERT, "Alterac Mountains", A, "Linzy Blackbolt", 246795, 18.7, 62.4 },
  { EXPERT, "Alterac Mountains", A, "Patricia Egan", 275322, 18.7, 62.4 },
  { EXPERT, "Darnassus", A, "Sylvanna Forestmoon", 11042, 56.1, 24.3 },
  { ARTISAN, "Feralas", A, "Kylanna Windwhisper", 7948, 32.6, 43.7 },
  { ARTISAN, "Swamp of Sorrows", H, "Rogvar", 1386, 48.3, 55.5 },
  { ARTISAN, "Felwood", N, "Master Mycologist Shurome", 259585, 51.5, 81.9 },
  { APPRENTICE, "Tirisfal Glades", H, "Carolai Anise", 2132, 59.5, 52.3 },
  { APPRENTICE, "Undercity", H, "Doctor Martin Felben", 11044, 46.5, 74.6 },
  { APPRENTICE, "Thunder Bluff", H, "Kray", 11047, 47.1, 34.6 },
  { APPRENTICE, "Durotar", H, "Miao'zan", 3184, 55.5, 74.0 },
  { APPRENTICE, "Orgrimmar", H, "Whuut", 11046, 55.5, 33.4 },
  { JOURNEYMAN, "Thunder Bluff", H, "Bena Winterhoof", 3009, 46.6, 33.2 },
  { JOURNEYMAN, "Undercity", H, "Doctor Marsh", 4609, 51.6, 75.4 },
  { JOURNEYMAN, "Hillsbrad Foothills", H, "Serge Hinott", 2391, 61.5, 19.2 },
  { JOURNEYMAN, "Orgrimmar", H, "Yelmak", 3347, 56.4, 33.8 },
  { EXPERT, "Undercity", H, "Doctor Herbert Halsey", 4611, 48.3, 72.3 },
})

primary("Blacksmithing", 5, {
  { APPRENTICE, "Zephras Isle", N, "Aedi Thriceforged", 251913, 44.8, 44.3 },
  { APPRENTICE, "Riverglades", A, "Alphonse Dumas", 259250, 64.4, 82.0 },
  { APPRENTICE, "Stormwind City", A, "Dane Lindgren", 957, 63.8, 37.2 },
  { APPRENTICE, "Darkshore", A, "Delfrum Flintbeard", 6299, 38.2, 41.0 },
  { APPRENTICE, "Stormwind City", A, "Gelman Stonehand", 5513, 59.1, 37.7 },
  { APPRENTICE, "Ironforge", A, "Groum Stonebeard", 10277, 52.2, 41.4 },
  { APPRENTICE, "Elwynn Forest", A, "Smith Argus", 514, 41.7, 65.6 },
  { APPRENTICE, "Dun Morogh", A, "Tognus Flintfire", 1241, 45.2, 52.1 },
  { JOURNEYMAN, "Duskwood", A, "Clarise Gnarltree", 3136, 74.0, 48.1 },
  { JOURNEYMAN, "Zephras Isle", N, "Daeann Steelwind", 252479, 65.4, 80.0 },
  { JOURNEYMAN, "Ironforge", A, "Rotgath Stonebeard", 10276, 51.2, 43.2 },
  { JOURNEYMAN, "Stormwind City", A, "Therum Deepforge", 5511, 63.4, 37.0 },
  { EXPERT, "Alterac Mountains", A, "Alard Schmied", 28694, 19.7, 63.2 },
  { EXPERT, "Ironforge", A, "Bengus Deepforge", 4258, 51.6, 42.4 },
  { ARTISAN, "Stranglethorn Vale", N, "Brikk Keencraft", 2836, 29.0, 75.5 },
  { APPRENTICE, "Undercity", H, "Basil Frye", 4605, 61.0, 28.4 },
  { APPRENTICE, "Durotar", H, "Dwukk", 3174, 52.1, 40.6 },
  { APPRENTICE, "Silverpine Forest", H, "Guillaume Sorouy", 3557, 43.2, 41.0 },
  { APPRENTICE, "Riverglades", H, "Gur'dok", 256658, 60.2, 46.1 },
  { APPRENTICE, "Thunder Bluff", H, "Thrag Stonehoof", 10278, 39.9, 56.5 },
  { APPRENTICE, "Orgrimmar", H, "Ug'thok", 10266, 80.6, 23.8 },
  { JOURNEYMAN, "Tirisfal Glades", H, "Angus Hammerhand", 276067, 21.2, 45.8 },
  { JOURNEYMAN, "Undercity", H, "James Van Brunt", 4596, 61.6, 30.2 },
  { JOURNEYMAN, "Thunder Bluff", H, "Karn Stonehoof", 2998, 39.7, 55.5 },
  { JOURNEYMAN, "Orgrimmar", H, "Snarl", 1383, 79.8, 23.4 },
  { JOURNEYMAN, "The Barrens", H, "Traugh", 3478, 51.2, 28.8 },
  { EXPERT, "Orgrimmar", H, "Saru Steelfury", 3355, 82.4, 23.5 },
})

primary("Enchanting", 5, {
  { APPRENTICE, "Teldrassil", A, "Alanna Raveneye", 3606, 36.8, 34.2 },
  { APPRENTICE, "Stormwind City", A, "Betty Quin", 11068, 53.2, 74.0 },
  { APPRENTICE, "Zephras Isle", N, "Eaysaa Brightgust", 257004, 59.2, 76.3 },
  { APPRENTICE, "Darnassus", A, "Lalina Summermoon", 11070, 59.6, 12.4 },
  { APPRENTICE, "Zephras Isle", N, "Nasalanna Windsinger", 257020, 43.2, 43.3 },
  { APPRENTICE, "Ironforge", A, "Thonys Pillarstone", 11065, 60.6, 44.8 },
  { JOURNEYMAN, "Ironforge", A, "Gimble Thistlefuzz", 5157, 60.2, 45.6 },
  { JOURNEYMAN, "Stormwind City", A, "Lucan Cordell", 1317, 52.9, 74.3 },
  { JOURNEYMAN, "Darnassus", A, "Taladan", 4213, 58.6, 13.6 },
  { JOURNEYMAN, "Feralas", A, "Xylinnia Starshine", 7949, 31.6, 44.2 },
  { EXPERT, "Elwynn Forest", A, "Kitta Firewind", 11072, 64.9, 70.7 },
  { EXPERT, "Riverglades", A, "Melanie Sable", 259287, 66.2, 83.3 },
  { EXPERT, "Alterac Mountains", A, "Vanessa Sellers", 251978, 16.8, 62.4 },
  -- Inside Uldaman, south of the Temple Hall; the source gives no coordinates.
  { ARTISAN, "Uldaman", N, "Annora", 11073 },
  { APPRENTICE, "Orgrimmar", H, "Jhag", 11066, 53.6, 38.2 },
  { APPRENTICE, "Undercity", H, "Malcomb Wynn", 11067, 62.6, 60.6 },
  { APPRENTICE, "Thunder Bluff", H, "Mot Dawnstrider", 11071, 45.0, 38.1 },
  { APPRENTICE, "Durotar", H, "Pa'zula", 266881, 56.7, 73.7 },
  { APPRENTICE, "Tirisfal Glades", H, "Vance Undergloom", 5695, 61.7, 51.7 },
  { JOURNEYMAN, "Orgrimmar", H, "Godan", 3345, 53.6, 38.3 },
  { JOURNEYMAN, "Undercity", H, "Lavinia Crowe", 4616, 62.5, 61.3 },
  { JOURNEYMAN, "Thunder Bluff", H, "Teg Dawnstrider", 3011, 45.2, 38.5 },
  { EXPERT, "Stonetalon Mountains", H, "Hgarth", 11074, 49.2, 57.2 },
})

primary("Engineering", 5, {
  { APPRENTICE, "Dun Morogh", A, "Bronk Guzzlegear", 1702, 50.3, 50.4 },
  { APPRENTICE, "Loch Modan", A, "Deek Fizzlebizz", 3290, 45.6, 13.7 },
  { APPRENTICE, "Ironforge", A, "Jemma Quikswitch", 11028, 68.0, 44.5 },
  { APPRENTICE, "Darkshore", A, "Jenna Lemkenilli", 11037, 38.1, 41.0 },
  { APPRENTICE, "Stormwind City", A, "Sprite Jumpsprocket", 11026, 62.0, 30.7 },
  { APPRENTICE, "Zephras Isle", N, "Strange Hermit", 251684, 54.0, 38.9 },
  { APPRENTICE, "The Barrens", N, "Tinkerwiz", 3494, 62.7, 36.3 },
  { JOURNEYMAN, "Duskwood", A, "Finbus Geargrind", 1676, 77.5, 48.6 },
  { JOURNEYMAN, "Stormwind City", A, "Lilliam Sparkspindle", 5518, 62.0, 30.6 },
  { JOURNEYMAN, "Ironforge", A, "Trixie Quikswitch", 11029, 68.2, 44.2 },
  { EXPERT, "Ironforge", A, "Springspindle Fizzlegear", 5174, 68.8, 45.2 },
  { ARTISAN, "Tanaris", N, "Buzzek Bracketswing", 8736, 52.2, 27.6 },
  { ARTISAN, "Mount Hyjal", N, "Kaylaena Springwhisper", 249235, 60.2, 61.4 },
  { APPRENTICE, "Undercity", H, "Graham Van Talen", 4586, 75.6, 74.7 },
  { APPRENTICE, "Durotar", H, "Mukdrak", 11025, 52.2, 40.9 },
  { APPRENTICE, "Orgrimmar", H, "Thund", 2857, 75.4, 24.6 },
  { APPRENTICE, "Mulgore", H, "Twizwick Sprocketgrind", 10993, 58.6, 39.4 },
  { JOURNEYMAN, "Undercity", H, "Franklin Lloyd", 11031, 76.5, 75.0 },
  { JOURNEYMAN, "Orgrimmar", H, "Nogg", 3412, 75.8, 25.2 },
  { EXPERT, "Orgrimmar", H, "Roxxik", 11017, 76.0, 25.0 },
})

primary("Leatherworking", 5, {
  { APPRENTICE, "Elwynn Forest", A, "Adele Fielder", 1632, 46.4, 62.1 },
  { APPRENTICE, "Darnassus", A, "Darianna", 11083, 64.6, 21.0 },
  { APPRENTICE, "Ironforge", A, "Gretta Finespindle", 1466, 39.6, 33.8 },
  { APPRENTICE, "Zephras Isle", N, "Indari Sunseam", 251993, 44.6, 44.6 },
  { APPRENTICE, "Teldrassil", A, "Nadyia Maneweaver", 3605, 41.9, 49.6 },
  { APPRENTICE, "Stormwind City", A, "Randal Worth", 11096, 71.9, 62.6 },
  { APPRENTICE, "The Barrens", N, "Waldor", 5784, 46.0, 35.8 },
  { JOURNEYMAN, "Ashenvale", A, "Aayndia Floralwind", 3967, 35.9, 52.1 },
  { JOURNEYMAN, "Zephras Isle", N, "Emerii Tallgust", 252376, 63.8, 80.7 },
  { JOURNEYMAN, "Darnassus", A, "Faldron", 11081, 64.4, 21.6 },
  { JOURNEYMAN, "Ironforge", A, "Fimble Finespindle", 5127, 39.8, 33.5 },
  { JOURNEYMAN, "Stormwind City", A, "Simon Tanner", 5564, 71.9, 62.7 },
  { EXPERT, "Darnassus", A, "Telonis", 4212, 64.6, 21.5 },
  { ARTISAN, "The Hinterlands", A, "Drakk Stonehand", 11097, 13.4, 43.4 },
  { APPRENTICE, "Mulgore", H, "Chaw Stronghide", 3069, 45.0, 61.4 },
  { APPRENTICE, "Undercity", H, "Dan Golthas", 223, 71.3, 59.8 },
  { APPRENTICE, "Orgrimmar", H, "Kamari", 5811, 63.1, 45.1 },
  { APPRENTICE, "Thunder Bluff", H, "Mak", 3008, 42.4, 43.1 },
  { APPRENTICE, "Tirisfal Glades", H, "Shelene Rhobart", 3549, 65.4, 60.1 },
  { JOURNEYMAN, "Undercity", H, "Arthur Moore", 4588, 70.6, 58.5 },
  { JOURNEYMAN, "Stranglethorn Vale", H, "Brawn", 1385, 31.4, 28.8 },
  { JOURNEYMAN, "Orgrimmar", H, "Karolek", 3365, 62.6, 44.8 },
  { JOURNEYMAN, "The Barrens", H, "Krulmoo Fullmoon", 3703, 44.9, 59.5 },
  { JOURNEYMAN, "Desolace", H, "Narv Hidecrafter", 8153, 55.2, 56.3 },
  { JOURNEYMAN, "Thunder Bluff", H, "Tarn", 11084, 42.5, 43.0 },
  { EXPERT, "Thunder Bluff", H, "Una", 3007, 41.7, 42.7 },
  { ARTISAN, "Feralas", H, "Hahrana Ironhide", 11098, 74.4, 43.1 },
})

primary("Tailoring", 5, {
  { APPRENTICE, "Elwynn Forest", A, "Eldrin", 1103, 79.2, 69.1 },
  { APPRENTICE, "Darkshore", A, "Grondal Moonbreeze", 4193, 38.2, 40.6 },
  { APPRENTICE, "Darnassus", A, "Trianna", 11050, 63.6, 21.7 },
  { APPRENTICE, "Ironforge", A, "Uthrar Threx", 1703, 43.9, 28.9 },
  { JOURNEYMAN, "Stranglethorn Vale", N, "Grarnik Goodstitch", 2627, 28.6, 76.8 },
  { JOURNEYMAN, "Ironforge", A, "Jormund Stonebrow", 5153, 44.0, 30.4 },
  { JOURNEYMAN, "Darnassus", A, "Me'lynn", 4159, 62.6, 22.6 },
  { JOURNEYMAN, "Zephras Isle", N, "Othesia Evengale", 252380, 64.4, 81.1 },
  { JOURNEYMAN, "Stormwind City", A, "Sellandus", 5567, 52.3, 83.4 },
  { JOURNEYMAN, "Zephras Isle", N, "Taleen Shimmerthread", 251991, 44.8, 44.3 },
  { EXPERT, "Alterac Mountains", A, "Charles Worth", 251972, 17.9, 60.7 },
  { EXPERT, "Stormwind City", A, "Georgio Bolero", 1346, 53.3, 81.7 },
  { EXPERT, "Stormwind City", A, "Lawrence Schneider", 1300, 53.5, 81.8 },
  { ARTISAN, "Dustwallow Marsh", A, "Timothy Worthington", 11052, 66.2, 51.6 },
  { APPRENTICE, "Tirisfal Glades", H, "Bowen Brisboise", 3523, 52.6, 55.5 },
  { APPRENTICE, "The Barrens", H, "Kil'hala", 3484, 52.2, 31.8 },
  { APPRENTICE, "Orgrimmar", H, "Snang", 2855, 62.8, 49.5 },
  { APPRENTICE, "Thunder Bluff", H, "Vhan", 11051, 44.0, 44.6 },
  { APPRENTICE, "Undercity", H, "Victor Ward", 11048, 70.7, 29.6 },
  { JOURNEYMAN, "Orgrimmar", H, "Magar", 3363, 63.7, 50.0 },
  { JOURNEYMAN, "The Barrens", H, "Mahani", 3704, 44.8, 59.5 },
  { JOURNEYMAN, "Undercity", H, "Rhiannon Davis", 11049, 70.4, 29.6 },
  { JOURNEYMAN, "Thunder Bluff", H, "Tepa", 3004, 43.9, 44.8 },
  { EXPERT, "Undercity", H, "Josef Gregorian", 4576, 70.8, 30.6 },
  { ARTISAN, "Hillsbrad Foothills", H, "Daryl Stack", 2399, 63.6, 20.8 },
})

-- Gathering trainers outside the starting areas teach every rank; the new
-- Junior trainers in the starting areas teach Apprentice only.
primary("Herbalism", 1, {
  { APPRENTICE, "Teldrassil", A, "Eleyna Duskbreeze", 267335, 59.8, 41.3 },
  { APPRENTICE, "Dun Morogh", A, "Emrys Flintbeard", 267338, 28.8, 66.7 },
  { APPRENTICE, "Elwynn Forest", A, "Nancy Songflower", 247223, 52.4, 43.8 },
  { APPRENTICE, "Tirisfal Glades", H, "Florence Nightshade", 267326, 32.4, 65.2 },
  { APPRENTICE, "Mulgore", H, "Garan Sunstrider", 267332, 44.2, 77.8 },
  { APPRENTICE, "Durotar", H, "Zor'la", 267329, 42.7, 67.4 },
  { ARTISAN, "Redridge Mountains", A, "Alma Jainrose", 812, 16.8, 46.8 },
  { ARTISAN, "Dustwallow Marsh", A, "Brant Jasperbloom", 4898, 64.1, 47.5 },
  { ARTISAN, "Ashenvale", A, "Cylania Rootstalker", 3965, 50.6, 67.0 },
  { ARTISAN, "Alterac Mountains", A, "Edward Egan", 275321, 18.4, 63.4 },
  { ARTISAN, "Darnassus", A, "Firodren Mooncaller", 4204, 47.9, 68.6 },
  { ARTISAN, "Stranglethorn Vale", N, "Flora Silverwind", 908, 27.6, 77.8 },
  { ARTISAN, "Zephras Isle", N, "Halassa Fernbreeze", 257021, 43.1, 43.5 },
  { ARTISAN, "Elwynn Forest", A, "Herbalist Pomeroy", 1218, 39.9, 48.3 },
  { ARTISAN, "Loch Modan", A, "Kali Healtouch", 1473, 36.6, 48.4 },
  { ARTISAN, "Teldrassil", A, "Malorne Bladeleaf", 3604, 57.7, 60.6 },
  { ARTISAN, "Moonglade", N, "Malvor", 12025, 45.6, 46.8 },
  { ARTISAN, "Ironforge", A, "Reyna Stonebranch", 5137, 55.6, 58.0 },
  { ARTISAN, "Stormwind City", A, "Shylamiir", 5502, 31.4, 62.9 },
  { ARTISAN, "Zephras Isle", N, "Syriel Nightrain", 254345, 57.9, 75.5 },
  { ARTISAN, "Stormwind City", A, "Tannysa", 5566, 54.5, 83.9 },
  { ARTISAN, "Wetlands", A, "Telurinon Moonshadow", 1458, 8.0, 55.9 },
  { ARTISAN, "Stranglethorn Vale", H, "Angrun", 2856, 32.2, 27.6 },
  { ARTISAN, "Hillsbrad Foothills", H, "Aranae Venomblood", 2390, 61.8, 19.7 },
  { ARTISAN, "Tirisfal Glades", H, "Faruza", 2114, 59.9, 52.1 },
  { ARTISAN, "Orgrimmar", H, "Jandi", 3404, 55.6, 40.0 },
  { ARTISAN, "Thunder Bluff", H, "Komin Winterhoof", 3013, 49.7, 39.6 },
  { ARTISAN, "Undercity", H, "Martha Alliestar", 4614, 54.8, 50.1 },
  { ARTISAN, "Durotar", H, "Mishiki", 3185, 55.4, 75.1 },
  { ARTISAN, "Feralas", H, "Ruw", 8146, 76.0, 43.4 },
})

primary("Mining", 1, {
  { APPRENTICE, "Teldrassil", A, "Fanorran Stilloak", 267334, 58.2, 41.3 },
  { APPRENTICE, "Elwynn Forest", A, "Kelsey Fargo", 247226, 47.1, 32.3 },
  { APPRENTICE, "Dun Morogh", A, "Sally Swiftwrench", 267337, 28.7, 67.8 },
  { ARTISAN, "Loch Modan", A, "Brock Stoneseeker", 1681, 37.2, 46.9 },
  { ARTISAN, "Dun Morogh", A, "Dank Drizzlecut", 1701, 69.1, 55.5 },
  { ARTISAN, "Stormwind City", A, "Gelman Stonehand", 5513, 59.1, 37.7 },
  { ARTISAN, "Ironforge", A, "Geofram Bouldertoe", 4254, 50.3, 28.0 },
  { ARTISAN, "Riverglades", N, "Grungle", 255891, 77.7, 51.9 },
  { ARTISAN, "Zephras Isle", N, "Halavuul Cragwind", 252388, 65.4, 80.4 },
  { ARTISAN, "Darkshore", A, "Kurdram Stonehammer", 6297, 38.2, 41.0 },
  { ARTISAN, "Duskwood", A, "Matt Johnson", 3137, 74.0, 49.6 },
  { ARTISAN, "Zephras Isle", N, "Messana Crestwind", 257022, 44.7, 44.5 },
  { ARTISAN, "Tanaris", N, "Pikkle", 8128, 51.0, 28.0 },
  { ARTISAN, "Dun Morogh", A, "Yarr Hammerstone", 5392, 50.0, 50.4 },
  { APPRENTICE, "Durotar", H, "Norzsh", 267328, 40.5, 68.0 },
  { APPRENTICE, "Mulgore", H, "Vartha Rockmane", 267331, 44.2, 78.2 },
  { APPRENTICE, "Tirisfal Glades", H, "Walter Mason", 267325, 32.3, 65.7 },
  { ARTISAN, "Thunder Bluff", H, "Brek Stonehoof", 3001, 34.5, 57.5 },
  { ARTISAN, "Undercity", H, "Brom Killian", 4598, 55.9, 36.0 },
  { ARTISAN, "Silverpine Forest", H, "Johan Focht", 3555, 43.3, 40.6 },
  { ARTISAN, "Durotar", H, "Krunn", 3175, 51.8, 40.7 },
  { ARTISAN, "Orgrimmar", H, "Makaru", 3357, 73.0, 27.0 },
})

primary("Skinning", 1, {
  { APPRENTICE, "Dun Morogh", A, "Brighid Stormflayer", 267336, 29.2, 67.7 },
  { APPRENTICE, "Elwynn Forest", A, "Riley Peltskinner", 247227, 47.0, 39.8 },
  { APPRENTICE, "Teldrassil", A, "Terunne Bearshaper", 267333, 59.4, 38.7 },
  { ARTISAN, "Ironforge", A, "Balthus Stoneflayer", 6291, 39.6, 32.8 },
  { ARTISAN, "Darnassus", A, "Eladriel", 6292, 64.2, 21.7 },
  { ARTISAN, "Elwynn Forest", A, "Helene Peltskinner", 6306, 46.3, 62.2 },
  { ARTISAN, "Zephras Isle", N, "Ishlee Breezewhisper", 257003, 59.6, 75.9 },
  { ARTISAN, "Ashenvale", A, "Jayla", 6288, 50.1, 67.2 },
  { ARTISAN, "Stormwind City", A, "Maris Granger", 1292, 72.3, 62.3 },
  { ARTISAN, "Zephras Isle", N, "Mendalass Tattermend", 257024, 43.2, 43.4 },
  { ARTISAN, "Teldrassil", A, "Radnaal Maneweaver", 6287, 42.1, 50.0 },
  { ARTISAN, "Redridge Mountains", A, "Wilma Ranthal", 6295, 83.6, 71.1 },
  { APPRENTICE, "Durotar", H, "Kagil", 267327, 40.8, 68.0 },
  { APPRENTICE, "Tirisfal Glades", H, "Margaret Weaver", 267324, 32.6, 65.7 },
  { APPRENTICE, "Mulgore", H, "Nawka Wildsong", 267330, 44.8, 76.8 },
  { ARTISAN, "The Barrens", H, "Dranh", 6387, 45.1, 59.0 },
  { ARTISAN, "Undercity", H, "Killian Hagey", 7087, 71.0, 59.5 },
  { ARTISAN, "Feralas", H, "Kulleg Stonehorn", 8144, 74.4, 43.0 },
  { ARTISAN, "Desolace", H, "Malux", 12030, 23.2, 69.8 },
  { ARTISAN, "Thunder Bluff", H, "Mooranta", 7089, 44.7, 43.3 },
  { ARTISAN, "Tirisfal Glades", H, "Rand Rhobart", 6289, 65.6, 60.1 },
  { ARTISAN, "Orgrimmar", H, "Thuwd", 7088, 63.1, 45.3 },
  { ARTISAN, "Mulgore", H, "Yonn Deepcut", 6290, 45.0, 61.4 },
})

-- Secondary professions: trainers teach Apprentice and Journeyman (no level
-- needed in Forever), a book teaches Expert (skill 125) and a quest at level
-- 35 and skill 225 unlocks Artisan, taught by the quest giver.
local function secondary(prof, trainers, expertVendors, artisan)
  local requirements = {}
  for rank = APPRENTICE, JOURNEYMAN do
    local sources = trainersFor(trainers, JOURNEYMAN)
    requirements[#requirements + 1] = training(prof, rank, sources, {
      gates = { profession = { name = prof, skill = RANKS[rank].skill } },
    })
  end
  local vendors = {}
  for _, t in ipairs(expertVendors) do
    vendors[#vendors + 1] = source("vendor", t)
  end
  requirements[#requirements + 1] = training(prof, EXPERT, vendors, {
    trainingName = "Expert " .. prof .. " (" .. artisan.book .. ")",
    purpose = "Buy and read " .. artisan.book .. " to learn Expert " .. prof .. " (cap 225)",
    gates = { profession = { name = prof, skill = 125 } },
  })
  local teachers = {}
  for _, quest in ipairs(artisan.quests) do
    requirements[#requirements + 1] = {
      id = "professions-" .. slug(prof) .. "-artisan-quest" .. (quest.suffix or ""),
      kind = "quest",
      quest = quest.id,
      questName = quest.name,
      purpose = quest.name .. " unlocks Artisan " .. prof .. " (cap 300)",
      gates = { profession = { name = prof, skill = 225 }, minLevel = 35, faction = quest.faction },
      sources = { source("questgiver", quest.giver) },
    }
    teachers[#teachers + 1] = source("trainer", quest.giver)
  end
  requirements[#requirements + 1] = training(prof, ARTISAN, teachers, {
    purpose = "Artisan " .. prof .. " (cap 300), taught after " .. artisan.quests[1].name,
    gates = { profession = { name = prof, skill = 225 }, minLevel = 35 },
  })
  for _, item in ipairs(artisan.items or {}) do
    item.kind = "item"
    item.id = "professions-" .. slug(prof) .. "-" .. slug(item.itemName)
    requirements[#requirements + 1] = item
  end
  goal(prof, requirements)
end

local DIRGE = { ARTISAN, "Tanaris", N, "Dirge Quikcleave", 8125, 52.6, 28.1 }

secondary("Cooking", {
  { JOURNEYMAN, "Darnassus", A, "Alegorn", 4210, 48.9, 21.3 },
  { JOURNEYMAN, "Dun Morogh", A, "Cook Ghilm", 1355, 68.4, 54.5 },
  { JOURNEYMAN, "Redridge Mountains", A, "Crystal Boughman", 3087, 17.7, 43.6 },
  { JOURNEYMAN, "Ironforge", A, "Daryl Riknussun", 5159, 60.4, 38.1 },
  { JOURNEYMAN, "Dun Morogh", A, "Gremlock Pilsnor", 1699, 47.6, 52.4 },
  { JOURNEYMAN, "Mount Hyjal", A, "Hnaz Blunderflame", 249968, 15.6, 50.2 },
  { JOURNEYMAN, "Alterac Mountains", A, "Katherine Lee", 252084, 12.5, 65.7 },
  { JOURNEYMAN, "Zephras Isle", N, "Nyalah Brightfire", 257006, 60.6, 72.7 },
  { JOURNEYMAN, "Stormwind City", A, "Stephen Ryback", 5482, 78.3, 53.1 },
  { JOURNEYMAN, "Elwynn Forest", A, "Tomas", 1430, 44.3, 66.0 },
  { JOURNEYMAN, "Teldrassil", A, "Zarrin", 6286, 57.1, 61.2 },
  { JOURNEYMAN, "Zephras Isle", N, "Zerril Softbreeze", 251905, 43.8, 43.9 },
  { JOURNEYMAN, "Thunder Bluff", H, "Aska Mistrunner", 3026, 51.0, 52.3 },
  { JOURNEYMAN, "Durotar", H, "Cook Torka", 3191, 51.1, 42.5 },
  { JOURNEYMAN, "The Barrens", H, "Duhng", 8306, 55.2, 31.8 },
  { JOURNEYMAN, "Undercity", H, "Eunice Burch", 4552, 62.6, 44.8 },
  { JOURNEYMAN, "Riverglades", H, "Gorg", 256655, 58.8, 44.5 },
  { JOURNEYMAN, "Stranglethorn Vale", H, "Mudduk", 1382, 31.4, 28.0 },
  { JOURNEYMAN, "Mount Hyjal", H, "Ortak Lomgok", 244512, 13.2, 52.8 },
  { JOURNEYMAN, "Mulgore", H, "Pyall Silentstride", 3067, 45.1, 61.5 },
  { JOURNEYMAN, "Tirisfal Glades", H, "William Pickman", 265944, 61.8, 51.5 },
  { JOURNEYMAN, "Orgrimmar", H, "Zamja", 3399, 57.4, 53.8 },
}, {
  { EXPERT, "Ashenvale", A, "Shandrina", 3955, 49.6, 67.0 },
  { EXPERT, "Desolace", H, "Wulan", 12033, 26.2, 69.8 },
}, {
  book = "Expert Cookbook",
  quests = { { id = 6610, name = "Clamlette Surprise", giver = DIRGE } },
  -- Clamlette Surprise also needs 20 Alterac Swiss, which Cooking.lua's
  -- checked "Cooking 300" Goal already tracks. These two are drops, so they
  -- only show in tooltips and the keep warning. No skill gate, like the
  -- cheese: the point is to keep them when they drop early.
  items = {
    {
      item = 12207,
      itemName = "Giant Egg",
      quantity = 12,
      purpose = "Clamlette Surprise, the Artisan Cooking quest (Dirge Quikcleave, Gadgetzan)",
      doneWhen = { questTurnedIn = 6610 },
      gates = { profession = { name = "Cooking" } },
      sources = { { type = "drop", note = "Classic: dropped by buzzards (Badlands), rocs (Tanaris) and other large birds" } },
    },
    {
      item = 7974,
      itemName = "Zesty Clam Meat",
      quantity = 10,
      purpose = "Clamlette Surprise, the Artisan Cooking quest (Dirge Quikcleave, Gadgetzan)",
      doneWhen = { questTurnedIn = 6610 },
      gates = { profession = { name = "Cooking" } },
      sources = { { type = "drop", note = "Classic: inside clams dropped by coastal murlocs, makrura and turtles of level 35 and up" } },
    },
  },
})

secondary("Fishing", {
  { JOURNEYMAN, "Teldrassil", A, "Androl Oakhand", 3607, 55.8, 93.5 },
  { JOURNEYMAN, "Stormwind City", A, "Arnold Leland", 5493, 55.1, 69.6 },
  { JOURNEYMAN, "Darnassus", A, "Astaia", 4156, 47.5, 56.5 },
  { JOURNEYMAN, "Zephras Isle", N, "Baelann Swiftcurrent", 257008, 63.2, 75.7 },
  { JOURNEYMAN, "Feralas", A, "Brannock", 7946, 32.2, 41.4 },
  { JOURNEYMAN, "Hillsbrad Foothills", A, "Donald Rabonne", 2367, 50.3, 64.3 },
  { JOURNEYMAN, "Zephras Isle", N, "Fenn Fairweather", 251992, 45.0, 48.4 },
  { JOURNEYMAN, "Ironforge", A, "Grimnur Stonebrand", 5161, 48.5, 6.2 },
  { JOURNEYMAN, "Wetlands", A, "Harold Riggs", 3179, 8.2, 58.3 },
  { JOURNEYMAN, "Hillsbrad Foothills", A, "Hunter Moore", 255877, 54.0, 80.6 },
  { JOURNEYMAN, "Riverglades", N, "Krix", 260558, 79.3, 54.7 },
  { JOURNEYMAN, "Elwynn Forest", A, "Lee Brown", 1651, 47.6, 62.3 },
  { JOURNEYMAN, "Redridge Mountains", A, "Matthew Hooper", 1680, 21.5, 51.0 },
  { JOURNEYMAN, "Stranglethorn Vale", N, "Myizz Luckycatch", 2834, 27.5, 77.2 },
  { JOURNEYMAN, "Dun Morogh", A, "Paxton Ganter", 1700, 35.6, 40.4 },
  { JOURNEYMAN, "Loch Modan", A, "Warg Deepwater", 1683, 40.5, 39.4 },
  { JOURNEYMAN, "Undercity", H, "Armand Cromwell", 4573, 81.0, 29.5 },
  { JOURNEYMAN, "Tirisfal Glades", H, "Clyde Kellen", 5690, 67.1, 51.0 },
  { JOURNEYMAN, "Thunder Bluff", H, "Kah Mistrunner", 3028, 56.4, 47.6 },
  { JOURNEYMAN, "The Hinterlands", H, "Katoom the Angler", 14740, 80.5, 81.5 },
  { JOURNEYMAN, "Ashenvale", H, "Kil'Hiwana", 12961, 10.7, 33.5 },
  { JOURNEYMAN, "Durotar", H, "Lau'Tiki", 5941, 53.2, 81.5 },
  { JOURNEYMAN, "Desolace", H, "Lui'Mala", 12032, 22.7, 72.7 },
  { JOURNEYMAN, "Orgrimmar", H, "Lumak", 3332, 69.7, 29.3 },
  { JOURNEYMAN, "Mulgore", H, "Uthan Stillwater", 5938, 44.2, 63.9 },
}, {
  { EXPERT, "Stranglethorn Vale", N, "Old Man Heming", 2626, 27.4, 77.0 },
}, {
  book = "Expert Fishing - The Bass and You",
  -- The four quest fish only bite once the quest is accepted, so they are
  -- left out; the quest pickup carries the Goal until then.
  quests = {
    { id = 6607, name = "Nat Pagle, Angler Extreme", giver = { ARTISAN, "Dustwallow Marsh", N, "Nat Pagle", 12919, 58.6, 60.0 } },
  },
})

secondary("First Aid", {
  { JOURNEYMAN, "Alterac Mountains", A, "Angelique Butler", 251977, 17.1, 61.0 },
  { JOURNEYMAN, "Teldrassil", A, "Byancie", 6094, 55.4, 56.9 },
  { JOURNEYMAN, "Darnassus", A, "Dannelor", 4211, 51.5, 13.7 },
  { JOURNEYMAN, "Wetlands", A, "Fremal Doohickey", 3181, 10.8, 61.1 },
  { JOURNEYMAN, "Zephras Isle", N, "Melasa Fairmend", 257007, 63.1, 72.6 },
  { JOURNEYMAN, "Elwynn Forest", A, "Michelle Belle", 2329, 43.4, 65.7 },
  { JOURNEYMAN, "Zephras Isle", N, "Naleeia Tattermend", 257018, 43.1, 46.3 },
  { JOURNEYMAN, "Ironforge", A, "Nissa Firestone", 5150, 54.8, 58.6 },
  { JOURNEYMAN, "Stormwind City", A, "Shaina Fuller", 2327, 52.9, 44.9 },
  { JOURNEYMAN, "Dun Morogh", A, "Thamner Pol", 2326, 47.2, 52.6 },
  { JOURNEYMAN, "Orgrimmar", H, "Arnok", 3373, 34.0, 84.3 },
  { JOURNEYMAN, "Undercity", H, "Mary Edras", 4591, 73.5, 55.5 },
  { JOURNEYMAN, "Tirisfal Glades", H, "Nurse Neela", 5759, 61.8, 52.8 },
  { JOURNEYMAN, "Thunder Bluff", H, "Pand Stonebinder", 2798, 29.2, 21.7 },
  { JOURNEYMAN, "Durotar", H, "Rawrk", 5943, 54.0, 42.0 },
  { JOURNEYMAN, "Mulgore", H, "Vira Younghoof", 5939, 46.2, 64.8 },
}, {
  { EXPERT, "Arathi Highlands", A, "Deneb Walker", 2805, 27.1, 58.8 },
  { EXPERT, "Dustwallow Marsh", H, "Balai Lok'Wein", 13476, 36.4, 30.4 },
}, {
  book = "Expert First Aid - Under Wraps",
  -- Classic: 6624 is the Alliance Triage and 6622 the Horde one (Forever DB
  -- names both "Triage" but its pages don't load the faction).
  quests = {
    {
      id = 6624, name = "Triage", faction = A, suffix = "-alliance",
      giver = { ARTISAN, "Dustwallow Marsh", A, "Doctor Gustaf VanHowzen", 12939, 67.6, 48.8 },
    },
    {
      id = 6622, name = "Triage", faction = H, suffix = "-horde",
      giver = { ARTISAN, "Arathi Highlands", H, "Doctor Gregory Victor", 12920, 73.4, 36.9 },
    },
  },
})

ns.Data.addSet({
  name = "Professions",
  clientVersion = "UNVERIFIED-draft",
  goals = goals,
})
