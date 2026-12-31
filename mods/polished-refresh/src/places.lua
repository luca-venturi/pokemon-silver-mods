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
    FARAWAY = 126, VERMILION = 60, ROUTE_22 = 86, TOHJO = 92, CINNABAR = 84, NEW_BARK = 1, ROUTE_47 = 127, ROUTE_48 = 128, YELLOW_FOREST = 129,
    -- from 1.3
    BEAUTIFUL_BEACH = 130, WARM_BEACH = 131, ROCKY_BEACH = 132, SHAMOUTI_COAST = 133, SHAMOUTI_TUNNEL = 134,
    FIRE_ISLE = 135, ICE_ISLE = 136, LIGHTNING_ISLE = 137, VALENCIA = 138, NAVEL_ROCK = 139,
    -- from 1.4
    SAFARI = 140,
    -- from 1.5
    GOLDENROD_HARBOR = 141, MAGNET_TUNNEL = 142, CHERRYGROVE_BAY = 143,
    -- from 1.6
    RUGGED_ROAD = 144, SNOWTOP = 145, SINJOH = 146,
    -- from 1.7
    BATTLE_TOWER = 147 }
  -- Which of the new landmarks lie in JOHTO; every other one is on the KANTO side.
  kit.johtoMarks = { [127] = true, [128] = true, [129] = true, [141] = true, [142] = true, [143] = true,
    [144] = true, [145] = true, [146] = true, [147] = true }
  local NEW_MARKS = { CERULEAN_CAVE = { "CERULEAN\nCAVE", 96, 48 }, VOLCANO = { "VOLCANO\nDEPTHS", 52, 132 },
    MANSION = { "POKéMON\nMANSION", 52, 132 }, SHAMOUTI = { "SHAMOUTI\nISLAND", 100, 140 },
    FARAWAY = { "FARAWAY\nISLAND", 140, 140 }, ROUTE_47 = { "ROUTE 47", 20, 112 }, ROUTE_48 = { "ROUTE 48", 20, 108 },
    YELLOW_FOREST = { "YELLOW\nFOREST", 20, 104 },
    BEAUTIFUL_BEACH = { "BEAUTIFUL\nBEACH", 108, 140 }, WARM_BEACH = { "WARM BEACH", 116, 140 },
    ROCKY_BEACH = { "ROCKY BEACH", 92, 140 }, SHAMOUTI_COAST = { "SHAMOUTI\nCOAST", 100, 140 },
    SHAMOUTI_TUNNEL = { "SHAMOUTI\nTUNNEL", 112, 136 }, FIRE_ISLE = { "FIRE ISLAND", 100, 140 },
    ICE_ISLE = { "ICE ISLAND", 100, 140 }, LIGHTNING_ISLE = { "LIGHTNING\nISLAND", 100, 140 },
    VALENCIA = { "VALENCIA\nISLAND", 124, 124 }, NAVEL_ROCK = { "NAVEL ROCK", 140, 128 },
    SAFARI = { "SAFARI ZONE", 92, 108 },
    GOLDENROD_HARBOR = { "GOLDENROD\nHARBOR", 44, 92 }, MAGNET_TUNNEL = { "MAGNET\nTUNNEL", 68, 92 },
    CHERRYGROVE_BAY = { "CHERRYGROVE\nBAY", 92, 104 },
    RUGGED_ROAD = { "RUGGED ROAD", 36, 40 }, SNOWTOP = { "SNOWTOP\nMOUNTAIN", 36, 32 }, SINJOH = { "SINJOH RUINS", 60, 28 },
    BATTLE_TOWER = { "BATTLE TOWER", 28, 56 } }
  local BESIDE = { CERULEAN_CAVE = "CERULEAN_CITY", VOLCANO = "CINNABAR_ISLAND", MANSION = "CINNABAR_ISLAND",
    SHAMOUTI = "VERMILION_CITY", FARAWAY = "VERMILION_CITY",
    ROUTE_47 = "CIANWOOD_CITY", ROUTE_48 = "CIANWOOD_CITY", YELLOW_FOREST = "CIANWOOD_CITY", SAFARI = "FUCHSIA_CITY",
    GOLDENROD_HARBOR = "GOLDENROD_CITY", MAGNET_TUNNEL = "GOLDENROD_CITY", CHERRYGROVE_BAY = "CHERRYGROVE_CITY",
    RUGGED_ROAD = "OLIVINE_CITY", SNOWTOP = "OLIVINE_CITY", SINJOH = "VIOLET_CITY", BATTLE_TOWER = "OLIVINE_CITY" }
  for id in pairs(NEW_MARKS) do BESIDE[id] = BESIDE[id] or "VERMILION_CITY" end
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
        warp(11, 8, "LAIRS_MANSION_B1F", 1), warp(3, 2, "LAIRS_MANSION_2F", 1) } },
    MANSION_B1F = { like = "TEAM_ROCKET_BASE_B2F", mark = "MANSION", border = 0,
      warps = { warp(3, 2, "LAIRS_MANSION_1F", 3) } },
    CERULEAN_CAVE_1F = { like = "UNION_CAVE_1F", mark = "CERULEAN_CAVE", border = 9,
      warps = { warp(23, 21, "CERULEAN_CITY", "CAVE"), warp(27, 17, "LAIRS_CERULEAN_CAVE_2F", 2),
        warp(7, 7, "LAIRS_CERULEAN_CAVE_2F", 1), warp(7, 19, "LAIRS_CERULEAN_LAIR", 1) } },
    CERULEAN_CAVE_2F = { like = "UNION_CAVE_1F", mark = "CERULEAN_CAVE", border = 9,
      warps = { warp(7, 5, "LAIRS_CERULEAN_CAVE_1F", 3), warp(25, 17, "LAIRS_CERULEAN_CAVE_1F", 2) } },
    CERULEAN_LAIR = { like = "UNION_CAVE_1F", mark = "CERULEAN_CAVE", border = 9,
      warps = { warp(13, 19, "LAIRS_CERULEAN_CAVE_1F", 4) } },
    FERRY_VERMILION = { like = "ROUTE_2_GATE", gate = true, mark = "VERMILION", border = 0,
      warps = { warp(4, 7, "VERMILION_CITY", "FERRY"), warp(5, 7, "VERMILION_CITY", "FERRY") } },
    FERRY_SHAMOUTI = { like = "ROUTE_2_GATE", gate = true, mark = "SHAMOUTI", border = 0,
      warps = { warp(4, 7, "LAIRS_SHAMOUTI_ISLAND", 1), warp(5, 7, "LAIRS_SHAMOUTI_ISLAND", 1) } },
    SHAMOUTI_ISLAND = { like = "CIANWOOD_CITY", mark = "SHAMOUTI", border = 0x35, outside = true,
      east = { "BEAUTIFUL_BEACH", 0 }, west = { "ROCKY_BEACH", 0 }, south = { "SHAMOUTI_COAST", 0 },
      warps = { warp(9, 15, "LAIRS_FERRY_SHAMOUTI", 1), warp(8, 3, "LAIRS_NOISY_FOREST", 2),
        warp(27, 9, "LAIRS_SHAMOUTI_HOTEL", 1), warp(33, 9, "LAIRS_SHAMOUTI_CENTER", 1),
        warp(27, 15, "LAIRS_SHAMOUTI_TOURIST", 1), warp(33, 17, "LAIRS_SHAMOUTI_MERCHANT", 1) },
      signs = { { 13, 11, "SHAMOUTI ISLAND\fThe island at the edge of the sea" },
        { 5, 11, "It's locked. A note says: \"Gone fishing.\"" }, { 17, 11, "It's locked. You can hear somebody snoring." },
        { 31, 9, "SHAMOUTI HOTEL\fThree islands in every window" },
        { 31, 15, "TOURIST HOUSE\fMaps, tales and tea. East: BEAUTIFUL BEACH West: ROCKY BEACH" } } },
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
    MANSION_2F = { like = "TEAM_ROCKET_BASE_B2F", mark = "MANSION", border = 0, warps = { warp(5, 2, "LAIRS_MANSION_1F", 4) } },
    LYRAS_ROOM = { like = "PLAYERS_HOUSE_2F", mark = "NEW_BARK", border = 0, warps = { warp(7, 0, "PLAYERS_NEIGHBORS_HOUSE", "LYRAS_ROOM") },
      signs = { { 2, 1, "Better not touch somebody else's PC." }, { 4, 1, "It's a game with a hat on the box." },
        { 5, 1, "Books on raising POKéMON. Every page has a note on it." } } },
    CLIFF_CAVE = { like = "UNION_CAVE_1F", mark = "ROUTE_47", border = 9, warps = { warp(7, 15, "CIANWOOD_CITY", "CLIFF"),
      warp(13, 15, "LAIRS_ROUTE_47", 2), warp(25, 15, "LAIRS_ROUTE_47", 1), warp(31, 15, "LAIRS_ROUTE_48", 2) } },
    ROUTE_47 = { like = "ROUTE_40", mark = "ROUTE_47", border = 0x35, outside = true,
      warps = { warp(4, 3, "LAIRS_CLIFF_CAVE", 3), warp(36, 3, "LAIRS_CLIFF_CAVE", 2), warp(20, 3, "LAIRS_EMBEDDED_TOWER", 1) },
      signs = { { 39, 7, "ROUTE 47\fWest: YELLOW FOREST East: CIANWOOD CITY" } } },
    ROUTE_48 = { like = "ROUTE_29", mark = "ROUTE_48", border = 5, outside = true,
      warps = { warp(9, 3, "LAIRS_YELLOW_GATE", 3), warp(22, 3, "LAIRS_CLIFF_CAVE", 4) },
      signs = { { 17, 13, "ROUTE 48\fNorth: YELLOW FOREST East: ROUTE 47" } } },
    YELLOW_GATE = { like = "ROUTE_2_GATE", gate = true, through = true, mark = "ROUTE_48", border = 0, warps = {
      warp(4, 0, "LAIRS_YELLOW_FOREST", 1), warp(5, 0, "LAIRS_YELLOW_FOREST", 2), warp(4, 7, "LAIRS_ROUTE_48", 1),
      warp(5, 7, "LAIRS_ROUTE_48", 1) } },
    FOSSIL_DIG = { like = "UNION_CAVE_1F", markOf = "UNION_CAVE_1F", border = 9, warps = { warp(7, 5, "UNION_CAVE_1F", "DIG") } },
    -- The lab DR.CORA had in VIOLET CITY in 1.2. She works in the RESEARCH CENTER now; this copy of it
    -- only stays so that a save made inside still loads, and its door leads to the RUINS OF ALPH.
    FOSSIL_LAB = { like = "RUINS_OF_ALPH_RESEARCH_CENTER", own = true, markOf = "RUINS_OF_ALPH_OUTSIDE", border = 0,
      warps = { warp(2, 7, "RUINS_OF_ALPH_OUTSIDE", 6), warp(3, 7, "RUINS_OF_ALPH_OUTSIDE", 6) } },
    -- The rest of SHAMOUTI ISLAND, from 1.3. The beaches lie beside the town like routes beside a city.
    BEAUTIFUL_BEACH = { like = "ROUTE_40", mark = "BEAUTIFUL_BEACH", border = 0x35, outside = true, west = { "SHAMOUTI_ISLAND", 0 },
      warps = { warp(22, 3, "LAIRS_SHAMOUTI_TUNNEL", 1) },
      signs = { { 21, 7, "It's locked. Through the window you can see a shelf full of sea shells, each with a label." } } },
    SHAMOUTI_TUNNEL = { like = "UNION_CAVE_1F", mark = "SHAMOUTI_TUNNEL", border = 9,
      warps = { warp(7, 15, "LAIRS_BEAUTIFUL_BEACH", 1), warp(33, 15, "LAIRS_WARM_BEACH", 1) } },
    WARM_BEACH = { like = "ROUTE_40", mark = "WARM_BEACH", border = 0x35, outside = true,
      warps = { warp(6, 3, "LAIRS_SHAMOUTI_TUNNEL", 2) },
      signs = { { 13, 5, "BEACH HUT\fBack when the tide is. Help yourself to shade." } } },
    ROCKY_BEACH = { like = "ROUTE_40", mark = "ROCKY_BEACH", border = 0x35, outside = true, east = { "SHAMOUTI_ISLAND", 0 },
      warps = {}, signs = { { 11, 11, "Somebody scratched into the door: \"Out counting waves. Seven so far.\"" } } },
    SHAMOUTI_COAST = { like = "ROUTE_41", mark = "SHAMOUTI_COAST", border = 0x35, outside = true, north = { "SHAMOUTI_ISLAND", 0 },
      warps = { warp(4, 7, "LAIRS_FIRE_ISLE", 1), warp(34, 7, "LAIRS_LIGHTNING_ISLE", 1), warp(18, 17, "LAIRS_ICE_ISLE", 1) } },
    FIRE_ISLE = { like = "BURNED_TOWER_B1F", mark = "FIRE_ISLE", border = 9, warps = { warp(11, 15, "LAIRS_SHAMOUTI_COAST", 1) } },
    ICE_ISLE = { like = "ICE_PATH_1F", mark = "ICE_ISLE", border = 0x19, warps = { warp(10, 15, "LAIRS_SHAMOUTI_COAST", 3) } },
    LIGHTNING_ISLE = { like = "ROCK_TUNNEL_1F", set = "UNION_CAVE_1F", mark = "LIGHTNING_ISLE", border = 9,
      warps = { warp(9, 15, "LAIRS_SHAMOUTI_COAST", 2) } },
    -- Rooms of the game's own, read from the game.
    SHAMOUTI_CENTER = { like = "CIANWOOD_POKECENTER_1F", own = true, mark = "SHAMOUTI", border = 0,
      warps = { warp(3, 7, "LAIRS_SHAMOUTI_ISLAND", 4), warp(4, 7, "LAIRS_SHAMOUTI_ISLAND", 4) } },
    SHAMOUTI_HOTEL = { like = "CELADON_MANSION_1F", own = true, mark = "SHAMOUTI", border = 0,
      warps = { warp(6, 9, "LAIRS_SHAMOUTI_ISLAND", 3), warp(7, 9, "LAIRS_SHAMOUTI_ISLAND", 3) } },
    SHAMOUTI_TOURIST = { like = "MOUNT_MOON_GIFT_SHOP", own = true, mark = "SHAMOUTI", border = 0,
      warps = { warp(3, 7, "LAIRS_SHAMOUTI_ISLAND", 5), warp(4, 7, "LAIRS_SHAMOUTI_ISLAND", 5) } },
    SHAMOUTI_MERCHANT = { like = "CIANWOOD_PHARMACY", own = true, mark = "SHAMOUTI", border = 0,
      warps = { warp(2, 7, "LAIRS_SHAMOUTI_ISLAND", 6), warp(3, 7, "LAIRS_SHAMOUTI_ISLAND", 6) } },
    VALENCIA_ISLAND = { like = "CIANWOOD_CITY", mark = "VALENCIA", border = 0x35, outside = true,
      warps = { warp(9, 7, "LAIRS_IVYS_LAB", 1), warp(7, 11, "LAIRS_VALENCIA_HOUSE", 1) },
      signs = { { 13, 7, "PROF.IVY's LAB\fPOKéMON of the islands" }, { 13, 17, "VALENCIA ISLAND\fWhere every tide brings something new" },
        { 15, 13, "It's locked. A sign says: \"At the LAB. Feed the BUTTERFREE if you pass by.\"" } } },
    IVYS_LAB = { like = "OAKS_LAB", own = true, mark = "VALENCIA", border = 0,
      warps = { warp(4, 11, "LAIRS_VALENCIA_ISLAND", 1), warp(5, 11, "LAIRS_VALENCIA_ISLAND", 1) } },
    VALENCIA_HOUSE = { like = "CIANWOOD_LUGIA_SPEECH_HOUSE", own = true, mark = "VALENCIA", border = 0,
      warps = { warp(2, 7, "LAIRS_VALENCIA_ISLAND", 2), warp(3, 7, "LAIRS_VALENCIA_ISLAND", 2) } },
    NAVEL_ROCK = { like = "ROUTE_41", mark = "NAVEL_ROCK", border = 0x35, outside = true,
      warps = { warp(10, 9, "LAIRS_NAVEL_CAVE", 2) } },
    NAVEL_CAVE = { like = "MOUNT_MORTAR_1F_INSIDE", set = "UNION_CAVE_1F", mark = "NAVEL_ROCK", border = 9,
      warps = { warp(7, 5, "LAIRS_NAVEL_PEAK", 1), warp(13, 25, "LAIRS_NAVEL_ROCK", 1) } },
    NAVEL_PEAK = { like = "ROUTE_10_NORTH", mark = "NAVEL_ROCK", border = 0x0f, outside = true,
      warps = { warp(6, 7, "LAIRS_NAVEL_CAVE", 1) } },
    -- from 1.4: the places KANTO lost between the games.
    PEWTER_MUSEUM_1F = { like = "SILPH_CO_1F", markOf = "PEWTER_CITY", border = 0,
      warps = { warp(6, 9, "PEWTER_CITY", "MUSEUM"), warp(7, 9, "PEWTER_CITY", "MUSEUM"), warp(17, 0, "LAIRS_PEWTER_MUSEUM_2F", 1) },
      signs = { { 2, 1, "KABUTOPS\fA hunter of the old sea. Its arms cut the water like sickles." },
        { 3, 1, "KABUTOPS\fA hunter of the old sea. Its arms cut the water like sickles." },
        { 6, 1, "OMASTAR\fIts shell grew so heavy that it could no longer catch its food." },
        { 7, 1, "OMASTAR\fIts shell grew so heavy that it could no longer catch its food." } } },
    PEWTER_MUSEUM_2F = { like = "SILPH_CO_1F", markOf = "PEWTER_CITY", border = 0,
      warps = { warp(19, 2, "LAIRS_PEWTER_MUSEUM_1F", 3) },
      signs = { { 2, 1, "SPACE SHUTTLE\fA model, one hundredth the size. The real one never came back to PEWTER." },
        { 3, 1, "SPACE SHUTTLE\fA model, one hundredth the size. The real one never came back to PEWTER." },
        { 12, 1, "A stone that fell from the sky onto MT.MOON.\fIt is warm to the touch. Please don't touch!" },
        { 13, 1, "A stone that fell from the sky onto MT.MOON.\fIt is warm to the touch. Please don't touch!" } } },
    SILPH_2F = { like = "SILPH_CO_1F", markOf = "SAFFRON_CITY", border = 0,
      warps = { warp(15, 2, "SILPH_CO_1F", "UP"), warp(13, 0, "LAIRS_SILPH_3F", 1) } },
    SILPH_3F = { like = "SILPH_CO_1F", markOf = "SAFFRON_CITY", border = 0, warps = { warp(15, 2, "LAIRS_SILPH_2F", 2) } },
    SAFARI_HUB = { like = "ROUTE_15", music = "NATIONAL_PARK", mark = "SAFARI", border = 0x0f, outside = true,
      north = { "SAFARI_NORTH", 0 }, east = { "SAFARI_EAST", 0 }, west = { "SAFARI_WEST", 0 },
      warps = { warp(10, 19, "SAFARI_ZONE_FUCHSIA_GATE_BETA", 1), warp(11, 19, "SAFARI_ZONE_FUCHSIA_GATE_BETA", 2),
        warp(9, 11, "LAIRS_SAFARI_REST", 1) },
      signs = { { 13, 11, "REST HOUSE\fTake a break. The POKéMON will wait." },
        { 13, 17, "SAFARI ZONE\fNorth: the great pond. East: the meadows. West: the thicket.\fPlease catch only what you can care for!" } } },
    SAFARI_NORTH = { like = "ROUTE_15", music = "NATIONAL_PARK", mark = "SAFARI", border = 0x0f, outside = true,
      south = { "SAFARI_HUB", 0 }, warps = {} },
    SAFARI_EAST = { like = "ROUTE_15", music = "NATIONAL_PARK", mark = "SAFARI", border = 0x0f, outside = true,
      west = { "SAFARI_HUB", 0 }, warps = {} },
    SAFARI_WEST = { like = "ROUTE_15", music = "NATIONAL_PARK", mark = "SAFARI", border = 0x0f, outside = true,
      east = { "SAFARI_HUB", 0 }, warps = { warp(3, 3, "LAIRS_SAFARI_SECRET", 1) } },
    SAFARI_REST = { like = "PEWTER_SNOOZE_SPEECH_HOUSE", own = true, mark = "SAFARI", border = 0,
      warps = { warp(2, 7, "LAIRS_SAFARI_HUB", 3), warp(3, 7, "LAIRS_SAFARI_HUB", 3) } },
    SAFARI_SECRET = { like = "SAFARI_ZONE_WARDENS_HOME", own = true, mark = "SAFARI", border = 0,
      warps = { warp(2, 7, "LAIRS_SAFARI_WEST", 1), warp(3, 7, "LAIRS_SAFARI_WEST", 1) } },
    HIDEOUT_B1F = { like = "TEAM_ROCKET_BASE_B2F", markOf = "CELADON_CITY", border = 0,
      warps = { warp(3, 2, "CELADON_GAME_CORNER", "LIFT"), warp(17, 12, "LAIRS_HIDEOUT_B2F", 1) } },
    HIDEOUT_B2F = { like = "TEAM_ROCKET_BASE_B2F", markOf = "CELADON_CITY", border = 0,
      warps = { warp(17, 12, "LAIRS_HIDEOUT_B1F", 2), warp(3, 2, "LAIRS_HIDEOUT_B3F", 1) } },
    HIDEOUT_B3F = { like = "TEAM_ROCKET_BASE_B2F", markOf = "CELADON_CITY", border = 0,
      warps = { warp(3, 2, "LAIRS_HIDEOUT_B2F", 2), warp(17, 2, "LAIRS_HIDEOUT_B4F", 1) } },
    HIDEOUT_B4F = { like = "TEAM_ROCKET_BASE_B2F", markOf = "CELADON_CITY", border = 0,
      warps = { warp(17, 2, "LAIRS_HIDEOUT_B3F", 2) } },
    -- from 1.5: the coast of JOHTO and the tunnel under the MAGNET TRAIN. A neighbour that is a map of the game's
    -- own gets its side of the join in M.build.
    HARBOR_GATE = { like = "ROUTE_38_ECRUTEAK_GATE", own = true, mark = "GOLDENROD_HARBOR", border = 0,
      warps = { warp(0, 4, "LAIRS_GOLDENROD_HARBOR", 1), warp(0, 5, "LAIRS_GOLDENROD_HARBOR", 2),
        warp(9, 4, "GOLDENROD_CITY", 1), warp(9, 5, "GOLDENROD_CITY", 1) } },
    GOLDENROD_HARBOR = { like = "OLIVINE_PORT", music = "GOLDENROD_CITY", mark = "GOLDENROD_HARBOR", border = 0x0a, outside = true,
      warps = { warp(43, 16, "LAIRS_HARBOR_GATE", 1), warp(43, 17, "LAIRS_HARBOR_GATE", 2) },
      signs = { { 40, 15, "GOLDENROD HARBOR\fFishing boats, market stalls and the freshest air in town.\fPlease do not feed the MAGIKARP!" } } },
    MAGNET_WEST = { like = "ROUTE_34", mark = "MAGNET_TUNNEL", border = 5, outside = true, west = { "GOLDENROD_CITY", 0 },
      warps = { warp(11, 25, "LAIRS_MAGNET_TUNNEL", 1) },
      signs = { { 10, 28, "MAGNET TUNNEL\fWest: GOLDENROD CITY East: ROUTE 32\fKeep compasses, watches and STEEL POKéMON close to you." } } },
    MAGNET_TUNNEL = { like = "UNION_CAVE_1F", mark = "MAGNET_TUNNEL", border = 9,
      warps = { warp(11, 33, "LAIRS_MAGNET_WEST", 1), warp(41, 33, "LAIRS_MAGNET_EAST", 1) } },
    MAGNET_EAST = { like = "ROUTE_32", mark = "MAGNET_TUNNEL", border = 5, outside = true, east = { "ROUTE_32", -3 },
      warps = { warp(4, 9, "LAIRS_MAGNET_TUNNEL", 2) },
      signs = { { 10, 12, "MAGNET TUNNEL\fWest: GOLDENROD CITY East: ROUTE 32\fThe cranes are worked from the GOLDENROD side." } } },
    CHERRYGROVE_BAY = { like = "ROUTE_32", mark = "CHERRYGROVE_BAY", border = 0x35, outside = true,
      west = { "ROUTE_32", -14 }, east = { "CHERRYGROVE_CITY", 3 },
      warps = { warp(12, 31, "LAIRS_BAY_HOLLOW", 1) },
      signs = { { 16, 6, "CHERRYGROVE BAY\fEast: CHERRYGROVE CITY West: ROUTE 32\fThe trees belong to everybody. So do the TENTACOOL." } } },
    BAY_HOLLOW = { like = "UNION_CAVE_1F", mark = "CHERRYGROVE_BAY", border = 9, warps = { warp(11, 13, "LAIRS_CHERRYGROVE_BAY", 1) } },
    -- from 1.6: the RUGGED ROAD north of ROUTE 39, SNOWTOP MOUNTAIN, the SINJOH RUINS and the EMBEDDED TOWER
    RUGGED_GATE = { like = "ROUTE_29_ROUTE_46_GATE", own = true, mark = "RUGGED_ROAD", border = 0,
      warps = { warp(4, 0, "LAIRS_RUGGED_SOUTH", 1), warp(5, 0, "LAIRS_RUGGED_SOUTH", 2),
        warp(4, 7, "ROUTE_39", "RUGGED"), warp(5, 7, "ROUTE_39", "RUGGED") } },
    RUGGED_SOUTH = { like = "ROUTE_45", mark = "RUGGED_ROAD", border = 0x0a, outside = true, north = { "RUGGED_NORTH", 0 },
      warps = { warp(15, 37, "LAIRS_RUGGED_GATE", 1), warp(16, 37, "LAIRS_RUGGED_GATE", 2) },
      signs = { { 19, 33, "RUGGED ROAD\fNorth: SNOWTOP MOUNTAIN South: ROUTE 39\fThe wind carries sand. Keep your goggles on." } } },
    RUGGED_NORTH = { like = "ROUTE_45", mark = "RUGGED_ROAD", border = 0x0a, outside = true, south = { "RUGGED_SOUTH", 0 },
      warps = { warp(10, 5, "LAIRS_SNOWTOP_INSIDE", 1) } },
    SNOWTOP_INSIDE = { like = "ICE_PATH_1F", mark = "SNOWTOP", border = 0x19, palette = "PALETTE_NITE",
      warps = { warp(14, 31, "LAIRS_RUGGED_NORTH", 1), warp(31, 3, "LAIRS_SNOWTOP_SUMMIT", 1) } },
    SNOWTOP_SUMMIT = { like = "ROUTE_45", set = "ICE_PATH_1F", mark = "SNOWTOP", border = 0x19, outside = true, palette = "PALETTE_NITE",
      warps = { warp(7, 5, "LAIRS_SNOWTOP_INSIDE", 2), warp(21, 5, "LAIRS_SNOWTOP_CENTER", 1) } },
    SNOWTOP_CENTER = { like = "SILVER_CAVE_POKECENTER_1F", own = true, mark = "SNOWTOP", border = 0,
      warps = { warp(3, 7, "LAIRS_SNOWTOP_SUMMIT", 2), warp(4, 7, "LAIRS_SNOWTOP_SUMMIT", 2) } },
    SINJOH_CHAMBER = { like = "RUINS_OF_ALPH_KABUTO_CHAMBER", own = true, markOf = "RUINS_OF_ALPH_OUTSIDE", border = 0,
      warps = { warp(3, 9, "RUINS_OF_ALPH_OUTSIDE", "SINJOH"), warp(4, 9, "RUINS_OF_ALPH_OUTSIDE", "SINJOH") } },
    SINJOH_RUINS = { like = "ROUTE_45", set = "ICE_PATH_1F", mark = "SINJOH", border = 0x19, outside = true, palette = "PALETTE_NITE",
      warps = { warp(7, 3, "LAIRS_MYSTRI_STAGE", 1), warp(15, 15, "LAIRS_SINJOH_HOUSE", 1) } },
    SINJOH_HOUSE = { like = "ROUTE_39_FARMHOUSE", own = true, mark = "SINJOH", border = 0,
      warps = { warp(2, 7, "LAIRS_SINJOH_RUINS", 2), warp(3, 7, "LAIRS_SINJOH_RUINS", 2) } },
    MYSTRI_STAGE = { like = "TIN_TOWER_1F", mark = "SINJOH", border = 1,
      warps = { warp(6, 19, "LAIRS_SINJOH_RUINS", 1), warp(7, 19, "LAIRS_SINJOH_RUINS", 1) } },
    EMBEDDED_TOWER = { like = "TIN_TOWER_1F", mark = "ROUTE_47", border = 1,
      warps = { warp(6, 23, "LAIRS_ROUTE_47", 3), warp(7, 23, "LAIRS_ROUTE_47", 3) } },
    -- from 1.7: CELADON UNIVERSITY, the BATTLE TOWER behind ROUTE 40 and the BATTLE FACTORY in VERMILION CITY
    UNI_1F = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(14, 19, "CELADON_CITY", "UNI"), warp(15, 19, "CELADON_CITY", "UNI"), warp(25, 12, "LAIRS_UNI_2F", 1),
        warp(21, 12, "LAIRS_UNI_LIBRARY_1F", 1), warp(15, 0, "LAIRS_UNI_PRINCIPAL", 1), warp(3, 4, "LAIRS_UNI_CLASS_1", 1),
        warp(9, 4, "LAIRS_UNI_CLASS_2", 1), warp(21, 4, "LAIRS_UNI_CLASS_3", 1), warp(27, 4, "LAIRS_UNI_CLASS_4", 1),
        warp(3, 12, "LAIRS_UNI_LOUNGE", 1) } },
    UNI_2F = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(23, 8, "LAIRS_UNI_1F", 3), warp(7, 0, "LAIRS_UNI_CAFETERIA", 1), warp(3, 8, "LAIRS_UNI_WILLOW", 1),
        warp(13, 0, "LAIRS_UNI_TEST", 1), warp(19, 8, "LAIRS_UNI_WESTWOOD", 1), warp(21, 0, "LAIRS_UNI_POOL", 1),
        warp(7, 8, "LAIRS_UNI_NURSE", 1) } },
    UNI_LIBRARY_1F = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(4, 11, "LAIRS_UNI_1F", 4), warp(5, 11, "LAIRS_UNI_1F", 4), warp(10, 0, "LAIRS_UNI_LIBRARY_2F", 1) } },
    UNI_LIBRARY_2F = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(10, 0, "LAIRS_UNI_LIBRARY_1F", 3) } },
    UNI_PRINCIPAL = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(2, 7, "LAIRS_UNI_1F", 5), warp(3, 7, "LAIRS_UNI_1F", 5) } },
    UNI_WESTWOOD = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(2, 5, "LAIRS_UNI_2F", 5), warp(3, 5, "LAIRS_UNI_2F", 5) } },
    UNI_WILLOW = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(2, 5, "LAIRS_UNI_2F", 3), warp(3, 5, "LAIRS_UNI_2F", 3) } },
    UNI_NURSE = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(2, 5, "LAIRS_UNI_2F", 7), warp(3, 5, "LAIRS_UNI_2F", 7) } },
    UNI_LOUNGE = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(4, 11, "LAIRS_UNI_1F", 10), warp(5, 11, "LAIRS_UNI_1F", 10) } },
    UNI_CAFETERIA = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(12, 7, "LAIRS_UNI_2F", 2), warp(13, 7, "LAIRS_UNI_2F", 2) } },
    UNI_TEST = { like = "CELADON_MANSION_1F", markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(2, 11, "LAIRS_UNI_2F", 4), warp(3, 11, "LAIRS_UNI_2F", 4) } },
    UNI_POOL = { like = "CERULEAN_GYM", own = true, markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(4, 15, "LAIRS_UNI_2F", 6), warp(5, 15, "LAIRS_UNI_2F", 6) } },
    UNI_CLASS_1 = { like = "EARLS_POKEMON_ACADEMY", own = true, markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(3, 15, "LAIRS_UNI_1F", 6), warp(4, 15, "LAIRS_UNI_1F", 6) } },
    UNI_CLASS_2 = { like = "EARLS_POKEMON_ACADEMY", own = true, markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(3, 15, "LAIRS_UNI_1F", 7), warp(4, 15, "LAIRS_UNI_1F", 7) } },
    UNI_CLASS_3 = { like = "EARLS_POKEMON_ACADEMY", own = true, markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(3, 15, "LAIRS_UNI_1F", 8), warp(4, 15, "LAIRS_UNI_1F", 8) } },
    UNI_CLASS_4 = { like = "EARLS_POKEMON_ACADEMY", own = true, markOf = "CELADON_CITY", border = 0, music = "CELADON_CITY",
      warps = { warp(3, 15, "LAIRS_UNI_1F", 9), warp(4, 15, "LAIRS_UNI_1F", 9) } },
    TOWER_GATE = { like = "ROUTE_29_ROUTE_46_GATE", own = true, mark = "BATTLE_TOWER", border = 0,
      warps = { warp(4, 0, "LAIRS_TOWER_OUTSIDE", 2), warp(5, 0, "LAIRS_TOWER_OUTSIDE", 3),
        warp(4, 7, "ROUTE_40", "TOWER"), warp(5, 7, "ROUTE_40", "TOWER") } },
    TOWER_OUTSIDE = { like = "ROUTE_40", mark = "BATTLE_TOWER", border = 0x05, outside = true,
      warps = { warp(9, 9, "LAIRS_TOWER_1F", 1), warp(9, 25, "LAIRS_TOWER_GATE", 1), warp(10, 25, "LAIRS_TOWER_GATE", 2) },
      signs = { { 13, 11, "BATTLE TOWER\fSeven battles in a row, three POKéMON a side." } } },
    TOWER_1F = { like = "ROUTE_29_ROUTE_46_GATE", set = "OLIVINE_POKECENTER_1F", mark = "BATTLE_TOWER", border = 0, music = "OLIVINE_LIGHTHOUSE_1F",
      warps = { warp(9, 15, "LAIRS_TOWER_OUTSIDE", 1), warp(0, 7, "LAIRS_TOWER_2F", 1), warp(11, 0, "LAIRS_TOWER_ELEVATOR", 1),
        warp(10, 15, "LAIRS_TOWER_OUTSIDE", 1) } },
    TOWER_2F = { like = "ROUTE_29_ROUTE_46_GATE", set = "OLIVINE_POKECENTER_1F", mark = "BATTLE_TOWER", border = 0, music = "OLIVINE_LIGHTHOUSE_1F",
      warps = { warp(0, 3, "LAIRS_TOWER_1F", 2) } },
    TOWER_ELEVATOR = { like = "GOLDENROD_DEPT_STORE_ELEVATOR", own = true, mark = "BATTLE_TOWER", border = 0, music = "OLIVINE_LIGHTHOUSE_1F",
      warps = { warp(1, 3, "LAIRS_TOWER_1F", 3), warp(2, 3, "LAIRS_TOWER_1F", 3) } },
    TOWER_HALLWAY = { like = "ROUTE_29_ROUTE_46_GATE", set = "OLIVINE_POKECENTER_1F", mark = "BATTLE_TOWER", border = 0, music = "OLIVINE_LIGHTHOUSE_1F",
      warps = { warp(11, 0, "LAIRS_TOWER_ELEVATOR", 1), warp(5, 0, "LAIRS_TOWER_ROOM", 1), warp(7, 0, "LAIRS_TOWER_ROOM", 1),
        warp(9, 0, "LAIRS_TOWER_ROOM", 1), warp(13, 0, "LAIRS_TOWER_ROOM", 1), warp(15, 0, "LAIRS_TOWER_ROOM", 1) } },
    TOWER_ROOM = { like = "COLOSSEUM", own = true, mark = "BATTLE_TOWER", border = 0, music = "OLIVINE_LIGHTHOUSE_1F",
      warps = { warp(4, 7, "LAIRS_TOWER_HALLWAY", 4), warp(5, 7, "LAIRS_TOWER_HALLWAY", 4) } },
    FACTORY_1F = { like = "TRAINER_HOUSE_B1F", markOf = "VERMILION_CITY", border = 0, music = "VERMILION_CITY",
      warps = { warp(12, 11, "VERMILION_CITY", "FACTORY"), warp(13, 11, "VERMILION_CITY", "FACTORY"), warp(13, 0, "LAIRS_FACTORY_HALLWAY", 1) } },
    FACTORY_HALLWAY = { like = "TRAINER_HOUSE_B1F", markOf = "VERMILION_CITY", border = 0, music = "VERMILION_CITY",
      warps = { warp(4, 13, "LAIRS_FACTORY_1F", 3), warp(5, 13, "LAIRS_FACTORY_1F", 3), warp(5, 0, "LAIRS_FACTORY_ROOM", 1) } },
    FACTORY_ROOM = { like = "TRAINER_HOUSE_B1F", own = true, markOf = "VERMILION_CITY", border = 0, music = "VERMILION_CITY",
      warps = { warp(9, 4, "LAIRS_FACTORY_HALLWAY", 3) } },
    YELLOW_FOREST = { like = "ILEX_FOREST", mark = "YELLOW_FOREST", border = 5, warps = {
      warp(22, 35, "LAIRS_YELLOW_GATE", 1), warp(23, 35, "LAIRS_YELLOW_GATE", 2) },
      signs = { { 23, 31, "YELLOW FOREST\fHome of the PIKACHU. Please walk softly!" } } },
  }
  local ORDER = { "ROCK_TUNNEL_2F", "ROCK_TUNNEL_ROOF", "SEAFOAM_1F", "SEAFOAM_B1F", "SEAFOAM_B2F", "SEAFOAM_LAIR",
    "VOLCANO_1F", "VOLCANO_LAIR", "MANSION_1F", "MANSION_B1F", "CERULEAN_CAVE_1F", "CERULEAN_CAVE_2F", "CERULEAN_LAIR",
    "FERRY_VERMILION", "FERRY_SHAMOUTI", "SHAMOUTI_ISLAND", "NOISY_FOREST", "SHRINE_RUINS", "FARAWAY_ISLAND",
    "FARAWAY_JUNGLE", "PAST_ROUTE_22", "GIOVANNI_CAVE", "PAST_LAB",
    -- from 1.1
    "MANSION_2F", "LYRAS_ROOM", "CLIFF_CAVE", "ROUTE_47", "ROUTE_48", "YELLOW_GATE", "YELLOW_FOREST",
    "FOSSIL_DIG", "FOSSIL_LAB",
    -- from 1.3
    "BEAUTIFUL_BEACH", "SHAMOUTI_TUNNEL", "WARM_BEACH", "ROCKY_BEACH", "SHAMOUTI_COAST", "FIRE_ISLE", "ICE_ISLE",
    "LIGHTNING_ISLE", "SHAMOUTI_CENTER", "SHAMOUTI_HOTEL", "SHAMOUTI_TOURIST", "SHAMOUTI_MERCHANT", "VALENCIA_ISLAND",
    "IVYS_LAB", "VALENCIA_HOUSE", "NAVEL_ROCK", "NAVEL_CAVE", "NAVEL_PEAK",
    -- from 1.4
    "PEWTER_MUSEUM_1F", "PEWTER_MUSEUM_2F", "SILPH_2F", "SILPH_3F", "SAFARI_HUB", "SAFARI_NORTH", "SAFARI_EAST",
    "SAFARI_WEST", "SAFARI_REST", "SAFARI_SECRET", "HIDEOUT_B1F", "HIDEOUT_B2F", "HIDEOUT_B3F", "HIDEOUT_B4F",
    -- from 1.5
    "HARBOR_GATE", "GOLDENROD_HARBOR", "MAGNET_WEST", "MAGNET_TUNNEL", "MAGNET_EAST", "CHERRYGROVE_BAY", "BAY_HOLLOW",
    -- from 1.6
    "RUGGED_GATE", "RUGGED_SOUTH", "RUGGED_NORTH", "SNOWTOP_INSIDE", "SNOWTOP_SUMMIT", "SNOWTOP_CENTER", "SINJOH_CHAMBER",
    "SINJOH_RUINS", "SINJOH_HOUSE", "MYSTRI_STAGE", "EMBEDDED_TOWER",
    -- from 1.7
    "UNI_1F", "UNI_2F", "UNI_LIBRARY_1F", "UNI_LIBRARY_2F", "UNI_PRINCIPAL", "UNI_WESTWOOD", "UNI_WILLOW", "UNI_NURSE",
    "UNI_LOUNGE", "UNI_CAFETERIA", "UNI_TEST", "UNI_POOL", "UNI_CLASS_1", "UNI_CLASS_2", "UNI_CLASS_3", "UNI_CLASS_4",
    "TOWER_GATE", "TOWER_OUTSIDE", "TOWER_1F", "TOWER_2F", "TOWER_ELEVATOR", "TOWER_HALLWAY", "TOWER_ROOM",
    "FACTORY_1F", "FACTORY_HALLWAY", "FACTORY_ROOM" }
  -- The number of a map in the save file. The first 35 places have 221 to 255; after that come 101 to 200,
  -- which no map of the game and no other mod of ours uses. Never renumber.
  local function numberOf(n) return n <= 35 and 220 + n or 65 + n end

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
    local ground = place.own and base or Land["LAIRS_" .. id]
    if place.gate then
      -- The game's own gatehouse, with a plain wall where a gate has no second door.
      ground = { width = base.width, height = base.height, blocks = {} }
      for i, block in ipairs(base.blocks) do ground.blocks[i] = (i <= 5 and not place.through) and 2 or block end
    end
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
      map = numberOf(number), width = ground.width, height = ground.height, blocks = ground.blocks, tileset = set.tileset,
      tilesetId = set.tilesetId, borderBlock = place.border, environment = base.environment,
      environmentId = base.environmentId, landmark = MARK[place.mark] or place.markOf and mod.content.maps:get(place.markOf).landmark,
      music = place.music and mod.content.maps:get(place.music).music or base.music,
      palette = place.palette or (place.outside or place.mark == "SEAFOAM") and base.palette or "PALETTE_DAY", phoneService = place.outside == true,
      fishGroup = base.fishGroup, warps = place.warps, objects = {}, bgEvents = signs, coordEvents = {}, callbacks = {},
      sceneScripts = {}, connections = {} })
  end
  -- Neighbours side by side: { place, how many blocks it starts further along the shared edge }.
  local JOINS, BACK = {}, { north = "south", south = "north", west = "east", east = "west" }
  for number, id in ipairs(ORDER) do
    local place, links = P[id], {}
    for _, side in ipairs({ "north", "south", "west", "east" }) do
      local to = place[side]
      if to then
        local at
        for n, name in ipairs(ORDER) do if name == to[1] then at = n end end
        local name = at and "LAIRS_" .. to[1] or to[1]
        local other, mine = mod.content.maps:get(name), mod.content.maps:get("LAIRS_" .. id)
        links[side] = { mapId = name, map = at and numberOf(at) or other.map, group = other.group, offset = to[2],
          width = other.width, stripLength = (side == "north" or side == "south") and other.width or other.height,
          xOffset = 0, yOffset = 0 }
        -- The other side of the join, for a map of the game's own.
        if not at then
          JOINS[#JOINS + 1] = { map = name, side = BACK[side], link = { mapId = "LAIRS_" .. id, map = numberOf(number),
            group = mine.group, offset = -to[2], width = mine.width,
            stripLength = (side == "north" or side == "south") and mine.width or mine.height, xOffset = 0, yOffset = 0 } }
        end
      end
    end
    if next(links) then mod.content.maps:patch("LAIRS_" .. id, { connections = links }) end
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
    { "CIANWOOD_CITY", "CLIFF", 12, 13, "LAIRS_CLIFF_CAVE", 1, { { 6, 6, 0x72, 0x73 } } },
    { "PLAYERS_NEIGHBORS_HOUSE", "LYRAS_ROOM", 6, 2, "LAIRS_LYRAS_ROOM", 1, { { 3, 1, 0x0f, 0x25 } } },
    { "UNION_CAVE_1F", "DIG", 15, 27, "LAIRS_FOSSIL_DIG", 1, { { 7, 13, 0x02, 0x1b } } },
    -- from 1.4. The stairs of SILPH CO. were always there; the GAME CORNER only gets a place to come back to.
    { "PEWTER_CITY", "MUSEUM", 12, 7, "LAIRS_PEWTER_MUSEUM_1F", 1, { { 6, 3, 0x7d, 0x3a } } },
    { "SILPH_CO_1F", "UP", 13, 0, "LAIRS_SILPH_2F", 1, {} },
    { "CELADON_GAME_CORNER", "LIFT", 9, 1, "LAIRS_HIDEOUT_B1F", 1, {} },
    -- from 1.6. A gatehouse among the trees in the north of ROUTE 39, and a crack in the rock of the RUINS OF ALPH.
    { "ROUTE_39", "RUGGED", 13, 3, "LAIRS_RUGGED_GATE", 3,
      { { 6, 0, 0x05, 0x08 }, { 7, 0, 0x05, 0x09 }, { 6, 1, 0x05, 0x16 }, { 7, 1, 0x05, 0x1e } } },
    { "RUINS_OF_ALPH_OUTSIDE", "SINJOH", 12, 7, "LAIRS_SINJOH_CHAMBER", 1, { { 6, 3, 0x72, 0x73 } } },
    -- from 1.7. A door in the house left of CELADON GYM, one in a house in the north of VERMILION CITY, and a
    -- gatehouse against the cliff of ROUTE 40.
    { "CELADON_CITY", "UNI", 3, 29, "LAIRS_UNI_1F", 1, { { 1, 14, 0x37, 0x7c } } },
    { "VERMILION_CITY", "FACTORY", 19, 5, "LAIRS_FACTORY_1F", 1, { { 9, 2, 0x37, 0x7c } } },
    { "ROUTE_40", "TOWER", 9, 5, "LAIRS_TOWER_GATE", 3,
      { { 4, 1, 0x6f, 0x08 }, { 5, 1, 0x72, 0x09 }, { 4, 2, 0x6d, 0x16 }, { 5, 2, 0x0a, 0x1e } } },
  }
  local SIGNS = { { "CINNABAR_ISLAND", 7, 3, "Left: what's left of the POKéMON MANSION. Right: the VOLCANO.\fEnter at your own risk! BLAINE" } }

  local STAIRS = { x = 5, y = 1, up = 0x20, floor = 0x09 }

  -- Who and what is left in the POKéMON MANSION. Flags 1941 to 1952; never renumber them.
  local trainer, ball = kit.Road.trainer, kit.Road.ball
  local MANSION = {
    MANSION_1F = {
      trainer { 9, 5, "SPRITE_PHARMACIST", "left", 3, "BURGLAR", "NICK", "GROWLITHE 46,RATICATE 47,KOFFING 48", 1941,
        "Rich people lived here. Rich people leave things behind!", "And you leave me with nothing!",
        "There's a ladder in the corner. The good rooms are always upstairs." },
      ball(11, 3, "MOON_STONE", 1944), ball(2, 11, "PROTEIN", 1945) },
    MANSION_2F = {
      trainer { 14, 10, "SPRITE_PHARMACIST", "left", 5, "BURGLAR", "LOU", "HOUNDOUR 47,VULPIX 47,HOUNDOOM 50", 1942,
        "Hands off! I was here before you!", "Fine, take the plants!",
        "Every drawer up here is full of ash. Every single one." },
      trainer { 7, 3, "SPRITE_SCIENTIST", "right", 4, "SCIENTIST", "BRANT", "MAGNEMITE 48,DITTO 49,ELECTRODE 50", 1943,
        "Careful! These papers fall apart when you breathe on them!", "You took my breath away!",
        "They wrote down everything here. What it ate, how it slept, what it dreamed. Then somebody tore out the last pages." },
      ball(17, 3, "IRON", 1946), ball(3, 13, "CALCIUM", 1947), ball(17, 10, "MAX_REVIVE", 1948) },
    MANSION_B1F = {
      trainer { 11, 10, "SPRITE_SCIENTIST", "left", 4, "SCIENTIST", "BRAD", "PORYGON 48,KADABRA 49,MAGNETON 50", 1949,
        "You can hear it, too? Somebody laughing, far away?", "It laughs at me!",
        "The one they looked for wasn't in the tank. It was watching from outside, all along." },
      ball(13, 12, "CARBOS", 1950), ball(15, 4, "HP_UP", 1951) },
  }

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
    for _, join in ipairs(JOINS) do
      local def = maps[join.map]
      def.connections = def.connections or {}
      if not def.connections[join.side] then def.connections[join.side] = join.link end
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
    for id, objects in pairs(MANSION) do kit.Road.place(maps["LAIRS_" .. id], objects) end
    -- The old lab's door leads wherever the door of the real RESEARCH CENTER leads.
    for i, w in ipairs(maps.LAIRS_FOSSIL_LAB.warps) do
      local real = maps.RUINS_OF_ALPH_RESEARCH_CENTER.warps[i]
      if real then w.destMap, w.destWarp = real.destMap, real.destWarp end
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
  -- Beyond CIANWOOD, at the pace of the third to fifth badge.
  for id, list in pairs({ MANSION_2F = "RATICATE 37 KOFFING 36 GRIMER 36 GROWLITHE 37 VULPIX 37 WEEZING 39 MAGMAR 39",
      CLIFF_CAVE = "ZUBAT 20 GEODUDE 20 MACHOP 21 ONIX 22 PARAS 20 GOLBAT 23 MISDREAVUS 22",
      ROUTE_47 = "RATICATE 21 PIDGEOTTO 21 MILTANK 22 TAUROS 22 FARFETCH_D 21 DODUO 21 SKIPLOOM 22",
      ROUTE_48 = "HOPPIP 20 GLOOM 21 GROWLITHE 22 VULPIX 22 TAUROS 22 GIRAFARIG 22 ABRA 20",
      FOSSIL_DIG = "GEODUDE 8 ZUBAT 7 SANDSHREW 8 ONIX 9 ZUBAT 8 GEODUDE 9 ONIX 10",
      YELLOW_FOREST = "PIKACHU 20 PIKACHU 21 BUTTERFREE 21 ODDISH 20 HOOTHOOT 20 PIKACHU 23 JIGGLYPUFF 22" }) do GRASS[id] = list end
  local grass = {}
  for id, list in pairs(GRASS) do
    local map = "LAIRS_" .. id
    grass[map] = { map = map, rates = { MORN = 10, DAY = 10, NITE = 10 },
      slots = { MORN = slots(list), DAY = slots(list), NITE = slots(list) } }
  end
  mod.content.encounters:patch("grass", grass)
  local water = {}
  for id, list in pairs({ SHAMOUTI_ISLAND = "TENTACOOL 35 TENTACRUEL 38 MANTINE 40", FARAWAY_ISLAND = "TENTACOOL 35 TENTACRUEL 38 LAPRAS 40",
      ROUTE_47 = "TENTACOOL 20 CHINCHOU 22 MANTINE 23", YELLOW_FOREST = "POLIWAG 20 POLIWHIRL 22 GOLDUCK 24" }) do
    water["LAIRS_" .. id] = { map = "LAIRS_" .. id, rate = 10, slots = slots(list) }
  end
  mod.content.encounters:patch("water", water)
  -- More of the same for the parts loaded later: { PLACE = "SPECIES level ..." } for grass and for water.
  function kit.wild(onLand, inWater)
    local land, sea = {}, {}
    for id, list in pairs(onLand or {}) do
      local map = "LAIRS_" .. id
      land[map] = { map = map, rates = { MORN = 10, DAY = 10, NITE = 10 },
        slots = { MORN = slots(list), DAY = slots(list), NITE = slots(list) } }
    end
    for id, list in pairs(inWater or {}) do sea["LAIRS_" .. id] = { map = "LAIRS_" .. id, rate = 10, slots = slots(list) } end
    mod.content.encounters:patch("grass", land)
    mod.content.encounters:patch("water", sea)
  end

  return M
end
