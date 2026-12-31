-- Every trainer team on every level, the AI, wild levels, OPTION, save and reload.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local Runtime, Trainers = require("src.mods.Runtime"), require("src.world.gen2.Trainers")
  local Save = require("src.core.gen2.Save")
  local data, world, save = game.data, game.world, game.save
  local function team(class, member)
    local c = data.gen2Trainers.classes[class]
    local entry = Trainers.lookup(data.gen2Trainers, c.index, member or 1)
    return Runtime.call("trainer.party", function(_, _, p) return p end, class, entry.id, Trainers.party(data, entry))
  end
  local function top(class) local n = 0 for _, m in ipairs(team(class)) do n = math.max(n, m.level) end return n end
  local function level(id) save.silverTougherTrainers = id and { level = id } or nil end
  local tops = {}
  for _, id in ipairs({ "off", "hard", "expert" }) do
    level(id)
    world:setMap("ROUTE_42", 20, 10, "down") U.wait(10)
    local count = 0
    for class, c in pairs(data.gen2Trainers.classes) do
      for i = 1, #c.trainers do
        local t = team(class, i)
        assert(#t >= 1 and #t <= 6, class .. i)
        for _, m in ipairs(t) do assert(data.pokemon[m.species] and #m.moves > 0 and m.level <= 100, class .. i) end
        count = count + 1
      end
    end
    world:setMap("LANCES_ROOM", 5, 8, "up") U.wait(10)
    tops[id] = top("CHAMPION")
    print(id, "teams fine", count, "Lance", tops[id])
  end
  assert(tops.off == 50 and tops.hard > tops.off and tops.expert > tops.hard)
  level(nil) assert(top("CHAMPION") == tops.hard, "a save without a choice counts as HARD")
  -- a stronger rematch team wins over the difficulty
  save.hallOfFame = { count = 1, teams = {} } save.sapphireLeaders = { round = 2, done = {}, league = 1, red = 1 }
  assert(top("CHAMPION") == 80 and top("RED") == 90, "rematch teams")
  save.sapphireLeaders, save.hallOfFame.count = nil, 0
  -- Polished Refresh's places next to Cianwood count as early Johto until the League is beaten
  if data.maps and data.maps.LAIRS_YELLOW_FOREST or data.gen2Maps and data.gen2Maps.LAIRS_YELLOW_FOREST or os.getenv("REAL") then
    local ex for _, h in pairs({ Runtime.loader, game.mods, game.modLoader }) do ex = ex or type(h) == "table" and h.exports and h.exports.silver_challenge end
    for _, id in ipairs({ "LAIRS_ROUTE_47", "LAIRS_ROUTE_48", "LAIRS_YELLOW_FOREST" }) do
      save.hallOfFame = { count = 0, teams = {} } world:setMap(id, 5, 5, "down") U.wait(5)
      assert(world.map.id == id and ex.placeOf(world.map) == "early", id)
      require("src.core.gen2.HallOfFame").record(save).entered = true assert(ex.placeOf(world.map) == "late", id)
    end
    print("near Cianwood", ex.raise(28, "early", false, "hard"), ex.raise(60, "late", false, "hard"))
    save.hallOfFame = { count = 0, teams = {} }
  end
  -- its other places in Johto are early at any time; whatever is not known lies in Kanto
  do
    local ex for _, h in pairs({ Runtime.loader, game.mods, game.modLoader }) do ex = ex or type(h) == "table" and h.exports and h.exports.silver_challenge end
    for _, entered in ipairs({ false, true }) do
      save.hallOfFame = { count = 0, teams = {} } if entered then require("src.core.gen2.HallOfFame").record(save).entered = true end
      for at, place in pairs({ [130] = "kanto", [140] = "kanto", [141] = "early", [142] = "early", [143] = "early", [144] = "early", [145] = "early", [146] = "kanto", [250] = "kanto" }) do
        assert(ex.placeOf({ id = "X", def = { landmark = at } }) == place, at)
      end
    end
    local other = (Runtime.loader or game.mods).exports.polished_refresh
    if other then
      local was = other.difficultyPlaces
      other.difficultyPlaces = { [250] = "late", [251] = "nonsense" }
      assert(ex.placeOf({ id = "X", def = { landmark = 250 } }) == "late" and ex.placeOf({ id = "X", def = { landmark = 251 } }) == "kanto", "named places")
      other.difficultyPlaces = was print("NAMED FINE")
    end
    save.hallOfFame = { count = 0, teams = {} }
  end
  -- a real battle
  world:setMap("ROUTE_25", 20, 8, "up") U.wait(20)
  local c = data.gen2Trainers.classes.COOLTRAINERM
  world:startScriptedBattle(Trainers.lookup(data.gen2Trainers, c.index, 2), nil, function() end) U.wait(300)
  local battle for _, s in ipairs(game.stack.states) do if type(s) == "table" and s.battle then battle = s.battle end end
  assert(battle and battle.enemyParty) while game.stack:top() do game.stack:pop() end U.wait(20)
  -- wild Pokemon
  local function wild(species) return world:rollEncounter("wild", "grass", world:wildTables(), function() return { species = species, level = 40 } end) end
  local rat, mew = wild("RATTATA"), wild("MEW") print("wild", rat.species, rat.level, mew.species, mew.level)
  assert(rat.level > 40 or rat.species ~= "RATTATA", "wild levels")
  assert(mew.level == 40 or mew.species ~= "MEW", "legendaries keep theirs") -- Polished Refresh may put another in its place
  -- OPTION, by keys, then save and reload
  local menu = require("src.ui.gen2.OptionsMenu").new(game, { options = game.options or Save.defaultOptions(), onDone = function() end })
  game.stack:push(menu) U.wait(10)
  local rows = 0 for _, r in ipairs(menu.rows) do if r.label == "DIFFICULTY" then rows = rows + 1 end end
  assert(rows == 1 and menu:row().label == "DIFFICULTY", "one DIFFICULTY row, at the top: " .. rows)
  U.tap(game, "right") U.wait(8) game.stack:pop()
  assert(save.silverTougherTrainers.level == "expert")
  save.party = { require("src.battle.gen2.Mon").new(data, "PIDGEY", 5) }
  assert(game:writeSave()) assert(Save.load(nil, data).silverTougherTrainers.level == "expert", "kept in the save")
  print("OK all") love.event.quit(0)
end
