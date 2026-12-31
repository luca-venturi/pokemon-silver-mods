-- EVOLUTION in every Poke Mart, between SELL and QUIT: all items a Pokemon can
-- evolve with, for nothing.
return function(kit)
  local Chrome = require("src.ui.gen2.Chrome")
  local MartMenu = require("src.ui.gen2.MartMenu")
  local RomText = require("src.core.RomText")

  local ALWAYS = { "SUN_STONE", "MOON_STONE", "FIRE_STONE", "THUNDERSTONE", "WATER_STONE",
    "LEAF_STONE", "KINGS_ROCK", "METAL_COAT", "DRAGON_SCALE", "UP_GRADE" }

  -- Silver's own ten, then whatever another mod lets Pokemon evolve with.
  local function catalogue(menu)
    local ids, seen, more = {}, {}, {}
    local function add(list, id)
      if type(id) == "string" and not seen[id] and menu.items and menu.items[id] then
        seen[id] = true
        list[#list + 1] = id
      end
    end
    for _, id in ipairs(ALWAYS) do add(ids, id) end
    for _, mon in pairs(menu.game.data.pokemon or {}) do
      for _, evo in ipairs(type(mon) == "table" and mon.evolutions or {}) do add(more, evo.item) end
    end
    table.sort(more)
    for _, id in ipairs(more) do ids[#ids + 1] = id end
    local entries = {}
    for i, id in ipairs(ids) do
      entries[i] = { id = id, name = menu.items[id].name or id, price = 0 }
    end
    return entries
  end

  local function offered(menu)
    return menu.martType == "STANDARD" and kit.on("shop")
  end

  local ROWS = 4
  local updateTop = MartMenu.updateTop
  function MartMenu:updateTop(input, ...)
    if not offered(self) then return updateTop(self, input, ...) end
    if input:wasPressed("up") then self.topIndex = (self.topIndex - 2) % ROWS + 1
    elseif input:wasPressed("down") then self.topIndex = self.topIndex % ROWS + 1
    elseif input:wasPressed("b") then self:quit()
    elseif input:wasPressed("a") then
      if self.topIndex == 1 then self:enterBuy()
      elseif self.topIndex == 2 then self:enterSell()
      elseif self.topIndex == 3 then
        self.comfortShelf = self.entries
        self.entries = catalogue(self)
        self:enterBuy()
      else self:quit() end
    end
  end

  -- What is free here is not bought back: it would be money for nothing, and pay
  -- for the dear items of stock.lua.
  local offerToSell = MartMenu.offerToSell
  function MartMenu:offerToSell(id, ...)
    if kit.on("shop") then
      for _, entry in ipairs(catalogue(self)) do
        if entry.id == id then return self:say(self.sellText.cantBuy) end
      end
    end
    return offerToSell(self, id, ...)
  end

  local leaveBuy = MartMenu.leaveBuy
  function MartMenu:leaveBuy(...)
    if self.comfortShelf then self.entries, self.comfortShelf = self.comfortShelf, nil end
    return leaveBuy(self, ...)
  end

  local drawTopMenu = MartMenu.drawTopMenu
  function MartMenu:drawTopMenu(...)
    if not offered(self) then return drawTopMenu(self, ...) end
    local data = self.game and self.game.data
    local function label(n) return RomText(data, "MenuHeader_BuySell.MenuData#" .. n) end
    Chrome.box(0, 0, 12, 11)
    for i, text in ipairs({ label(1), label(2), "EVOLUTION", label(3) }) do
      if i == self.topIndex then Chrome.cursor(1, i * 2) end
      Chrome.print(text, 2, i * 2)
    end
  end
end
