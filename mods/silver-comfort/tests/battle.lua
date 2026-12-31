-- A whole battle with shared experience, and the page with the switches.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  w:setMap("CHERRYGROVE_CITY", 20, 10, "down") U.wait(40)
  save.party = { Mon.new(data, "FERALIGATR", 60), Mon.new(data, "PIDGEY", 5), Mon.new(data, "ONIX", 9) }
  for _, m in ipairs(save.party) do m.otId = save.player.id end
  save.party[1].moves = { { id = "SURF", pp = 15, maxPp = 15 } }
  local before = save.party[2].level
  local wild = Mon.new(data, "SNORLAX", 20) wild.hp = 1
  local Battle = require("src.battle.gen2.Battle")
  local emit, said = Battle.emit, false
  Battle.emit = function(self, e, ...) if type(e.text) == "string" and e.text:find("rest of the") then said = true end return emit(self, e, ...) end
  local over = false
  w:startBattle({ wild = wild }, function() over = true end)
  for i = 1, 4000 do
    if over then break end
    if i % 14 == 0 then U.tap(game, "a") end
    U.wait(1)
    if i % 60 == 0 and said and i < 2000 then U.still(game, S .. ("/battle-%04d.png"):format(i)) end
  end
  U.wait(60)
  print("T", over and "ok" or "BAD", "battle over")
  print("T", said and "ok" or "BAD", "text seen") print("T", save.party[2].level > before and "ok" or "BAD", "levels", save.party[2].level, save.party[3].level)
  U.wait(20)
  U.tap(game, "start") U.wait(20)
  local l = game.stack:top().list or game.stack:top()
  for _ = 1, 12 do if l.items[l.index].label == "MODS" then break end U.tap(game, "down") U.wait(5) end
  U.tap(game, "a") U.wait(30)
  for i, key in ipairs({ "down", "a", "down", "a", "down", "down", "down" }) do
    U.tap(game, key) U.wait(20) U.still(game, S .. "/mods-" .. i .. ".png")
  end
  print(said and "OK battle" or "FAILED battle") love.event.quit(said and 0 or 1)
end
