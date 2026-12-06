-- Loads addon files the way the WoW client does: each file gets the addon
-- name and a shared namespace table as its varargs.
local helper = {}

function helper.load(...)
  local ns = {}
  for _, path in ipairs({ ... }) do
    local chunk = assert(loadfile(path))
    chunk("Provisioner", ns)
  end
  return ns
end

return helper
