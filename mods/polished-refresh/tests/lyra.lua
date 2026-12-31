-- LYRA from the first morning to her place at the INDIGO PLATEAU.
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
  at("NEW_BARK_TOWN", 13, 7, "down") run("hello") expect("hello", st("lyraHello"))
  at("PLAYERS_NEIGHBORS_HOUSE", 5, 5, "right") talk("dad1") at("PLAYERS_NEIGHBORS_HOUSE", 2, 4, "up") talk("sister")
  at("PLAYERS_NEIGHBORS_HOUSE", 6, 3, "up") step("up") U.wait(60) expect("upstairs", w.map.id == "LAIRS_LYRAS_ROOM") shot("room") step("up") U.wait(60) expect("downstairs " .. where(), w.map.id == "PLAYERS_NEIGHBORS_HOUSE")
  -- the real lab scene
  w:setMap("ELMS_LAB", 4, 11, "up") U.wait(30) run("elm") shot("lab") print(where()) expect("waits", person("LYRA_LAB"))
  w:setMap("ELMS_LAB", 6, 4, "up") U.wait(20) run("x") U.tap(game, "a") run("choose") expect("got one", get("EVENT_GOT_A_POKEMON_FROM_ELM")) expect("first battle", st("lyraFirst")) shot("after_first")
  expect("her ball gone", get("EVENT_CHIKORITA_POKEBALL_IN_ELMS_LAB")) expect("other ball there", not get("EVENT_TOTODILE_POKEBALL_IN_ELMS_LAB"))
  newParty()
  flag("EVENT_GOT_MYSTERY_EGG_FROM_MR_POKEMON") flag("EVENT_COP_IN_ELMS_LAB") at("ELMS_LAB", 4, 6, "up") run("witness") expect("witness", st("lyraWitness"))
  flag("EVENT_GAVE_MYSTERY_EGG_TO_ELM") local b = has("POKE_BALL") at("ROUTE_29", 40, 9, "left") run("balls") expect("balls", has("POKE_BALL") == b + 5)
  johto("ZEPHYR") at("ROUTE_32", 9, 12, "down") run("warning") expect("potions", has("SUPER_POTION") >= 3)
  johto("HIVE") at("ROUTE_34", 12, 19, "up") run("daycare") expect("daycare", st("lyraDayCare"))
  at("OLIVINE_CAFE", 3, 6, "up") expect("cafe", beside("LYRA_CAFE")) talk("cafe") expect("coin", has("AMULET_COIN") == 1)
  johto("PLAIN", "FOG", "STORM", "MINERAL") at("ROUTE_42", 12, 9, "right") run("mortar") expect("mortar", st("lyraMortar"))
  johto("GLACIER", "RISING") weak = true newParty("RATTATA", 3) local money = save.player.money at("NEW_BARK_TOWN", 13, 7, "down") run("goodbye") expect("goodbye although lost", st("lyraGoodbye") and w.map.id == "NEW_BARK_TOWN" and save.party[1].hp > 0) weak = false newParty()
  save.hallOfFame = save.hallOfFame or {} save.hallOfFame.count = 1 at("ELMS_LAB", 4, 7, "up") run("setsout") expect("setsout", st("lyraSetsOut"))
  local stops = { "VIOLET_CITY", "AZALEA_TOWN", "GOLDENROD_CITY", "ECRUTEAK_CITY", "CIANWOOD_CITY", "OLIVINE_CITY", "MAHOGANY_TOWN", "BLACKTHORN_CITY" }
  for i, m in ipairs(stops) do at(m, 5, 5, "down") expect("tour " .. m, beside("LYRA_TOUR" .. i)) talk("tour" .. i) expect("next", st("lyraTour") == i + 1) if i == 3 then at("PLAYERS_NEIGHBORS_HOUSE", 5, 5, "right") talk("dad2") end end
  at("INDIGO_PLATEAU_POKECENTER_1F", 7, 12, "up") expect("league", beside("LYRA_LEAGUE")) talk("champion") expect("champion", st("lyraChampion"))
  local wd = w.weekday local day = 2 function w:weekday() return day end
  at("INDIGO_PLATEAU_POKECENTER_1F", 7, 12, "up") expect("tuesday", beside("LYRA_LEAGUE")) talk("again")
  day = 3 at("INDIGO_PLATEAU_POKECENTER_1F", 7, 12, "up") expect("wednesday off", not person("LYRA_LEAGUE"))
  at("LAIRS_LYRAS_ROOM", 6, 1, "down") expect("home", beside("LYRA_HOME")) talk("home") beside("LYRA_BIRD") talk("bird") at("PLAYERS_NEIGHBORS_HOUSE", 5, 5, "right") talk("dad3")
  local L = game.mods.exports and game.mods.exports.polished_refresh or {} L = L.lyra or {} print("export", L.class, L.member, L.starter and L.starter(), L.ready and L.ready(), data.trainers.classes.LYRA and data.trainers.classes.LYRA.index)
  -- her portrait: four tones and two colours like the game's own trainers, and
  -- a full colour picture of her own beside the Sapphire Look mod
  local look = game.mods.exports and game.mods.exports.silver_sapphire_look
  local path, full = require("src.ui.gen2.BattleState").trainerArt(data, "LYRA")
  print("portrait", path, full, look and "beside Sapphire Look" or "plain")
  if look then expect("LYRA comes in full colour beside Sapphire Look", full and tostring(path):find("lyra_battle_color.png", 1, true))
  else expect("LYRA has the game's four tones", not full and tostring(path):find("lyra_battle.png", 1, true)) end
  expect("LYRA has her two colours", data.gen2Palettes.trainers.LYRA and #data.gen2Palettes.trainers.LYRA == 2)
  expect("the picture is there", pcall(require("src.render.Assets").image, path))
  finish()
end
