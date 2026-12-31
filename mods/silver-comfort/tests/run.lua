-- Running: speed of a step with every choice, the trails, cut grass, safe grass, trail status.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local mods, w, save = game.mods, game.world, game.save
  mods.modOptions.silver_comfort = mods.modOptions.silver_comfort or {}
  local opt = mods.modOptions.silver_comfort
  local bad = 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function shot(n) assert(U.still(game, S .. "/" .. n .. ".png")) end
  save.party = { Mon.new(game.data, "FERALIGATR", 65) }
  local rate = w.tryWildEncounter
  local function place(map, x, y) w:setMap(map, x, y, "down") U.wait(40) end
  -- Holds a direction, with B or not, until the player has gone n cells.
  local function walk(dir, b, n)
    local p, steps, frames = game.world.player, {}, 0
    game.input.state.b = b or false
    local x, y = p.cellX, p.cellY
    for _ = 1, 900 do
      table.insert(game.input.pressQueue, dir) game.input.state[dir] = true
      coroutine.yield()
      if p.moving then steps[p.stepFrames] = true end
      if math.abs(p.cellX - x) + math.abs(p.cellY - y) >= n then break end
    end
    return steps, function() game.input.state[dir], game.input.state.b = false, false U.wait(1) end
  end
  local function only(t) local n, v = 0 for k in pairs(t) do n, v = n + 1, k end return n == 1 and v or nil, n end
  place("ROUTE_29", 45, 8)
  save.repelSteps = 60000
  local function test(name, dir, b, want)
    local steps, stop = walk(dir, b, 3) stop() U.wait(20)
    local got = only(steps) check(name, got == want, got, "want", want)
  end
  test("walk", "left", false, 16) test("run x2", "right", true, 8)
  for v, f in pairs({ ["1.5"] = 11, ["3"] = 5, ["4"] = 4 }) do opt.run_speed = v test("run x" .. v, v == "3" and "left" or "right", true, f) end
  opt.run_speed = "2" opt.run_auto = true test("auto", "left", false, 8) test("auto with b", "left", true, 16) opt.run_auto = nil
  opt.run_ramp = true local st, stop = walk("right", true, 5) stop() local _, kinds = only(st) check("ramp", kinds >= 3, kinds) opt.run_ramp = nil U.wait(20)
  opt.running = false test("off", "left", true, 16) opt.running = nil
  w.playerState = nil
  -- indoors
  place("CHERRYGROVE_POKECENTER_1F", 5, 5) test("indoors runs", "left", true, 8)
  opt.run_indoors = true place("CHERRYGROVE_POKECENTER_1F", 5, 5) test("walk indoors", "left", true, 16) opt.run_indoors = nil
  -- trails
  for _, fx in ipairs({ "dust", "fire", "bolt", "rainbow" }) do
    opt.run_trail = fx place("ROUTE_29", 56, 9)
    local _, s1 = walk("left", true, 6) shot("trail-" .. fx) s1()
  end
  opt.run_trail = "rainbow" place("ROUTE_29", 54, 9) local _, s2 = walk("left", true, 4) s2() _, s2 = walk("down", true, 3) shot("trail-corner") s2()
  place("ROUTE_41", 26, 33)
  do local m2, wx, wy = game.world.map -- open water, six cells wide
    for y = 8, m2.heightCells - 8 do for x = 8, m2.widthCells - 16 do local all = not wx for i = -1, 7 do all = all and m2:isWaterCell(x + i, y) end if all then wx, wy = x, y end end end
    place("ROUTE_41", wx, wy) end
  opt.run_surf = true _, s2 = walk("right", true, 5) check("surfing", _[8], next(_)) shot("trail-water") s2() opt.run_surf = nil
  opt.run_trail = nil
  -- grass: find a row of it on Route 29
  place("ROUTE_29", 45, 8)
  local map, gx, gy = game.world.map
  for y = 0, map.heightCells - 1 do for x = 2, map.widthCells - 8 do
    local all = true for i = 0, 4 do all = all and map:isGrassCell(x + i, y) end
    if all and not gx then gx, gy = x, y end
  end end
  check("grass found", gx, gx, gy)
  opt.run_cut = true place("ROUTE_29", gx, gy)
  local _, s3 = walk("right", true, 4) s3() U.wait(30)
  map = game.world.map check("cut", not map:isGrassCell(gx + 2, gy) and map:isWalkable(gx + 2, gy)) shot("cut") opt.run_cut = nil
  place("ROUTE_29", gx, gy) check("grown back", game.world.map:isGrassCell(gx + 2, gy))
  -- wild Pokemon
  save.repelSteps = 0
  local E = require("src.battle.gen2.Encounter") local triggers = E.triggers E.triggers = function() return true end
  local started = game.world.startBattle
  local met = 0 game.world.startBattle = function(self, o) met = met + 1 return true end
  local function tries(fast) met = 0 local p = game.world.player
    for _ = 1, 200 do p.cellX, p.cellY = gx, gy game.world.wildCooldown = 0 game.world:tryWildEncounter() end return met end
  local function mode(b) place("ROUTE_29", gx, gy) game.world.startBattle = function() met = met + 1 return true end E.triggers = function() return false end local _, s = walk("right", b, 1) E.triggers = function() return true end local n = tries() s() return n end
  local normal = mode(true) check("grass is dangerous", normal > 100, normal)
  opt.run_safe = "on" check("safe on", mode(true) == 0, met) check("safe, walking", mode(false) > 100, met)
  opt.run_safe = "half" local half = mode(true) check("safe half", half > 50 and half < 150, half) opt.run_safe = nil
  -- trail status in a real battle
  game.world.startBattle = nil
  local want = { fire = "burn", bolt = "paralyze" }
  for _, fx in ipairs({ "fire", "bolt", "rainbow", "dust" }) do
    opt.run_status, opt.run_trail = true, fx
    place("ROUTE_29", gx, gy) game.world.startBattle = nil
    local seen for _, name in ipairs({}) do end
    local un = game.mods.events:on("battle.started", function(ev) if ev.battle.stages then seen = ev.battle end end, -5000)
    local _, s = walk("right", true, 4) s() for _ = 1, 400 do if seen then break end U.wait(1) end un()
    if not seen then check("met " .. fx, false) else
      local e = seen.enemy
      check("status " .. fx, fx == "dust" and seen.stages.enemy.accuracy == -1 or fx == "rainbow" and seen:volatile(e).confuseCount or e.status ~= nil and e.status == want[fx], e.species, e.status) end
    U.wait(fx == "fire" and 420 or 60) if fx == "fire" then shot("status") end
    game.stack:clear() U.wait(30)
  end
  E.triggers = triggers
  print(bad == 0 and "OK run" or "FAILED run " .. bad) love.event.quit(bad == 0 and 0 or 1)
end
