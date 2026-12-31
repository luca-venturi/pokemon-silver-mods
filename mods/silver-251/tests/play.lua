-- Plays the parts that "all" only reads: encounters on the map, evolutions,
-- Snorlax and Sudowoodo coming back, the AREA page and the switches.
-- OLD=1 when Legendary Lairs or another mod is on that does part of the same itself.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local Evolution = require("src.core.gen2.Evolution")
  local Mon = require("src.battle.gen2.Mon")
  local Nests = require("src.core.gen2.Nests")
  local FlagIds = require("src.core.gen2.FlagIds")
  local Encounter = require("src.battle.gen2.Encounter")
  local data, save, world, bad = game.data, game.save, game.world, 0
  local shots = os.getenv("POKEPORT_SHOT_DIR")
  local function check(ok, ...) if ok then print("ok", ...) else bad = bad + 1 print("FAIL", ...) end end
  local function go(map, x, y) world = game.world world:setMap(map, x, y, "down") U.wait(30) world = game.world end
  local function set(key, value)
    game.mods.modOptions.silver_251 = game.mods.modOptions.silver_251 or {}
    game.mods.modOptions.silver_251[key] = value
    game.mods.events:emit("mod.options_changed", { mod = "silver_251", key = key, value = value })
  end
  local ctxLevels
  local function odds(map, time, n)
    if world.map.id ~= map then go(map, 10, 10) end
    world.tod = time
    local out = {} ctxLevels = {}
    for _ = 1, n do
      local e = world:rollEncounter("wild", "grass", world:wildTables(), function(t) return Encounter.grassSlot(t, map, time, function(k) return love.math.random(k) - 1 end) end)
      out[e.species] = (out[e.species] or 0) + 1 / n
      ctxLevels[e.species] = e.level
    end
    return out
  end
  local function show(o) local l = {} for s, x in pairs(o) do l[#l + 1] = ("%s %.0f%% L%s"):format(s, x * 100, ctxLevels[s]) end table.sort(l) return table.concat(l, ", ") end

  -- in the world, night on Route 36
  local o = odds("ROUTE_36", "NITE", 4000)
  print("ROUTE 36 night", show(o))
  check(o.HOUNDOUR and o.HOUNDOUR > .08 and o.GROWLITHE > .08, "Houndour and Growlithe at night")
  check(not o.MEW or false, "no Mew slipped in")
  local day = odds("ROUTE_36", "DAY", 4000)
  check(not day.HOUNDOUR, "no Houndour by day")
  local dist = require("src.world.gen2.WorldAPI").effectiveEncounters({ game = game }, "ROUTE_36", "grass", { daytime = "NITE" })
  local sum = 0 for _, x in pairs(dist.dist) do sum = sum + x end
  check(math.abs(sum - 100) < 1e-6 and dist.dist.HOUNDOUR and dist.dist.HOUNDOUR > 9.99, "encounter.table", sum, dist.dist.HOUNDOUR)

  -- steps in Dark Cave at night, and one battle that really starts
  save.party = { Mon.new(data, "TYRANITAR", 65) }
  go("DARK_CAVE_VIOLET_ENTRANCE", 5, 14)
  local met, start = {}, world.startBattle
  world.startBattle = function(_, o) met[o.wild.species] = (met[o.wild.species] or 0) + 1 end
  for _ = 1, 6000 do world.tod = "NITE" world:tryWildEncounter() end
  local list = {} for s, n in pairs(met) do list[#list + 1] = s .. " " .. n end
  check(met.CYNDAQUIL and met.DUNSPARCE and met.GEODUDE, "Dark Cave at night", table.concat(list, ", "))
  world.startBattle = function(w, o) if o.wild.species == "CYNDAQUIL" then met.now = true start(w, o) end end
  for _ = 1, 6000 do if not met.now then world.tod = "NITE" world:tryWildEncounter() end end
  world.startBattle = nil
  U.wait(400) U.shot(game, shots .. "/BATTLE.png")
  check(met.now and game.stack:top(), "a battle with Cyndaquil")
  while game.stack:top() do game.stack:pop() end

  -- evolutions
  local function evolves(species, level, extra, ctx)
    local mon = Mon.new(data, species, level, {}) mon.item = extra
    local entry = Evolution.check(data.pokemon[species], mon, ctx or { timeOfDay = "DAY" }, data)
    return entry and entry.into or nil
  end
  for a, b in pairs({ POLIWHIRL = "POLITOED", KADABRA = "ALAKAZAM", MACHOKE = "MACHAMP", GRAVELER = "GOLEM", SLOWPOKE = "SLOWKING",
      HAUNTER = "GENGAR", ONIX = "STEELIX", SEADRA = "KINGDRA", SCYTHER = "SCIZOR", PORYGON = "PORYGON2" }) do
    check(evolves(a, 36) == b and not evolves(a, 35), a .. " at 36", evolves(a, 36), evolves(a, 35))
    check(not evolves(a, 36, "EVERSTONE"), a .. " with Everstone")
  end
  check(evolves("SLOWPOKE", 37) == "SLOWBRO", "Slowbro at 37")
  local function stone(species, item) return evolves(species, 20, nil, { force = true, item = item, timeOfDay = "DAY" }) end
  check(stone("KADABRA", "MOON_STONE") == "ALAKAZAM" and stone("SCYTHER", "LEAF_STONE") == "SCIZOR"
    and stone("PORYGON", "THUNDERSTONE") == "PORYGON2" and stone("ONIX", "SUN_STONE") == "STEELIX", "stones")
  check(stone("POLIWHIRL", "WATER_STONE") == "POLIWRATH" and stone("POLIWHIRL", "MOON_STONE") == "POLITOED", "Poliwhirl's two stones")

  -- the Pokedex' AREA page
  local function lives(s, region) return #Nests.find(data, s, region, save) end
  check(lives("CHARMANDER", "johto") == 1 and lives("PORYGON2", "kanto") == 1, "AREA page")

  -- Snorlax and Sudowoodo
  local flags = FlagIds.events(data.gen2Constants)
  local function visible(sheet, x, y) for _, n in ipairs(game.world.npcs) do if n.x == x and n.y == y or n.def and n.def.x == x and n.def.y == y then return true end end end
  save.pokedex = save.pokedex or {} save.pokedex.caught = save.pokedex.caught or {} save.pokedex.seen = save.pokedex.seen or {}
  for _, c in ipairs({ { "SNORLAX", "VERMILION_CITY", "EVENT_FOUGHT_SNORLAX", "EVENT_VERMILION_CITY_SNORLAX", 31, 9 },
      { "SUDOWOODO", "ROUTE_36", "EVENT_FOUGHT_SUDOWOODO", "EVENT_ROUTE_36_SUDOWOODO", 33, 10 } }) do
    local index for i, ob in ipairs(data.gen2Maps[c[2]].objects) do if ob.eventFlag == flags[c[4]] then index = i end end
    local ob = data.gen2Maps[c[2]].objects[index]
    world.events:set(flags[c[3]], true) world.events:set(flags[c[4]], true)
    if c[1] == "SUDOWOODO" then world.variableSprites[4] = 0x26 save.variableSprites = save.variableSprites or {} save.variableSprites[4] = 0x26 end
    save.pokedex.caught[c[1]] = true
    go("NEW_BARK_TOWN", 8, 8) go(c[2], c[5], c[6])
    check(not visible(nil, ob.x, ob.y), c[1] .. " stays away once caught")
    local run = save.newGamePlus
    save.newGamePlus = { run = 2, kept = { [c[1]] = true } }
    go("NEW_BARK_TOWN", 8, 8) go(c[2], c[5], c[6])
    check(visible(nil, ob.x, ob.y), c[1] .. " is back when only an earlier run caught it")
    save.newGamePlus = run
    world.events:set(flags[c[4]], true)
    save.pokedex.caught[c[1]] = nil
    set("back", false) go("NEW_BARK_TOWN", 8, 8) go(c[2], c[5], c[6])
    check(not visible(nil, ob.x, ob.y), c[1] .. " stays away when switched off")
    set("back", true) go("NEW_BARK_TOWN", 8, 8) go(c[2], c[5], c[6])
    check(visible(nil, ob.x, ob.y), c[1] .. " is back", ob.x, ob.y)
    U.wait(20) U.shot(game, shots .. "/" .. c[1] .. ".png")
    if c[1] == "SUDOWOODO" then
      check(game.world.variableSprites[4] == 82, "odd tree looks like one", game.world.variableSprites[4])
      go("ROUTE_37", 6, 13)
      check(game.world.variableSprites[4] == 0x26, "twins look like twins", game.world.variableSprites[4])
      U.wait(20) U.shot(game, shots .. "/TWINS.png")
      go("ROUTE_36", 33, 10)
      check(game.world.variableSprites[4] == 82 and visible(nil, ob.x, ob.y), "and the tree is still there")
    end
  end

  -- the switches
  local before = data.gen2Encounters.treeSets.TREEMON_SET_CANYON.rare
  set("wild", false)
  check(lives("CHARMANDER") == 0 and not odds("ROUTE_36", "NITE", 1500).HOUNDOUR, "newcomers off")
  set("minimum", false)
  local plain = odds("ROUTE_35", "DAY", 6000)
  check(plain.YANMA and (plain.YANMA < .03 or os.getenv("OLD")), "10% off", plain.YANMA)
  check(data.gen2Encounters.bugContest[9].chance == 5, "Contest as it was", data.gen2Encounters.bugContest[9].species)
  set("wild", true)
  check((odds("ROUTE_34", "DAY", 6000).EEVEE or 0) > .03, "Eevee without the 10% rule", show(odds("ROUTE_34", "DAY", 6000)))
  set("minimum", true)
  check(odds("ROUTE_35", "DAY", 6000).YANMA > .08, "10% on again")
  check(data.gen2Encounters.bugContest[9].chance == 10, "Contest raised again")
  set("level36", false) check(not evolves("KADABRA", 50) and stone("KADABRA", "MOON_STONE") == "ALAKAZAM", "Lv 36 off")
  set("stones", false) check(not stone("KADABRA", "MOON_STONE") or os.getenv("OLD"), "stones off", evolves("KADABRA", 50, nil, { link = true }))
  set("level36", true) set("stones", true) check(evolves("KADABRA", 36) == "ALAKAZAM", "both on again")
  local n = 0 for _, s in ipairs(data.gen2Encounters.grass.ROUTE_36.slots.NITE) do n = n + 1 end
  check(n == 9 or os.getenv("OLD"), "nothing added twice", n)

  print(bad == 0 and "OK play" or "FAILED play " .. bad)
  love.event.quit(bad == 0 and 0 or 1)
end
