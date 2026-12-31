-- Step 2, with only this mod on and the saves folder kept: the save goes on.
local U = require("tests.drivers.util")
return function(game)
  U.wait(45)
  local bad = 0
  local function expect(what, ok) print(ok and "ok  " or "FAIL", what) if not ok then bad = bad + 1 end end
  local old = require("src.core.gen2.Save").load("silver", game.data)
  expect("save found", old and old.modData and old.modData.silver_legends_10)
  game:continueGame(old) U.wait(120)
  local w, md = game.world, game.save.modData
  print("at", w.map.id, w.player.cellX, w.player.cellY, "walkable", w.map:isWalkable(w.player.cellX, w.player.cellY))
  local mine = md.polished_refresh
  for k, v in pairs(md.silver_legends_10) do expect("kept " .. k, mine and mine[k] == v) end
  expect("what was beaten is kept", w.events:get(1984) and w.events:get(1985) and not w.events:get(1987))
  local roamer = game.mods.exports.polished_refresh.roamer
  expect("Moltres roams", roamer("BURNED_TOWER_1F") == "MOLTRES") expect("others don't", roamer("ROUTE_38") == nil)
  w:setMap("CINNABAR_ISLAND", 8, 6, "up") U.wait(40) U.hold(game, "up", 14) U.wait(80) expect("the old lab is open", w.map.id == "CINNABAR_VOLCANO_1F")
  w:setMap("LAIRS_FERRY_VERMILION", 4, 4, "up") U.wait(30)
  local people = {} for _, p in ipairs(w.npcs) do people[p.def.name or "?"] = true end expect("sailor there", people.LAIRS_SAILOR_VERMILION)
  mine.story_gsBall = 3 pcall(game.writeSave, game)
  local again = require("src.core.gen2.Save").load("silver", game.data) game:continueGame(again) U.wait(60)
  expect("not carried twice", game.save.modData.polished_refresh.story_gsBall == 3)
  game:newGame()
  local fresh = game.save.modData.polished_refresh or {} local n = 0 for k in pairs(fresh) do if k ~= "carried" then n = n + 1 end end
  expect("a new game starts the stories again", n == 0)
  print("bad", bad) love.event.quit(bad)
end
