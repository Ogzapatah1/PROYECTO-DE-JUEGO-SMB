-- Counts by item ID, so future items do not need a separate inventory system.
local Inventory = {}
Inventory.__index = Inventory
function Inventory.new() return setmetatable({items={}}, Inventory) end
function Inventory:count(id) return self.items[id] or 0 end
function Inventory:add(id) self.items[id] = self:count(id) + 1 end
function Inventory:take(id)
    if self:count(id) == 0 then return false end
    self.items[id] = self:count(id) - 1
    return true
end
return Inventory
