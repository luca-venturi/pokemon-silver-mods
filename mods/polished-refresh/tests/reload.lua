-- Saving and loading in the new places, and exporting outside of them.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local G2 = require("src.save_convert.Gen2Save")
local Core = require("src.core.gen2.Save")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45) local data = game.data
  local function npcs() local t = {} for _, p in ipairs(game.world.npcs) do t[#t+1] = tostring(p.def.name or p.def.sprite) end return table.concat(t, " ") end
  game.save.party = { Mon.new(data, "GENGAR", 60, {}) }
  local function export(tag)
    local ok, a, b = pcall(require("src.save_convert.SaveConvert").exportSav, game.save, "silver")
    print("export", tag, ok, type(a) == "string" and #a > 100 and "bytes" or type(a) == "table" and "table" or a, b)
    if ok and a then local ok2, d = pcall(G2.decode, a, "silver", require("src.save_convert.SaveConvert").importSav and data) print("  back", ok2, ok2 and d and d.position and d.position.map or d) end
  end
  for _, m in ipairs { {"LAIRS_SEAFOAM_LAIR",13,12},{"LAIRS_ROCK_TUNNEL_ROOF",13,11},{"LAIRS_SHAMOUTI_ISLAND",10,12},{"LAIRS_FARAWAY_JUNGLE",13,12},{"LAIRS_CERULEAN_LAIR",15,9},{"TIN_TOWER_1F",9,14},{"LAIRS_PAST_LAB",11,13},{"LAIRS_YELLOW_FOREST",22,30},{"LAIRS_ROUTE_48",9,8},{"LAIRS_LYRAS_ROOM",5,4},{"VERMILION_CITY",23,24} } do
    game.world:setMap(m[1], m[2], m[3], "down") U.wait(40)
    print("write", m[1], pcall(game.writeSave, game), game.save.position and game.save.position.map)
    if m[1] == "VERMILION_CITY" then export(m[1]) end
    local s = require("src.core.gen2.Save")
    local loaded = game.save
    game:continueGame(loaded) U.wait(120)
    print("loaded", game.world.map.id, game.world.player and game.world.player.cellX, game.world.player and game.world.player.cellY, npcs()) U.shot(game, S .. "/re_" .. m[1] .. ".png")
  end
  game.save.position.map = "NO_SUCH_MAP" print("gone", pcall(game.continueGame, game, game.save)) U.wait(120) print("lands", game.world.map.id)
  print("OK reload") love.event.quit(0)
end
