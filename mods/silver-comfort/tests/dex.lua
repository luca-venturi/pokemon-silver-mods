-- The Pokedex keeps its place, also in Modern UI Suite's shiny list (needs "suite").
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local Unown = require("src.core.gen2.Unown")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data = game.save, game.data
  local function tap(k, n) U.tap(game, k) U.wait(n or 8) end
  local function shot(n) U.wait(1) U.shot(game, S .. "/" .. n .. ".png") end
  save.pokedex = { seen = {}, caught = {} }
  for id in pairs(data.gen2Pokedex.entries) do save.pokedex.seen[id] = true save.pokedex.caught[id] = true end
  local g, z = Mon.new(data, "GYARADOS", 30), Mon.new(data, "ZUBAT", 9) 
  for _, m in ipairs({g, z}) do m.shiny = true m.dvs = { attack = 14, defense = 10, speed = 10, special = 10 } end
  local u = Mon.new(data, "UNOWN", 5) u.unownLetter = nil u.dvs = Unown.dvsForLetter(7)
  save.party = { Mon.new(data, "FERALIGATR", 65), g, z, u } save.boxes = save.boxes or {}
  local box = {} for i, l in ipairs({7, 2, 19}) do box[i] = Mon.new(data, "UNOWN", 5) box[i].unownLetter = nil box[i].dvs = Unown.dvsForLetter(l) end save.unownDex = {}

  local function here() local t = game.stack:top() return t.rows[t.index] and t.rows[t.index].species, t.modernDexShinyOnly, #t.rows end
  local function clear() for _ = 1, 9 do if not game.stack:top() then break end tap("b", 12) end end
  local function open() clear() game:pushStartMenuItem("pokedex") U.wait(30) return game.stack:top() end
  local t = open() for i = 1, 30 do tap("down", 3) end
  local at = here() print("start", here()) tap("right") print("shiny", here()) tap("down") local s = here() print("shiny2", here())
  tap("left") print("back", here(), here() == at and "OK" or "BAD") tap("right") print("shiny again", here(), here() == s and "OK" or "BAD") shot("m1")
  t = open() print("reopened", here(), here() == at and "OK" or "BAD") tap("down") tap("down") local at2 = here() tap("left") print("sh", here()) tap("a", 20) tap("b")
  if game.stack:top() then tap("left") print("back2", here(), here() == at2 and "OK" or "BAD") end
  t = open() print("two letters", #t:optionRows() == 3 and #save.unownDex == 1 and "OK" or "BAD") save.boxes[1] = box
  t = open() print("three", #t:optionRows() == 4 and #save.unownDex == 3 and "OK" or "BAD") print(t.view, t.modernPokedexUI) tap("start") shot("m2") tap("up") shot("m3") tap("a") print("view", t.view, #t:unownDex()) shot("m4")
  love.event.quit(0)
end
