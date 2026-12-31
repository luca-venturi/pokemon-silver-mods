-- What the Poke Marts sell. A shop that has the weak kind of something also gets
-- the stronger kinds, once the player has been to the first town that sells them.
-- After the League, shops with balls also sell the Master Ball and Rare Candy.
return function(kit)
  local FieldMoves = require("src.world.gen2.FieldMoves")
  local HallOfFame = require("src.core.gen2.HallOfFame")
  local MartMenu = require("src.ui.gen2.MartMenu")
  local Save = require("src.core.gen2.Save")

  -- Weakest first, each with that first town.
  local LINES = {
    { { "POKE_BALL" }, { "GREAT_BALL", "SPAWN_GOLDENROD" }, { "ULTRA_BALL", "SPAWN_BLACKTHORN" } },
    { { "POTION" }, { "SUPER_POTION", "SPAWN_AZALEA" }, { "HYPER_POTION", "SPAWN_OLIVINE" },
      { "MAX_POTION", "SPAWN_BLACKTHORN" }, { "FULL_RESTORE", "SPAWN_INDIGO" } },
    { { "REPEL" }, { "SUPER_REPEL", "SPAWN_OLIVINE" }, { "MAX_REPEL", "SPAWN_BLACKTHORN" } },
    { { "ANTIDOTE" }, { "PARLYZ_HEAL" }, { "AWAKENING" }, { "BURN_HEAL" }, { "ICE_HEAL" },
      { "FULL_HEAL", "SPAWN_GOLDENROD" } },
  }
  local DEAR = {
    { id = "MASTER_BALL", price = 50000, switch = "master_ball" },
    { id = "RARE_CANDY", price = 200000, switch = "rare_candy" },
  }
  -- Team Rocket's souvenir shop in Mahogany is no real shop.
  local SOUVENIRS = 15

  local function place(menu, id)
    for i, entry in ipairs(menu.entries) do if entry.id == id then return i end end
  end
  local function put(menu, at, id, price)
    local item = menu.items and menu.items[id]
    if not item then return false end
    table.insert(menu.entries, at, { id = id, name = item.name or id, price = price or item.price or 0,
      comfortDear = price ~= nil })
    return true
  end

  local function restock(menu)
    if kit.on("better_stock") then
      for _, line in ipairs(LINES) do
        local at
        for _, kind in ipairs(line) do
          local here = place(menu, kind[1])
          if here then at = math.max(at or 0, here)
          elseif at and kind[2] and FieldMoves.hasVisitedSpawn(menu.save, kind[2])
              and put(menu, at + 1, kind[1]) then at = at + 1 end
        end
      end
    end
    local balls = place(menu, "POKE_BALL") or place(menu, "GREAT_BALL") or place(menu, "ULTRA_BALL")
    if balls and HallOfFame.hasEntered(menu.save) then
      for _, dear in ipairs(DEAR) do
        if kit.on(dear.switch) and not place(menu, dear.id) then
          put(menu, #menu.entries + 1, dear.id, dear.price)
        end
      end
    end
  end

  local buildEntries = MartMenu.buildEntries
  function MartMenu:buildEntries(...)
    buildEntries(self, ...)
    if (self.martType == "STANDARD" or self.martType == "PHARMACY")
        and self.martId ~= SOUVENIRS and self.save then restock(self) end
  end

  -- No more than a full purse can pay, so the total always fits its box.
  local offerToBuy = MartMenu.offerToBuy
  function MartMenu:offerToBuy(...)
    offerToBuy(self, ...)
    local entry = self.qtyItem
    if self.phase == "buyQuantity" and entry and entry.comfortDear then
      self.qtyMax = math.min(self.qtyMax, math.floor(Save.MAX_MONEY / entry.price))
    end
  end
end
