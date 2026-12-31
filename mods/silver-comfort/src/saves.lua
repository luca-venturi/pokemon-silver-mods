-- Several save files. The engine already keeps numbered save slots with one of
-- them active; this adds the screens: pick a file when saving, and SAVE FILES
-- on the title menu to load or delete one.
--
-- Sapphire Look up to 2.0 has these screens too. It marks the menus it adds them
-- to with sapphireFiles. This part comes after it, leaves those alone, and sets
-- the same marks itself. Later versions leave the screens to this mod and lend it
-- their touch and their tall letters.
return function(kit)
  local mod = kit.mod
  local Chrome = require("src.ui.gen2.Chrome")
  local GameVersion = require("src.core.GameVersion")
  local Save = require("src.core.gen2.Save")
  local SaveData = require("src.core.SaveData")
  local Serializer = require("src.core.SaveSerializer")

  local function lent()
    local look = mod.find("silver_sapphire_look")
    local kind = look and look.exports and look.exports.comfort
    return type(kind) == "table" and kind.api == 1 and kind or nil
  end
  local function tall(draw)
    local drawTall
    return function(...)
      local look = lent()
      if not (look and look.tall) then return draw(...) end
      drawTall = drawTall or look.tall(draw)
      return drawTall(...)
    end
  end
  local Files = {}

  local function on() return mod.options:get("save_files") ~= false end

  -- Saves of a game pack ("cart") live in their own list.
  local function api(name, ...)
    local cart = SaveData.getCart and SaveData.getCart() or nil
    if type(cart) == "string" and cart ~= "" then
      return SaveData[(name:gsub("Slot", "CartSlot"))](cart, ...)
    end
    return SaveData[name](GameVersion.get(), ...)
  end
  local function fs() return SaveData.persistenceFs() end

  function Files.active() return api("activeSlot") end
  function Files.list()
    local out = {}
    Files.active()
    for _, slot in ipairs(api("listSlots")) do
      local body = slot.exists and api("readSlotSource", slot.id)
      local save = body and Serializer.decode(body)
      if type(save) == "table" then
        out[#out + 1] = { id = slot.id, label = slot.label, info = Save.summary(save),
          number = tonumber(slot.id:match("%d+")) }
      end
    end
    return out
  end

  -- A trade that is still being completed is tied to its file.
  local function trading()
    local main = Save.filenames()
    local base = main:gsub("%.lua$", "")
    for _, name in ipairs({ base .. "_trade.lua", base .. "_xtrade.lua" }) do
      local body = fs().getInfo(name) and fs().read(name)
      local data = body and Serializer.decode(body)
      for _, entry in ipairs(type(data) == "table" and data.entries or {}) do
        if type(entry) == "table" and (entry.sent or entry.out) then return true end
      end
    end
    return false
  end

  -- What other mods stored for this game goes along to the other file.
  local function copyTree(from, to)
    local f = fs()
    if not (f.getDirectoryItems and f.getInfo(from)) then return end
    f.createDirectory(to)
    for _, name in ipairs(f.getDirectoryItems(from)) do
      local src, dst = from .. "/" .. name, to .. "/" .. name
      local info = f.getInfo(src)
      if info and info.type == "directory" then copyTree(src, dst)
      elseif info then
        local body = f.read(src)
        if type(body) == "string" then f.write(dst, body) end
      end
    end
  end

  -- Saves the running game into file `id`, or into a new file when nil.
  -- From then on that file is the one being played.
  function Files.saveTo(game, id, write)
    local before, save = Files.active(), game.save
    if id and id == before then return write() end
    if before and trading() then
      mod.log:warn("save files: a trade is still open, not saved")
      return false
    end
    local fresh = not id
    local oldId = SaveData.ensurePlaythroughId(save)
    local meta = save.meta
    id = id or api("createSlot")
    if not id then return false end
    local newId = SaveData.newPlaythroughId()
    local root = "mod_storage/" .. tostring(save.version) .. "/"
    copyTree(root .. tostring(oldId), root .. newId)
    api("setActiveSlot", id)
    meta.playthroughId = newId
    local done, ok = pcall(write)
    if done and ok then
      local opts = SaveData.loadOptions()
      local scope = Save.filenames():match("^saves/([^/]+)/")
      if scope then
        opts.playthroughIds = type(opts.playthroughIds) == "table" and opts.playthroughIds or {}
        opts.playthroughIds[scope] = opts.playthroughIds[scope] or {}
        opts.playthroughIds[scope][id] = newId
        SaveData.saveOptions(opts)
      end
      return true
    end
    if not done then mod.log:warn("save files: %s", tostring(ok)) end
    (save.meta or meta).playthroughId = oldId
    if before then api("setActiveSlot", before) end
    if fresh and before then api("deleteSlot", id) end
    return false
  end

  -- ------------------------------------------------------------- the list

  local ROWS = 3
  local Picker = {}
  Picker.__index = Picker
  local function picker(withNew, current)
    local self = setmetatable({ files = Files.list(), top = 1, index = 1 }, Picker)
    for i, file in ipairs(self.files) do
      if file.id == current then self.index = i end
    end
    if withNew then
      self.files[#self.files + 1] = { new = true }
      if not current then self.index = #self.files end
    end
    return self
  end
  function Picker:file() return self.files[self.index] end
  function Picker:move(input)
    local step = input:wasPressed("down") and 1 or input:wasPressed("up") and -1
    if step then self.index = (self.index - 1 + step) % #self.files + 1 end
  end
  function Picker:draw(line1, line2)
    if self.index < self.top then self.top = self.index end
    if self.index >= self.top + ROWS then self.top = self.index - ROWS + 1 end
    Chrome.box(0, 0, 20, 12)
    for row = 0, ROWS - 1 do
      local file = self.files[self.top + row]
      if file then
        local y = 1.25 + row * 3.25
        if self.top + row == self.index then Chrome.cursor(1, y) end
        local at = self.top + row
        local look = lent()
        if look then
          look.Touch.row(0, y * 8 - 4, 160, 26, at == self.index, function() self.index = at end)
        end
        if file.new then
          Chrome.print("NEW FILE", 2, y)
        else
          local info = file.info
          Chrome.print("FILE " .. file.number, 2, y)
          Chrome.print(info.name, 9, y)
          Chrome.print(("%d:%02d"):format(info.hours, info.minutes), 2, y + 1.25)
          Chrome.print("BADGES " .. info.badges, 9, y + 1.25)
        end
      end
    end
    if self.top + ROWS <= #self.files then Chrome.print("\xe2\x96\xbc", 18, 10) end
    Chrome.box(0, 12, 20, 6)
    Chrome.print(line1, 1, 14)
    if line2 then Chrome.print(line2, 1, 16) end
    love.graphics.setColor(1, 1, 1, 1)
  end

  -- -------------------------------------------------------------- saving

  local function attachSave(menu, game)
    if menu.sapphireFiles or menu.phase ~= "confirm" then return end
    menu.sapphireFiles = true
    local current = game.save and game.save.savedAt and Files.active() or nil
    local list = picker(true, current)
    -- The very first save of all: nothing to choose from.
    if #list.files == 1 then return end
    local update, draw, write = menu.update, menu.draw, menu.writer
    local target
    menu.writer = function(...)
      local args = { ... }
      return Files.saveTo(game, target, function() return write((unpack or table.unpack)(args)) end)
    end
    local picking = true
    local promptText = menu.promptText
    function menu:promptText()
      local file = list:file()
      if self.phase ~= "overwrite" or not file.info then return promptText(self) end
      return ("Overwrite FILE %d?\n%s  %d:%02d"):format(file.number, file.info.name,
        file.info.hours, file.info.minutes)
    end
    menu.update = function(self, dt)
      if not picking then return update(self, dt) end
      local input = game.input
      if not input then return end
      if input:wasPressed("a") then
        local file = list:file()
        picking, target = false, file.id
        self.existed, self.choice = not file.new, 1
        self:enterPhase(file.new and "saving" or "overwrite")
      elseif input:wasPressed("b") then self:finish(false)
      else list:move(input) end
    end
    menu.draw = tall(function(self)
      if not picking then return draw(self) end
      local docked = Chrome.dockPush("bottom")
      list:draw("Save to which", "file?")
      Chrome.dockPop(docked)
    end)
  end

  -- --------------------------------------------------------- title menu

  mod.hooks:wrap("ui.title_menu.items", function(next, game, items)
    items = next(game, items) or items
    if on() and type(items) == "table" and items[1] and items[1].value ~= nil
        and #Files.list() > 0 then
      local at = 1
      for i, item in ipairs(items) do
        if item.value == "sapphire_files" then return items end
        if item.value == "continue" then at = i + 1 end
      end
      table.insert(items, at, { label = "SAVE FILES", value = "sapphire_files" })
    end
    return items
  end, 3000)

  local function attachTitle(menu, game)
    if menu.sapphireFiles then return end
    menu.sapphireFiles = true
    local class = getmetatable(menu).__index
    local update, panel = menu.update, menu.drawPanel
    local list, step, pick
    local function reload()
      menu.save = Save.load(nil, game.data)
      menu.hasSave = menu.save ~= nil
      menu.phase = "menu"
      menu:buildList()
    end
    local function open()
      list, step = picker(false, Files.active()), "list"
      if #list.files == 0 then list = nil end
    end
    function menu:choose(value)
      if value == "sapphire_files" then return open() end
      return class.choose(self, value)
    end
    function menu:update(dt)
      if not list then return update(self, dt) end
      local input = game.input
      if not input then return end
      local a, b = input:wasPressed("a"), input:wasPressed("b")
      if step == "list" then
        if a then step, pick = "what", 1
        elseif b then list = nil
        else list:move(input) end
        return
      end
      local count = step == "what" and 3 or 2
      if input:wasPressed("down") then pick = pick % count + 1
      elseif input:wasPressed("up") then pick = (pick - 2) % count + 1
      elseif b then step = "list"
      elseif a and step == "what" then
        if pick == 1 then
          api("setActiveSlot", list:file().id)
          list = nil
          reload()
          if self.hasSave then class.choose(self, "continue") end
        elseif pick == 2 then step, pick = "delete", 2
        else step = "list" end
      elseif a then
        if pick == 1 then
          local ok, err = api("deleteSlot", list:file().id)
          if not ok then mod.log:warn("save files: %s", tostring(err)) end
          list = nil
          reload()
          open()
        else step = "list" end
      end
    end
    menu.drawPanel = tall(function(self)
      if not list then return panel(self) end
      Chrome.clear()
      local file = list:file()
      if step == "delete" then list:draw("Delete FILE " .. file.number .. "?", "It can't come back.")
      elseif step == "what" then list:draw("What to do with", "FILE " .. file.number .. "?")
      else list:draw("Which file?") end
      if step == "list" then return end
      local look = lent()
      if look then look.Touch.over() end
      local rows = step == "what" and { "LOAD", "DELETE", "CANCEL" } or { "YES", "NO" }
      local h = #rows * 2 + 1
      Chrome.box(11, 12 - h, 9, h)
      for i, text in ipairs(rows) do
        Chrome.print(text, 13, 12 - h - 1 + i * 2)
        if i == pick then Chrome.cursor(12, 12 - h - 1 + i * 2) end
      end
      love.graphics.setColor(1, 1, 1, 1)
    end)
  end

  mod.events:on("screen.pushed", function(event)
    local menu = event and event.state
    if type(menu) ~= "table" or not on() then return end
    local ok, err = true, nil
    if menu.screenId == "Gen2SaveMenu" then ok, err = pcall(attachSave, menu, menu.game)
    elseif menu.screenId == "Gen2MainMenu" then ok, err = pcall(attachTitle, menu, menu.game) end
    if not ok then mod.log:warn("save files: %s", tostring(err)) end
  end, -3000)
end
