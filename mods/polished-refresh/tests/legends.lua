-- The whole legendary story. WHO=carried: with some already caught. REAL=1: fights the trainers for real; it can lose.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local World = require("src.world.gen2.World")
local S = os.getenv("POKEPORT_SHOT_DIR")
local MODE = os.getenv("WHO") or "new"
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  local n, bad = 0, 0
  local function shot(name) n = n + 1 U.shot(game, ("%s/%02d_%s.png"):format(S, n, name)) U.wait(1) end
  local function party() save.party = { Mon.new(data, "GENGAR", 100, { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } }), Mon.new(data, "SNORLAX", 100, {}) }
    save.party[1].moves = { { id = "AEROBLAST", pp = 40, maxPp = 40 } } save.party[2].moves = { { id = "SURF", pp = 40, maxPp = 40 } } end
  party() if os.getenv("REAL") then save.party[2] = nil end
  save.pokedex = save.pokedex or { seen = {}, caught = {} }
  local how, fights = "catch", {}
  local real = World.startScriptedBattle
  function World:startScriptedBattle(trainer, wild, done)
    if trainer then
      local t = "" for _, m in ipairs(trainer.party or trainer.mons or {}) do t = t .. (m.species or "?") .. (m.level or "") .. " " end
      print("TRAINER", trainer.className, trainer.name, t)
      if os.getenv("REAL") then return real(self, trainer, wild, done) end
      return done("win")
    end
    local id for k, m in pairs(data.pokemon) do if type(m) == "table" and m.index == wild.species then id = k end end
    fights[id] = wild.level print("WILD", id, wild.level, how)
    if how == "real" then return real(self, trainer, wild, done) end
    if how == "lose" then return done(nil) end
    if how == "catch" then save.pokedex.caught[id] = true if id == "CELEBI" then save.party[#save.party + 1] = Mon.new(data, "CELEBI", 30, {}) end end
    done("win")
  end
  local function idle() return not w:busy() and not game.stack:top() and not w.fade and not w.queuedScript end
  local V = os.getenv("TEXT")
  local function run(label, limit, answer)
    local calm, seen, last = 0, false, nil
    for f = 1, limit or 40000 do
      local s = game.stack:top()
      if s and s.battle and f % 10 == 0 then for _, m in ipairs(save.party) do m.hp = m.maxHp m.status = nil for _, v in ipairs(m.moves) do v.pp = 40 end end end
      if w.textbox and not seen then seen = true U.wait(os.getenv("REAL") and 5 or 40) shot(label) end
      if os.getenv("FILM") and w.textbox and not (s and s.battle) and f % 90 == 0 then shot("film") end
      if idle() then calm = calm + 1 if calm > 30 then return seen end else calm = 0 end
      if f % 4 == 0 and not idle() then local q = s and s.phase == "ask-switch" local z = game.stack.states if z[1] and z[1].battle and z[1].phase == "menu" then z[1].menuIndex = 1 end if #z == 2 and z[1].phase == "submenu" then q = true end U.tap(game, (q or answer == "no" and f % 8 == 0) and "b" or "a") end
      U.wait(1)
    end
    for i, z in ipairs(game.stack.states) do print("state", i, z.name, z.phase, z.battle and "B", z.isMenu) end print("STUCK", label, w.map.id, w.player.cellX, w.player.cellY) shot("stuck") love.event.quit(1) U.wait(50)
  end
  local function at(map, x, y, dir) w:setMap(map, x, y, dir or "down") U.wait(8) end
  local function talk(label, answer) U.tap(game, "a") U.wait(6) return run(label, nil, answer) end
  local function lug() for y=3,9 do local r="" for x=6,12 do r=r..(w.map:isWalkable(x,y) and "." or "#")..(w:npcAt(x,y) and "n" or " ") end print(r) end end
  local function expect(what, ok) if not ok then bad = bad + 1 end print(ok and "ok  " or "FAIL", what, ok and "" or (w.map.id .. " " .. w.player.cellX .. "," .. w.player.cellY)) end
  local function st(k) local b = game.mods.modSave.polished_refresh return b and b["story_" .. k] end
  local function here(id) for _, p in ipairs(w.npcs) do if p.def.name == "LAIRS_" .. id then return p end end end
  local flags = require("src.core.gen2.FlagIds").events(data.gen2Constants)
  local function ev(name, on) w.events:set(assert(flags[name], name), on ~= false) end
  local function by(id, label, answer)
    local p = here(id) if not p then return expect("present " .. id, false) end
    for d, v in pairs({ down = { 0, -1 }, up = { 0, 1 }, right = { -1, 0 }, left = { 1, 0 } }) do
      local x, y = p.cellX + v[1], p.cellY + v[2]
      if w.map:isWalkable(x, y) and not w:npcAt(x, y) and not w.map:warpAt(x, y) then
        w.player.cellX, w.player.cellY = x, y w.player.px, w.player.py = x * 16, y * 16 w.player.facing = d U.wait(4)
        return talk(label or id, answer)
      end
    end
    expect("reach " .. id, false)
  end
  local function hof(c) save.hallOfFame = save.hallOfFame or {} save.hallOfFame.count = c end
  local C = save.pokedex.caught
  -- doors
  local function door(map, x, y, to) at(map, x, y + 1, "up") U.hold(game, "up", 14) U.wait(60) run("door " .. to) expect("door to " .. to, w.map.id == to) shot(to)
    U.hold(game, "down", 14) U.wait(50) if w.map.id ~= map then U.hold(game, "down", 14) U.wait(50) end print("   back:", w.map.id, w.player.cellX, w.player.cellY) end
  door("ROUTE_20", 30, 5, "LAIRS_SEAFOAM_1F") door("CINNABAR_ISLAND", 6, 1, "LAIRS_MANSION_1F") door("CINNABAR_ISLAND", 8, 1, "LAIRS_VOLCANO_1F")
  -- before the bell
  if MODE == "carried" then
    for _, s in ipairs { "ARTICUNO", "ZAPDOS", "RAIKOU", "SUICUNE" } do C[s] = true end
    ev("EVENT_CLEARED_RADIO_TOWER") ev("EVENT_GOT_SILVER_WING") ev("EVENT_TEAM_ROCKET_DISBANDED") ev("EVENT_CLEARED_SLOWPOKE_WELL") ev("EVENT_RESTORED_POWER_TO_KANTO") hof(3)
  end
  save.player.badges = save.player.badges or {} save.player.badges.FOG = true
  if MODE == "new" then
    at("ECRUTEAK_TIN_TOWER_ENTRANCE", 4, 9, "up") U.wait(20) expect("guard there", here("GUARD1")) by("GUARD1")
    at("TIN_TOWER_1F", 9, 14, "up") U.wait(40) expect("tower empty", not here("RAIKOU") and #w.npcs == 0) shot("tower_before")
    at("WHIRL_ISLAND_LUGIA_CHAMBER", 9, 8, "up") expect("no lugia yet", #w.npcs == 0)
    local rows = data.gen2Scripts["43:6828"] print("director", rows[1].op, rows[1].text, rows[2].text)
    ev("EVENT_CLEARED_RADIO_TOWER")
    at("ECRUTEAK_TIN_TOWER_ENTRANCE", 4, 9, "up") expect("guard gone", not here("GUARD1"))
  end
  -- beasts
  how = "roam"
  at("TIN_TOWER_1F", 9, 14, "up") U.wait(6) shot("beasts") run("beasts", 9000)
  if MODE == "new" then
    expect("beasts roam", fights.RAIKOU == 40 and fights.ENTEI == 40 and fights.SUICUNE == 40) shot("sages") by("SAGE2")
    expect("no wing yet", not st("rainbowWing"))
    for _, s in ipairs { "RAIKOU", "ENTEI", "SUICUNE" } do C[s] = true end
    at("TIN_TOWER_1F", 9, 14, "up") by("SAGE2", "sage_league") expect("still no wing", not st("rainbowWing")) hof(1)
    ev("EVENT_CLEARED_SLOWPOKE_WELL") ev("EVENT_RESTORED_POWER_TO_KANTO")
  else expect("only entei", fights.ENTEI and not fights.RAIKOU) by("SAGE2", "sage_one_left") expect("not yet", not st("rainbowWing")) C.ENTEI = true end
  expect("beastsMet", st("beastsMet"))
  at("TIN_TOWER_1F", 9, 14, "up") by("SAGE1", "wing") expect("rainbow wing", st("rainbowWing")) shot("stairs")
  at("TIN_TOWER_1F", 9, 2, "right") U.hold(game, "right", 14) U.wait(50) expect("stairs work", w.map.id == "TIN_TOWER_2F")
  how = "catch" at("TIN_TOWER_ROOF", 9, 8, "up") shot("roof") by("HO_OH") expect("ho-oh 75", fights.HO_OH == 75) expect("ho-oh gone", not here("HO_OH"))
  at("TIN_TOWER_1F", 9, 14, "up") U.wait(6) expect("eusine bye", run("eusine_bye") and st("eusineBye"))
  -- lawrence
  at("VERMILION_CITY", 18, 14, "down") expect("lawrence 1", run("lawrence1") and st("metLawrence"))
  at("ROUTE_10_NORTH", 6, 10, "down") run("lawrence2") expect("lawrence 2", MODE == "carried" or st("lawrenceZapdos"))
  if MODE == "new" then
    how = "roam" at("LAIRS_SEAFOAM_LAIR", 13, 15, "up") shot("articuno") by("ARTICUNO") expect("65 & gone", fights.ARTICUNO == 65 and not here("ARTICUNO"))
    how = "lose" at("LAIRS_ROCK_TUNNEL_ROOF", 13, 11, "up") shot("roof10") by("ZAPDOS") print("after loss", w.map.id)
    C.ARTICUNO, C.ZAPDOS = true, true
  end
  how = "catch" at("LAIRS_VOLCANO_LAIR", 20, 16, "up") shot("moltres") by("MOLTRES") run("lawrence3") expect("lawrence 3", st("lawrenceAngry"))
  at("VERMILION_CITY", 23, 24, "up") U.hold(game, "up", 14) U.wait(60) expect("ferry gate", w.map.id == "LAIRS_FERRY_VERMILION") shot("ferry")
  by("SAILOR_VERMILION", "sail") expect("at shamouti", w.map.id == "LAIRS_FERRY_SHAMOUTI" and st("orangeTicket")) print(w.map.id, w.player.cellX, w.player.cellY)
  at("LAIRS_SHAMOUTI_ISLAND", 9, 17, "up") shot("shamouti") by("SHAMOUTI_KID") by("SHAMOUTI_FISHER")
  at("LAIRS_SHAMOUTI_ISLAND", 8, 4, "up") U.hold(game, "up", 14) U.wait(60) expect("forest", w.map.id == "LAIRS_NOISY_FOREST") shot("noisy")
  at("LAIRS_NOISY_FOREST", 13, 8, "up") U.hold(game, "up", 14) U.wait(60) expect("ruins", w.map.id == "LAIRS_SHRINE_RUINS") shot("ruins")
  by("SHRINE_ELDER") by("SHRINE_LADY") by("RUBBLE1") by("SHRINE_LAWRENCE") expect("silver wing", st("silverWing") and not here("SHRINE_LAWRENCE"))
  at("WHIRL_ISLAND_LUGIA_CHAMBER", 9, 8, "up") run("lugia_call") shot("lugia") at("WHIRL_ISLAND_LUGIA_CHAMBER", 9, 6, "up") talk("lugia_talk") expect("lugia 75", fights.LUGIA == 75)
  at("LAIRS_CERULEAN_LAIR", 15, 9, "up") shot("mewtwo") by("MEWTWO") expect("mewtwo 80", fights.MEWTWO == 80)
  at("LAIRS_MANSION_1F", 6, 10, "up") by("DIARY1") at("LAIRS_MANSION_B1F", 6, 5, "up") shot("mansionB") by("DIARY2") by("SEA_MAP") expect("sea map", st("seaMap") and not here("SEA_MAP"))
  at("LAIRS_FERRY_VERMILION", 4, 4, "up") -- first stop no, second yes
  do local one = here("SAILOR_VERMILION") w.player.facing = "up" at("LAIRS_FERRY_VERMILION", 4, 3, "up") U.tap(game, "a")
    local asked, was = 0, false for f = 1, 3000 do local s = game.stack:top() local q = w.choicebox and true or false if q and not was then asked = asked + 1 U.wait(12) U.tap(game, asked == 1 and "b" or "a") U.wait(12) end was = q
      if not q and f % 5 == 0 and not idle() then U.tap(game, "a") end U.wait(1) if w.map.id == "LAIRS_FARAWAY_ISLAND" and idle() then break end end end
  expect("faraway", w.map.id == "LAIRS_FARAWAY_ISLAND") shot("faraway") by("FARAWAY_LAWRENCE") at("LAIRS_FARAWAY_ISLAND", 9, 12, "down") by("SAILOR_FARAWAY", "sailor3", "no")
  at("LAIRS_FARAWAY_JUNGLE", 13, 12, "up") shot("jungle") for _ = 1, 5 do if not fights.MEW then by("MEW") end end expect("mew 30", fights.MEW == 30)
  -- celebi
  at("GOLDENROD_POKECENTER_1F", 7, 5, "up") U.wait(5) shot("teala") by("TEALA") expect("gs ball", st("gsBall") == 1)
  at("KURTS_HOUSE", 3, 3, "up") talk("kurt1") expect("kurt has it", st("gsBall") == 2) talk("kurt2") expect("still", st("gsBall") == 2)
  local wd = World.weekday function World:weekday(...) return (wd(self, ...) + 1) % 7 end
  at("KURTS_HOUSE", 3, 3, "up") talk("kurt3") expect("kurt ran", st("gsBall") == 2.5) shot("kurt_gone")
  at("AZALEA_TOWN", 9, 6, "down") run("kurt4") expect("ball back", st("gsBall") == 3)
  at("ILEX_FOREST", 9, 22, "left") talk("shrine") expect("celebi 30", fights.CELEBI == 30 and st("gsBall") == 4)
  at("ILEX_FOREST", 9, 22, "left") talk("past") expect("time travel", st("timeTravel") and w.map.id == "ILEX_FOREST") print(w.map.id, w.player.cellX, w.player.cellY, #w.npcs)
  talk("shrine_after")
  print("DONE bad=" .. bad) love.event.quit(bad)
end
