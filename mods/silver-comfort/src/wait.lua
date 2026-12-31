-- WAIT. Adds WAIT to the START menu: pick a time and the game's clock moves forward
-- to it. The game reads the device clock through an offset kept in the save,
-- and only that offset is changed here.

return function(kit)
  local mod = kit.mod
  local BugContest = require("src.core.gen2.BugContest")
  local Chrome = require("src.ui.gen2.Chrome")
  local Clock = require("src.core.gen2.Clock")
  local Palettes = require("src.world.gen2.Palettes")

  local DAY = Clock.MINUTES_PER_DAY
  local MINUTE_STEP = 5
  -- When morning, day and night begin.
  local PERIODS = { 4 * 60, 10 * 60, 18 * 60 }

  ----------------------------------------------------------------
  -- The clock
  ----------------------------------------------------------------

  -- The engine changes the weekday at the device's midnight, which after a wait
  -- can be the middle of the game's day. Once WAIT has been used, the save is
  -- marked and the weekday changes at the game's own midnight instead.
  local MARK = "silverWait"

  local function carry(rtc)
    return math.floor((Clock.hostMinutes() + (tonumber(rtc.startMinute) or 0)) / DAY)
  end

  local weekday = Clock.weekday
  function Clock.weekday(save)
    local rtc = type(save) == "table" and save.rtc
    if not (rtc and rtc[MARK]) then return weekday(save) end
    local startDay = rtc.startDay
    rtc.startDay = (tonumber(startDay) or 0) + carry(rtc)
    local day = weekday(save)
    rtc.startDay = startDay
    return day
  end

  local setWeekday = Clock.setWeekday
  function Clock.setWeekday(save, day)
    if type(save) == "table" and save.rtc then save.rtc[MARK] = nil end
    return setWeekday(save, day)
  end

  -- Some evolution checks ask for the time of day without saying which hour,
  -- and get the device's. The save last seen by the clock answers for them.
  local current = setmetatable({}, { __mode = "v" })
  local hourOf = Clock.hour
  function Clock.hour(save)
    if type(save) == "table" then current.save = save end
    return hourOf(save)
  end

  local clockDaytime = Palettes.clockDaytime
  function Palettes.clockDaytime(hour)
    if not hour and current.save and kit.on("wait") then hour = hourOf(current.save) end
    return clockDaytime(hour)
  end

  -- Once-a-day timers count the device's days, so a wait past midnight makes
  -- each of them one day older.
  local function ageTimers(save)
    local function older(day)
      return day and (day - 1) % BugContest.DAY_WRAP
    end
    if save.dailyReset then save.dailyReset.day = older(save.dailyReset.day) end
    if save.luckyNumberReset then
      save.luckyNumberReset.day = older(save.luckyNumberReset.day)
    end
    save.pokerusStartDay = older(save.pokerusStartDay)
  end

  -- True when waiting from `now` until `target` goes past midnight. The time
  -- it already is means the same time tomorrow.
  local function isTomorrow(now, target)
    return target <= now
  end

  local function waitUntil(save, target)
    local tomorrow = isTomorrow(Clock.minutes(save), target)
    local day = (Clock.weekday(save) + (tomorrow and 1 or 0)) % Clock.DAYS
    Clock.setTime(save, math.floor(target / 60), target % 60)
    Clock.setWeekday(save, day)
    save.rtc.startDay = (save.rtc.startDay - carry(save.rtc)) % Clock.DAYS
    save.rtc[MARK] = true
    if tomorrow then ageTimers(save) end
  end

  -- The world looks at the clock once a second; this makes it look now.
  local function refreshWorld(world)
    if not (world and world.map) then return end
    world.paletteClock = math.huge
    world.lastMaskHour = world.lastMaskHour or -1
    world:pollTimeOfDay()
  end

  local function clockText(minutes)
    local hour = math.floor(minutes / 60)
    return ("%s %d:%02d"):format(Clock.daytimeLabel(hour),
      (hour - 1) % 12 + 1, minutes % 60)
  end

  ----------------------------------------------------------------
  -- Fade to black, move the clock, fade back
  ----------------------------------------------------------------
  local FADE_STEPS, STEP_FRAMES, BLACK_FRAMES = 4, 8, 30

  local Fade = {}
  Fade.__index = Fade

  function Fade:update()
    local world = self.game.world
    local ramp = FADE_STEPS * STEP_FRAMES
    self.frame = self.frame + 1
    if self.frame == ramp then
      waitUntil(self.game.save, self.target)
      refreshWorld(world)
    end
    if self.frame >= 2 * ramp + BLACK_FRAMES then
      self.game.stack:pop()
      self.game:say("It is now\n" .. clockText(self.target) .. ".")
      return
    end
    local into = math.min(self.frame, 2 * ramp + BLACK_FRAMES - self.frame, ramp)
    if world then
      world.fade = "black"
      world.fadeLevel = math.ceil(into / STEP_FRAMES) / FADE_STEPS
    end
  end

  function Fade:exit()
    local world = self.game.world
    if world then world.fade, world.fadeLevel = nil, nil end
  end

  function Fade:draw() end

  ----------------------------------------------------------------
  -- The time picker
  ----------------------------------------------------------------
  local REPEAT_DELAY, REPEAT_RATE = 20, 5
  local BOX_X, BOX_Y, BOX_W, BOX_H = 3, 2, 14, 9
  local TIME_Y = BOX_Y + 5
  local HOUR_X, MINUTE_X = BOX_X + 7, BOX_X + 10
  local ARROW = { 1, 3, 5, 7 }

  local function arrow(tx, ty, up)
    local G = love.graphics
    G.setColor(0, 0, 0, 1)
    for i, width in ipairs(ARROW) do
      local row = up and i or #ARROW + 1 - i
      -- Centred over the two digits.
      G.rectangle("fill", tx * 8 + 8 - (width + 1) / 2, ty * 8 + 1 + row, width, 1)
    end
    G.setColor(1, 1, 1, 1)
  end

  local Picker = {}
  Picker.__index = Picker
  Picker.isOpaque = false

  local function newPicker(game)
    local now = Clock.minutes(game.save)
    local target = PERIODS[1]
    for _, start in ipairs(PERIODS) do
      if start > now then target = start break end
    end
    return setmetatable({ game = game, target = target, field = "hour" }, Picker)
  end

  function Picker:step(delta)
    local hour, minute = math.floor(self.target / 60), self.target % 60
    if self.field == "hour" then
      hour = (hour + delta) % 24
    else
      minute = (minute + delta * MINUTE_STEP) % 60
    end
    self.target = hour * 60 + minute
  end

  function Picker:update()
    local input, stack = self.game.input, self.game.stack
    if input:wasPressed("b") then
      stack:pop()
      return self.game:openStartMenu()
    end
    if input:wasPressed("a") then
      stack:pop()
      return stack:push(setmetatable(
        { game = self.game, target = self.target, frame = 0 }, Fade))
    end
    if input:wasPressed("left") or input:wasPressed("right") then
      self.field = self.field == "hour" and "minute" or "hour"
      return
    end
    for button, delta in pairs({ up = 1, down = -1 }) do
      if input:wasPressed(button) then
        self.held, self.frames = button, 0
        return self:step(delta)
      elseif self.held == button then
        if not input:isDown(button) then
          self.held = nil
        else
          self.frames = self.frames + 1
          local past = self.frames - REPEAT_DELAY
          if past >= 0 and past % REPEAT_RATE == 0 then self:step(delta) end
        end
      end
    end
  end

  function Picker:draw()
    local save = self.game.save
    local now = Clock.minutes(save)
    local hour, minute = math.floor(self.target / 60), self.target % 60

    Chrome.box(BOX_X, BOX_Y, BOX_W, BOX_H)
    Chrome.print("WAIT UNTIL", BOX_X + 2, BOX_Y + 2)
    Chrome.print(Clock.daytimeLabel(hour), BOX_X + 2, TIME_Y)
    Chrome.print(("%2d:%02d"):format((hour - 1) % 12 + 1, minute), HOUR_X, TIME_Y)
    local x = self.field == "hour" and HOUR_X or MINUTE_X
    arrow(x, TIME_Y - 1, true)
    arrow(x, TIME_Y + 1, false)
    Chrome.print(isTomorrow(now, self.target) and "TOMORROW" or "TODAY",
      BOX_X + 2, TIME_Y + 2)

    Chrome.box(0, 12, 20, 6)
    Chrome.print("Now: " .. clockText(now), 1, 14)
    Chrome.print("A: WAIT  B: BACK", 1, 16)
  end

  ----------------------------------------------------------------
  -- The START menu row
  ----------------------------------------------------------------
  mod.hooks:wrap("ui.start_menu.items", function(nextFn, game, items)
    items = nextFn(game, items)
    if type(items) ~= "table" or not kit.on("wait") or not (game and game.save)
        or BugContest.isActive(game.save) then
      return items
    end
    -- Above SAVE, or at the end if another mod took that row away.
    local at = #items + 1
    for index, item in ipairs(items) do
      if item.value == "save" then at = index break end
    end
    table.insert(items, at, {
      id = "silver_wait", label = "WAIT",
      desc = { "Wait until", "later" },
      onSelect = function()
        -- The START menu closes, so that the picker sits over the map.
        game.stack:pop()
        game.stack:push(newPicker(game))
      end,
    })
    return items
  end)
end
