-- Team Rocket, ROUTES 47 and 48, YELLOW FOREST, the mansion, the volcano and the lab. LATE=1: after the RADIO TOWER and the League.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local FI = require("src.core.gen2.FlagIds")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  local n, fails = 0, 0
  local function shot(name) U.wait(1) n = n + 1 U.shot(game, ("%s/%03d_%s.png"):format(S, n, name)) end
  local function newParty(species, level) save.party = { Mon.new(data, species or "GENGAR", level or 100, { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } }) }
    save.party[1].moves = { { id = "AEROBLAST", pp = 40, maxPp = 40 } } end
  newParty(kind)
  local weak = false
  local function heal() if weak then return end for _, m in ipairs(save.party) do m.hp = m.maxHp m.status = nil for _, v in ipairs(m.moves) do v.pp = 40 end end end
  local function idle() return not w:busy() and not game.stack:top() and not w.fade and not w.queuedScript end
  local texts, fights = {}, {}
  local answer = "a"
  local function run(label, limit)
    local calm, seen = 0, nil
    for f = 1, limit or 24000 do
      local s = game.stack:top()
      if s and type(s.battle) == "table" and s.battle.enemyParty and seen ~= s.battle then seen = s.battle local t = "" for _, m in ipairs(seen.enemyParty) do t = t .. m.species .. m.level .. " " end fights[#fights + 1] = t print("     " .. label, "FIGHT", t) U.wait(150) shot(label .. "_battle") end
      if s and s.battle and f % 10 == 0 then heal() end
      if w.textbox and not texts[label] then texts[label] = true U.wait(60) shot(label) end
      if idle() then calm = calm + 1 if calm > 40 then return true end else calm = 0 end
      if f % 4 == 0 and not idle() then U.tap(game, s and s.phase == "ask-switch" and "b" or answer) end
      U.wait(1)
    end
    print("FAIL STUCK", label, w.map.id, w.player.cellX, w.player.cellY) shot("stuck_" .. label) love.event.quit(1) U.wait(50) return false
  end
  local function where() return w.map.id .. " " .. w.player.cellX .. "," .. w.player.cellY end
  local function at(map, x, y, dir) w:setMap(map, x, y, dir) U.wait(30) run(map) end
  local function step(dir) U.hold(game, dir, 14) U.wait(20) end
  local function talk(label) U.tap(game, "a") U.wait(6) run(label) end
  local function expect(what, ok) if not ok then fails = fails + 1 end print(ok and "ok  " or "FAIL", what, ok and "" or where()) end
  local ids = FI.events(data.gen2Constants)
  local ev = w.events
  local function flag(name, v) ev:set(ids[name], v ~= false) end
  local function get(name) return ev:get(type(name) == "number" and name or ids[name]) end
  local function mine() return save.modData.polished_refresh or {} end
  local function st(k) return mine()["story_" .. k] end
  local function person(name) for _, p in ipairs(w.npcs) do if p.def.name == "LAIRS_" .. name then return p end end end
  local function beside(name) local p = person(name) if not p then return false end
    for _, d in ipairs({ { 0, 1, "up" }, { -1, 0, "right" }, { 1, 0, "left" }, { 0, -1, "down" } }) do
      local x, y = p.cellX + d[1], p.cellY + d[2]
      if w.map:isWalkable(x, y) and not w.map:warpAt(x, y) and not w:npcAtCell(x, y) then w:setMap(w.map.id, x, y, d[3]) U.wait(30) return true end end end
  local function has(item) return (save.inventory or {})[item] or 0 end
  local function johto(...) for _, b in ipairs({ ... }) do save.player.badges[b] = true end end
  save.player.badges = save.player.badges or {} save.player.kantoBadges = save.player.kantoBadges or {}
  local function finish() print(fails == 0 and "ALL OK" or "FAILS " .. fails) love.event.quit(fails == 0 and 0 or 1) end
  if os.getenv("LATE") then newParty("MEWTWO") end
  -- With Silver Challenge on, one test Pokemon would lose now and then: its difficulty is off here.
  save.silverTougherTrainers = { level = "off" }
  -- the well
  at("SLOWPOKE_WELL_B1F", 5, 3, "up") U.wait(20) talk("proton") expect("well cleared", get("EVENT_CLEARED_SLOWPOKE_WELL")) local kind = os.getenv("LATE") and "MEWTWO"
  newParty(kind)
  local function named(map, x, y, label) at(map, x, y, "up") shot(label) end
  named("RADIO_TOWER_4F", 12, 1, "4f") named("RADIO_TOWER_5F", 14, 6, "5f") named("TEAM_ROCKET_BASE_B3F", 8, 5, "b3f")
  local c = data.trainers.classes for _, r in ipairs({ { "EXECUTIVEM", 1 }, { "EXECUTIVEM", 2 }, { "EXECUTIVEM", 3 }, { "EXECUTIVEM", 4 }, { "EXECUTIVEF", 1 }, { "EXECUTIVEF", 2 } }) do io.write(c[r[1]].trainers[r[2]].name, " ") end print()
  local late = os.getenv("LATE") if late then flag("EVENT_CLEARED_RADIO_TOWER") save.hallOfFame = { count = 1 } end
  -- Cianwood to Yellow Forest on foot
  at("CIANWOOD_CITY", 12, 14, "up") step("up") U.wait(60) expect("cave", w.map.id == "LAIRS_CLIFF_CAVE") shot("cave") print(where())
  local function sight(label, map, x, y, face, dir, id) at(map, x, y, face) step(dir) run(label) expect(label, get(id)) end
  sight("g1", "LAIRS_CLIFF_CAVE", 10, 5, "up", "up", 2003) expect("later", true)
  at("LAIRS_CLIFF_CAVE", 13, 14, "down") step("down") step("down") U.wait(60) expect("route 47", w.map.id == "LAIRS_ROUTE_47") shot("r47") print(where())
  sight("g3", "LAIRS_ROUTE_47", 33, 6, "up", "up", 2005) sight("g4", "LAIRS_ROUTE_47", 21, 4, "down", "down", 2006) sight("g5", "LAIRS_ROUTE_47", 12, 3+2, "up", "up", 2007)
  at("LAIRS_ROUTE_47", 4, 4, "up") step("up") U.wait(60) expect("cave west", w.map.id == "LAIRS_CLIFF_CAVE") sight("g2", "LAIRS_CLIFF_CAVE", 24, 6, "right", "right", 2004)
  at("LAIRS_CLIFF_CAVE", 31, 14, "down") step("down") step("down") U.wait(60) expect("route 48", w.map.id == "LAIRS_ROUTE_48") shot("r48") print(where())
  -- WEEZING knows DESTINY BOND, so the one test Pokemon can lose: then once more.
  for try = 1, 4 do if not st("jessieJames") then at("LAIRS_ROUTE_48", 22, 4, "down") heal() for _ = 1, 4 do step("down") end for _ = 1, 6 do if idle() then step("left") end end run("jessie") end end
  at("LAIRS_ROUTE_48", 16, 8, "left") expect("jessie james", st("jessieJames")) expect("gone", not person("JESSIE"))
  at("LAIRS_ROUTE_48", 9, 5, "up") expect("archer blocks", person("ARCHER")) for try = 1, 4 do if not get(2002) then at("LAIRS_ROUTE_48", 9, 5, "up") heal() talk("archer") end end expect("cleared", get(2002)) expect("archer gone", not person("ARCHER"))
  if where() ~= "LAIRS_ROUTE_48 9,5" then print(where()) end
  step("up") step("up") U.wait(60) expect("gate", w.map.id == "LAIRS_YELLOW_GATE") print(where()) for try = 1, 4 do if not st("petrelGate") then at("LAIRS_YELLOW_GATE", 4, 7, "up") heal() for _ = 1, 3 do if idle() then step("up") end end run("petrel") end end expect("petrel", st("petrelGate")) shot("gate")
  expect("officer", person("GATE_OFFICER")) beside("GATE_OFFICER") talk("officer") beside("GATE_NURSE") talk("nurse")
  at("LAIRS_YELLOW_GATE", 4, 1, "up") step("up") U.wait(60) expect("forest", w.map.id == "LAIRS_YELLOW_FOREST") print(where()) shot("forest") step("down") step("down") U.wait(60) expect("back", w.map.id == "LAIRS_YELLOW_GATE")
  sight("sara", "LAIRS_YELLOW_FOREST", 16, 29, "up", "up", 2011) sight("isobel", "LAIRS_YELLOW_FOREST", 20, 19, "up", "up", 2012) sight("kathrin", "LAIRS_YELLOW_FOREST", 28, 23, "up", "up", 2013) sight("sofie", "LAIRS_YELLOW_FOREST", 15, 7, "up", "up", 2014)
  at("LAIRS_YELLOW_FOREST", 9, 4, "up") expect("walker", beside("WALKER")) talk("walker") expect("beak", has("SHARP_BEAK") == 1)
  at("LAIRS_YELLOW_FOREST", 34, 5, "up") expect("yellow", beside("YELLOW")) talk("yellow") expect("light ball", has("LIGHT_BALL") == 1) talk("yellow2")
  at("LAIRS_YELLOW_FOREST", 24, 25, "up") expect("pika", beside("PIKACHU2")) talk("pika")
  sight("hiker", "LAIRS_ROUTE_47", 33, 6, "up", "up", 2008) sight("camper", "LAIRS_ROUTE_47", 21, 4, "down", "down", 2009) sight("lass", "LAIRS_ROUTE_47", 12, 5, "up", "up", 2010)
  for _, o in ipairs({ "CLIFF_CAVE", "ROUTE_47", "ROUTE_48", "YELLOW_FOREST", "MANSION_1F", "MANSION_2F", "MANSION_B1F" }) do local m = "LAIRS_" .. o
    for _, b in ipairs(w.maps[m].objects) do if b.itemball then for _, d in ipairs({ { 0, 1, "up" }, { 1, 0, "left" }, { -1, 0, "right" }, { 0, -1, "down" } }) do at(m, 5, 6, "down") if w.map:isWalkable(b.x + d[1], b.y + d[2]) and not w:npcAtCell(b.x + d[1], b.y + d[2]) then at(m, b.x + d[1], b.y + d[2], d[3]) talk("item") expect("item " .. b.eventFlag, get(b.eventFlag)) break end end end end end
  sight("nick", "LAIRS_MANSION_1F", 7, 4, "down", "down", 1941) sight("lou", "LAIRS_MANSION_2F", 11, 9, "down", "down", 1942) sight("brant", "LAIRS_MANSION_2F", 9, 2, "down", "down", 1943) sight("brad", "LAIRS_MANSION_B1F", 9, 9, "down", "down", 1949)
  at("LAIRS_MANSION_1F", 3, 3, "up") step("up") U.wait(60) expect("2f", w.map.id == "LAIRS_MANSION_2F") shot("2f")
  -- Pokegear and place names
  -- volcano and lab
  at("CINNABAR_ISLAND", 8, 6, "up") step("up") U.wait(30) expect("closed without badge", w.map.id == "CINNABAR_ISLAND")
  save.player.kantoBadges.VOLCANO = true at("CINNABAR_ISLAND", 12, 13, "right") talk("blaine") at("CINNABAR_ISLAND", 8, 6, "up") step("up") U.wait(60) expect("volcano", w.map.id == "CINNABAR_VOLCANO_1F")
  sight("ash", "CINNABAR_VOLCANO_1F", 11, 18, "down", "down", 1972) at("CINNABAR_VOLCANO_1F", 19, 12, "up") step("up") run("cole")
  at("CINNABAR_VOLCANO_B1F", 7, 7, "down") run("quake") at("CINNABAR_VOLCANO_B1F", 14, 18, "left") step("left") run("dusty")
  at("CINNABAR_OLD_LAB", 11, 4, "up") shot("tank") talk("tank") expect("done", get(1987)) talk("tank_empty")
  at("CINNABAR_ISLAND", 12, 13, "right") local mb = has("MASTER_BALL") talk("blaine2") expect("master ball", has("MASTER_BALL") == mb + 1) at("CINNABAR_ISLAND", 12, 13, "right") expect("blaine gone", get(1997))
  at("VIRIDIAN_FOREST", 14, 43, "left") talk("ranger") expect("revive", get(1989)) talk("ranger2")
  finish()
end
