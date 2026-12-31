-- The whole Rocket story, all doors and items.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  local n = 0
  local function shot(name) U.wait(1) n = n + 1 U.shot(game, ("%s/%02d_%s.png"):format(S, n, name)) end
  local function newParty() save.party = { Mon.new(data, "GENGAR", 100, { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } }) }
    save.party[1].moves = { { id = "AEROBLAST", pp = 40, maxPp = 40 } } end
  newParty()
  local function heal() for _, m in ipairs(save.party) do m.hp = m.maxHp m.status = nil for _, v in ipairs(m.moves) do v.pp = 40 end end end
  local function idle() return not w:busy() and not game.stack:top() and not w.fade and not w.queuedScript end
  -- press on until nothing happens anymore; notes battles and texts
  local texts, fights = {}, {}
  local function run(label, limit)
    local calm, last, seen = 0, nil, nil
    for f = 1, limit or 20000 do
      local s = game.stack:top()
      if s and type(s.battle) == "table" and s.battle.enemyParty and seen ~= s.battle then seen = s.battle local t = "" for _, m in ipairs(seen.enemyParty or {seen.enemy}) do t = t .. m.species .. m.level .. " " end fights[#fights + 1] = t print(label, "FIGHT", t) U.wait(200) shot(label .. "_battle") end
      if s and s.battle and f % 10 == 0 then heal() end
      if w.textbox then if texts[label] == nil then texts[label] = true U.wait(60) shot(label) end end
      if idle() then calm = calm + 1 if calm > 40 then return true end else calm = 0 end
      if f % 4 == 0 and not idle() then U.tap(game, s and s.phase == "ask-switch" and "b" or "a") end
      U.wait(1)
    end
    print("STUCK", label, w.map.id, w.player.cellX, w.player.cellY) shot("stuck_" .. label) love.event.quit(1) U.wait(50) return false
  end
  local function at(map, x, y, dir) w:setMap(map, x, y, dir) U.wait(30) end
  local function step(dir) U.hold(game, dir, 14) U.wait(20) end
  local function where() return w.map.id .. " " .. w.player.cellX .. "," .. w.player.cellY end
  local function talk(label) U.tap(game, "a") U.wait(6) run(label) end
  local function expect(what, ok) print(ok and "ok  " or "FAIL", what, ok and "" or where()) end
  local FM = require("src.world.gen2.FieldMoves")
  local ev = w.events
  local function count(id) local c = 0 for _, i in ipairs(save.inventory and {} or {}) do c = c + 1 end return c end
  -- before the badge: calm
  save.player.badges, save.player.kantoBadges = {}, {}
  at("ROUTE_2", 1, 6, "up") step("up") U.wait(60) expect("north door in", w.map.id == "VIRIDIAN_FOREST_NORTH_GATE") shot("gateN")
  for _ = 1, 9 do step("down") end U.wait(60) expect("forest from north", w.map.id == "VIRIDIAN_FOREST") shot("forestN") print(where())
  step("up") step("up") U.wait(60) expect("back in gate", w.map.id == "VIRIDIAN_FOREST_NORTH_GATE")
  step("up") step("up") for _ = 1, 11 do if w.map.id ~= 'ROUTE_2' then step("up") end end U.wait(60) expect("back on route 2", w.map.id == "ROUTE_2") print(where())
  at("ROUTE_2", 1, 38, "up") step("up") U.wait(60) expect("south door in", w.map.id == "VIRIDIAN_FOREST_SOUTH_GATE")
  for _ = 1, 9 do step("up") end U.wait(60) expect("forest from south", w.map.id == "VIRIDIAN_FOREST") shot("forestS") print(where())
  step("down") step("down") step("down") U.wait(60) expect("back in south gate", w.map.id == "VIRIDIAN_FOREST_SOUTH_GATE")
  at("VIRIDIAN_FOREST", 14, 43, "left") talk("ranger_calm") shot("npcs")
  local function here(sprite) for _, p in ipairs(w.npcs) do if p.def.sprite == sprite then return true end end return false end
  expect("no rockets yet", not here("SPRITE_ROCKET"))
  at("CINNABAR_ISLAND", 8, 6, "up") step("up") U.wait(20) expect("cliff closed", w.map.id == "CINNABAR_ISLAND" and w.player.cellY == 6)
  -- story
  save.player.kantoBadges.EARTH = true
  at("VIRIDIAN_FOREST_NORTH_GATE", 4, 4, "left") talk("officer_alarm")
  at("VIRIDIAN_FOREST", 14, 43, "left") talk("ranger_alarm") expect("rockets there", here("SPRITE_ROCKET"))
  shot("forest_grunt")
  local function sight(label, map, x, y, face, dirs, flag)
    for try = 1, 4 do
      at(map, x, y, face) for d in dirs:gmatch("%S+") do step(d) end run(label) U.wait(10)
      if ev:get(flag) then break end
      print("lost", label, where()) newParty()
    end
    expect(label .. " beaten", ev:get(flag)) end
  sight("bug1", "VIRIDIAN_FOREST", 19, 42, "down", "down", 1960)
  sight("bug2", "VIRIDIAN_FOREST", 28, 31, "up", "up", 1961)
  sight("bug3", "VIRIDIAN_FOREST", 9, 24, "down", "down", 1962)
  sight("bug4", "VIRIDIAN_FOREST", 33, 9, "left", "left", 1963)
  sight("g1", "VIRIDIAN_FOREST", 20, 12, "down", "down", 1964)
  sight("g2", "VIRIDIAN_FOREST", 11, 5, "down", "down", 1965)
  sight("g2b", "VIRIDIAN_FOREST", 12, 7, "up", "up", 1965)
  sight("g3", "VIRIDIAN_FOREST", 26, 9, "right", "right", 1966)
  for _, b in ipairs({ { 2, 12, 1968 }, { 28, 26, 1969 }, { 19, 32, 1970 } }) do at("VIRIDIAN_FOREST", b[1], b[2], "down") talk("item") expect("item " .. b[3], ev:get(b[3])) end
  at("VIRIDIAN_FOREST", 17, 44, "down") talk("signS") at("VIRIDIAN_FOREST", 11, 8, "up") talk("signN")
  at("VIRIDIAN_FOREST", 20, 4, "up") shot("exec_seen") talk("exec") expect("forest won", ev:get(1984)) shot("exec_gone") expect("rockets gone", not here("SPRITE_ROCKET_GIRL"))
  at("VIRIDIAN_FOREST", 14, 43, "left") talk("ranger_gift") expect("gift", ev:get(1989)) talk("ranger_after")
  at("CINNABAR_ISLAND", 12, 13, "right") talk("blaine_before") at("CINNABAR_ISLAND", 8, 7, "up") shot("guard_seen") talk("guard") for _ = 1, 4 do if ev:get(1985) then break end print("lost guard") at("CINNABAR_ISLAND", 8, 7, "up") talk("guard") end expect("guard won", ev:get(1985)) shot("guard_gone")
  step("up") step("up") step("up") U.wait(60) expect("in the volcano", w.map.id == "CINNABAR_VOLCANO_1F") shot("volcano") print(where())
  step("down") step("down") U.wait(60) expect("out again", w.map.id == "CINNABAR_ISLAND") print(where())
  sight("v1", "CINNABAR_VOLCANO_1F", 12, 20, "up", "up", 1972)
  sight("v2", "CINNABAR_VOLCANO_1F", 20, 12, "left", "left", 1973)
  sight("hiker", "CINNABAR_VOLCANO_1F", 6, 12, "right", "right", 1976)
  for _, b in ipairs({ { 5, 4, 1980 }, { 9, 6, 1991 } }) do at("CINNABAR_VOLCANO_1F", b[1], b[2], "up") talk("item") expect("item " .. b[3], ev:get(b[3])) end
  at("CINNABAR_VOLCANO_1F", 20, 5, "right") step("right") U.wait(40) run("quake") expect("B1F + quake", w.map.id == "CINNABAR_VOLCANO_B1F" and ev:get(1990)) print(where())
  step("left") step("right") U.wait(60) expect("back up", w.map.id == "CINNABAR_VOLCANO_1F") print(where())
  sight("s1", "CINNABAR_VOLCANO_B1F", 8, 14, "down", "down", 1977)
  sight("v3", "CINNABAR_VOLCANO_B1F", 19, 14, "left", "left", 1974)
  sight("v4", "CINNABAR_VOLCANO_B1F", 14, 18, "left", "left", 1975)
  for _, b in ipairs({ { 17, 8, 1981, "down" }, { 26, 6, 1982, "up" } }) do at("CINNABAR_VOLCANO_B1F", b[1], b[2], b[4]) talk("item") expect("item " .. b[3], ev:get(b[3])) end
  at("CINNABAR_VOLCANO_B1F", 14, 25, "right") step("right") U.wait(60) expect("in the lab", w.map.id == "CINNABAR_OLD_LAB") shot("lab") print(where())
  sight("s2", "CINNABAR_OLD_LAB", 5, 15, "up", "up", 1978)
  sight("s3", "CINNABAR_OLD_LAB", 10, 11, "up", "up", 1979)
  at("CINNABAR_OLD_LAB", 4, 14, "left") step("left") U.wait(60) expect("lab back up", w.map.id == "CINNABAR_VOLCANO_B1F") print(where())
  for _, p in ipairs({ { 2, 4 }, { 20, 4 }, { 16, 10 } }) do at("CINNABAR_OLD_LAB", p[1], p[2], "up") talk("paper" .. p[1]) end
  at("CINNABAR_OLD_LAB", 19, 6, "up") talk("item") expect("candy", ev:get(1983))
  at("CINNABAR_OLD_LAB", 11, 5, "up") shot("boss_seen") talk("boss") expect("boss + done", ev:get(1986) and ev:get(1987)) shot("lab_empty") expect("lab empty", not here("SPRITE_ROCKET") and not here("SPRITE_SCIENTIST"))
  at("CINNABAR_ISLAND", 12, 13, "right") talk("blaine_after") expect("reward", ev:get(1988)) expect("blaine left", not here("SPRITE_BLAINE")) shot("cinnabar_end")
  at("VIRIDIAN_FOREST_SOUTH_GATE", 4, 4, "left") talk("officer_over")
  print("OK play", #fights) love.event.quit(0)
end
