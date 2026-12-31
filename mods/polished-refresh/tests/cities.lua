-- The cities of KANTO: the MUSEUM of PEWTER, SILPH CO. upstairs, the SAFARI ZONE and the cellar under the GAME CORNER.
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
  newParty()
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
  local FM = require("src.world.gen2.FieldMoves")
  local function grid(x0, y0, x1, y1) for y = y0, y1 do local s = "" for x = x0, x1 do s = s .. (w:npcAtCell(x, y) and "N" or w.map:warpAt(x, y) and "W" or w.map:isWalkable(x, y) and "." or "#") end print(s) end end
  local function door(label, map, x, y, inside)
    at(map, x, y + 1, "up") step("up") U.wait(60) expect(label .. " in", w.map.id == inside) shot(label)
    local wp = w.map.def.warps[1] at(inside, wp.x, wp.y - 1, "down") step("down") step("down") U.wait(60) expect(label .. " out", w.map.id == map and w.player.cellY == y + 1) end
  save.silverTougherTrainers = { level = "off" }
  local N = game.mods.exports.polished_refresh.notes local function note(id) for _, x in ipairs(N()) do if x.id == id then assert(#x.title <= 16, x.title) print("     note", x.title, "|", x.text) return x.text end end return nil end
  local seen, clash = {}, 0 for id, d in pairs(w.maps) do if type(d) == "table" and d.group and d.map then local k = d.group * 1000 + d.map if seen[k] then clash = clash + 1 print("CLASH", id, seen[k]) end seen[k] = id end end
  expect("every map has its own number", clash == 0)
  -- every move and species of the new teams exists
  local bad = 0 for _, class in pairs(data.gen2Trainers.classes) do for _, t in pairs(class.trainers or {}) do if type(t) == "table" and type(t.id) == "string" and (t.id:find("^LAIRS_") or t.id:find("^SILVER_ROAD_")) then
    for _, m in ipairs(t.party) do if not data.pokemon[m.species] then bad = bad + 1 print("BAD species", m.species) end for _, mv in ipairs(m.moves or {}) do if not data.moves[mv] then bad = bad + 1 print("BAD move", mv, t.name) end end end end end end
  expect("teams are made of real POKéMON and moves", bad == 0)
  local function shopOf(label, list)
    save.money = 99999 local before = table.concat(w.marts.lists[1], ",")
    U.tap(game, "a") U.wait(30) for f = 1, 400 do local top = game.stack:top() if top and top.entries then break end if f % 8 == 0 then U.tap(game, "a") end U.wait(2) end
    local top = game.stack:top() expect(label .. " open", top and top.entries ~= nil) if top and top.entries then local t = "" for _, e in ipairs(top.entries) do t = t .. e.id .. ":" .. tostring(e.price) .. " " end print("     stock", t) expect(label .. " stock", t:find(list)) end
    U.wait(30) shot(label) for f = 1, 200 do if idle() then break end if f % 6 == 0 then U.tap(game, "b") end U.wait(2) end run(label .. "_close")
    expect("mart list is the game's again", table.concat(w.marts.lists[1], ",") == before)
  end

  -- PEWTER: the door, both floors, the machine
  local M1, M2 = "LAIRS_PEWTER_MUSEUM_1F", "LAIRS_PEWTER_MUSEUM_2F"
  at("PEWTER_CITY", 12, 9, "up") shot("pewter") at("PEWTER_CITY", 15, 10, "up") talk("pewter_sign")
  at("PEWTER_CITY", 12, 8, "up") step("up") U.wait(60) expect("museum door", w.map.id == M1) print(where()) shot("museum_1f")
  step("down") step("down") U.wait(60) expect("and out in front of it", where() == "PEWTER_CITY 12,8") print(where())
  at(M1, 17, 1, "up") step("up") U.wait(60) expect("upstairs", w.map.id == M2) print(where()) shot("museum_2f")
  at(M2, 18, 2, "right") step("right") U.wait(60) expect("and down again", w.map.id == M1) print(where())
  at(M1, 2, 2, "up") talk("kabutops") at(M2, 12, 2, "up") talk("moon_stone_sign")
  at(M1, 4, 4, "up") expect("DR.FLINT", beside("DR_FLINT")) talk("flint") expect("met him", st("metFlint"))
  mine().story_fossilAMBER = true newParty() beside("DR_FLINT") talk("flint_amber") expect("AERODACTYL from the museum", #save.party == 2 and save.party[2].species == "AERODACTYL" and not st("fossilAMBER")) shot("flint_after") newParty()
  at(M2, 14, 4, "up") expect("keeper of the stone", beside("STONE_KEEPER")) talk("stone") expect("MOON STONE", has("MOON_STONE") == 1 and st("museumStone")) talk("stone_again") expect("only one", has("MOON_STONE") == 1)

  -- SILPH CO.
  local S2, S3 = "LAIRS_SILPH_2F", "LAIRS_SILPH_3F"
  at("SILPH_CO_1F", 12, 3, "up") shot("silph_1f") grid(0, 0, 15, 7)
  local guard for _, p in ipairs(w.npcs) do if p.def.sprite == "SPRITE_OFFICER" then guard = p end end
  expect("the guard stands beside the stairs", guard and guard.cellX == 12 and guard.cellY == 1)
  at("SILPH_CO_1F", 12, 2, "up") talk("guard") expect("UP-GRADE from the guard", has("UP_GRADE") == 1 and get("EVENT_GOT_UP_GRADE")) talk("guard_again") expect("only one", has("UP_GRADE") == 1)
  at("SILPH_CO_1F", 13, 1, "up") step("up") U.wait(60) expect("second floor", w.map.id == S2) print(where()) shot("silph_2f")
  at(S2, 14, 2, "right") step("right") U.wait(60) expect("down to the lobby", w.map.id == "SILPH_CO_1F") print(where())
  at(S2, 13, 1, "up") step("up") U.wait(60) expect("third floor", w.map.id == S3) print(where()) shot("silph_3f")
  at(S3, 14, 2, "right") step("right") U.wait(60) expect("down to the second", w.map.id == S2) print(where())
  at(S3, 4, 4, "up") grid(0, 0, 15, 9) shopOf("silph_shop", "UP_GRADE")
  at(S3, 11, 6, "right") talk("tester") expect("SCOPE LENS", has("SCOPE_LENS") == 1 and st("silphGift")) talk("tester_again") expect("only one", has("SCOPE_LENS") == 1)
  expect("no cellar note yet", not note("hideout"))
  at(S3, 8, 7, "down") talk("rumor") expect("heard of the cellar", st("heardHideout")) expect("cellar note", note("hideout") and note("hideout"):find("poster"))

  -- the SAFARI ZONE
  local G, H = "SAFARI_ZONE_FUCHSIA_GATE_BETA", "LAIRS_SAFARI_HUB"
  at("FUCHSIA_CITY", 18, 5, "up") shot("fuchsia") at("FUCHSIA_CITY", 17, 6, "up") talk("fuchsia_sign")
  at("FUCHSIA_CITY", 18, 4, "up") step("up") U.wait(60) expect("the gate opens", w.map.id == G) print(where()) shot("gate") grid(0, 0, 9, 7)
  expect("no warden note yet", not note("warden"))
  at(G, 2, 4, "left") talk("officer") expect("officer talks across the counter", st("heardWarden")) expect("warden note", note("warden") and note("warden"):find("western"))
  at(G, 4, 1, "up") step("up") U.wait(60) expect("into the zone", w.map.id == H) print(where()) shot("hub")
  step("down") U.wait(60) expect("and back into the gate", w.map.id == G) print(where())
  at(G, 4, 6, "down") step("down") step("down") U.wait(60) expect("and out to FUCHSIA", where() == "FUCHSIA_CITY 18,4") print(where())
  at("SAFARI_ZONE_WARDENS_HOME", 3, 4, "left") talk("granddaughter") at("FUCHSIA_CITY", 16, 15, "up") for _, o in ipairs(w.npcs) do if o.def.sprite == "SPRITE_TEACHER" then w:setMap("FUCHSIA_CITY", o.cellX, o.cellY + 1, "up") U.wait(20) end end talk("teacher")
  at(H, 10, 1, "up") step("up") step("up") step("up") expect("north", w.map.id == "LAIRS_SAFARI_NORTH" and w.player.cellX == 10) print(where()) shot("north")
  step("down") step("down") step("down") expect("and back", w.map.id == H)
  at(H, 22, 9, "right") step("right") step("right") step("right") expect("east", w.map.id == "LAIRS_SAFARI_EAST" and w.player.cellY == 9) print(where()) shot("east")
  step("left") step("left") step("left") expect("and back", w.map.id == H)
  at(H, 1, 10, "left") step("left") step("left") step("left") expect("west", w.map.id == "LAIRS_SAFARI_WEST" and w.player.cellY == 10) print(where()) shot("west")
  step("right") step("right") step("right") expect("and back", w.map.id == H)
  at(H, 13, 12, "up") talk("rest_sign") at(H, 13, 18, "up") talk("zone_sign")
  door("rest house", H, 9, 11, "LAIRS_SAFARI_REST")
  at("LAIRS_SAFARI_REST", 3, 5, "up") grid(0, 0, 7, 7) save.party[1].hp = 1 expect("keeper", beside("REST_KEEPER")) talk("rest") expect("rested", save.party[1].hp == save.party[1].maxHp) shot("rest")
  print("     landmark", w:currentLandmarkId(), w.map.def.landmark) expect("landmark", w.map.def.landmark == 140) expect("KANTO side", w:region() == "kanto")
  local enc = data.gen2Encounters or {} print("     wild", w.map.id)
  door("secret house", "LAIRS_SAFARI_WEST", 3, 3, "LAIRS_SAFARI_SECRET")
  at("LAIRS_SAFARI_SECRET", 4, 5, "up") grid(0, 0, 9, 7) expect("WARDEN", beside("WARDEN")) shot("warden") fights = {} talk("warden") expect("battle with the WARDEN", #fights == 1 and fights[1]:find("DRAGONAIR50"))
  expect("beaten, with a prize", st("wardenBeaten") and has("KINGS_ROCK") == 1) expect("warden note gone", not note("warden"))
  fights = {} talk("warden_again") expect("he battles again", #fights == 1) expect("but one prize", has("KINGS_ROCK") == 1)
  -- trainers of the zone
  for _, t in ipairs({ { H, 14, 13, "right", "ROLAND" }, { "LAIRS_SAFARI_NORTH", 12, 7, "left", "ALBAN" }, { "LAIRS_SAFARI_EAST", 12, 10, "up", "FELIX" }, { "LAIRS_SAFARI_WEST", 13, 9, "left", "IGOR" } }) do
    fights = {} at(t[1], t[2], t[3], t[4]) run(t[5], 3000) expect("trainer " .. t[5], #fights == 1) end

  -- the cellar
  local B = { "LAIRS_HIDEOUT_B1F", "LAIRS_HIDEOUT_B2F", "LAIRS_HIDEOUT_B3F", "LAIRS_HIDEOUT_B4F" }
  local C = "CELADON_GAME_CORNER"
  at(C, 9, 1, "up") shot("poster") answer = "b" talk("poster_no") expect("no: stay", w.map.id == C and not st("liftFound")) answer = "a"
  talk("poster_yes") U.wait(120) run("poster_after") expect("behind the poster", w.map.id == B[1] and st("liftFound")) print(where()) shot("b1f")
  at(B[1], 4, 2, "left") step("left") U.wait(60) expect("stairs up to the GAME CORNER", where() == C .. " 9,1") print(where())
  at(C, 9, 2, "up") step("up") expect("the spot in front of the poster doesn't take you away", w.map.id == C)
  -- trainers on the way down are beaten by walking past; here each floor's stairs are tried
  for _, f in ipairs({ 2130 + 12, 2130 + 13, 2130 + 14, 2130 + 15, 2130 + 16, 2130 + 17 }) do ev:set(f, true) end
  at(B[1], 16, 12, "right") step("right") U.wait(60) expect("B1F down", w.map.id == B[2]) print(where()) shot("b2f")
  at(B[2], 16, 12, "right") step("right") U.wait(60) expect("B2F up", w.map.id == B[1]) print(where())
  at(B[2], 4, 2, "left") step("left") U.wait(60) expect("B2F down", w.map.id == B[3]) print(where()) shot("b3f")
  at(B[3], 4, 2, "left") step("left") U.wait(60) expect("B3F up", w.map.id == B[2]) print(where())
  at(B[3], 16, 2, "right") step("right") U.wait(60) expect("B3F down", w.map.id == B[4]) print(where()) shot("b4f")
  at(B[4], 16, 2, "right") step("right") U.wait(60) expect("B4F up", w.map.id == B[3]) print(where())
  for _, f in ipairs({ 2130 + 12, 2130 + 13 }) do ev:set(f, false) end
  fights = {} at(B[1], 10, 3, "right") run("OTIS", 3000) expect("trainer OTIS", #fights == 1)
  at(B[4], 9, 8, "up") shot("leaders")
  for i, id in ipairs({ "CANDELA", "SPARK", "BLANCHE" }) do
    at(B[4], 9, 8, "up") expect(id, beside(id)) fights = {} talk(id) expect("battle with " .. id, #fights == 1 and fights[1]:find("65")) expect(id .. " beaten", st("beat" .. id) and st("gift" .. id))
    expect("cellar note " .. i, i == 3 and not note("hideout") or i < 3 and note("hideout") and not note("hideout"):find(id .. "[ ,.]"))
  end
  expect("three gifts", has("CHARCOAL") == 1 and has("MAGNET") == 1 and has("NEVERMELTICE") == 1)
  at(B[4], 9, 8, "up") beside("SPARK") fights = {} talk("spark_again") expect("SPARK battles again", #fights == 1) expect("one MAGNET", has("MAGNET") == 1)
  finish()
end
