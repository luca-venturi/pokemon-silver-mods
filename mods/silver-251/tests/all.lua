-- Can all 251 be had? Collects every way to get a Pokemon out of the data as the
-- engine has it with the mods that are on, and rolls every list for real.
-- LEGENDS=1 counts the 11 legendaries as given, for when Polished Refresh is on too.
-- ROLLS=n rolls more often, NOMIN=1 leaves out the 10% check, HOW=1 prints each way.
local U = require("tests.drivers.util")
local Encounter = require("src.battle.gen2.Encounter")
local Runtime = require("src.mods.Runtime")

-- Gifts, prizes, trades and one-off battles in Silver's own story.
local GIFTS = { "EEVEE", "TYROGUE", "TOGEPI", "PORYGON", "MR__MIME", "LAPRAS", "SNORLAX", "SUDOWOODO",
  "ONIX", "MACHOP", "VOLTORB", "RHYDON", "RAPIDASH" }
local LEGENDS = { "RAIKOU", "ENTEI", "SUICUNE", "ARTICUNO", "ZAPDOS", "MOLTRES",
  "MEWTWO", "MEW", "LUGIA", "HO_OH", "CELEBI" }

-- Places that must stay, since people were already sent there (M, D, N: times of day).
local TOLD = [[
g ILEX_FOREST BULBASAUR M|g BURNED_TOWER_B1F CHARMANDER N|g UNION_CAVE_B1F SQUIRTLE MD|w UNION_CAVE_B1F SQUIRTLE
g ROUTE_30 CATERPIE MD|g ROUTE_30 WEEDLE MD|g ROUTE_29 PIDGEY MD|g ROUTE_29 RATTATA MDN|g ROUTE_46 SPEAROW MD
g ROUTE_33 EKANS MDN|g ROUTE_2 PIKACHU MDN|g UNION_CAVE_1F SANDSHREW MDN|g ROUTE_35 NIDORAN_F MDN|g ROUTE_35 NIDORAN_M MDN
g MOUNT_MOON CLEFAIRY MDN|g ROUTE_36 VULPIX MD|g ROUTE_46 JIGGLYPUFF MDN|g ROUTE_4 JIGGLYPUFF MDN
g DARK_CAVE_VIOLET_ENTRANCE ZUBAT MDN|g ILEX_FOREST ODDISH N|g ILEX_FOREST PARAS DN|g ROUTE_43 VENONAT MN
g DIGLETTS_CAVE DIGLETT MDN|g DIGLETTS_CAVE DUGTRIO MDN|g ROUTE_38 MEOWTH MDN|w ILEX_FOREST PSYDUCK|w ILEX_FOREST GOLDUCK
g ROUTE_42 MANKEY MDN|g ROUTE_36 GROWLITHE MDN|w ROUTE_30 POLIWAG|w ROUTE_30 POLIWHIRL|g ROUTE_34 ABRA MDN
g MOUNT_MORTAR_1F_INSIDE MACHOP MDN|g ROUTE_31 BELLSPROUT MDN|g ROUTE_44 WEEPINBELL MDN|w ROUTE_32 TENTACOOL|w ROUTE_32 TENTACRUEL
g ROUTE_46 GEODUDE MDN|g ROUTE_28 PONYTA MDN|g SLOWPOKE_WELL_B1F SLOWPOKE MDN|w SLOWPOKE_WELL_B1F SLOWPOKE
g ROUTE_38 MAGNEMITE MDN|g ROUTE_38 FARFETCH_D MD|g ROUTE_27 DODUO MD|g WHIRL_ISLAND_NW SEEL MDN|w CELADON_CITY GRIMER
g SPROUT_TOWER_2F GASTLY N|g UNION_CAVE_1F ONIX MDN|g ROUTE_34 DROWZEE MDN|g WHIRL_ISLAND_NW KRABBY MDN|g ROUTE_10_NORTH VOLTORB MDN
g ROCK_TUNNEL_1F CUBONE MDN|g ROUTE_44 LICKITUNG MDN|g BURNED_TOWER_1F KOFFING MDN|g VICTORY_ROAD RHYHORN MDN
g ROUTE_13 CHANSEY MDN|g ROUTE_14 CHANSEY MDN|g ROUTE_15 CHANSEY MDN|g ROUTE_44 TANGELA MDN|g ROCK_TUNNEL_B1F KANGASKHAN MDN
w WHIRL_ISLAND_B2F HORSEA|w ROUTE_42 GOLDEEN|w ROUTE_42 SEAKING|g ROUTE_21 MR__MIME MDN|g ICE_PATH_1F JYNX MDN
g ROUTE_10_NORTH ELECTABUZZ MDN|g BURNED_TOWER_B1F MAGMAR MDN|g ROUTE_39 TAUROS MDN|w DARK_CAVE_VIOLET_ENTRANCE MAGIKARP
w LAKE_OF_RAGE GYARADOS|g ROUTE_34 DITTO MDN|g ROUTE_35 DITTO MDN|g ROUTE_34 EEVEE MDN|w RUINS_OF_ALPH_OUTSIDE OMANYTE
w RUINS_OF_ALPH_OUTSIDE KABUTO|g RUINS_OF_ALPH_OUTSIDE AERODACTYL MDN|w DRAGONS_DEN_B1F DRATINI
g ROUTE_31 CHIKORITA M|g DARK_CAVE_VIOLET_ENTRANCE CYNDAQUIL N|g ROUTE_32 TOTODILE D|g ROUTE_29 SENTRET MD|g ROUTE_29 HOOTHOOT N
g ROUTE_30 LEDYBA M|g ROUTE_30 SPINARAK N|g ROUTE_30 TOGEPI MDN|g RUINS_OF_ALPH_OUTSIDE NATU MDN|g ROUTE_32 MAREEP MDN
g MOUNT_MORTAR_1F_OUTSIDE MARILL MDN|g ROUTE_33 HOPPIP MD|g NATIONAL_PARK SUNKERN D|g ROUTE_24 SUNKERN D|g ROUTE_35 YANMA MDN
g ROUTE_32 WOOPER N|w RUINS_OF_ALPH_OUTSIDE WOOPER|g ROUTE_38 MURKROW N|g SILVER_CAVE_ITEM_ROOMS MISDREAVUS N
g RUINS_OF_ALPH_INNER_CHAMBER UNOWN MDN|g DARK_CAVE_BLACKTHORN_ENTRANCE WOBBUFFET MDN|g ROUTE_43 GIRAFARIG MDN
g DARK_CAVE_VIOLET_ENTRANCE DUNSPARCE MDN|g ROUTE_45 GLIGAR MDN|g ROUTE_38 SNUBBULL MDN|g NATIONAL_PARK SCIZOR MDN
g ROUTE_28 SNEASEL N|g ROUTE_45 TEDDIURSA MD|g BURNED_TOWER_B1F SLUGMA D|g ICE_PATH_1F SWINUB MDN|w ROUTE_34 CORSOLA
w ROUTE_41 REMORAID|g ICE_PATH_1F DELIBIRD MDN|w ROUTE_41 MANTINE|g ROUTE_45 SKARMORY MDN|g ROUTE_36 HOUNDOUR N
g ROUTE_45 PHANPY MDN|g ROUTE_7 PORYGON2 MD|g ROUTE_37 STANTLER MDN|g RUINS_OF_ALPH_OUTSIDE SMEARGLE MDN
g MOUNT_MORTAR_B1F TYROGUE MDN|g ROUTE_39 MILTANK MDN|g SILVER_CAVE_ROOM_1 LARVITAR MDN|g SILVER_CAVE_ROOM_1 URSARING MDN]]

return function(game)
  U.wait(60)
  local bad = 0
  local function check(ok, ...) if not ok then bad = bad + 1 print("FAIL", ...) end end
  for id, m in pairs(game.mods.mods) do
    if id:find("^silver_") or m.failed then print("MOD", id, m.manifest and m.manifest.version, m.failed and "FAILED" or "ok", m.error or "") end
  end
  local data = game.data
  local e, isLegend = data.gen2Encounters, {}
  for _, s in ipairs(LEGENDS) do isLegend[s] = true end
  local have, how, renewable = {}, {}, {}
  local function got(s, where) if s and not have[s] then have[s] = true how[s] = where end end

  -- every grass and water list: roll it, compare with encounter.table's odds
  local N = tonumber(os.getenv("ROLLS")) or 1500
  local rng = love.math.random
  local seen, lowest = {}, { 1 }
  local function rollList(kind, id, time)
    local count, levels = {}, {}
    for _ = 1, N do
      local enc = Runtime.call("encounter.roll", function(t)
        if kind == "water" then return Encounter.waterSlot(t, id, function(n) return rng(n) - 1 end) end
        return Encounter.grassSlot(t, id, time, function(n) return rng(n) - 1 end)
      end, e, { mapId = id, terrain = kind, kind = "wild", daytime = time, rng = rng, tables = e, data = data })
      count[enc.species] = (count[enc.species] or 0) + 1
      levels[enc.species] = levels[enc.species] or { 999, 0 }
      local l = levels[enc.species]
      l[1], l[2] = math.min(l[1], enc.level), math.max(l[2], enc.level)
      if math.floor(enc.level) ~= enc.level or enc.level < 2 or enc.level > 100 then check(false, "level", id, enc.species, enc.level) end
    end
    return count, levels
  end
  local minimum = os.getenv("NOMIN") == nil
  for _, kind in ipairs({ "grass", "water" }) do
    for id, entry in pairs(e[kind]) do
      for _, time in ipairs(kind == "water" and { "ANY" } or { "MORN", "DAY", "NITE" }) do
        local count = rollList(kind, id, time)
        local n = 0 for _ in pairs(count) do n = n + 1 end
        for s, c in pairs(count) do
          seen[kind:sub(1, 1) .. " " .. id .. " " .. s .. " " .. time] = c / N
          got(s, "wild, " .. id)
          check(not isLegend[s], "legendary in the wild", id, s)
          local want = math.min(0.10, 1 / n)
          if c / N < lowest[1] and n <= 10 then lowest = { c / N, id, time, s } end
          -- four standard deviations below the target is no accident
          if minimum then check(c / N >= want - 4 * math.sqrt(want * (1 - want) / N), "under 10%", id, time, s, c / N) end
        end
        if n > 9 then print("NOTE", n, "species on", id, time) end
      end
    end
  end
  print("LOWEST", unpack(lowest))
  -- What Polished Refresh revives from fossils is no longer in the wild.
  local story251 = game.mods.exports.polished_refresh
  local revived = story251 and story251.fossils and story251.fossils() or {}
  for s, yes in pairs(revived) do if yes then got(s, "fossil") end end
  for line in TOLD:gmatch("[^|\n]+") do
    local k, id, s, times = line:match("^(%a) (%S+) (%S+) ?(%S*)")
    if revived[s] then
      for at in pairs(seen) do check(not at:find(" " .. s .. " ", 1, true), "still in the wild", at) end
    elseif k == "w" then check(seen["w " .. id .. " " .. s .. " ANY"], "not where it was", line)
    else for t in times:gmatch(".") do
      check(seen["g " .. id .. " " .. s .. " " .. ({ M = "MORN", D = "DAY", N = "NITE" })[t]], "not where it was", line, t) end end
  end

  -- fishing, trees, rocks, Contest: read the lists, each species' part of each
  local function part(list, total, name)
    local w = {}
    for _, r in ipairs(list) do if r[1] then w[r[1]] = (w[r[1]] or 0) + r[2] end end
    local sum = 0
    for s, x in pairs(w) do sum = sum + x got(s, name) check(not isLegend[s], "legendary", name, s)
      if minimum then check(x >= math.floor(total * .1), "under 10%", name, s, x) end end
    return sum
  end
  for id, g in pairs(e.fishGroups) do
    for _, rod in ipairs({ "old", "good", "super" }) do for _, time in ipairs({ "day", "nite" }) do
      local list, last = {}, 0
      for i, r in ipairs(g[rod]) do
        local x = r[time] or r.timeGroup and e.timeFishGroups[r.timeGroup][time] or r
        check(r.chance > last or r.chance == last and r.chance == 0, "order", id, rod, i, r.chance, last)
        list[i] = { x.species, r.chance - last } last = r.chance
      end
      local n = part(list, 256, "fishing, " .. id)
      check(last >= 255 and last <= 256 and n == last, "fish total", id, rod, last)
    end end
  end
  for map, set in pairs(e.trees) do
    if set ~= "TREEMON_SET_NONE" and set ~= "TREEMON_SET_CITY" then
      for _, kind in ipairs({ "common", "rare" }) do
        local l = {} for i, r in ipairs(e.treeSets[set][kind]) do l[i] = { r.species, r.chance } end
        check(part(l, 100, "Headbutt, " .. map) == 100, "tree total", map)
      end
    end
  end
  for map, set in pairs(e.rocks) do
    local l = {} for i, r in ipairs(e.treeSets[set].common) do l[i] = { r.species, r.chance } end
    part(l, 100, "Rock Smash, " .. map)
  end
  local l, run = {}, 0
  for i, r in ipairs(e.bugContest) do if run < 100 then l[i] = { r.species, r.chance } run = run + r.chance end end
  check(part(l, 100, "Contest") == 100, "contest total")

  for _, s in ipairs(GIFTS) do got(s, "gift, trade or battle") end
  local story = os.getenv("LEGENDS")
  if story then for _, s in ipairs(LEGENDS) do got(s, story) end end

  -- evolution and breeding until nothing new turns up
  local more = true
  local parent = {}
  for id, r in pairs(data.pokemon) do for _, x in ipairs(type(r) == "table" and r.evolutions or {}) do parent[x.into] = id end end
  while more do
    more = false
    for s in pairs(have) do
      for _, x in ipairs(data.pokemon[s] and data.pokemon[s].evolutions or {}) do
        if x.method ~= "EVOLVE_TRADE" and not have[x.into] then
          got(x.into, "evolve " .. s .. " " .. x.method .. " " .. tostring(x.level or x.item or x.time or x.stat or "")) more = true break
        end
      end
      local p = parent[s]
      if p and not have[p] then got(p, "breed " .. s) more = true end
      if more then break end
    end
  end
  local n, missing = 0, {}
  for id, r in pairs(data.pokemon) do
    local dex = type(r) == "table" and (r.dex or r.id)
    if type(dex) == "number" and dex >= 1 and dex <= 251 then
      if have[id] then n = n + 1 if os.getenv("HOW") then print("HOW", dex, id, how[id]) end else missing[#missing + 1] = id end
    end
  end
  table.sort(missing)
  print("OBTAINABLE", n, "MISSING", #missing, table.concat(missing, " "))
  for _, id in ipairs({ "POLIWHIRL", "KADABRA", "SLOWPOKE" }) do
    local o = {} for i, x in ipairs(data.pokemon[id].evolutions) do o[i] = x.method:sub(8) .. ":" .. tostring(x.level or x.item) .. ">" .. x.into end
    print("EVOS", id, table.concat(o, " "))
  end
  local expect = story and 0 or #LEGENDS
  check(#missing == expect, "expected missing", expect)
  print(bad == 0 and "OK all" or "FAILED all " .. bad)
  love.event.quit(bad == 0 and 0 or 1)
end
