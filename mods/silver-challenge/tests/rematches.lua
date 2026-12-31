-- A Gym Leader once, then the whole circle twice: rival, League, Red. Each win must
-- count once. AWAKE=no: another mod runs the rematches and ours must sleep.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  local function shot(n) U.wait(1) assert(U.shot(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  love.window.setMode(590, 1278)
  save.party = { Mon.new(data, "MEWTWO", 100, {dvs={attack=15,defense=15,speed=15,special=15}}) }
  save.party[1].moves = { {id="AEROBLAST",pp=40,maxPp=40} }
  local function heal() for _, m in ipairs(save.party) do m.hp = m.maxHp m.status = nil for _, v in ipairs(m.moves) do v.pp = 40 end end end
  w:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(40)
  local FM = require("src.world.gen2.FieldMoves")
  save.player.badges, save.player.kantoBadges = {}, {}
  for _, b in ipairs(FM.JOHTO_BADGES) do save.player.badges[b] = true end for _, b in ipairs(FM.KANTO_BADGES) do save.player.kantoBadges[b] = true end
  for i, n in ipairs(data.gen2Constants.eventFlagOrder) do if n == "EVENT_GOT_TOTODILE_FROM_ELM" then w.events:set(i - 1, true) end end
  local top, team
  local function fight(show) top = nil local k = 0
    local seen for f = 1, 12000 do local s = game.stack:top()
      if s and s.battle and not seen then seen = s.battle top = seen.enemyParty[#seen.enemyParty].level team = "" for _, m in ipairs(seen.enemyParty) do team = team .. m.species .. m.level .. " " end shot("b" .. top) end
      if seen and not s and not w:busy() then break end
      if s and s.battle and f % 10 == 0 then heal() end
      if show and seen and not (s and s.battle) and k < 60 then k = k + 1 if k % 5 == 0 then shot("e" .. (10 + k / 5)) end end
      if f % 4 == 0 then U.tap(game, s and s.phase == "ask-switch" and "b" or "a") end U.wait(1) end
    heal() return seen and seen.outcome, team end
  -- progress of Sapphire Look 1.2 to 1.4 is taken over, then one leader by talking to them
  local mine = require("src.mods.Runtime").loader or game.mods
  local R for _, h in pairs({ mine, game.mods, game.modLoader }) do local e = type(h) == "table" and h.exports and h.exports.silver_challenge if e then R = e.Rematch end end
  print("exports", R ~= nil, R and R.awake()) if R then assert(R.awake() == (os.getenv("AWAKE") ~= "no"), "who runs them") end
  require("src.core.gen2.HallOfFame").record(save).entered = true
  save.sapphireRematch = { FALKNER = 1 } save.sapphireLeaders = nil
  w:setMap("AZALEA_GYM", 1, 1, "down") U.wait(60)
  local npc for _, n in ipairs(w.npcs) do for _, r in ipairs(n.def and w.vm.scripts[n.def.scriptKey or ""] or {}) do if r.op == "loadtrainer" then npc = npc or n end end end
  w:setMap("AZALEA_GYM", npc.cellX, npc.cellY + 1, "up") U.wait(60) tap("a", 90) shot("ask")
  print("BUGSY", fight()) assert(top == 70)
  local p = save.sapphireLeaders assert(p.done.FALKNER and p.done.BUGSY and not p.done.WHITNEY and p.round == 1 and p.league == 0, "counted once")
  for _ = 1, 20 do tap("b", 8) end w:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(40)
  local s = { lyra = 2, -- tests/lyra.lua is about her
    round = 1, league = 1, waiting = true, tell = true, rival = true, done = {} }
  for _, c in ipairs({ "FALKNER","BUGSY","WHITNEY","MORTY","CHUCK","JASMINE","PRYCE","CLAIR","BROCK","MISTY","LT_SURGE","ERIKA","JANINE","SABRINA","BLAINE","BLUE" }) do s.done[c] = true end
  save.sapphireLeaders = s
  require("src.core.gen2.HallOfFame").record(save).entered = true
  for i = 1, 6 do U.wait(9) shot("r" .. i) end
  print("rival", fight(true)) assert(top == 75 and not s.rival)
  if os.getenv("SHORT") then love.event.quit(0) end
  for i = 1, 5 do U.wait(60) shot("u" .. i) tap("a", 40) end for _ = 1, 10 do tap("b", 10) end
  assert(not s.tell, "Lance phoned")
  local ti = data.trainers.classes
  -- A critical hit can end a fight at once. Then start over from Cianwood.
  local function vs(c)
    for _ = 1, 5 do
      w:startScriptedBattle(w:trainerParty(ti[c].index, 1), nil, function() end)
      local out, who = fight()
      if out == "win" then return out, who end
      for _ = 1, 30 do tap("b", 8) end w:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(40)
    end
    error("never beat " .. c)
  end
  print("red before", vs("RED")) for _ = 1, 10 do tap("b", 8) end
  print("league", vs("CHAMPION")) assert(top == 80 and s.red == 1 and s.round == 2)
  for i = 1, 8 do U.wait(60) shot("v" .. i) tap("a", 40) end for _ = 1, 10 do tap("b", 10) end
  print("red", vs("RED")) assert(top == 90)
  -- second round, and losing to the rival once
  for c in pairs(ti) do end
  for _, c in ipairs({ "FALKNER","BUGSY","WHITNEY","MORTY","CHUCK","JASMINE","PRYCE","CLAIR","BROCK","MISTY","LT_SURGE","ERIKA","JANINE","SABRINA","BLAINE","BLUE" }) do s.done[c] = true end
  s.league, s.rival, s.tell = 2, true, true
  local keep = save.party[1].moves save.party[1].hp = 1 save.party[1].moves = { { id = "SPLASH", pp = 40, maxPp = 40 } }
  local h = heal heal = function() end U.wait(30) print("rival wins", fight()) heal = h save.party[1].moves = keep heal()
  for _ = 1, 30 do tap("b", 8) end print("at", w.map.id, s.rival, s.rest) assert(s.rival and s.rest > 100)
  for _ = 1, 5 do if s.rival then s.rest = 0 w:setMap("VIOLET_CITY", 20, 22, "down") U.wait(60) print("rival", fight()) assert(top == 95) for _ = 1, s.rival and 30 or 0 do tap("b", 8) end end end assert(not s.rival)
  U.wait(200) for _ = 1, 20 do tap("a", 20) end for _ = 1, 10 do tap("b", 8) end
  print("league", vs("CHAMPION")) assert(top == 100 and s.red == 2)
  for _ = 1, 20 do tap("a", 20) end for _ = 1, 10 do tap("b", 8) end
  print("red", vs("RED")) assert(team:match("^[%a_]+100 [%a_]+100 [%a_]+100 [%a_]+100 [%a_]+100 [%a_]+100 $"))
  print("OK all") love.event.quit(0)
end
