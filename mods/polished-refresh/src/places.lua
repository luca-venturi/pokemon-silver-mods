-- The places Silver does not have: caves, islands and ruins for the legendaries.
-- They are map records like the game's own. Changes to the game's own maps are
-- made last, so that they sit on top of whatever other mods have done.
return function(kit)
  local mod, Land = kit.mod, kit.Land
  local M = {}

  -- An event flag the cartridge never uses. It is always set while the mod runs
  -- and keeps the cartridge's own LUGIA, HO-OH and stair sage out of the way.
  local AWAY = 1940
  local MARK = { SEAFOAM = 83, ROCK_TUNNEL = 65, CERULEAN_CAVE = 122, VOLCANO = 123, MANSION = 124, SHAMOUTI = 125,
    FARAWAY = 126, VERMILION = 60, ROUTE_22 = 86, TOHJO = 92, CINNABAR = 84 }
  local NEW_MARKS = { CERULEAN_CAVE = { "CERULEAN\nCAVE", 96, 48 }, VOLCANO = { "VOLCANO\nDEPTHS", 52, 132 },
    MANSION = { "POKéMON\nMANSION", 52, 132 }, SHAMOUTI = { "SHAMOUTI\nISLAND", 100, 140 },
    FARAWAY = { "FARAWAY\nISLAND", 140, 140 } }
  local BESIDE = { CERULEAN_CAVE = "CERULEAN_CITY", VOLCANO = "CINNABAR_ISLAND", MANSION = "CINNABAR_ISLAND",
    SHAMOUTI = "VERMILION_CITY", FARAWAY = "VERMILION_CITY" }
  for id, m in pairs(NEW_MARKS) do
    kit.marks[MARK[id]] = BESIDE[id]
    mod.content.landmarks:register("LANDMARK_LAIRS_" .. id, { id = "LANDMARK_LAIRS_" .. id, index = MARK[id],
      name = m[1], x = m[2], y = m[3] })
  end

  local function warp(x, y, map, number) return { x = x, y = y, destMap = map, destWarp = number } end
  -- `like` lends music and the kind of place; `out` are warps to maps of the
  -- game's own, whose number is only known once every mod is loaded.
  local P = {
    ROCK_TUNNEL_2F = { like = "ROCK_TUNNEL_1F", set = "UNION_CAVE_1F", mark = "ROCK_TUNNEL", border = 9,
      warps = { warp(7, 5, "ROCK_TUNNEL_1F", "2F"), warp(23, 5, "LAIRS_ROCK_TUNNEL_ROOF", 1) } },
    ROCK_TUNNEL_ROOF = { like = "ROUTE_10_NORTH", mark = "ROCK_TUNNEL", border = 0x0f, outside = true,
      warps = { warp(6, 7, "LAIRS_ROCK_TUNNEL_2F", 2) } },
    SEAFOAM_1F = { like = "ICE_PATH_1F", mark = "SEAFOAM", border = 0x19,
      warps = { warp(6, 15, "ROUTE_20", "SEAFOAM"), warp(17, 7, "LAIRS_SEAFOAM_B1F", 1) } },
    SEAFOAM_B1F = { like = "ICE_PATH_1F", mark = "SEAFOAM", border = 0x19,
      warps = { warp(7, 3, "LAIRS_SEAFOAM_1F", 2), warp(5, 15, "LAIRS_SEAFOAM_B2F", 1) } },
    SEAFOAM_B2F = { like = "ICE_PATH_1F", mark = "SEAFOAM", border = 0x19,
      warps = { warp(5, 5, "LAIRS_SEAFOAM_B1F", 2), warp(11, 13, "LAIRS_SEAFOAM_LAIR", 1) } },
    SEAFOAM_LAIR = { like = "ICE_PATH_1F", mark = "SEAFOAM", border = 0x19,
      warps = { warp(13, 19, "LAIRS_SEAFOAM_B2F", 2) } },
    VOLCANO_1F = { like = "BURNED_TOWER_B1F", mark = "VOLCANO", border = 9,
      warps = { warp(9, 17, "CINNABAR_ISLAND", "VOLCANO"), warp(21, 5, "LAIRS_VOLCANO_LAIR", 1) } },
    VOLCANO_LAIR = { like = "BURNED_TOWER_B1F", mark = "VOLCANO", border = 9,
      warps = { warp(7, 5, "LAIRS_VOLCANO_1F", 2) } },
    MANSION_1F = { like = "TEAM_ROCKET_BASE_B2F", mark = "MANSION", border = 0,
      warps = { warp(6, 13, "CINNABAR_ISLAND", "MANSION"), warp(7, 13, "CINNABAR_ISLAND", "MANSION"),
        warp(11, 8, "LAIRS_MANSION_B1F", 1) } },
    MANSION_B1F = { like = "TEAM_ROCKET_BASE_B2F", mark = "MANSION", border = 0,
      warps = { warp(3, 2, "LAIRS_MANSION_1F", 3) } },
    CERULEAN_CAVE_1F = { like = "UNION_CAVE_1F", mark = "CERULEAN_CAVE", border = 9,
      warps = { warp(23, 21, "CERULEAN_CITY", "CAVE"), warp(27, 17, "LAIRS_CERULEAN_CAVE_2F", 2),
        warp(7, 7, "LAIRS_CERULEAN_CAVE_2F", 1), warp(7, 19, "LAIRS_CERULEAN_LAIR", 1) } },
    CERULEAN_CAVE_2F = { like = "UNION_CAVE_1F", mark = "CERULEAN_CAVE", border = 9,
      warps = { warp(7, 5, "LAIRS_CERULEAN_CAVE_1F", 3), warp(25, 17, "LAIRS_CERULEAN_CAVE_1F", 2) } },
    CERULEAN_LAIR = { like = "UNION_CAVE_1F", mark = "CERULEAN_CAVE", border = 9,
      warps = { warp(13, 19, "LAIRS_CERULEAN_CAVE_1F", 4) } },
    FERRY_VERMILION = { like = "ROUTE_2_GATE", land = "FERRY_GATE", mark = "VERMILION", border = 0,
      warps = { warp(4, 7, "VERMILION_CITY", "FERRY"), warp(5, 7, "VERMILION_CITY", "FERRY") } },
    FERRY_SHAMOUTI = { like = "ROUTE_2_GATE", land = "FERRY_GATE", mark = "SHAMOUTI", border = 0,
      warps = { warp(4, 7, "LAIRS_SHAMOUTI_ISLAND", 1), warp(5, 7, "LAIRS_SHAMOUTI_ISLAND", 1) } },
    SHAMOUTI_ISLAND = { like = "CIANWOOD_CITY", mark = "SHAMOUTI", border = 0x35, outside = true,
      warps = { warp(9, 15, "LAIRS_FERRY_SHAMOUTI", 1), warp(8, 3, "LAIRS_NOISY_FOREST", 2) },
      signs = { { 13, 11, "SHAMOUTI ISLAND\fThe island at the edge of the sea" },
        { 5, 11, "It's locked. A note says: \"Gone fishing.\"" }, { 17, 11, "It's locked. You can hear somebody snoring." } } },
    NOISY_FOREST = { like = "ILEX_FOREST", mark = "SHAMOUTI", border = 5,
      warps = { warp(13, 7, "LAIRS_SHRINE_RUINS", 1), warp(10, 25, "LAIRS_SHAMOUTI_ISLAND", 2),
        warp(11, 25, "LAIRS_SHAMOUTI_ISLAND", 2) },
      signs = { { 15, 23, "NOISY FOREST\fNorth: the old shrine. Mind the BUG POKéMON!" } } },
    SHRINE_RUINS = { like = "ILEX_FOREST", mark = "SHAMOUTI", border = 5,
      warps = { warp(10, 19, "LAIRS_NOISY_FOREST", 1), warp(11, 19, "LAIRS_NOISY_FOREST", 1) },
      signs = { { 10, 4, "What is left of a stone shrine. A great bird with silver wings is carved into it." } } },
    FARAWAY_ISLAND = { like = "ROUTE_40", mark = "FARAWAY", border = 0x35, outside = true,
      warps = { warp(8, 3, "LAIRS_FARAWAY_JUNGLE", 1) },
      signs = { { 13, 7, "Rain has washed most of it off:\f\"...left it alone. We only wanted to see it play...\f\"Whoever comes next, be kind to it.\"" } } },
    FARAWAY_JUNGLE = { like = "ILEX_FOREST", mark = "FARAWAY", border = 5,
      warps = { warp(12, 21, "LAIRS_FARAWAY_ISLAND", 1), warp(13, 21, "LAIRS_FARAWAY_ISLAND", 1) } },
    -- Three moments of the past. There is no way out of them but the story.
    PAST_ROUTE_22 = { like = "ROUTE_22", own = true, mark = "ROUTE_22", border = 0x2c, outside = true, warps = {} },
    GIOVANNI_CAVE = { like = "TOHJO_FALLS", mark = "TOHJO", border = 9, warps = {} },
    PAST_LAB = { like = "TEAM_ROCKET_BASE_B2F", mark = "CINNABAR", border = 0, warps = {} },
  }
  local ORDER = { "ROCK_TUNNEL_2F", "ROCK_TUNNEL_ROOF", "SEAFOAM_1F", "SEAFOAM_B1F", "SEAFOAM_B2F", "SEAFOAM_LAIR",
    "VOLCANO_1F", "VOLCANO_LAIR", "MANSION_1F", "MANSION_B1F", "CERULEAN_CAVE_1F", "CERULEAN_CAVE_2F", "CERULEAN_LAIR",
    "FERRY_VERMILION", "FERRY_SHAMOUTI", "SHAMOUTI_ISLAND", "NOISY_FOREST", "SHRINE_RUINS", "FARAWAY_ISLAND",
    "FARAWAY_JUNGLE", "PAST_ROUTE_22", "GIOVANNI_CAVE", "PAST_LAB" }

  local LATE = {}
  for number, id in ipairs(ORDER) do
    local place = P[id]
    for i, w in ipairs(place.warps) do
      if type(w.destWarp) == "string" then
        LATE[#LATE + 1] = { map = "LAIRS_" .. id, warp = i, door = w.destWarp }
        w.destWarp = 1
      end
    end
    local base = mod.content.maps:get(place.like)
    local set = place.set and mod.content.maps:get(place.set) or base
    -- The past is the game's own ROUTE 22, read from the game.
    local ground = place.own and base or Land["LAIRS_" .. (place.land or id)]
    assert(ground, id)
    local signs = {}
    for i, sign in ipairs(place.signs or {}) do
      local key = "LAIRS_SIGN_" .. id .. "_" .. i
      mod.content.text:register(key, kit.wrap(sign[3]))
      mod.content.map_scripts:register(key, { { op = "opentext" }, { op = "writetext", text = key },
        { op = "waitbutton" }, { op = "closetext" }, { op = "end" } })
      signs[i] = { x = sign[1], y = sign[2], kind = 0, script = 0, scriptKey = key }
    end
    local name = "LAIRS_" .. id
    P[id].id = name
    mod.content.maps:register(name, { id = name, index = 1220 + number, generation = 2, group = base.group,
      map = 220 + number, width = ground.width, height = ground.height, blocks = ground.blocks, tileset = set.tileset,
      tilesetId = set.tilesetId, borderBlock = place.border, environment = base.environment,
      environmentId = base.environmentId, landmark = MARK[place.mark], music = base.music,
      palette = (place.outside or place.mark == "SEAFOAM") and base.palette or "PALETTE_DAY", phoneService = place.outside == true,
      fishGroup = base.fishGroup, warps = place.warps, objects = {}, bgEvents = signs, coordEvents = {}, callbacks = {},
      sceneScripts = {}, connections = {} })
  end

  ----------------------------------------------------------------
  -- Changes to the game's own maps
  ----------------------------------------------------------------
  local function at(def, x, y) return y * def.width + x + 1 end
  -- { map, name of the door, x, y, blocks that must be there, blocks to put there }
  local DOORS = {
    { "ROCK_TUNNEL_1F", "2F", 17, 3, "LAIRS_ROCK_TUNNEL_2F", 1, { { 8, 1, 0x02, 0x1b } } },
    { "ROUTE_20", "SEAFOAM", 30, 5, "LAIRS_SEAFOAM_1F", 1, { { 15, 2, 0x57, 0x06 } } },
    { "CINNABAR_ISLAND", "MANSION", 6, 1, "LAIRS_MANSION_1F", 1,
      { { 3, 0, 0x51, 0x06 }, { 3, 1, 0x3e, 0x08 }, { 4, 1, 0x3f, 0x31 } } },
    { "CINNABAR_ISLAND", "VOLCANO", 8, 1, "LAIRS_VOLCANO_1F", 1, { { 4, 0, 0x51, 0x06 } } },
    { "CERULEAN_CITY", "CAVE", 6, 3, "LAIRS_CERULEAN_CAVE_1F", 1, { { 3, 1, 0x57, 0x06 } } },
    { "VERMILION_CITY", "FERRY", 23, 23, "LAIRS_FERRY_VERMILION", 1, { { 11, 11, nil, 0x02 }, { 12, 11, nil, 0x03 } } },
  }
  local SIGNS = { { "CINNABAR_ISLAND", 7, 3, "Left: what's left of the POKéMON MANSION. Right: the VOLCANO.\fEnter at your own risk! BLAINE" } }

  local STAIRS = { x = 5, y = 1, up = 0x20, floor = 0x09 }

  function M.build(data)
    local maps, tilesets = data.gen2Maps, data.gen2Tilesets
    -- A doormat at the edge of the forest floor.
    local set = tilesets.TILESET_FOREST
    if set and #set.blocks == 128 then
      local floor, mat, tiles = set.blocks[2], set.blocks[7], {}
      for i = 1, 16 do tiles[i] = i <= 8 and floor[i] or mat[(i - 1) % 2 + 3] end
      set.blocks[129] = tiles
      local down = tilesets.TILESET_CAVE.collision[0x24 + 1][4]
      set.collision[129] = { 0, 0, down, down }
    end
    for _, door in ipairs(DOORS) do
      local def, mine = maps[door[1]], maps[door[5]]
      local number
      for i, w in ipairs(def.warps) do if w.destMap == door[5] then number = i end end
      if not number then
        for _, b in ipairs(door[7]) do
          local i = at(def, b[1], b[2])
          if b[3] and def.blocks[i] ~= b[3] then
            mod.log:warn(door[1] .. " was changed by another mod at " .. b[1] .. "," .. b[2])
          end
          def.blocks[i] = b[4]
        end
        number = #def.warps + 1
        def.warps[number] = { x = door[3], y = door[4], destMap = door[5], destWarp = door[6] }
      end
      for _, late in ipairs(LATE) do
        if late.map == door[5] and late.door == door[2] then mine.warps[late.warp].destWarp = number end
      end
    end
    for i, sign in ipairs(SIGNS) do
      local def, key = maps[sign[1]], "LAIRS_CITY_SIGN_" .. i
      local known
      for _, b in ipairs(def.bgEvents) do known = known or b.scriptKey == key end
      if not known then def.bgEvents[#def.bgEvents + 1] = { x = sign[2], y = sign[3], kind = 0, script = 0, scriptKey = key } end
    end
    if not kit.legendsOn then return end
    -- The story brings LUGIA and HO-OH now, not the map itself.
    for _, id in ipairs({ "TIN_TOWER_ROOF", "WHIRL_ISLAND_LUGIA_CHAMBER", "TIN_TOWER_1F" }) do
      local def = maps[id]
      for _, object in ipairs(def.objects) do
        if object.sprite == "SPRITE_HO_OH" or object.sprite == "SPRITE_LUGIA" or id == "TIN_TOWER_1F" and object.sprite == "SPRITE_SAGE" and not object.owner then
          object.eventFlag = AWAY
        end
      end
      if id ~= "TIN_TOWER_1F" then def.callbacks = {} end
    end
    -- The wings come from the story: the director gives a bell, PEWTER only talk.
    local scripts = data.gen2Scripts
    for key, rows in pairs(scripts) do
      if type(rows) == "table" and rows[1] and rows[1].op then
        for i, row in ipairs(rows) do
          if row.op == "verbosegiveitem" and row.item == 71 and rows[i + 1] and rows[i + 1].op == "writetext"
              and rows[i + 1].text ~= "LAIRS_BELL_TEXT" then
            rows[i] = { op = "writetext", text = "LAIRS_BELL_GET" }
            rows[i + 1] = { op = "writetext", text = "LAIRS_BELL_TEXT" }
            table.insert(rows, i + 1, { op = "promptbutton" })
            break
          elseif row.op == "verbosegiveitem" and row.item == 178 and rows[1].op == "checkevent" then
            rows[i - 2] = { op = "writetext", text = "LAIRS_PEWTER_TEXT" }
            rows[i - 1], rows[i], rows[i + 1], rows[i + 2] = { op = "waitbutton" }, { op = "closetext" }, { op = "end" }, { op = "end" }
          end
        end
      end
    end
  end
  for i, sign in ipairs(SIGNS) do
    local key = "LAIRS_CITY_SIGN_" .. i
    mod.content.text:register(key, kit.wrap(sign[4]))
    mod.content.map_scripts:register(key, { { op = "opentext" }, { op = "writetext", text = key }, { op = "waitbutton" },
      { op = "closetext" }, { op = "end" } })
  end
  mod.content.text:register("LAIRS_BELL_GET", kit.wrap("{PLAYER} received the CLEAR BELL!"))
  mod.content.text:register("LAIRS_BELL_TEXT", kit.wrap("DIRECTOR: It was found here long ago, when they dug the ground for the tower."
    .. "\fIt has a gentle sound. They say it belongs to the TIN TOWER in ECRUTEAK.\fThe SAGES there will know what it means."))
  mod.content.text:register("LAIRS_PEWTER_TEXT", kit.wrap("I once had a feather in all the colors of the rainbow."
    .. "\fIt never felt like mine. So I sent it back to where it fell: to the SAGES of ECRUTEAK."))

  -- Before a map is built: the flag above, and whether TIN TOWER shows its stairs.
  function M.sync(world, stairs)
    local events = world and world.events
    if not (events and kit.legendsOn) then return end
    if not events:get(AWAY) then events:set(AWAY, true) end
    local def = mod.game.data.gen2Maps.TIN_TOWER_1F
    local i = at(def, STAIRS.x, STAIRS.y)
    if def.blocks[i] == STAIRS.up or def.blocks[i] == STAIRS.floor then def.blocks[i] = stairs and STAIRS.up or STAIRS.floor end
  end

  ----------------------------------------------------------------
  -- Wild Pokemon
  ----------------------------------------------------------------
  local function slots(list)
    local out = {}
    for species, level in list:gmatch("([%u%d_]+) (%d+)") do out[#out + 1] = { species = species, level = tonumber(level) } end
    return out
  end
  local GRASS = {
    ROCK_TUNNEL_2F = "ZUBAT 24 GEODUDE 25 MACHOP 25 GRAVELER 27 GOLBAT 27 CUBONE 26 ONIX 28",
    SEAFOAM_1F = "SEEL 34 ZUBAT 32 GOLBAT 35 GOLDUCK 36 JYNX 35 DEWGONG 38 DEWGONG 39",
    SEAFOAM_B1F = "SEEL 35 GOLBAT 36 GOLDUCK 37 JYNX 36 SNEASEL 37 DEWGONG 39 DEWGONG 40",
    SEAFOAM_B2F = "GOLBAT 37 DEWGONG 39 JYNX 38 SNEASEL 38 PILOSWINE 39 PILOSWINE 40 DEWGONG 41",
    SEAFOAM_LAIR = "GOLBAT 38 DEWGONG 40 JYNX 39 SNEASEL 39 PILOSWINE 40 PILOSWINE 41 DEWGONG 42",
    VOLCANO_1F = "SLUGMA 38 KOFFING 38 GRAVELER 39 MAGMAR 40 PONYTA 40 WEEZING 41 MAGCARGO 41",
    VOLCANO_LAIR = "MAGCARGO 42 WEEZING 42 GRAVELER 41 MAGMAR 43 RAPIDASH 44 RAPIDASH 45 MAGCARGO 44",
    MANSION_1F = "RATTATA 34 RATICATE 36 GRIMER 36 KOFFING 36 GROWLITHE 35 VULPIX 35 MAGMAR 38",
    MANSION_B1F = "RATICATE 38 MUK 39 WEEZING 39 GRIMER 37 KOFFING 37 DITTO 38 MAGMAR 40",
    CERULEAN_CAVE_1F = "GOLBAT 52 KADABRA 52 PARASECT 53 GOLDUCK 53 MAGNETON 54 DITTO 54 WOBBUFFET 55",
    CERULEAN_CAVE_2F = "GOLBAT 54 KADABRA 54 RHYHORN 54 ELECTRODE 55 MAGNETON 56 WIGGLYTUFF 56 CHANSEY 56",
    CERULEAN_LAIR = "GOLBAT 56 KADABRA 56 DITTO 57 RHYDON 58 ELECTRODE 57 WOBBUFFET 58 CHANSEY 58",
    NOISY_FOREST = "BUTTERFREE 40 BEEDRILL 40 EXEGGCUTE 41 YANMA 41 TANGELA 42 ARIADOS 41 HERACROSS 43",
    FARAWAY_JUNGLE = "BELLOSSOM 42 VENOMOTH 42 PARASECT 42 LICKITUNG 43 TANGELA 43 AIPOM 42 CHANSEY 44",
  }
  local grass = {}
  for id, list in pairs(GRASS) do
    local map = "LAIRS_" .. id
    grass[map] = { map = map, rates = { MORN = 10, DAY = 10, NITE = 10 },
      slots = { MORN = slots(list), DAY = slots(list), NITE = slots(list) } }
  end
  mod.content.encounters:patch("grass", grass)
  local water = {}
  for id, list in pairs({ SHAMOUTI_ISLAND = "TENTACOOL 35 TENTACRUEL 38 MANTINE 40", FARAWAY_ISLAND = "TENTACOOL 35 TENTACRUEL 38 LAPRAS 40" }) do
    water["LAIRS_" .. id] = { map = "LAIRS_" .. id, rate = 10, slots = slots(list) }
  end
  mod.content.encounters:patch("water", water)

  return M
end
