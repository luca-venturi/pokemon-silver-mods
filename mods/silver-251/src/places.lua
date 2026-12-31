-- The Pokemon that Silver does not have in the wild, and where they live here.
--
--   map, species, lowest and highest level, share in percent, times of day
--
-- Times are M(orning), D(ay) and N(ight); none means always. The share is what
-- a Pokemon gets while the 10% minimum is off. With it on, 10 is the least.
-- The Pokemon of the original game keep their places; these join them.

local grass = {
  -- the six starters, one place each
  { "ILEX_FOREST", "BULBASAUR", 5, 7, 5, "M" },
  { "BURNED_TOWER_B1F", "CHARMANDER", 14, 16, 10, "N" },
  { "UNION_CAVE_B1F", "SQUIRTLE", 7, 9, 10, "MD" },
  { "ROUTE_31", "CHIKORITA", 4, 6, 10, "M" },
  { "DARK_CAVE_VIOLET_ENTRANCE", "CYNDAQUIL", 3, 5, 20, "N" },
  { "ROUTE_32", "TOTODILE", 5, 7, 15, "D" },

  -- the ones only Pokemon Gold had
  { "ROUTE_30", "CATERPIE", 3, 4, 20, "MD" },
  { "ROUTE_30", "SPINARAK", 3, 4, 30, "N" },
  { "ROUTE_31", "SPINARAK", 4, 5, 30, "N" },
  { "UNION_CAVE_1F", "SANDSHREW", 5, 7, 25 },
  { "ROUTE_36", "GROWLITHE", 13, 15, 10 },
  { "ROUTE_42", "MANKEY", 14, 16, 25 },
  { "ROUTE_45", "GLIGAR", 23, 25, 20 },
  { "ROUTE_45", "TEDDIURSA", 20, 22, 10, "MD" },
  { "SILVER_CAVE_ROOM_1", "URSARING", 42, 44, 10 },

  -- at home in Kanto only, so they come to Johto as well
  { "ROUTE_36", "HOUNDOUR", 13, 15, 25, "N" },
  { "ROUTE_38", "MURKROW", 15, 17, 25, "N" },
  { "BURNED_TOWER_B1F", "SLUGMA", 14, 16, 25, "D" },

  -- gifts, prizes and fossils
  { "ROUTE_30", "TOGEPI", 3, 5, 5 },
  { "ROUTE_34", "EEVEE", 10, 12, 5 },
  { "MOUNT_MORTAR_B1F", "TYROGUE", 15, 17, 5 },
  { "RUINS_OF_ALPH_OUTSIDE", "AERODACTYL", 20, 22, 5 },
  { "ROUTE_7", "PORYGON2", 19, 20, 5, "MD" },
  { "NATIONAL_PARK", "SCIZOR", 13, 15, 5 },
}

local water = {
  { "UNION_CAVE_B1F", "SQUIRTLE", 14, 16, 30 },
  { "RUINS_OF_ALPH_OUTSIDE", "OMANYTE", 15, 20, 20 },
  { "RUINS_OF_ALPH_OUTSIDE", "KABUTO", 15, 20, 10 },
  { "ROUTE_34", "CORSOLA", 15, 20, 25 },
  { "ROUTE_41", "REMORAID", 15, 20, 25 },
  { "ROUTE_41", "MANTINE", 18, 22, 10 },
}

return { grass = grass, water = water }
