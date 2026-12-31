-- Lyra in the rematches: after the rival, once per round, and never in the way.
-- Runs with tests/lyra-stand-in as mod polished_refresh, or with Polished Refresh 1.1 or later (REAL=1).
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  save.player.name = "GOLD"
  save.party = { Mon.new(data, "MEWTWO", 100, { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } }) }
  local strong, weak = { { id = "AEROBLAST", pp = 40, maxPp = 40 } }, { { id = "SPLASH", pp = 40, maxPp = 40 } }
  local lose = false
  local function heal() local m = save.party[1] m.hp = lose and 1 or m.maxHp m.status = nil if m.moves[1].id ~= (lose and "SPLASH" or "AEROBLAST") then m.moves = lose and weak or strong end for _, v in ipairs(m.moves) do v.pp = 40 end end
  for i, n in ipairs(data.gen2Constants.eventFlagOrder) do if n == "EVENT_GOT_TOTODILE_FROM_ELM" then w.events:set(i - 1, true) end end
  require("src.core.gen2.HallOfFame").record(save).entered = true
  -- fights whoever walks up within `limit` frames; nil when nobody does
  local function fight(limit, name)
    heal()
    local seen, team, who
    for f = 1, 15000 do
      local s = game.stack:top()
      if s and s.battle and not seen then
        seen, team = s.battle, {}
        for _, m in ipairs(seen.enemyParty) do team[#team + 1] = m.species .. m.level end
        who = seen.trainer and seen.trainer.classId
        if name then U.wait(1) U.shot(game, S .. "/" .. name .. "-battle.png") end
      elseif s and not seen and name and f % 30 == 0 then U.shot(game, S .. "/" .. name .. "-talk" .. math.floor(f / 30) % 6 .. ".png") end
      if seen and not s and not w:busy() then break end
      if not seen and f > limit and not w:busy() then return nil end
      if s and s.battle and f % 10 == 0 and not lose then heal() end
      if f % 4 == 0 then U.tap(game, s and s.phase == "ask-switch" and "b" or "a") end
      U.wait(1)
    end
    lose = false heal() U.wait(120)
    return seen and seen.outcome, table.concat(team or {}, " "), who
  end
  -- the same, but tries again: a critical hit can end a fight at once
  local function beat(name)
    local out, team, who
    for _ = 1, 5 do
      out, team, who = fight(300, name)
      if out ~= "lose" then break end
      for _ = 1, 30 do tap("b", 8) end save.sapphireLeaders.rest = 0 w:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(5)
    end
    return out, team, who
  end
  local function place(state) save.sapphireLeaders = state w:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(5) return state end

  -- 1. a save that was past the rival before Lyra existed
  local s = place({ round = 1, league = 1, waiting = true, tell = true, done = {} })
  local out, team, who = beat("lyra")
  print("past the rival", out, team, who)
  assert(out == "win" and who ~= "RIVAL2" and team:find("AZUMARILL71") and team:find("TYPHLOSION75") and s.lyra == 1 and s.waiting and s.league == 1)
  for _ = 1, 60 do tap("a", 8) end
  assert(not s.tell, "then Lance phones") assert(fight(300) == nil, "only once per round")

  -- 2. second round: rival, a short break, Lyra; losing to her once
  s = place({ round = 2, league = 2, rival = true, tell = true, lyra = 1, done = {}, called = "FALKNER" })
  out, team, who = beat() print("rival", out, team, who) assert(out == "win" and who == "RIVAL2" and team:find("95") and not s.rival and s.lyra == 1)
  assert(s.rest and s.rest > 10 and s.rest <= 20, "a break: " .. tostring(s.rest)) assert(s.tell, "Lance waits for Lyra") s.rest = 0
  lose = true out, team, who = fight(300) print("lost to Lyra", out, team) assert(out == "lose" and s.lyra == 1 and s.rest > 100)
  for _ = 1, 30 do tap("b", 8) end s.rest = 0 w:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(5)
  out, team, who = beat() print("Lyra again", out, team) assert(out == "win" and team:find("TYPHLOSION95") and s.lyra == 2)

  -- 3. she can't come: Lance phones all the same
  if not os.getenv("REAL") then
    save.testWithoutLyra = true
    s = place({ round = 1, league = 1, waiting = true, tell = true, done = {} })
    assert(fight(600) == nil) for _ = 1, 40 do tap("b", 8) end assert(not s.tell and not s.lyra, "Lance phones")
  end
  print("OK all") love.event.quit(0)
end
