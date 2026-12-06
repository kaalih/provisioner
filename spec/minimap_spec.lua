local helper = require("spec.helper")
local Minimap = helper.load("Provisioner/Minimap.lua").Minimap

local function near(a, b)
  return math.abs(a - b) < 1e-6
end

describe("Minimap.settings", function()
  it("fills in a shown button at the default angle", function()
    local db = {}
    local s = Minimap.settings(db)
    assert.is_false(s.hide)
    assert.are.equal(225, s.angle)
    assert.are.equal(s, db.minimap)
  end)

  it("keeps saved choices", function()
    local db = { minimap = { hide = true, angle = 90 } }
    local s = Minimap.settings(db)
    assert.is_true(s.hide)
    assert.are.equal(90, s.angle)
  end)

  it("repairs a broken saved value", function()
    local s = Minimap.settings({ minimap = "junk" })
    assert.is_false(s.hide)
    assert.are.equal(225, s.angle)
  end)
end)

describe("Minimap position", function()
  it("puts angle 0 on the right and 90 at the top", function()
    local x, y = Minimap.offset(0, 80)
    assert.is_true(near(x, 80) and near(y, 0))
    x, y = Minimap.offset(90, 80)
    assert.is_true(near(x, 0) and near(y, 80))
  end)

  it("turns a cursor point back into the angle it came from", function()
    for _, angle in ipairs({ 0, 45, 135, 225, 300 }) do
      local x, y = Minimap.offset(angle, 80)
      assert.is_true(near(Minimap.angleTo(100, 200, 100 + x, 200 + y), angle))
    end
  end)
end)
