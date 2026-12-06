-- Curated data registry. Each data file adds one data set:
--
--   ns.Data.addSet({
--     name = "Cooking",
--     clientVersion = "1.60.1",   -- the Forever client it was checked on
--     goals = { ... },            -- Goal shape: see Core.lua
--   })
--
-- Adding a Goal is data only: put it in a set's goals. Every set is checked
-- by DataCheck.lua in CI (spec/data_spec.lua) and on load.

local _, ns = ...
ns = ns or {}

local Data = { sets = {}, goals = {} }
ns.Data = Data

function Data.addSet(set)
  Data.sets[#Data.sets + 1] = set
  for _, goal in ipairs(set.goals or {}) do
    Data.goals[#Data.goals + 1] = goal
  end
end

return Data
