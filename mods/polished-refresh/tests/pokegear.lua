-- The map cursor on the new places.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45) local save, data = game.save, game.data
  save.party = { Mon.new(data, "GENGAR", 60, {}) } save.pokedex = { seen = { ARTICUNO = true, MEWTWO = true }, caught = { ARTICUNO = true, MEWTWO = true } }
  save.flags = save.flags or {} save.flags.HALL_OF_FAME = true save.hallOfFame = { count = 1, teams = {}, entered = true }
  save.engineFlags = save.engineFlags or {}
  for _, f in ipairs({"ENGINE_POKEDEX","ENGINE_POKEGEAR","ENGINE_MAP_CARD"}) do save.engineFlags[require("src.core.gen2.EngineFlags").id(f)] = true end
  local function tap(k) U.tap(game, k) U.wait(12) end
  local function shot(n) U.shot(game, S .. "/" .. n .. ".png") end
  for _, m in ipairs({ {"LAIRS_ROUTE_47",30,5},{"LAIRS_ROUTE_48",9,8},{"LAIRS_YELLOW_FOREST",22,30},{"LAIRS_SHAMOUTI_ISLAND",10,12},{"LAIRS_CERULEAN_LAIR",15,9},{"LAIRS_SAFARI_NORTH",10,10},{"LAIRS_GOLDENROD_HARBOR",28,14},{"LAIRS_MAGNET_TUNNEL",11,30},{"LAIRS_CHERRYGROVE_BAY",14,10},{"LAIRS_RUGGED_SOUTH",16,30},{"LAIRS_SNOWTOP_SUMMIT",16,20},{"LAIRS_SINJOH_RUINS",8,16},{"LAIRS_TOWER_OUTSIDE",9,14},{"LAIRS_TOWER_1F",9,12},{"LAIRS_UNI_1F",14,16},{"LAIRS_FACTORY_1F",12,8} }) do
    game.world:setMap(m[1], m[2], m[3], "down") U.wait(100)
    game:pushStartMenuItem("pokegear") U.wait(40) local t = game.stack:top()
    for _ = 1, 3 do if t:card().id ~= "map" then tap("right") end end
    shot("gear_" .. m[1]) tap("a") local a = t:mapLandmark() tap("up") local b = t:mapLandmark() tap("down") local c = t:mapLandmark()
    print("gear", t:region(), game.world:region(), a and a.id, b and b.id, c and c.id) shot("gear2_" .. m[1])
    game.stack:pop() U.wait(20)
    game:pushStartMenuItem("pokedex") U.wait(40) t = game.stack:top()
    for i, r in ipairs(t.rows) do if r.species == (m[1]:find("SHA") and "ARTICUNO" or "MEWTWO") then t.index = i t:ensureVisible() end end
    tap("a") U.wait(20) tap("right") shot("dex1_" .. m[1]) tap("up") shot("dex_" .. m[1]) while game.stack:top() do game.stack:pop() end U.wait(20)
  end
  print("OK gear") love.event.quit(0)
end
