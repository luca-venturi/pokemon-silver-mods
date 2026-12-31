-- The islands of the ferry: the town of SHAMOUTI, its beaches, tunnel and isles, VALENCIA ISLAND and NAVEL ROCK.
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
  local T = "LAIRS_SHAMOUTI_ISLAND"
  -- With Silver Challenge on, one test Pokemon would lose now and then: its difficulty is off here.
  save.silverTougherTrainers = { level = "off" }
  -- no two maps share a number
  local seen, clash = {}, 0 for id, d in pairs(w.maps) do if type(d) == "table" and d.group and d.map then local k = d.group * 1000 + d.map if seen[k] then clash = clash + 1 print("CLASH", id, seen[k]) end seen[k] = id end end
  expect("every map has its own number", clash == 0)
  -- the town
  at(T, 30, 13, "up") shot("town") at(T, 10, 13, "up") shot("town_old")
  door("hotel", T, 27, 9, "LAIRS_SHAMOUTI_HOTEL") door("center", T, 33, 9, "LAIRS_SHAMOUTI_CENTER")
  door("tourist", T, 27, 15, "LAIRS_SHAMOUTI_TOURIST") door("merchant", T, 33, 17, "LAIRS_SHAMOUTI_MERCHANT")
  at(T, 9, 16, "up") step("up") U.wait(60) expect("ferry gate still there", w.map.id == "LAIRS_FERRY_SHAMOUTI")
  at(T, 8, 4, "up") step("up") U.wait(60) expect("forest still there", w.map.id == "LAIRS_NOISY_FOREST")
  at(T, 31, 10, "up") talk("sign_hotel") at(T, 31, 16, "up") talk("sign_tourist")
  -- side by side
  at(T, 38, 11, "right") step("right") step("right") step("right") expect("east: BEAUTIFUL BEACH", w.map.id == "LAIRS_BEAUTIFUL_BEACH" and w.player.cellY == 11) print(where()) shot("beautiful")
  step("left") step("left") step("left") expect("and back", w.map.id == T) print(where())
  at(T, 1, 10, "left") step("left") step("left") step("left") expect("west: ROCKY BEACH", w.map.id == "LAIRS_ROCKY_BEACH" and w.player.cellY == 10) print(where()) shot("rocky")
  step("right") step("right") step("right") expect("and back", w.map.id == T)
  at(T, 10, 20, "down") w:applyPlayerState(FM.PLAYER_SURF) U.wait(5) step("down") step("down") step("down") expect("south: the coast, surfing", w.map.id == "LAIRS_SHAMOUTI_COAST") print(where()) shot("coast")
  step("up") step("up") step("up") expect("and back", w.map.id == T) w:applyPlayerState(FM.PLAYER_NORMAL)
  at(T, 2, 8, "up") step("up") step("up") expect("no way onto the cliff", where() == T .. " 2,8") print(where())
  -- the hotel, the nurse, the shop
  at("LAIRS_SHAMOUTI_HOTEL", 6, 8, "up") save.party[1].hp = 1 expect("desk", beside("HOTEL_DESK")) shot("hotel_desk") talk("rest") expect("rested", save.party[1].hp == save.party[1].maxHp)
  at(T, 33, 10, "up") step("up") U.wait(60) expect("blackout here", save.blackoutMap == T) local hp = w:healPoint() expect("wake up at the door", hp and hp.map == T and hp.x == 33 and hp.y == 10)
  at("LAIRS_SHAMOUTI_CENTER", 3, 3, "up") grid(0, 0, 9, 7) save.party[1].hp = 1 weak = true U.tap(game, "a") U.wait(6) run("nurse") weak = false expect("nurse heals", save.party[1].hp == save.party[1].maxHp) shot("center")
  print("mart list 1", table.concat(w.marts.lists[1], ","))
  at("LAIRS_SHAMOUTI_MERCHANT", 2, 5, "up") expect("seller", beside("FRUIT_SELLER")) shot("seller")
  save.money = 5000 local before = table.concat(w.marts.lists[1], ",")
  U.tap(game, "a") U.wait(30) for f = 1, 400 do local top = game.stack:top() if top and top.entries then break end if f % 8 == 0 then U.tap(game, "a") end U.wait(2) end
  local top = game.stack:top() expect("shop open", top and top.entries ~= nil) if top and top.entries then local t = "" for _, e in ipairs(top.entries) do t = t .. e.id .. ":" .. tostring(e.price) .. " " end print("     stock", t) expect("fruit", t:find("GOLD_BERRY") and t:find("MYSTERYBERRY")) end
  U.wait(30) shot("shop") for f = 1, 200 do if idle() then break end if f % 6 == 0 then U.tap(game, "b") end U.wait(2) end run("shop_close")
  expect("mart list is the game's again", table.concat(w.marts.lists[1], ",") == before)
  -- stamps
  local N = game.mods.exports.polished_refresh.notes local function note(id) for _, x in ipairs(N()) do if x.id == id then assert(#x.title <= 16, x.title) print("     note", x.title, "|", x.text) return x.text end end return nil end
  expect("no stamp note yet", not note("stamps"))
  at("LAIRS_SHAMOUTI_TOURIST", 4, 5, "up") expect("guide", beside("TOURIST_GUIDE")) talk("guide") expect("card", st("stampCard")) expect("stamp note", note("stamps") and note("stamps"):find("WARM BEACH"))
  at("LAIRS_BEAUTIFUL_BEACH", 4, 11, "right") run("stamp1") expect("stamp 1", st("stampBEAUTIFUL_BEACH"))
  at("LAIRS_ROCKY_BEACH", 20, 10, "left") run("stamp2") expect("stamp 2", st("stampROCKY_BEACH"))
  at("LAIRS_SHAMOUTI_TOURIST", 4, 5, "up") beside("TOURIST_GUIDE") talk("guide_two") expect("no prize yet", not st("stampPrize") and has("LUCKY_EGG") == 0) expect("note names the last", note("stamps"):find("WARM BEACH") and not note("stamps"):find("ROCKY"))
  -- tunnel and beaches
  at("LAIRS_BEAUTIFUL_BEACH", 22, 4, "up") step("up") U.wait(60) expect("tunnel", w.map.id == "LAIRS_SHAMOUTI_TUNNEL") print(where()) shot("tunnel")
  step("down") step("down") U.wait(60) expect("back on the beach", w.map.id == "LAIRS_BEAUTIFUL_BEACH")
  at("LAIRS_SHAMOUTI_TUNNEL", 33, 14, "down") step("down") step("down") U.wait(60) run("stamp3") expect("WARM BEACH", w.map.id == "LAIRS_WARM_BEACH") expect("stamp 3", st("stampWARM_BEACH")) shot("warm")
  at("LAIRS_WARM_BEACH", 6, 4, "up") step("up") U.wait(60) expect("tunnel from the other side", where():find("LAIRS_SHAMOUTI_TUNNEL 33")) print(where())
  at("LAIRS_SHAMOUTI_TOURIST", 4, 5, "up") beside("TOURIST_GUIDE") talk("prize") expect("prize", st("stampPrize") and has("LUCKY_EGG") == 1) expect("stamp note gone", not note("stamps"))
  at("LAIRS_SHAMOUTI_TUNNEL", 16, 6, "up") expect("stone cutter", beside("STONE_CUTTER")) talk("cutter") expect("hard stone", has("HARD_STONE") == 1) talk("cutter2") expect("only once", has("HARD_STONE") == 1)
  local function sight(label, map, x, y, face, dir, id) at(map, x, y, face) step(dir) run(label) expect(label, get(id)) end
  sight("nora", "LAIRS_BEAUTIFUL_BEACH", 11, 12, "left", "left", 2100) sight("tobias", "LAIRS_SHAMOUTI_TUNNEL", 9, 6, "left", "left", 2105)
  sight("olaf", "LAIRS_WARM_BEACH", 12, 10, "up", "up", 2110) sight("goro", "LAIRS_ROCKY_BEACH", 8, 9, "up", "up", 2113)
  at("LAIRS_ROCKY_BEACH", 9, 14, "down") shot("rocky_people") expect("wave counter", beside("WAVE_COUNTER")) talk("counter")
  at("LAIRS_ROCKY_BEACH", 8, 11, "up") shot("rock") local rocks = 0 for _, p in ipairs(w.npcs) do if p.def.sprite == "SPRITE_ROCK" then rocks = rocks + 1 end end expect("four rocks", rocks == 4)
  -- the song
  expect("no song note", not note("song"))
  at("LAIRS_SHRINE_RUINS", 8, 10, "left") beside("SHRINE_ELDER") talk("elder0") expect("elder: nothing yet", not st("songDone"))
  at("LAIRS_WARM_BEACH", 9, 12, "up") expect("Maris", beside("MARIS")) shot("maris") talk("maris") expect("heard the song", st("heardSong")) expect("song note", note("song") and note("song"):find("three"))
  for i, isle in ipairs({ { "FIRE_ISLE", "FIRE", "Fire", 1, 2120 }, { "ICE_ISLE", "ICE", "Ice", 3, 2121 }, { "LIGHTNING_ISLE", "LIGHTNING", "Lightning", 2, 2122 } }) do
    local wp = w.maps.LAIRS_SHAMOUTI_COAST.warps[isle[4]]
    at("LAIRS_SHAMOUTI_COAST", wp.x, wp.y + 1, "up") shot("isle_" .. isle[2]) step("up") U.wait(60) expect("into " .. isle[1], w.map.id == "LAIRS_" .. isle[1]) print(where()) shot("in_" .. isle[2])
    step("down") step("down") U.wait(60) expect("out again", w.map.id == "LAIRS_SHAMOUTI_COAST" and w.player.cellX == wp.x)
    at("LAIRS_" .. isle[1], 2, 2, "down") expect("orb", beside("ORB_" .. isle[2])) shot("orb_" .. isle[2]) talk("orb" .. isle[2]) expect("took it", st("orb" .. isle[3]) and not person("ORB_" .. isle[2]))
    if i == 1 then at("LAIRS_SHRINE_RUINS", 8, 10, "left") beside("SHRINE_ELDER") talk("elder1") expect("one is not enough", not st("songDone")) print("     ", note("song")) end
  end
  expect("note: to the shrine", note("song"):find("shrine"))
  sight("ignaz", "LAIRS_FIRE_ISLE", 11, 13, "up", "up", 2120) at("LAIRS_FIRE_ISLE", 11, 12, "up") shot("keeper")
  at("LAIRS_SHRINE_RUINS", 8, 10, "left") beside("SHRINE_ELDER") talk("song") shot("after_song") expect("the song is whole", st("songDone") and st("tideChart")) expect("song note gone", not note("song")) expect("navel note", note("navel") and note("navel"):find("NAVEL"))
  beside("SHRINE_ELDER") talk("elder_after")
  -- the ferry: say yes to the nth question
  mine().story_orangeTicket = true
  local function sail(label, from, x, y, sailor, nth)
    at(from, x, y, "up") expect("sailor " .. sailor, beside("SAILOR_" .. sailor)) U.tap(game, "a")
    local asked, was = 0, false
    for f = 1, 5000 do
      local q = w.choicebox and true or false
      if q and not was then asked = asked + 1 U.wait(12) if asked == nth then shot(label) end U.tap(game, asked == nth and "a" or "b") U.wait(12) end
      was = q
      if not q and f % 5 == 0 and not idle() then U.tap(game, "a") end
      U.wait(1) if idle() and f > 150 then break end
    end
    U.wait(40) run(label .. "_end") return asked
  end
  mine().story_tideChart = nil
  local n = sail("to_valencia", "LAIRS_FERRY_VERMILION", 4, 4, "VERMILION", 2) expect("sailed to VALENCIA", w.map.id == "LAIRS_VALENCIA_ISLAND") print(where(), n) shot("valencia")
  n = sail("no", "LAIRS_FERRY_VERMILION", 4, 4, "VERMILION", 9) expect("without the chart two stops are offered", n == 2 and w.map.id == "LAIRS_FERRY_VERMILION")
  mine().story_tideChart = true
  -- VALENCIA ISLAND
  local V = "LAIRS_VALENCIA_ISLAND"
  at(V, 14, 14, "up") shot("valencia_town") door("lab", V, 9, 7, "LAIRS_IVYS_LAB") door("house", V, 7, 11, "LAIRS_VALENCIA_HOUSE") at(V, 13, 8, "up") talk("lab_sign")
  at("LAIRS_IVYS_LAB", 4, 5, "up") expect("Ivy", beside("PROF_IVY")) shot("ivy_lab") answer = "a" talk("ivy") expect("Ivy beaten, gift", st("ivyBeaten") and st("ivyGift") and has("LEFTOVERS") == 1)
  expect("Ivy's team", (fights[#fights] or ""):find("GYARADOS56")) talk("ivy2") expect("only once", has("LEFTOVERS") == 1)
  -- NAVEL ROCK
  n = sail("to_navel", V, 11, 19, "VALENCIA", 3) expect("sailed to NAVEL ROCK", w.map.id == "LAIRS_NAVEL_ROCK" and st("sailedNAVEL")) print(where(), n) shot("navel")
  expect("navel note two", note("navel") and note("navel"):find("top"))
  at("LAIRS_NAVEL_ROCK", 10, 10, "up") step("up") U.wait(60) expect("into the rock", w.map.id == "LAIRS_NAVEL_CAVE") print(where()) shot("navel_cave")
  step("down") step("down") U.wait(60) expect("out", w.map.id == "LAIRS_NAVEL_ROCK")
  at("LAIRS_NAVEL_CAVE", 8, 5, "left") shot("ladder") step("left") U.wait(60) expect("peak", w.map.id == "LAIRS_NAVEL_PEAK") print(where()) shot("peak")
  step("down") step("up") step("up") U.wait(60) expect("down again", w.map.id == "LAIRS_NAVEL_CAVE") print(where())
  local function pick(x, y, item) at("LAIRS_NAVEL_CAVE", x, y + 1, "up") talk("pick_" .. item) expect("found " .. item, has(item) == 1) end
  pick(33, 2, "MASTER_BALL") pick(33, 19, "SACRED_ASH")
  at("LAIRS_NAVEL_PEAK", 13, 12, "up") expect("Leaf", beside("LEAF")) shot("leaf") save.party[1].hp = 5 talk("leaf") expect("Leaf beaten", st("leafBeaten")) expect("Leaf's team", (fights[#fights] or ""):find("DRAGONITE78")) expect("navel note gone", not note("navel"))
  talk("leaf_again") expect("she battles again", #fights >= 2 and fights[#fights]:find("VENUSAUR78") and fights[#fights - 1]:find("VENUSAUR78"))
  n = sail("home", "LAIRS_NAVEL_ROCK", 10, 14, "NAVEL", 1) expect("home to VERMILION", w.map.id == "LAIRS_FERRY_VERMILION")
  -- wild
  local E = data.gen2Encounters for _, id in ipairs({ "BEAUTIFUL_BEACH", "SHAMOUTI_TUNNEL", "ICE_ISLE", "VALENCIA_ISLAND", "NAVEL_CAVE" }) do expect("grass " .. id, E.grass["LAIRS_" .. id] ~= nil) end
  expect("water coast", E.water.LAIRS_SHAMOUTI_COAST ~= nil)
  print("class names", data.gen2Trainers.classes.IVY.name, data.gen2Trainers.classes.LEAF.name, data.gen2Trainers.classes.RIVAL1 and data.gen2Trainers.classes.RIVAL1.name, data.gen2Trainers.classes.CAL and data.gen2Trainers.classes.CAL.name)
  finish()
end
