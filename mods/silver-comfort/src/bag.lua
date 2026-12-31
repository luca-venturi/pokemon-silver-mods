-- The bag has no limits: any number of different items in each pocket, and up
-- to 999 of each. (A game saved with more than Silver's own limits plays on as
-- usual, but does not fit a cartridge save file.)
return function(kit)
  local Bag = require("src.inventory.Bag")
  local KINDS, STACK = 9999, 999
  local capacity = Bag.capacity
  function Bag.capacity(...)
    if not kit.on("bag") then return capacity(...) end
    return KINDS
  end
  local add = Bag.add
  function Bag.add(save, id, qty, data)
    if add(save, id, qty, data) then return true end
    if not kit.on("bag") then return false end
    qty = qty or 1
    local total = (tonumber(save.inventory[id]) or 0) + qty
    if Bag.isBadge(id) or total <= 99 or total > STACK then return false end
    if not save.inventory[id] then
      local order = Bag.order(save, data)
      order[#order + 1] = id
    end
    save.inventory[id] = total
    return true
  end
end
