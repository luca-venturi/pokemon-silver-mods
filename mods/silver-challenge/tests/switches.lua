-- Every switch off: the game must be as it was. An older mod's stored choices become the first ones here.
-- CASE=off: ours stored as off. CASE=was: Tougher Trainers and the rematches were off in the earlier mods.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local Runtime, Trainers = require("src.mods.Runtime"), require("src.world.gen2.Trainers")
  local data, world, save = game.data, game.world, game.save
  save.party = { require("src.battle.gen2.Mon").new(data, "PIDGEY", 5) }
  save.hallOfFame = { count = 1, teams = {} } save.sapphireLeaders = { round = 2, done = {}, league = 1, red = 1 }
  local c = data.gen2Trainers.classes.CHAMPION
  local entry = Trainers.lookup(data.gen2Trainers, c.index, 1)
  world:setMap("LANCES_ROOM", 5, 8, "up") U.wait(10)
  local top = 0
  for _, m in ipairs(Runtime.call("trainer.party", function(_, _, p) return p end, "CHAMPION", entry.id, Trainers.party(data, entry))) do top = math.max(top, m.level) end
  assert(top == 50, "Lance " .. top)
  world:setMap("ROUTE_25", 20, 8, "up") U.wait(10)
  assert(world:rollEncounter("wild", "grass", world:wildTables(), function() return { species = "RATTATA", level = 40 } end).level == 40, "wild")
  local menu = require("src.ui.gen2.OptionsMenu").new(game, { options = game.options, onDone = function() end })
  for _, r in ipairs(menu.rows) do assert(r.label ~= "DIFFICULTY", "row") end
  assert(game:writeSave()) game:showMainMenu() U.wait(20)
  local row for _, i in ipairs(game.stack:top().list.items) do row = row or i.value == "new_game_plus" end
  assert((row or false) == (os.getenv("CASE") == "was"), "title row")
  print("OK all") love.event.quit(0)
end
