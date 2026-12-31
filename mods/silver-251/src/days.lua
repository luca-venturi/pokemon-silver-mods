-- What the game keeps for certain weekdays: Lapras in Union Cave (Fridays) and
-- the Bug-Catching Contest (Tuesdays, Thursdays, Saturdays). Here: every day.
--
-- The scripts ask for the weekday and compare it. The ones listed below get a
-- fixed answer instead, a day on which the thing happens. Everything else in
-- them stays, also the game's own "once a day" flags. Nobody else's question
-- about the weekday is touched, so the clock and the radio go on as they were.
return function(mod, on)
  local WEEKDAY = 0x0b -- VAR_WEEKDAY

  -- script, which of its steps asks for the weekday
  local CHANGES = {
    lapras = {
      day = 5,
      steps = { { "44:575e", 3 } }, -- UNION_CAVE_B2F, on arrival
      texts = {
        ["44:5182"] = "Listen well, and\nyou can hear a\f#MON roar deep\ninside the cave.\fIt comes back\nevery day.{DONE}",
        ["44:52c0"] = "Now and then a\nstrange roar comes\fup from the bottom\nof the cave.{DONE}",
        ["44:597c"] = "Every day a #-\nMON swims here,\fon the lowest\nfloor.\fMeet it, and it is\ngone until the\fnext day.{DONE}",
      },
    },
    contest = {
      day = 2,
      steps = {
        { "56:5db8", 1 }, { "56:5e0c", 1 }, -- gate on Route 35: who stands there, the officer
        { "56:6710", 3 }, { "56:67cc", 1 }, -- gate on Route 36, the same
        { "41:4390", 7 }, { "41:43b5", 7 }, -- Wade on the phone
        { "41:4650", 7 }, { "41:4675", 7 }, -- Derek on the phone
      },
      texts = {
        ["56:5ef2"] = false, ["56:69c0"] = false, -- both officers, see below
        ["56:6515"] = "BUG-CATCHING\nCONTEST\fEvery day in the\nNATIONAL PARK!\fThere is a prize\nfor everyone, and\fthe bug #MON\nyou catch is yours\fto keep.{DONE}",
      },
    },
  }
  local OFFICER = "Welcome to the\nBug-Catching Con-\ftest! It is held\nevery day now.\fYou take one #-\nMON with you and\fcatch a bug #-\nMON for the jury.\fWould you like to\ntake part?{DONE}"
  CHANGES.contest.texts["56:5ef2"] = OFFICER
  CHANGES.contest.texts["56:69c0"] = OFFICER

  local days = { changed = 0, missing = 0 }
  local asked = {} -- our answer -> the question that stood there
  local said = {}  -- text key -> what was said before
  local ready = {} -- the parts that are applied

  local function set(part, scripts, texts, want)
    for _, step in ipairs(part.steps) do
      local list = scripts[step[1]]
      local row = type(list) == "table" and list[step[2]]
      if want and row and row.op == "readvar" and row.var == WEEKDAY then
        local answer = { op = "setval", value = part.day }
        asked[answer] = row
        list[step[2]] = answer
      elseif not want and row and asked[row] then
        list[step[2]], asked[row] = asked[row], nil
      elseif want and not (row and asked[row]) then
        days.missing = days.missing + 1
        mod.log:warn("no weekday in script " .. step[1])
      end
    end
    for key, text in pairs(part.texts) do
      text = text:gsub("#%-\nMON", "POKé-\nMON"):gsub("#MON", "POKéMON")
      if want and texts[key] and texts[key] ~= text then
        said[key] = texts[key]
        texts[key] = text
      elseif not want and said[key] and texts[key] == text then
        texts[key], said[key] = said[key], nil
      end
    end
  end

  function days.apply(data)
    if not (data and data.gen2Scripts and data.gen2Text) then return end
    days.missing = 0
    for name, part in pairs(CHANGES) do
      ready[name] = on(name)
      set(part, data.gen2Scripts, data.gen2Text, ready[name])
    end
  end

  -- For other mods that speak of these days, such as a notepad.
  function days.daily(name) return ready[name] == true end

  return days
end
