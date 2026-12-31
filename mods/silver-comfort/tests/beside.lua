-- Next to the mods Silver Comfort replaces, and to Sapphire Look: nothing twice, nothing missing.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local w, save, data, bad = game.world, game.save, game.data, 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function shot(n) U.wait(2) assert(U.still(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function top() return game.stack:top() end
  local function count(items, label) local n = 0 for _, i in ipairs(items or {}) do if tostring(i.label) == label then n = n + 1 end end return n end
  for id, m in pairs(game.mods.mods) do if (id:find("^silver_") or id == "modern_ui_suite" or id == "running_shoes" or id == "tm_hm_names" or id:find("evolution")) then check("loaded " .. id, not m.failed and not m.error, m.error) end end
  save.player.name = "AAA" save.party = { Mon.new(data, "FERALIGATR", 40) } save.player.money = 50000 save.repelSteps = 5000
  w:setMap("ROUTE_29", 56, 9, "down") U.wait(60)
  for _ = 1, 20 do tap("b", 10) end
  -- one run, not two on top of each other
  local seen = {} game.input.state.b = true
  for _ = 1, 40 do table.insert(game.input.pressQueue, "left") game.input.state.left = true coroutine.yield() if w.player.moving then seen[w.player.stepFrames] = true end end
  shot("run") game.input.state.left, game.input.state.b = false, false U.wait(20)
  check("run once", seen[8] and not seen[4], next(seen))
  for _ = 1, 14 do tap("b", 10) end U.wait(20)
  tap("start", 30) print("T", "top", top() and top().screenId, w:busy()) if not top() then shot("nomenu") end local l = top().list or top() check("one WAIT", count(l.items, "WAIT") == 1) shot("start") game.stack:clear()
  local E = data.gen2Marts.lists[26] local ids, twice = {}, false for _, id in ipairs(E) do twice = twice or ids[id] ids[id] = true end check("50 TMs, none twice", #E == 50 and not twice, #E)
  w:openMart(0, 25, function() end) U.wait(20) shot("mart") tap("a", 20) tap("down") if top().screenId == "Gen2ScriptMenu" then tap("a", 20) end shot("mart-2") tap("a", 20) shot("mart-3") game.stack:clear()
  -- save files
  assert(game:writeSave()) game:showMainMenu() U.wait(20) l = top().list check("one SAVE FILES", count(l.items, "SAVE FILES") == 1) shot("title")
  for _ = 1, 9 do if l.items[l.index].label == "SAVE FILES" then break end tap("down", 5) end tap("a", 20) shot("files") tap("a", 10) shot("files-what") tap("b") tap("b")
  -- shared experience is paid once
  local Battle = require("src.battle.gen2.Battle")
  local party = { Mon.new(data, "FERALIGATR", 40), Mon.new(data, "ONIX", 40) } for _, p in ipairs(party) do p.otId = save.player.id end
  local b = Battle.new({ data = data, party = party, wild = Mon.new(data, "SNORLAX", 40), save = save })
  local x, y = party[1].experience, party[2].experience b.participants = { [1] = true } b:awardExperience(b.enemy)
  x, y = party[1].experience - x, party[2].experience - y check("shared once", y == math.floor(x / 2) and x > 0, x, y)
  local Bag = require("src.inventory.Bag") save.inventory, save.bagOrder = {}, nil check("bag", Bag.add(save, "POTION", 99, data) and Bag.add(save, "POTION", 100, data) and save.inventory.POTION == 199)
  print(bad == 0 and "OK beside" or "FAILED beside " .. bad) love.event.quit(bad == 0 and 0 or 1)
end
