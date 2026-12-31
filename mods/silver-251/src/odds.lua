-- Everything about odds: who a wild encounter can be, and the 10% minimum.
return function(mod, on, places)
  local Encounter = require("src.battle.gen2.Encounter")
  local odds = {}

  -- These are never "ordinary": Polished Refresh (or Legendary Lairs) decides when
  -- one of them appears. Whatever it decides passes through here unchanged.
  local LEGENDARY = {}
  for _, id in ipairs({ "ARTICUNO", "ZAPDOS", "MOLTRES", "MEWTWO", "MEW",
      "RAIKOU", "ENTEI", "SUICUNE", "LUGIA", "HO_OH", "CELEBI" }) do
    LEGENDARY[id] = true
  end
  odds.LEGENDARY = LEGENDARY

  local MINIMUM = 0.10
  -- A legendary that roams takes its share of an area first. The ordinary ones
  -- share the rest, so there a little more than 10% of the rest is needed.
  local function floorFor(mapId)
    local story = mod.find("polished_refresh")
    if story and story.exports and story.exports.roamer then
      local _, share = story.exports.roamer(mapId)
      return MINIMUM / (1 - (tonumber(share) or 0))
    end
    return mod.find("silver_legends_10") and MINIMUM / 0.95 or MINIMUM
  end
  local TIME = { M = "MORN", D = "DAY", N = "NITE" }
  local TIMES = { "MORN", "DAY", "NITE" }

  -- ---------------------------------------------------------- the newcomers

  -- They are added behind the game's own slots, where its dice never reach.
  -- The Pokedex reads all slots, so its AREA page shows them. `share` is ours.
  local added = {}

  function odds.removeNewcomers()
    for _, row in ipairs(added) do
      for i = #row.slots, 1, -1 do
        if row.slots[i] == row.slot then table.remove(row.slots, i) end
      end
    end
    added = {}
  end

  -- Omanyte, Kabuto and Aerodactyl live in the wild only until Polished Refresh
  -- revives them from fossils. It says which ones it really has.
  local FOSSILS = { "OMANYTE", "KABUTO", "AERODACTYL" }
  local revived, before = {}, ""

  function odds.fossilsChanged()
    local story, list = mod.find("polished_refresh"), nil
    local ask = story and story.exports and story.exports.fossils
    if on("fossils") and type(ask) == "function" then
      local ok, answer = pcall(ask)
      list = ok and type(answer) == "table" and answer or nil
    end
    revived = {}
    local now = ""
    for _, id in ipairs(FOSSILS) do
      if list and list[id] == true then revived[id], now = true, now .. id .. " " end
    end
    local changed = now ~= before
    before = now
    return changed
  end

  local function add(slots, size, row)
    if type(slots) ~= "table" or #slots < size or revived[row[2]] then return end
    for i = 1, #slots do
      -- another mod, or the game, already has it here
      if slots[i].species == row[2] then return end
    end
    local slot = { species = row[2], level = row[3], highest = row[4], share = row[5] }
    slots[#slots + 1] = slot
    added[#added + 1] = { slots = slots, slot = slot }
  end

  function odds.addNewcomers(encounters)
    odds.removeNewcomers()
    odds.fossilsChanged()
    if not on("wild") then return end
    for _, row in ipairs(places.grass) do
      local times = row[6] or "MDN"
      for _, kind in ipairs({ "grass", "swarmGrass" }) do
        local entry = encounters[kind] and encounters[kind][row[1]]
        for letter in times:gmatch(".") do
          add(entry and entry.slots and entry.slots[TIME[letter]], 7, row)
        end
      end
    end
    for _, row in ipairs(places.water) do
      for _, kind in ipairs({ "water", "swarmWater" }) do
        local entry = encounters[kind] and encounters[kind][row[1]]
        add(entry and entry.slots, 3, row)
      end
    end
  end

  -- -------------------------------------------------------- the 10% minimum

  -- Lifts every weight to at least `floor` and takes the difference from the
  -- others in proportion. With too many for that, all get the same.
  local function lift(weights, floor)
    local names, total = {}, 0
    for name, weight in pairs(weights) do
      names[#names + 1], total = name, total + weight
    end
    floor = math.min(floor * total, total / math.max(#names, 1))
    local low = {}
    while true do
      local free, rest = total, 0
      for _, name in ipairs(names) do
        if low[name] then free = free - floor else rest = rest + weights[name] end
      end
      local out, more = {}, false
      for _, name in ipairs(names) do
        out[name] = low[name] and floor or weights[name] * free / rest
        if out[name] < floor - 1e-9 then low[name], more = true, true end
      end
      if not more then return out end
    end
  end

  -- `own` holds the shares of the game's own slots, `slots` the whole list.
  local function shares(own, slots, size, mapId)
    local out, sum = {}, 0
    for species, weight in pairs(own) do
      if not LEGENDARY[species] and weight > 0 then sum = sum + weight end
    end
    local guests, taken = {}, 0
    for i = size + 1, #slots do
      local slot = slots[i]
      if slot.share and not own[slot.species] then
        guests[slot.species] = slot.share / 100
        taken = taken + slot.share / 100
      end
    end
    if sum <= 0 then return nil end
    for species, weight in pairs(own) do
      if not LEGENDARY[species] and weight > 0 then out[species] = weight / sum * (1 - taken) end
    end
    for species, share in pairs(guests) do out[species] = share end
    return on("minimum") and lift(out, floorFor(mapId)) or out, next(guests) ~= nil
  end

  local function listFor(tables, mapId, terrain, time)
    local entry = tables and tables[terrain == "water" and "water" or "grass"]
    entry = entry and entry[mapId]
    if not (entry and entry.slots) then return nil end
    if terrain == "water" then return entry.slots, Encounter.WATER_SLOT_CHANCES end
    if time == "DARK" then time = "NITE" end
    return entry.slots[time or "DAY"] or entry.slots.DAY, Encounter.GRASS_SLOT_CHANCES
  end

  -- species -> weight and species -> { level -> weight }, from the game's slots
  local function own(slots, chances)
    local weights, levels, before = {}, {}, 0
    for i, upTo in ipairs(chances) do
      local slot, weight = slots[i], upTo - before
      before = upTo
      if slot and slot.species then
        weights[slot.species] = (weights[slot.species] or 0) + weight
        local list = levels[slot.species] or {}
        levels[slot.species] = list
        list[slot.level] = (list[slot.level] or 0) + weight
      end
    end
    return weights, levels
  end

  -- In a fixed order, so that one roll always means one result.
  local function pick(weights, roll)
    local keys, total = {}, 0
    for key, weight in pairs(weights) do keys[#keys + 1], total = key, total + weight end
    table.sort(keys)
    roll = roll * total
    for _, key in ipairs(keys) do
      roll = roll - weights[key]
      if roll < 0 then return key end
    end
    return keys[#keys]
  end

  -- Who appears, for the game's own dice (`random()` gives 0 to 1).
  local ROLLS = { wild = true, sweet_scent = true }

  -- Outside every other mod, so the last word on ordinary Pokemon is here and
  -- an older Legendary Lairs cannot apply its own 10% on top.
  mod.hooks:wrap("encounter.roll", function(next, tables, ctx)
    local enc = next(tables, ctx)
    if not (enc and ctx and ROLLS[ctx.kind]) or LEGENDARY[enc.species] then return enc end
    local slots, chances = listFor(tables, ctx.mapId, ctx.terrain, ctx.daytime)
    if not slots then return enc end
    local weights, levels = own(slots, chances)
    local out, guests = shares(weights, slots, #chances, ctx.mapId)
    if not out or not (guests or on("minimum")) then return enc end
    -- Another mod brought its own Pokemon in: leave that alone. Only what
    -- Gen151 slips in is dropped, since all of it lives somewhere here.
    if not out[enc.species] and not mod.find("gen151") then return enc end

    local species = pick(out, ctx.rng())
    if levels[species] then
      enc.level = pick(levels[species], ctx.rng())
    else
      for i = #chances + 1, #slots do
        local slot = slots[i]
        if slot.species == species then
          enc.level = slot.level + math.floor(ctx.rng() * (slot.highest - slot.level + 1))
        end
      end
    end
    enc.species = species
    -- The slot no longer says what was rolled, and "All Pokemon Catchable 251"
    -- puts its own Pokemon into an encounter that names one.
    enc.slot = nil
    return enc
  end, 10001)

  -- What other mods ask for when they show a map's odds, in percent. Nobody
  -- says for which time of day, so it is found by comparing the lists.
  mod.hooks:wrap("encounter.table", function(next, dist, ctx)
    local data = mod.game and mod.game.data
    local before = {}
    for species, weight in pairs(dist or {}) do before[species] = weight end
    dist = next(dist, ctx)
    if not (dist and ctx and data) then return dist end
    local slots, chances
    for _, time in ipairs(TIMES) do
      local list, steps = listFor(data.gen2Encounters, ctx.mapId, ctx.terrain, time)
      if not list then return dist end
      local weights, same = own(list, steps), true
      for species, weight in pairs(weights) do same = same and before[species] == weight end
      for species in pairs(before) do same = same and weights[species] ~= nil end
      if same then slots, chances = list, steps break end
    end
    if not slots then return dist end
    local out = shares((own(slots, chances)), slots, #chances, ctx.mapId)
    if not out then return dist end
    local left = 100
    for species, weight in pairs(dist) do
      if LEGENDARY[species] then left = left - weight end
    end
    for species, share in pairs(out) do out[species] = share * left end
    for species, weight in pairs(dist) do
      if LEGENDARY[species] then out[species] = weight end
    end
    return out
  end, 10001)

  -- ------------------------------- fishing, trees, rocks and the Contest

  -- These lists carry whole-number chances, so the lists themselves change.
  -- `kept` remembers what stood there, for when the setting is switched off.
  local kept = {}

  local function put(row, chance)
    if row.chance == chance then return end
    if not kept[row] then kept[row] = { was = row.chance } end
    row.chance, kept[row].now = chance, chance
  end

  function odds.restoreLists()
    for row, note in pairs(kept) do
      if row.chance == note.now then row.chance = note.was end
    end
    kept = {}
  end

  -- `rows` are { key =, chance = }; gives the new chances in the same order.
  local function liftRows(rows, total)
    local weights, sum, low = {}, 0, false
    for _, row in ipairs(rows) do
      sum = sum + row.chance
      if row.key then weights[row.key] = (weights[row.key] or 0) + row.chance end
    end
    local least = math.ceil(total * MINIMUM)
    local filled = 0
    for _, weight in pairs(weights) do
      filled = filled + weight
      low = low or weight < least
    end
    if not low or filled <= 0 then return nil end
    local raised = lift(weights, least / filled)
    local out, spare, largest = {}, sum, nil
    for i, row in ipairs(rows) do
      out[i] = row.key and math.floor(row.chance * raised[row.key] / weights[row.key] + 1e-6)
        or row.chance
    end
    -- Rounding down can leave a Pokemon with several rows just under: it gets
    -- the missing points back, and the commonest row takes what is left over.
    local now = {}
    for i, row in ipairs(rows) do
      if row.key then now[row.key] = (now[row.key] or 0) + out[i] end
    end
    for i, row in ipairs(rows) do
      if row.key and now[row.key] < least then
        out[i] = out[i] + least - now[row.key]
        now[row.key] = least
      end
      spare = spare - out[i]
      if row.key and (not largest or out[i] > out[largest]) then largest = i end
    end
    out[largest] = out[largest] + spare
    return out
  end

  function odds.liftLists(encounters)
    odds.restoreLists()
    if not on("minimum") then return end
    for _, set in pairs(encounters.treeSets or {}) do
      for _, list in pairs(set) do
        if type(list) == "table" then
          local rows = {}
          for i, row in ipairs(list) do rows[i] = { key = row.species, chance = row.chance or 0 } end
          local out = liftRows(rows, 100)
          for i, chance in ipairs(out or {}) do put(list[i], chance) end
        end
      end
    end

    -- Fishing counts up to 255 or 256. A row with a time group is one Pokemon
    -- by day and maybe another at night, so it counts as one of its own unless
    -- it is the same at both times.
    for _, group in pairs(encounters.fishGroups or {}) do
      for _, rod in ipairs({ "old", "good", "super" }) do
        local list, rows, before = group[rod] or {}, {}, 0
        for i, row in ipairs(list) do
          local key = row.species
          local pair = row.timeGroup and (encounters.timeFishGroups or {})[row.timeGroup]
          local day = row.day or pair and pair.day
          local nite = row.nite or pair and pair.nite
          if day and nite then
            key = day.species == nite.species and day.species or day.species .. "/" .. nite.species
          end
          rows[i] = { key = key, chance = row.chance - before }
          before = row.chance
        end
        local out, running = liftRows(rows, 256), 0
        for i, chance in ipairs(out or {}) do
          running = running + chance
          put(list[i], running)
        end
      end
    end

    -- The Contest: rows past 100 are never reached.
    local list, rows, running = encounters.bugContest or {}, {}, 0
    for i, row in ipairs(list) do
      if running >= 100 then break end
      rows[i] = { key = row.species, chance = row.chance or 0 }
      running = running + rows[i].chance
    end
    local out = running == 100 and liftRows(rows, 100)
    for i, chance in ipairs(out or {}) do put(list[i], chance) end
  end

  return odds
end
