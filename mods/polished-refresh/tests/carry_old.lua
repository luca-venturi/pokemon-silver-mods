-- Step 1, with the old mods New Places 1.0 and Legendary Lairs on: makes a save in the middle of both stories. OLD14=1 for Lairs 1.4.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
return function(game)
  U.wait(45) local w, e = game.world, game.world.events
  game.save.party = { Mon.new(game.data, "GENGAR", 60, {}) }
  game.save.player.kantoBadges = { EARTH = true }
  game.save.pokedex.caught.ARTICUNO = true
  e:set(1984, true) e:set(1985, true) e:set(1960, true)
  local md = game.save.modData
  if os.getenv("OLD14") then
    md.silver_legends_10 = { roams_MOLTRES = true, event_MEWTWO_phase = 1, event_RAIKOU_open = true }
    w:setMap("OLIVINE_LIGHTHOUSE_6F", 19, 5, "down")
  else
    md.silver_legends_10 = { roams_MOLTRES = true, story_metLawrence = true, story_gsBall = 2, story_gsDay = 9, story_seaMap = true, story_orangeTicket = true }
    w:setMap("LAIRS_SHAMOUTI_ISLAND", 10, 12, "down")
  end
  U.wait(60) print("saved", w.map.id, w.player.cellX, w.player.cellY, pcall(game.writeSave, game))
  love.event.quit(0)
end
