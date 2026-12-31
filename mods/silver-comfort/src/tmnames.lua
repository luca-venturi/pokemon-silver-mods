-- The move's name next to a TM's number, in shops and at the prize counters of
-- the Game Corners. (Silver's own bag already shows it.)
return function(kit)
  local Chrome = require("src.ui.gen2.Chrome")
  local MartMenu = require("src.ui.gen2.MartMenu")
  local ScriptMenu = require("src.ui.gen2.ScriptMenu")

  local function moveName(game, item)
    local moves = game and game.data and game.data.moves
    local move = item and item.teaches and moves and moves[item.teaches]
    return move and move.name
  end

  -- Only while the list is drawn: the clerk's own sentences keep the number.
  local drawBuyList = MartMenu.drawBuyList
  function MartMenu:drawBuyList(...)
    if not kit.on("tm_names") then return drawBuyList(self, ...) end
    local names = {}
    for i, entry in ipairs(self.entries) do
      local name = moveName(self.game, self.items and self.items[entry.id])
      if name and not entry.name:find(name, 1, true) then
        names[i], entry.name = entry.name, entry.name .. " " .. name
      end
    end
    local ok, err = pcall(drawBuyList, self, ...)
    for i, name in pairs(names) do self.entries[i].name = name end
    if not ok then error(err, 0) end
  end

  -- Sapphire Look's letters are taller than a line; it says so in its exports.
  local function tallLetters()
    local look = kit.mod.find("silver_sapphire_look")
    local comfort = look and look.exports and look.exports.comfort
    return type(comfort) == "table" and comfort.api == 1 and type(comfort.tall) == "function"
  end

  -- A prize is a line such as "TM25    5500", with an empty line below it. The
  -- name goes there, or in place of the number where the letters are too tall.
  local byNumber
  local function machine(game, label)
    local number = type(label) == "string" and label:match("^%s*TM(%d%d)")
    if not number then return nil end
    if not byNumber then
      byNumber = {}
      for id, item in pairs(game.data.items or {}) do
        if type(id) == "string" and id:sub(1, 3) == "TM_" and type(item) == "table" and item.tmNumber then
          byNumber[tonumber(item.tmNumber)] = item
        end
      end
    end
    return moveName(game, byNumber[tonumber(number)])
  end
  local drawPanel = ScriptMenu.drawPanel
  function ScriptMenu:drawPanel(...)
    if not kit.on("tm_names") or self.style == "2d" then return drawPanel(self, ...) end
    if tallLetters() then
      local items, header, found = self.items, self.header, false
      local lines, wide = {}, {}
      for index, label in ipairs(items) do
        local name, price = machine(self.game, label), tostring(label):match("(%d+)%s*$")
        if name and price and not label:find(name, 1, true) then
          found, lines[index] = true, ("%-11s%5s"):format(name, price)
        else lines[index] = label end
      end
      if not found then return drawPanel(self, ...) end
      for key, value in pairs(header) do wide[key] = value end
      wide.right = math.max(wide.right or 0, math.min(19, self.textX + 16))
      self.items, self.header = lines, wide
      local ok, err = pcall(drawPanel, self, ...)
      self.items, self.header = items, header
      if not ok then error(err, 0) end
      return
    end
    drawPanel(self, ...)
    for index, label in ipairs(self.items) do
      local name = machine(self.game, label)
      if name and not label:find(name, 1, true) then
        local x, y = self:itemPosition(index)
        Chrome.print(name, x + 1, y + 1)
      end
    end
    love.graphics.setColor(1, 1, 1, 1)
  end
end
