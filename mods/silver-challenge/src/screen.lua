-- NEW GAME PLUS on the title menu, and the screen where the player picks what
-- comes along.
return function(kit)
  local mod, Carry, Files = kit.mod, kit.Carry, kit.Files
  local Chrome = require("src.ui.gen2.Chrome")
  local HallOfFame = require("src.core.gen2.HallOfFame")
  local Save = require("src.core.gen2.Save")
  local Mon = require("src.battle.gen2.Mon")
  local lib = { Mon = Mon, baseForm = require("src.core.gen2.Breeding").baseForm,
    keptNickname = require("src.core.gen2.Evolution").keptNickname, isShiny = function(mon) return Mon.isShiny(mon.dvs) end, Boxes = require("src.core.gen2.Boxes"), Mail = require("src.core.gen2.Mail"),
    Bag = require("src.inventory.Bag") }
  local pending

  local ROWS = {
    { key = "pokemon", label = "POKéMON", { "young", "LV 8", "In the PC at LV 8,", "not the legends." },
      { "later", "LATER", "At full strength", "after the LEAGUE." }, { "none", "NONE", "Start without your", "old POKéMON." } },
    { key = "money", label = "MONEY", { true, "KEEP", "Bring your money", "and coins." },
      { false, "NEW", "Start with the", "usual money." } },
    { key = "items", label = "ITEMS", { true, "KEEP", "All but KEY ITEMS", "and HMs." },
      { false, "NEW", "Start with an", "empty PACK." } },
    { key = "dex", label = "POKéDEX", { true, "KEEP", "Legends count as", "seen only." },
      { false, "NEW", "Start with an", "empty POKéDEX." } },
  }

  -- Without the difficulty there is no such row. The earlier single mod keeps
  -- its choice in the same place, so the row works beside it as well.
  local function tougher()
    local api = kit.difficulty
    if api.awake() or mod.find("silver_tougher_trainers") then return api end
  end

  local Screen = {}
  Screen.__index = Screen
  Screen.isOpaque = true
  Screen.screenId = "SilverNewGamePlus"
  function Screen:wantsFillScale() return true end
  function Screen:drawsWidescreen() return true end

  function Screen.new(game, old, onStart)
    local self = setmetatable({ game = game, old = old, onStart = onStart, index = 1, rows = {}, at = {} }, Screen)
    for _, row in ipairs(ROWS) do self.rows[#self.rows + 1] = row end
    local api = tougher()
    if api then
      local row, now = { key = "level", label = "TRAINERS" }, api.get(old)
      for i, level in ipairs(api.levels) do
        row[i] = { level.id, tostring(level.label or level.id), "How strong other", "TRAINERS are." }
        if level.id == now then self.at.level = i end
      end
      self.rows[#self.rows + 1] = row
    end
    self.rows[#self.rows + 1] = { label = "START" }
    return self
  end
  function Screen:value(row) return row[self.at[row.key] or 1] end
  function Screen:picks()
    local out = {}
    for _, row in ipairs(self.rows) do
      if row.key then out[row.key] = self:value(row)[1] end
    end
    return out
  end

  function Screen:update()
    local input = self.game.input
    if not input then return end
    if self.asking then
      if input:wasPressed("up") or input:wasPressed("down") then self.asking = 3 - self.asking
      elseif input:wasPressed("b") then self.asking = nil
      elseif input:wasPressed("a") then
        if self.asking == 1 then return self.onStart(self:picks()) end
        self.asking = nil
      end
      return
    end
    local row = self.rows[self.index]
    if input:wasPressed("down") then self.index = self.index % #self.rows + 1
    elseif input:wasPressed("up") then self.index = (self.index - 2) % #self.rows + 1
    elseif input:wasPressed("b") then self.game.stack:pop()
    elseif row.key then
      local step = (input:wasPressed("right") or input:wasPressed("a")) and 1 or input:wasPressed("left") and -1
      if step then self.at[row.key] = ((self.at[row.key] or 1) - 1 + step) % #row + 1 end
    elseif input:wasPressed("a") then self.asking = 1 end
  end

  function Screen:drawPanel()
    Chrome.clear()
    Chrome.box(0, 0, 20, 14)
    for i, row in ipairs(self.rows) do
      local y = i * 2
      Chrome.print(row.label, 2, y)
      if row.key then Chrome.printRight(self:value(row)[2]:sub(1, 8), 19, y) end
      if i == self.index then Chrome.cursor(1, y) end
    end
    Chrome.box(0, 14, 20, 4)
    local row = self.rows[self.index]
    local value = row.key and self:value(row) or { nil, nil, "Your old file will", "stay as it is." }
    if self.asking then value = { nil, nil, "Start the story", "again?" } end
    Chrome.print(value[3], 1, 15)
    Chrome.print(value[4], 1, 16)
    if self.asking then
      Chrome.box(14, 9, 6, 5)
      Chrome.print("YES", 16, 10)
      Chrome.print("NO", 16, 12)
      Chrome.cursor(15, self.asking == 1 and 10 or 12)
    end
    love.graphics.setColor(1, 1, 1, 1)
  end
  function Screen:draw() self:drawPanel() end
  function Screen:drawWidescreen(w, h)
    Chrome.withPanel(w, h, 1, 1, 1, function() self:drawPanel() end)
  end

  -- ------------------------------------------------------------- starting

  mod.hooks:wrap("save.new_game", function(next, save)
    save = next(save) or save
    local job = pending
    if not job then return save end
    pending = nil
    -- On a copy of its own, so a failure leaves a plain new game behind.
    local ok, err = pcall(Carry.apply, save, job.old, job.picks, mod.game.data, lib)
    if not ok then
      mod.log:warn("new game plus: %s", tostring(err))
      job.failed = true
    end
    if job.picks.level ~= nil then
      local api = tougher()
      if api then pcall(api.set, save, job.picks.level) end
    end
    Files.begin(save)
    return save
  end, -3000)

  local function start(game, picks)
    -- Read again: the game that is carried over must not be shared with anyone.
    local old = Save.load(nil, game.data)
    if not old then return end
    local job = { old = old, picks = picks }
    pending = job
    local ok, err = pcall(game.newGame, game)
    pending = nil
    if not ok then error(err, 0) end
    if job.failed then game:showMainMenu() end
  end

  mod.hooks:wrap("ui.title_menu.items", function(next, game, items)
    items = next(game, items) or items
    if type(items) ~= "table" or not items[1] or items[1].value == nil then return items end
    local at, listed
    for i, item in ipairs(items) do
      if item.value == "new_game_plus" then return items end
      if item.value == "new" then at = i end
      if item.value == "sapphire_files" then listed = true end
    end
    if not at then return items end
    local save = Save.load(nil, game and game.data)
    if mod.options:get("new_game_plus") ~= false and save and HallOfFame.hasEntered(save) then
      table.insert(items, at + 1, { label = "NEW GAME PLUS", value = "new_game_plus" })
    end
    if not listed and Files.other() then
      table.insert(items, at, { label = "OTHER FILE", value = "new_game_plus_file" })
    end
    return items
  end, 2990) -- inside the earlier single mod, which leaves everything to a row it finds

  mod.events:on("screen.pushed", function(event)
    local menu = event and event.state
    if type(menu) ~= "table" or menu.screenId ~= "Gen2MainMenu" or menu.silverChallenge then return end
    menu.silverChallenge = true
    local choose = menu.choose
    function menu:choose(value)
      local game = self.game
      if value == "new_game_plus" then
        game.stack:push(Screen.new(game, self.save or {}, function(picks) start(game, picks) end))
      elseif value == "new_game_plus_file" then
        local id = Files.other()
        if id then Files.switch(id) end
        game:showMainMenu()
        local now = game.stack:top()
        if now and now.hasSave then now:choose("continue") end
      else return choose(self, value) end
    end
  end, -3100) -- after the mods with a file list, which replace `choose`
end
