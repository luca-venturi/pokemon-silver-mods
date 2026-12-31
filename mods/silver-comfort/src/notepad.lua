-- The NOTEPAD on the screen: its row in the START menu, the list, one note, and
-- the small sign after a conversation that was worth a note.
return function(kit, Notes)
  local mod = kit.mod
  local BugContest = require("src.core.gen2.BugContest")
  local Chrome = require("src.ui.gen2.Chrome")

  local HEADINGS = { STORY = "STORY", LEGENDS = "LEGENDARY POKéMON", RARE = "RARE POKéMON",
    REMATCH = "REMATCHES" }
  local ROWS = 6            -- lines of the list on the screen, two tiles each
  local WIDTH, STEP = 18, 1.5 -- of a note's text

  -- Sapphire Look lends its touch and its tall letters.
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

  local Pad = {}
  Pad.__index = Pad
  Pad.isOpaque = true

  local function newPad(game)
    local self = setmetatable({ game = game, notes = Notes.open(game.save), index = 1, top = 1 }, Pad)
    Notes.tidy(game.save, self.notes)
    self.rows = {}
    local group
    for i, note in ipairs(self.notes) do
      if note.group ~= group then
        group = note.group
        self.rows[#self.rows + 1] = { heading = HEADINGS[group] }
      end
      self.rows[#self.rows + 1] = { at = i }
      note.row = #self.rows
    end
    return self
  end

  function Pad:move(step)
    if #self.notes == 0 then return end
    self.index = (self.index - 1 + step) % #self.notes + 1
    if self.reading then Notes.markRead(self.game.save, self.notes[self.index]) end
  end

  function Pad:update()
    local input, stack = self.game.input, self.game.stack
    if input:wasPressed("b") then
      if self.reading then self.reading = false return end
      stack:pop()
      return self.game:openStartMenu()
    end
    if input:wasPressed("a") then
      if self.reading then self.reading = false
      elseif self.notes[self.index] then
        self.reading = true
        Notes.markRead(self.game.save, self.notes[self.index])
      end
    elseif input:wasPressed("down") or self.reading and input:wasPressed("right") then self:move(1)
    elseif input:wasPressed("up") or self.reading and input:wasPressed("left") then self:move(-1)
    end
  end

  local function dot(tx, ty)
    local G = love.graphics
    G.setColor(0.85, 0.2, 0.15, 1)
    G.rectangle("fill", tx * 8 + 2, ty * 8 + 2, 4, 4)
    G.setColor(1, 1, 1, 1)
  end

  function Pad:drawList(look)
    Chrome.print("NOTEPAD", 1, 1)
    if #self.notes == 0 then
      Chrome.printWrapped("No notes. When someone tells you something useful, you find it here.",
        1, 5, WIDTH, 8, 2)
      return
    end
    -- With its heading, if that is right above.
    local row = self.notes[self.index].row
    local first = row > 1 and self.rows[row - 1].heading and row - 1 or row
    if first < self.top then self.top = first end
    if row >= self.top + ROWS then self.top = row - ROWS + 1 end
    for line = 0, ROWS - 1 do
      local entry, y = self.rows[self.top + line], 4.5 + line * 2
      if entry and entry.heading then
        Chrome.print(entry.heading, 1, y)
      elseif entry then
        local at = entry.at
        if look then
          look.Touch.row(0, y * 8 - 4, 160, 16, at == self.index, function() self.index = at end)
        end
        if at == self.index then Chrome.cursor(1, y) end
        if self.notes[at].fresh then dot(2, y) end
        Chrome.print(self.notes[at].title, 3, y)
      end
    end
    if self.top > 1 then Chrome.print("▲", 18, 1) end
    if self.top + ROWS <= #self.rows then Chrome.print("▼", 18, 16) end
  end

  function Pad:drawNote(look)
    local note = self.notes[self.index]
    if look then look.Touch.spot(0, 0, 160, 144, function() look.Touch.key("b") end) end
    Chrome.print(note.title, 1, 1)
    Chrome.printWrapped(note.text, 1, 4.5, WIDTH, 8, STEP)
  end

  local function panel(self)
    Chrome.clear()
    Chrome.box(0, 0, 20, 3)
    Chrome.box(0, 3, 20, 15)
    if self.reading then self:drawNote(lent()) else self:drawList(lent()) end
    love.graphics.setColor(1, 1, 1, 1)
  end
  Pad.drawPanel = tall(panel)
  function Pad:draw() self:drawPanel() end

  -- ----------------------------------------------- the START menu row

  mod.hooks:wrap("ui.start_menu.items", function(nextFn, game, items)
    items = nextFn(game, items)
    if type(items) ~= "table" or not kit.on("notes") or not (game and game.save)
        or BugContest.isActive(game.save) then
      return items
    end
    local at = #items + 1
    for index, item in ipairs(items) do
      if item.value == "save" or item.id == "silver_wait" then at = index break end
    end
    table.insert(items, at, {
      id = "silver_notepad", label = "NOTEPAD",
      desc = { "What people", "told you" },
      onSelect = function()
        game.stack:pop()
        game.stack:push(newPad(game))
      end,
    })
    return items
  end)

  -- ----------------------------------------------------- the small sign

  local SECONDS = 1.8
  local since
  local drawSign = tall(function()
    Chrome.box(7, 0, 13, 3)
    Chrome.print("NOTE TAKEN", 8.5, 1)
    love.graphics.setColor(1, 1, 1, 1)
  end)
  mod.hooks:wrap("render.hud", function(nextFn, game, viewport)
    nextFn(game, viewport)
    if Notes.wrote then Notes.wrote, since = nil, false end
    if since == nil then return end
    local world = game and game.world
    if not world or not kit.on("notes") then since = nil return end
    if world.textbox or game.stack:top() then return end
    since = since or love.timer.getTime()
    if love.timer.getTime() - since > SECONDS then since = nil return end
    local G = love.graphics
    local scale = Chrome.fitScale(viewport.width, viewport.height)
    local x, y = Chrome.fitOrigin(viewport.width, viewport.height, scale)
    G.push("all")
    G.translate(x, y)
    G.scale(scale, scale)
    drawSign()
    G.pop()
  end)
end
