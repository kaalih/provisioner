local helper = require("spec.helper")

describe("curated Cooking data", function()
  local ns = helper.load("Provisioner/Core.lua", "Provisioner/Data/Cooking.lua")
  local Core, data = ns.Core, ns.Data

  local function character(fields)
    local s = { class = "MAGE", faction = "Horde", level = 10, completedQuests = {}, questLog = {}, items = {} }
    for k, v in pairs(fields) do
      s[k] = v
    end
    return s
  end

  it("asks a fresh character to buy 20 Alterac Swiss in Stormwind for Cooking 300", function()
    local tracker = Core.tracker(data, character({}), {})
    assert.are.equal(1, #tracker)
    assert.are.equal("Cooking 300", tracker[1].name)
    local row = tracker[1].requirements[1]
    assert.are.same(
      { "Buy", 20, "Alterac Swiss", 0, "Stormwind City", "Needed" },
      { row.action, row.quantity, row.itemName, row.have, row.sources[1].zone, row.phase }
    )
  end)

  it("is Held at 20 cheese and gone once Clamlette Surprise is turned in", function()
    assert.are.equal("Held", Core.tracker(data, character({ items = { [8932] = 20 } }), {})[1].requirements[1].phase)
    assert.are.equal(0, #Core.tracker(data, character({ completedQuests = { [6610] = true } }), {}))
  end)
end)
