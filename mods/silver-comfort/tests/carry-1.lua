-- First half of the carry-over test: play with the mods Silver Comfort replaces and
-- save two files. Then start carry-2 in the same save folder with Silver Comfort instead.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local Bag = require("src.inventory.Bag")
local Clock = require("src.core.gen2.Clock")
local SaveData = require("src.core.SaveData")
return function(game)
  U.wait(45)
  for _ = 1, 12 do U.tap(game, "b") U.wait(6) end
  local save, data = game.save, game.data
  game.world:setMap("CHERRYGROVE_CITY", 20, 10, "down") U.wait(40)
  save.player.name = "ONE" save.party = { Mon.new(data, "FERALIGATR", 40) }
  save.inventory, save.bagOrder = {}, nil local n = 0
  for id, it in pairs(data.items) do if type(it) == "table" and it.pocket == "ITEM" and n < 40 then n = n + 1 assert(Bag.add(save, id, 1, data)) end end
  assert(Bag.add(save, "ULTRA_BALL", 99, data) and Bag.add(save, "ULTRA_BALL", 500, data))
  save.party[1].silverTmMovesHistory = { "SURF", "ICE_BEAM" }
  save.sapphireDex, save.sapphireShinyDex = "GEODUDE", "GYARADOS"
  Clock.setTime(save, 20, 0) Clock.setWeekday(save, 4) save.rtc.silverWait = true
  assert(game:writeSave())
  local o = SaveData.loadOptions() o.modOptions = o.modOptions or {}
  o.modOptions.running_shoes = { speed = "3", fx = "rainbow", safe = "half", bike = true } SaveData.saveOptions(o)
  local id = SaveData.createSlot("silver") SaveData.setActiveSlot("silver", id)
  save.player.name = "TWO" assert(game:writeSave())
  SaveData.setActiveSlot("silver", SaveData.listSlots("silver")[1].id)
  print("OK carry-1") love.event.quit(0)
end
