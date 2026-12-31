-- Celebi's trip with real battles, and losing to a legendary. Use REAL=1.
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
  local function party() save.party = { Mon.new(data, "LUGIA", 100, { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } }), Mon.new(data, "SNORLAX", 100, {}) }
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

  C.CELEBI = true game.mods.modSave.polished_refresh = { story_gsBall = 4, story_metLawrence = true }
  save.party[2] = Mon.new(data, "CELEBI", 30, {})
  at("ILEX_FOREST", 9, 22, "left") talk("past") expect("time travel", st("timeTravel") and w.map.id == "ILEX_FOREST") print(w.map.id, w.player.cellX, w.player.cellY, #w.npcs)
  -- a real loss against a legendary: home, and it roams
  how = "real" save.party = { Mon.new(data, "MAGIKARP", 5, {}) }
  at("LAIRS_CERULEAN_LAIR", 15, 9, "up")
  local heal = save.party[1] local p = here("MEWTWO") U.tap(game, "a") U.tap(game, "a") w.player.cellY = 8 w.player.py = 128 U.wait(4) U.tap(game, "a")
  for f = 1, 6000 do if f % 4 == 0 then U.tap(game, "a") end U.wait(1) if w.map.id ~= "LAIRS_CERULEAN_LAIR" and idle() then break end end
  print("after whiteout", w.map.id, game.mods.modSave.polished_refresh.roams_MEWTWO)
  at("LAIRS_CERULEAN_LAIR", 15, 9, "up") expect("mewtwo away", not here("MEWTWO"))
  love.event.quit(bad)
end
