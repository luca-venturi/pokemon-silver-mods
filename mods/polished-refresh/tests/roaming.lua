-- How often each legendary roams, the spots older versions had, the Clear Bell and Pewter.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local World = require("src.world.gen2.World")
return function(game)
  U.wait(45) local save, data, w = game.save, game.data, game.world
  save.party = { Mon.new(data, "GENGAR", 100, {}) }
  local bucket = game.mods.modSave.polished_refresh or {} game.mods.modSave.polished_refresh = bucket
  save.pokedex = save.pokedex or { seen = {}, caught = {} }
  local AR = { RAIKOU = "ROUTE_38", ENTEI = "ROUTE_36", SUICUNE = "ROUTE_42", ARTICUNO = "LAIRS_SEAFOAM_1F LAIRS_SEAFOAM_LAIR ICE_PATH_1F", ZAPDOS = "LAIRS_ROCK_TUNNEL_2F ROUTE_9 ROUTE_10_NORTH", MOLTRES = "LAIRS_VOLCANO_1F LAIRS_VOLCANO_LAIR BURNED_TOWER_1F",
    LUGIA = "WHIRL_ISLAND_NW WHIRL_ISLAND_NE WHIRL_ISLAND_SW WHIRL_ISLAND_SE WHIRL_ISLAND_CAVE WHIRL_ISLAND_B1F WHIRL_ISLAND_B2F ROUTE_41", HO_OH = "TIN_TOWER_2F TIN_TOWER_3F TIN_TOWER_4F TIN_TOWER_5F TIN_TOWER_6F TIN_TOWER_7F TIN_TOWER_8F TIN_TOWER_9F",
    MEWTWO = "LAIRS_CERULEAN_CAVE_1F LAIRS_CERULEAN_CAVE_2F LAIRS_CERULEAN_LAIR SILVER_CAVE_ROOM_1 ROUTE_28", MEW = "LAIRS_FARAWAY_JUNGLE ROUTE_6 ROUTE_11", CELEBI = "ILEX_FOREST" }
  local E = require("src.battle.gen2.Encounter")
  local Runtime = require("src.mods.Runtime")
  local rng = love.math.newRandomGenerator(5)
  for sp, list in pairs(AR) do for map in list:gmatch("%S+") do
    local out = {}
    for _, on in ipairs { false, true } do bucket["roams_" .. sp] = on or nil
      local hit, tot = 0, 0
      for _, terrain in ipairs { "grass", "water" } do
        local e = data.gen2Encounters[terrain][map]
        if e then for _ = 1, 3000 do
          local slot = terrain == "water" and e.slots[1] or (e.slots.DAY or e.slots)[1]
          local enc = Runtime.call("encounter.roll", function() return { species = slot.species, level = slot.level, slot = 1 } end, data.gen2Encounters, { kind = "wild", mapId = map, terrain = terrain, daytime = "DAY", rng = function() return rng:random() end })
          tot = tot + 1 if enc and enc.species == sp then hit = hit + 1 end end end
      end
      out[#out + 1] = tot > 0 and ("%.1f%%"):format(hit / tot * 100) or "NO TABLE"
    end
    bucket["roams_" .. sp] = nil
    print(sp, map, out[1], out[2])
  end end
  -- old hiding places and the past
  local Ev = game.mods.events or Runtime
  for _, t in ipairs { { "VERMILION_CITY", 36, 17 }, { "ROUTE_21", 15, 3 }, { "CELADON_CITY", 36, 30 }, { "VERMILION_PORT", 17, 9 }, { "OLIVINE_LIGHTHOUSE_6F", 21, 7 }, { "BURNED_TOWER_B1F", 21, 6 }, { "LAKE_OF_RAGE", 26, 15 }, { "GOLDENROD_CITY", 3, 16 }, { "GOLDENROD_CITY", 2, 17 }, { "LAIRS_PAST_LAB", 11, 13 }, { "VERMILION_CITY", 20, 10 } } do
    w:setMap(t[1], t[2], t[3], "down") U.wait(5)
    Runtime.emit("save.loaded", { game = game, save = save }) U.wait(40)
    local f = 0 for _, d in ipairs { { 0, 1 }, { 1, 0 }, { -1, 0 }, { 0, -1 } } do if w.map:isWalkable(w.player.cellX + d[1], w.player.cellY + d[2]) then f = f + 1 end end
    print("RESCUE", t[1], t[2], t[3], "->", w.map.id, w.player.cellX, w.player.cellY, w.map:isWalkable(w.player.cellX, w.player.cellY), "open sides", f)
  end
  -- the director's gift
  w:setMap("RADIO_TOWER_5F", 12, 4, "down") U.wait(10)
  local got = {} local show = w.showText
  function World:showText(b, ...) got[#got + 1] = b return show(self, b, ...) end
  w.queuedScript = data.gen2Scripts["43:6828"] for f = 1, 700 do if f % 4 == 0 then U.tap(game, "a") end U.wait(1) end
  print("DIRECTOR", (table.concat(got, " | "):gsub("%s+", " "))) print("wing in bag", w:hasItem(71))
  got = {} w:setMap("PEWTER_CITY", 12, 12, "down") U.wait(10) w.queuedScript = data.gen2Scripts["4d:585c"] for f = 1, 500 do if f % 4 == 0 then U.tap(game, "a") end U.wait(1) end
  print("PEWTER", (table.concat(got, " | "):gsub("%s+", " "))) print("wing in bag", w:hasItem(178))
  love.event.quit(0)
end
