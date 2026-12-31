-- Lapras, the Bug-Catching Contest and the fossils: every weekday, with the
-- switches on and off. FOSSILS=1 when a stand-in for Polished Refresh is on whose
-- exports.state.list is what exports.fossils() returns.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local EngineFlags = require("src.core.gen2.EngineFlags")
  local Apricorns = require("src.core.gen2.Apricorns")
  local Mon = require("src.battle.gen2.Mon")
  local FlagIds = require("src.core.gen2.FlagIds")
  local data, save, bad = game.data, game.save, 0
  local shots = os.getenv("POKEPORT_SHOT_DIR")
  local flags = FlagIds.events(data.gen2Constants)
  local function check(ok, ...) if ok then print("ok", ...) else bad = bad + 1 print("FAIL", ...) end end
  local function go(day, map, x, y, face) game.world.clockDay = day game.world:setMap(map, x, y, face or "down") U.wait(12) end
  local function set(key, value)
    game.mods.modOptions.silver_251 = game.mods.modOptions.silver_251 or {}
    game.mods.modOptions.silver_251[key] = value
    game.mods.events:emit("mod.options_changed", { mod = "silver_251", key = key, value = value })
  end
  local function there(index)
    local ob = game.world.map.def.objects[index]
    for _, n in ipairs(game.world.npcs) do if n.def == ob or n.def and n.def.index == ob.index then return n end end
  end
  local function week(map, x, y, index)
    local out = "" for day = 0, 6 do go(day, map, x, y) out = out .. (there(index) and "x" or "-") end return out
  end
  save.party = { Mon.new(data, "TYRANITAR", 65) }
  local lapras = EngineFlags.id("ENGINE_UNION_CAVE_LAPRAS")

  -- Lapras
  check(week("UNION_CAVE_B2F", 5, 4, 6) == "xxxxxxx", "Lapras all week", week("UNION_CAVE_B2F", 5, 4, 6))
  go(1, "UNION_CAVE_B2F", 11, 29) U.shot(game, shots .. "/LAPRAS.png")
  game.world:setEngineFlag(lapras, true)
  check(week("UNION_CAVE_B2F", 5, 4, 6) == "-------", "gone for the day once met")
  Apricorns.dailyReset(save) go(3, "UNION_CAVE_B2F", 5, 4)
  check(there(6), "back on the next day")
  set("lapras", false)
  check(week("UNION_CAVE_B2F", 5, 4, 6) == "-----x-", "switched off: Fridays", week("UNION_CAVE_B2F", 5, 4, 6))
  check(data.gen2Text["44:5182"]:find("Friday"), "and the old words")
  set("lapras", true)
  check(week("UNION_CAVE_B2F", 5, 4, 6) == "xxxxxxx" and not data.gen2Text["44:5182"]:find("Friday"), "on again")

  -- the Contest: officer of the day at both gates
  local function gates() return week("ROUTE_35_NATIONAL_PARK_GATE", 3, 6, 1), week("ROUTE_36_NATIONAL_PARK_GATE", 5, 4, 1) end
  local a, b = gates() check(a == "xxxxxxx" and b == a, "contest officer all week", a, b)
  set("contest", false) a, b = gates() check(a == "--x-x-x" and b == a, "switched off: three days", a, b)
  set("contest", true) a, b = gates() check(a == "xxxxxxx" and b == a, "on again", a, b)
  for _, key in ipairs({ "41:4390", "41:43b5", "41:4650", "41:4675" }) do
    local row = data.gen2Scripts[key][7] check(row.op == "setval" and row.value == 2, "phone", key)
  end
  -- No line is longer than the box.
  for _, key in ipairs({ "44:5182", "44:52c0", "44:597c", "56:5ef2", "56:69c0", "56:6515" }) do
    for line in data.gen2Text[key]:gsub("{DONE}", ""):gmatch("[^\n\f]+") do
      if #line:gsub("é", "e") > 18 then check(false, "too long", key, line) end
    end
    for page in data.gen2Text[key]:gmatch("[^\f]+") do check(select(2, page:gsub("\n", "")) <= 1, "two lines", key) end
  end

  -- Take part on a Monday or, with GATE=2, on a Friday from the other gate.
  local GATE = tonumber(os.getenv("GATE")) or 1
  for _, try in ipairs({ ({ { 1, "ROUTE_35_NATIONAL_PARK_GATE" }, { 5, "ROUTE_36_NATIONAL_PARK_GATE" } })[GATE] }) do
    go(try[1], try[2], 3, 6)
    local officer = there(1)
    local x, y = officer.cellX or officer.def.x, officer.cellY or officer.def.y
    go(try[1], try[2], x, y + 1, "up") U.wait(20)
    for i = 1, 400 do
      U.tap(game, "a") U.wait(12)
      if i == 5 then U.shot(game, shots .. "/ASK" .. try[1] .. ".png") end
      if game.world.map.id == "NATIONAL_PARK_BUG_CONTEST" then break end
    end
    check(game.world.map.id == "NATIONAL_PARK_BUG_CONTEST", "in the contest", try[2], game.world.map.id)
    U.wait(60) U.shot(game, shots .. "/PARK" .. try[1] .. ".png")
    game.world:setEngineFlag(EngineFlags.id("ENGINE_BUG_CONTEST_TIMER"), false) save.bugContest = nil
    game.world:setEngineFlag(EngineFlags.id("ENGINE_DAILY_BUG_CONTEST"), true)
    go(try[1], try[2], x, y + 1, "up") U.wait(20)
    for _ = 1, 20 do U.tap(game, "a") U.wait(12) end
    check(game.world.map.id == try[2], "only once a day", game.world.map.id)
    game.world:setEngineFlag(EngineFlags.id("ENGINE_DAILY_BUG_CONTEST"), false)
    while game.stack:top() do game.stack:pop() end
  end

  -- the fossils
  local e = data.gen2Encounters
  local function wild()
    local out = {}
    for _, list in ipairs({ e.grass.RUINS_OF_ALPH_OUTSIDE.slots.DAY, e.water.RUINS_OF_ALPH_OUTSIDE.slots }) do
      for _, slot in ipairs(list) do
        if ("OMANYTE KABUTO AERODACTYL"):find(slot.species, 1, true) then out[#out + 1] = slot.species end
      end
    end
    return table.concat(out, " ")
  end
  local ALL = "AERODACTYL OMANYTE KABUTO"
  if os.getenv("FOSSILS") then
    local state = game.mods.exports.polished_refresh.state
    local function map() go(2, "NEW_BARK_TOWN", 8, 8) return wild() end
    check(map() == ALL, "wild while there are none", wild())
    state.list = { OMANYTE = true, KABUTO = true, AERODACTYL = true } check(map() == "", "gone once revived", wild())
    set("fossils", false) check(wild() == ALL, "switched off", wild())
    set("fossils", true) check(wild() == "", "on again", wild())
    state.list = { KABUTO = true } check(map() == "AERODACTYL OMANYTE", "only the one", wild())
    state.fail = true check(map() == ALL, "an error counts as none", wild())
  elseif not (game.mods.exports.polished_refresh and game.mods.exports.polished_refresh.fossils) then
    check(wild() == ALL, "fossil Pokemon stay wild", wild())
  end
  print(bad == 0 and "OK days" or "FAILED days " .. bad)
  love.event.quit(bad == 0 and 0 or 1)
end
