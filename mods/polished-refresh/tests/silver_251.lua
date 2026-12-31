-- With Silver 251: an ordinary species keeps 10%, the roamer 5%.
local U = require("tests.drivers.util")
return function(game) U.wait(45)
  local Runtime, data, bad = require("src.mods.Runtime"), game.data, 0
  local E = require("src.battle.gen2.Encounter")
  local b = game.save.modData.polished_refresh or {} game.save.modData.polished_refresh = b
  for _, id in ipairs { "RAIKOU", "ARTICUNO", "MOLTRES", "MEWTWO", "CELEBI" } do b["roams_" .. id] = true end
  local rng = love.math.newRandomGenerator(7) local function r() return rng:random() end
  for _, map in ipairs { "ROUTE_38", "LAIRS_SEAFOAM_1F", "LAIRS_CERULEAN_CAVE_1F", "ILEX_FOREST", "VIRIDIAN_FOREST", "BURNED_TOWER_1F" } do
    local e, n, tot = data.gen2Encounters.grass[map], {}, 20000
    for _ = 1, tot do local x, slot = r() * 100, 1 for i, c in ipairs(E.GRASS_SLOT_CHANCES) do if x < c then slot = i break end end
      local s = e.slots.DAY[slot]
      local enc = Runtime.call("encounter.roll", function() return { species = s.species, level = s.level, slot = slot } end, data.gen2Encounters, { kind = "wild", mapId = map, terrain = "grass", daytime = "DAY", rng = r })
      n[enc.species] = (n[enc.species] or 0) + 1 end
    io.write(map, " ") for k, c in pairs(n) do io.write(k, "=", ("%.1f"):format(c / tot * 100), " ") end print()
  end
  love.event.quit(0) end
