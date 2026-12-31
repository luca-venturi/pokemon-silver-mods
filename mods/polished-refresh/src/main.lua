-- Polished Refresh, for Pokemon Silver in Gen1Recomp: new places and new stories.
--
--   main.lua     the legendaries that got away, the save, and what ties it together
--   lyra.lua     LYRA, your friend from NEW BARK TOWN
--   rockets.lua  the four who lead TEAM ROCKET, ROUTES 47 and 48 and YELLOW FOREST
--   kanto.lua    VIRIDIAN FOREST and the old lab under CINNABAR
--   people.lua   new faces, drawn by tools/people.py
--   places.lua   the places of the legendaries, and doors in the game's own maps
--   legends.lua  the scenes of the legendary story
--   fossils.lua  the dig under UNION CAVE, DR.CORA in the RUINS OF ALPH, two traders in CIANWOOD
--   islands.lua  all of SHAMOUTI ISLAND, VALENCIA ISLAND and NAVEL ROCK
--   cities.lua   the MUSEUM of PEWTER, SILPH CO. upstairs, the SAFARI ZONE, the hideout under CELADON
--   coast.lua    GOLDENROD HARBOR, the MAGNET TUNNEL and CHERRYGROVE BAY
--   peaks.lua    the RUGGED ROAD, SNOWTOP MOUNTAIN, the SINJOH RUINS and the EMBEDDED TOWER
--   campus.lua   CELADON UNIVERSITY
--   arena.lua    the BATTLE TOWER and the BATTLE FACTORY
--   notes.lua    the hints you have been given, for a notepad
--   stage.lua    what a scene needs: people, words, battles
--   road.lua     what a map needs: trainers, items, signs and their scripts
--   land.lua     the ground of the new places, made by tools/
--
-- The stories (who, where and in what order) come from the ROM hack Polished
-- Crystal by Rangi42 and contributors, github.com/Rangi42/polishedcrystal.
-- The words, the pictures and the maps are this mod's own, and nothing of that
-- project's files is in here. It is not an official part of it.
--
-- It continues saves made with two earlier mods: New Places & Rocket Story
-- (silver_new_places) and Legendary Lairs (silver_legends_10).

local ROAM_SHARE = 0.05

-- `map` is where the story brings it, `roams` its area once it got away. No two
-- areas overlap. The areas of version 1 are still in them, for old saves.
local LEGENDS = {
  RAIKOU = { map = "TIN_TOWER_1F", level = 40, roams = { "ROUTE_38", "ROUTE_39" }, near = "ROUTES 38 and 39" },
  ENTEI = { map = "TIN_TOWER_1F", level = 40, roams = { "ROUTE_36", "ROUTE_37" }, near = "ROUTES 36 and 37" },
  SUICUNE = { map = "TIN_TOWER_1F", level = 40, roams = { "ROUTE_42", "ROUTE_43" }, near = "ROUTES 42 and 43" },
  ARTICUNO = { map = "LAIRS_SEAFOAM_LAIR", level = 65, roams = { "LAIRS_SEAFOAM_1F", "LAIRS_SEAFOAM_B1F",
      "LAIRS_SEAFOAM_B2F", "LAIRS_SEAFOAM_LAIR", "ICE_PATH_1F", "ICE_PATH_B1F", "ICE_PATH_B2F_MAHOGANY_SIDE",
      "ICE_PATH_B2F_BLACKTHORN_SIDE", "ICE_PATH_B3F" }, near = "the SEAFOAM ISLANDS and the ICE PATH" },
  ZAPDOS = { map = "LAIRS_ROCK_TUNNEL_ROOF", level = 65, roams = { "LAIRS_ROCK_TUNNEL_2F", "ROUTE_9", "ROUTE_10_NORTH" },
    near = "ROCK TUNNEL and ROUTES 9 and 10" },
  MOLTRES = { map = "LAIRS_VOLCANO_LAIR", level = 65, roams = { "LAIRS_VOLCANO_1F", "LAIRS_VOLCANO_LAIR",
      "BURNED_TOWER_1F", "BURNED_TOWER_B1F" }, near = "CINNABAR's volcano and the BURNED TOWER" },
  LUGIA = { map = "WHIRL_ISLAND_LUGIA_CHAMBER", level = 75, roams = { "WHIRL_ISLAND_NW", "WHIRL_ISLAND_NE",
      "WHIRL_ISLAND_SW", "WHIRL_ISLAND_SE", "WHIRL_ISLAND_CAVE", "WHIRL_ISLAND_B1F", "WHIRL_ISLAND_B2F", "ROUTE_41" },
    near = "the WHIRL ISLANDS and the sea around them" },
  HO_OH = { map = "TIN_TOWER_ROOF", level = 75, roams = { "TIN_TOWER_2F", "TIN_TOWER_3F", "TIN_TOWER_4F", "TIN_TOWER_5F",
      "TIN_TOWER_6F", "TIN_TOWER_7F", "TIN_TOWER_8F", "TIN_TOWER_9F" }, near = "the upper floors of the TIN TOWER" },
  MEWTWO = { map = "LAIRS_CERULEAN_LAIR", level = 80, roams = { "LAIRS_CERULEAN_CAVE_1F", "LAIRS_CERULEAN_CAVE_2F",
      "LAIRS_CERULEAN_LAIR", "SILVER_CAVE_ROOM_1", "SILVER_CAVE_ROOM_2", "SILVER_CAVE_ROOM_3", "SILVER_CAVE_ITEM_ROOMS",
      "ROUTE_28" }, near = "CERULEAN CAVE and MT.SILVER" },
  MEW = { map = "LAIRS_FARAWAY_JUNGLE", level = 30, roams = { "LAIRS_FARAWAY_JUNGLE", "ROUTE_6", "ROUTE_11" },
    near = "the jungle of FARAWAY ISLAND and ROUTES 6 and 11" },
  CELEBI = { map = "ILEX_FOREST", level = 30, roams = { "ILEX_FOREST" }, near = "ILEX FOREST" },
}
local LEGENDARY = {}
for species in pairs(LEGENDS) do LEGENDARY[species] = true end

return function(mod)
  local Encounter = require("src.battle.gen2.Encounter")
  local Battle = require("src.battle.gen2.Battle")
  local FieldMoves = require("src.world.gen2.FieldMoves")
  local FlagIds = require("src.core.gen2.FlagIds")
  local Nests = require("src.core.gen2.Nests")
  local Roamers = require("src.core.gen2.Roamers")
  local World = require("src.world.gen2.World")

  mod.options:define({
    { key = "johto", type = "toggle", label = "LYRA (RESTART)", default = true },
    { key = "legends", type = "toggle", label = "LEGENDS (RESTART)", default = true },
  })
  -- Read once: it changes the game's own maps and scripts.
  local legendsOn = mod.options:get("legends") ~= false
  local johtoOn = mod.options:get("johto") ~= false

  local function save() return mod.game and mod.game.save end

  ----------------------------------------------------------------
  -- What this mod remembers, in the save under its own id
  ----------------------------------------------------------------
  -- The first time it meets a save, it takes over what Legendary Lairs kept there.
  local OLD = "silver_legends_10"
  local function memory()
    local s = save()
    if not s then return nil end
    s.modData = s.modData or {}
    local mine = s.modData[mod.id]
    if not mine then mine = {} s.modData[mod.id] = mine end
    if not mine.carried then
      mine.carried = true
      for key, value in pairs(s.modData[OLD] or {}) do
        if mine[key] == nil then mine[key] = value end
      end
    end
    return mine
  end
  local function recall(key) local mine = memory() return mine and mine[key] or false end
  local function remember(key, value) local mine = memory() if mine then mine[key] = value end end

  local function isCaught(species)
    local dex = save() and save().pokedex
    return dex and dex.caught and dex.caught[species] or false
  end

  local function isRoaming(species)
    return recall("roams_" .. species) and not isCaught(species)
  end

  -- The legendary roaming a map right now, if there is one.
  local ROAMER_OF = {}
  for species, lair in pairs(LEGENDS) do
    for _, mapId in ipairs(lair.roams) do ROAMER_OF[mapId] = species end
  end
  local function roamerOn(mapId)
    local species = ROAMER_OF[mapId]
    return species and isRoaming(species) and species or nil
  end

  -- For the mod that sets the odds of ordinary Pokemon.
  function mod.exports.roamer(mapId)
    local species = legendsOn and roamerOn(mapId)
    if species then return species, ROAM_SHARE end
  end

  ----------------------------------------------------------------
  -- Wild encounters: no legendary but the one that roams the map
  ----------------------------------------------------------------
  local function slotList(tables, mapId, terrain, daytime)
    local entry = tables and tables[terrain] and tables[terrain][mapId]
    local slots = entry and entry.slots
    if not slots then return nil end
    if terrain == "water" then return slots, Encounter.WATER_SLOT_CHANCES end
    local key = daytime == "DARK" and "NITE" or daytime or "DAY"
    return slots[key] or slots.DAY, Encounter.GRASS_SLOT_CHANCES
  end

  -- Picks a key of `weights` in a fixed order, so one roll means one result.
  local function pick(weights, roll)
    local keys, total = {}, 0
    for key, weight in pairs(weights) do
      keys[#keys + 1] = key
      total = total + weight
    end
    table.sort(keys)
    roll = roll * total
    for _, key in ipairs(keys) do
      roll = roll - weights[key]
      if roll < 0 then return key end
    end
    return keys[#keys]
  end

  local WILD = { wild = true, sweet_scent = true }

  if legendsOn then
    mod.hooks:wrap("encounter.roll", function(nextFn, tables, ctx)
      local enc = nextFn(tables, ctx)
      if not (enc and ctx and WILD[ctx.kind]) then return enc end
      local roamer = roamerOn(ctx.mapId)
      if roamer and ctx.rng() < ROAM_SHARE then
        enc.species, enc.level = roamer, LEGENDS[roamer].level
      elseif LEGENDARY[enc.species] then
        -- Another mod rolled a legendary: an ordinary one from here instead.
        local slots, chances = slotList(tables, ctx.mapId, ctx.terrain, ctx.daytime)
        local weights, previous = {}, 0
        for index, cumulative in ipairs(slots and chances or {}) do
          local slot = slots[index]
          if slot and slot.species and not LEGENDARY[slot.species] then weights[index] = cumulative - previous end
          previous = cumulative
        end
        if not next(weights) then return enc end
        local slot = slots[pick(weights, ctx.rng())]
        enc.species, enc.level = slot.species, slot.level
      else
        return enc
      end
      -- The slot no longer says what was rolled. "All Pokemon Catchable 251" reads
      -- it to put its own species in, and leaves an encounter without one alone.
      enc.slot = nil
      return enc
    end, 10000)

    -- What other mods read to show a map's odds, in percent.
    mod.hooks:wrap("encounter.table", function(nextFn, dist, ctx)
      dist = nextFn(dist, ctx)
      if not (dist and ctx) then return dist end
      local roamer, sum, out = roamerOn(ctx.mapId), 0, {}
      for species, share in pairs(dist) do if not LEGENDARY[species] then sum = sum + share end end
      if sum <= 0 then return dist end
      local left = 100 * (roamer and 1 - ROAM_SHARE or 1)
      for species, share in pairs(dist) do if not LEGENDARY[species] then out[species] = share / sum * left end end
      if roamer then out[roamer] = 100 * ROAM_SHARE end
      return out
    end, 10000)
  end

  -- Takes legendaries out of a slot list, so the Pokedex does not list them
  -- there. The list's commonest ordinary slot stands in.
  local function removeLegendaries(slots)
    local stand
    for _, slot in ipairs(slots or {}) do
      if slot.species and not LEGENDARY[slot.species] then stand = slot break end
    end
    if not stand then return end
    for _, slot in ipairs(slots) do
      if LEGENDARY[slot.species] then
        slot.species, slot.level = stand.species, stand.level
      end
    end
  end

  local function clearTables(encounters)
    for _, kind in ipairs({ "grass", "swarmGrass" }) do
      for _, entry in pairs(encounters[kind] or {}) do
        for _, slots in pairs(entry.slots or {}) do removeLegendaries(slots) end
      end
    end
    for _, kind in ipairs({ "water", "swarmWater" }) do
      for _, entry in pairs(encounters[kind] or {}) do removeLegendaries(entry.slots) end
    end
  end

  ----------------------------------------------------------------
  -- The stories
  ----------------------------------------------------------------
  local function part(name)
    return assert(load(assert(mod:read(name), name .. " is missing"), "@" .. mod.path .. "/" .. name))()
  end

  -- Breaks a text into the box's two lines of 18 letters.
  local function wrap(text)
    local pages = {}
    for page in (text .. "\f"):gmatch("(.-)\f") do
      local lines, line = {}, ""
      for word in page:gmatch("%S+") do
        local width = #(word:gsub("{PLAYER}", "PLAYERS"):gsub("é", "e"))
        if line ~= "" and #(line:gsub("é", "e")) + 1 + width > 18 then
          lines[#lines + 1], line = line, word
        else
          line = line == "" and word or line .. " " .. word
        end
      end
      if line ~= "" then lines[#lines + 1] = line end
      for i = 1, #lines, 2 do pages[#pages + 1] = lines[i] .. (lines[i + 1] and "\n" .. lines[i + 1] or "") end
    end
    return table.concat(pages, "\f") .. "{DONE}"
  end
  local texts = 0

  local kit = { mod = mod, legends = LEGENDS, isCaught = isCaught, wrap = wrap, Land = part("land.lua"),
    legendsOn = legendsOn, johtoOn = johtoOn, recall = recall, remember = remember,
    -- number of a new place name -> the game's own place beside it on the map
    marks = {} }
  function kit.isMet(species) return isCaught(species) or recall("roams_" .. species) end
  function kit.startRoaming(species) remember("roams_" .. species, true) end
  function kit.words(text)
    texts = texts + 1
    local key = "LAIRS_WORDS_" .. texts
    mod.content.text:register(key, wrap(text))
    return key
  end
  function kit.flag(world, name)
    local id = FlagIds.events(mod.game.data.gen2Constants)[name]
    return id ~= nil and world.events:get(id) or false
  end
  function kit.setFlag(name, value)
    local id = type(name) == "number" and name or FlagIds.events(mod.game.data.gen2Constants)[name]
    local events = mod.game.world and mod.game.world.events
    if id and events and events:get(id) ~= value then events:set(id, value) end
  end
  function kit.eventSet(id)
    local events = mod.game.world and mod.game.world.events
    return events and events:get(id) or false
  end
  function kit.champion()
    return save() and require("src.core.gen2.HallOfFame").hasEntered(save()) or false
  end
  function kit.badge(name)
    if FieldMoves.hasBadge(save(), name) then return true end
    local kanto = save().player and save().player.kantoBadges or {}
    for index, id in ipairs(FieldMoves.KANTO_BADGES) do
      if id == name then return kanto[name] or kanto[index] or false end
    end
    return false
  end
  function kit.warp(map, x, y, dir) return mod.world:warpTo(map, x, y, dir) end
  kit.Stage = part("stage.lua")(kit)
  part("people.lua")(kit)
  kit.Road = part("road.lua")(kit)
  local places = part("places.lua")(kit)
  kit.Stage.on = legendsOn
  part("legends.lua")(kit)
  kit.Stage.on = true
  local kanto = part("kanto.lua")(kit)
  kit.Stage.on = johtoOn
  local rockets = part("rockets.lua")(kit)
  part("lyra.lua")(kit)
  kit.Stage.on = true
  local fossils = part("fossils.lua")(kit)
  local islands = part("islands.lua")(kit)
  local cities = part("cities.lua")(kit)
  local coast = part("coast.lua")(kit)
  local peaks = part("peaks.lua")(kit)
  local campus = part("campus.lua")(kit)
  local arena = part("arena.lua")(kit)
  part("notes.lua")(kit)
  function kit.sync()
    places.sync(mod.game and mod.game.world, recall("story_rainbowWing") or kit.isMet("HO_OH"))
    kanto.sync()
    rockets.sync()
    fossils.sync()
    coast.sync()
    kit.Road.sync()
  end

  -- Before a map is built, so that it is built right.
  local setMap = World.setMap
  function World:setMap(...)
    if self.events and save() then
      kit.sync()
    end
    return setMap(self, ...)
  end

  -- Where version 1 opened hidden places that are walls or water again now, and
  -- the scenes of the past, which only the story leads out of.
  local RESCUE = {
    VERMILION_CITY = { 34, 14, 39, 19, 28, 14 }, ROUTE_21 = { 14, 2, 15, 3, 13, 4 }, CELADON_CITY = { 36, 28, 37, 31, 20, 20 },
    VERMILION_PORT = { 16, 8, 19, 9, 7, 17, "VERMILION_CITY", 19, 30 }, OLIVINE_LIGHTHOUSE_6F = { 18, 4, 99, 99, 9, 13 },
    BURNED_TOWER_B1F = { 18, 2, 99, 9, 8, 15 }, LAKE_OF_RAGE = { 24, 14, 27, 17, 21, 29 },
    -- from 1.5: the gatehouse of the harbor stands where the fence of GOLDENROD CITY ended.
    GOLDENROD_CITY = { 2, 14, 3, 19, 6, 16 },
  }
  local SEA = { LAIRS_FERRY_SHAMOUTI = true, LAIRS_SHAMOUTI_ISLAND = true, LAIRS_NOISY_FOREST = true,
    LAIRS_SHRINE_RUINS = true, LAIRS_FARAWAY_ISLAND = true, LAIRS_FARAWAY_JUNGLE = true }
  local function rescue()
    local world = mod.world:overworld()
    if not (world and save()) then return end
    local here, p = world.map.id, world.player
    -- Without the legendary story there are no sailors to bring anybody back.
    if not legendsOn and SEA[here] then return mod.world:warpTo("VERMILION_CITY", 23, 24, "down") end
    if kit.PAST[here] then return mod.world:warpTo("ILEX_FOREST", 9, 22, "left") end
    local old = RESCUE[here]
    if not old or p.cellX < old[1] or p.cellY < old[2] or p.cellX > old[3] or p.cellY > old[4] then return end
    if world.map:isWalkable(p.cellX, p.cellY) and here ~= "BURNED_TOWER_B1F" then return end
    if old[7] then return mod.world:warpTo(old[7], old[8], old[9], "down") end
    mod.world:warpTo(here, old[5], old[6], "down")
  end

  mod.events:on("map.entered", function(ev)
    if ev.mapId ~= "TIN_TOWER_1F" then kit.beastsPaused = false end
    kit.Stage.visit(ev.mapId)
  end)
  mod.events:on("save.loaded", function()
    kit.beastsPaused = false
    local world = mod.world:overworld()
    if not world then return end
    kit.sync()
    rescue()
    kit.Stage.refresh()
  end)

  if legendsOn then
    -- The birds and beasts run from wild battles. These legendaries stay.
    local tryEnemyFlee = Battle.tryEnemyFlee
    function Battle:tryEnemyFlee(...)
      if self.wild and self.enemy and LEGENDS[self.enemy.species] then return false end
      return tryEnemyFlee(self, ...)
    end

    -- Silver's own roaming is off. The beasts' save slots stay as they are, so without
    -- this mod they roam again.
    function Roamers.checkEncounter() return nil end

    -- The Pokedex shows a legendary's lair, or its area while it roams.
    local findNests = Nests.find
    function Nests.find(data, species, region, record)
      local lair = LEGENDS[species]
      if not lair then return findNests(data, species, region, record) end
      local marks, seen = {}, {}
      for _, mapId in ipairs(isRoaming(species) and lair.roams or { lair.map }) do
        local def = data and data.gen2Maps and data.gen2Maps[mapId]
        local where = def and Nests.regionOf(def.landmark, data)
        if where and (not region or region == where) and not seen[def.landmark] then
          seen[def.landmark] = true
          marks[#marks + 1] = def.landmark
        end
      end
      return marks
    end
  end

  -- The engine finds only the cartridge's own place names by number.
  local currentLandmarkId = World.currentLandmarkId
  function World:currentLandmarkId()
    return currentLandmarkId(self)
      or Nests.landmarkId(self.game and self.game.data, self.map and self.map.def and self.map.def.landmark)
  end
  local regionOf = Nests.regionOf
  function Nests.regionOf(landmark, data)
    if kit.marks[landmark] then return kit.johtoMarks[landmark] and "johto" or "kanto" end
    return regionOf(landmark, data)
  end
  -- The map cursor walks the cartridge's own places in order, so it leaves a new
  -- place from the one beside it instead of through a gap in the list.
  local Gear = require("src.ui.gen2.Pokegear")
  local gearRegion, worldRegion = Gear.region, World.region
  function Gear:region()
    local current = self.landmarks and self.landmarks.landmarks and self.landmarks.landmarks[self.currentLandmark]
    if current and kit.marks[current.index] then return Nests.regionOf(current.index) end
    return gearRegion(self)
  end
  function World:region()
    local mark = self.map and self.map.def and self.map.def.landmark
    if kit.marks[mark] then return Nests.regionOf(mark) end
    return worldRegion(self)
  end
  local step = Gear.stepMapCursor
  function Gear:stepMapCursor(delta)
    local beside = kit.marks[self:mapCursorIndex()]
    if beside then self.mapCursor = self:landmarkIndex(beside) end
    return step(self, delta)
  end

  ----------------------------------------------------------------
  -- After every other mod has set its encounters up.
  ----------------------------------------------------------------
  mod.events:on("game.ready", function(ev)
    local game = ev and ev.game or mod.game
    local encounters = game and game.data and game.data.gen2Encounters
    if encounters and legendsOn then clearTables(encounters) end
    if game and game.data then
      -- The dig comes first: it is the second door on CINNABAR ISLAND.
      kanto.build(game.data)
      places.build(game.data)
      rockets.build(game.data)
      fossils.build(game.data)
      islands.build(game.data)
      cities.build(game.data)
      coast.build(game.data)
      peaks.build(game.data)
      campus.build(game.data)
      arena.build(game.data)
      if kit.neighbours then kit.neighbours(game.data) end
      kit.Road.build(game.data)
      if legendsOn then kit.shrine(game.data) end
      for _, one in ipairs(kit.Stage.teams) do
        game.data.gen2Trainers.classes[one.class].trainers[one.member] = one.record
      end
    end
    if mod.world:overworld() and save() then
      kit.sync()
      kit.Stage.refresh()
    end
  end, -10000)
end
