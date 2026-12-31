-- The switches (NOOPT=1 with both off, by changing the defaults in a copy) and foreign legendaries.
local U = require("tests.drivers.util")
return function(game)
  U.wait(45) local bad, w = 0, game.world
  local function expect(what, ok) print(ok and "ok  " or "FAIL", what) if not ok then bad = bad + 1 end end
  local function people() local t = {} for _, p in ipairs(w.npcs) do t[p.def.name or p.def.sprite] = true end return t end
  local Runtime = require("src.mods.Runtime") local E = game.data.gen2Encounters
  local function roll(species, map) return Runtime.call("encounter.roll", function() return { species = species, level = 9, slot = 1 } end, E, { kind = "wild", mapId = map, terrain = "grass", daytime = "DAY", rng = math.random }) end
  local on = not os.getenv("NOOPT")
  game.save.modData.polished_refresh = { story_lyraHello = true }
  w:setMap("ELMS_LAB", 4, 7, "up") U.wait(20) expect("Lyra " .. tostring(on), (people().LAIRS_LYRA_LAB or false) == on)
  local names = game.data.trainers.classes.EXECUTIVEM.trainers expect("Executives " .. tostring(on), (names[1].name == "ARCHER") == on)
  w:setMap("LAIRS_ROUTE_48", 9, 8, "up") U.wait(20) expect("Archer " .. tostring(on), (people().LAIRS_ARCHER or false) == on)
  w:setMap("LAIRS_YELLOW_FOREST", 22, 30, "up") U.wait(20) print("in Yellow Forest", w.map.id)
  game.save.player.kantoBadges = { VOLCANO = true }
  w:setMap("CINNABAR_ISLAND", 8, 8, "up") U.wait(20) expect("Blaine is there either way", people().SPRITE_BLAINE)
  w.events:set(28, true)
  w:setMap("LAIRS_SEAFOAM_LAIR", 13, 14, "up") U.wait(20) expect("Articuno " .. tostring(on), (people().LAIRS_ARTICUNO or false) == on)
  w:setMap("LAIRS_SHAMOUTI_ISLAND", 10, 12, "down") U.wait(20) Runtime.emit("save.loaded", { save = game.save }) U.wait(60)
  expect("Shamouti stays " .. tostring(on), (w.map.id == "LAIRS_SHAMOUTI_ISLAND") == on) print(w.map.id)
  local n = 0 for _ = 1, 300 do if roll("MEWTWO", "ROUTE_38").species == "MEWTWO" then n = n + 1 end end
  expect("a foreign legendary is swapped " .. tostring(on), (n == 0) == on)
  local dist = Runtime.call("encounter.table", function() return { RATTATA = 60, MEWTWO = 40 } end, { RATTATA = 60, MEWTWO = 40 }, { mapId = "ROUTE_38", terrain = "grass" })
  expect("odds shown " .. tostring(on), (dist.RATTATA == 100) == on)
  local objects = 0 for _, o in ipairs(game.data.gen2Maps.WHIRL_ISLAND_LUGIA_CHAMBER.objects) do if o.sprite == "SPRITE_LUGIA" and o.eventFlag ~= 1940 then objects = objects + 1 end end
  expect("Silver's own Lugia " .. tostring(not on), (objects == 1) == not on)
  local doors = game.data.gen2Maps.CINNABAR_ISLAND.warps expect("four doors on Cinnabar", #doors == 4) for i, d in ipairs(doors) do io.write(i, d.destMap, " ") end print()
  print("bad", bad) love.event.quit(bad)
end
