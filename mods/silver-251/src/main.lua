-- Silver 251, for Pokemon Silver in Gen1Recomp.
--
--   places.lua  which Pokemon are added, and where
--   odds.lua    the wild encounters and the 10% minimum
--   days.lua    Lapras and the Bug-Catching Contest on every day
--   this file   the settings, the trade evolutions, Snorlax and Sudowoodo
--
-- Stores nothing in the save. Legendaries belong to Polished Refresh.

return function(mod)
  local function part(name)
    return assert(load(assert(mod:read(name), name .. " is missing"), "@" .. name))()
  end

  mod.options:define({
    { key = "wild", type = "toggle", label = "ALL 251 IN THE WILD", default = true },
    { key = "minimum", type = "toggle", label = "10% MINIMUM", default = true },
    { key = "level36", type = "toggle", label = "TRADE EVOS AT LV 36", default = true },
    { key = "stones", type = "toggle", label = "TRADE EVOS BY STONE", default = true },
    { key = "back", type = "toggle", label = "SNORLAX COMES BACK", default = true },
    { key = "lapras", type = "toggle", label = "LAPRAS EVERY DAY", default = true },
    { key = "contest", type = "toggle", label = "CONTEST EVERY DAY", default = true },
    { key = "fossils", type = "toggle", label = "FOSSILS NOT IN WILD", default = true },
  })
  local function on(key) return mod.options:get(key) ~= false end

  local odds = part("odds.lua")(mod, on, part("places.lua"))
  local days = part("days.lua")(mod, on)

  -- --------------------------------------------------- the trade evolutions

  local TRADED = {
    POLIWHIRL = { "POLITOED", "MOON_STONE" },
    KADABRA = { "ALAKAZAM", "MOON_STONE" },
    MACHOKE = { "MACHAMP", "SUN_STONE" },
    GRAVELER = { "GOLEM", "SUN_STONE" },
    SLOWPOKE = { "SLOWKING", "WATER_STONE" },
    HAUNTER = { "GENGAR", "MOON_STONE" },
    ONIX = { "STEELIX", "SUN_STONE" },
    SEADRA = { "KINGDRA", "WATER_STONE" },
    SCYTHER = { "SCIZOR", "LEAF_STONE" },
    PORYGON = { "PORYGON2", "THUNDERSTONE" },
  }
  -- Their other evolution, for when another mod has dropped it.
  local OTHER = {
    POLIWHIRL = { method = "EVOLVE_ITEM", item = "WATER_STONE", into = "POLIWRATH" },
    SLOWPOKE = { method = "EVOLVE_LEVEL", level = 37, into = "SLOWBRO" },
  }

  local found = {} -- species record -> its evolutions before we came
  local function setEvolutions(pokemon)
    for id, want in pairs(TRADED) do
      local record = pokemon[id]
      if record then
        found[record] = found[record] or record.evolutions or {}
        local rows, other = {}, OTHER[id]
        for _, row in ipairs(found[record]) do
          local ours = row.into == want[1]
          if other and row.into == other.into then other = nil end
          if not ours or not on("level36") and row.method ~= "EVOLVE_ITEM"
              or not on("stones") and row.method == "EVOLVE_ITEM" then
            rows[#rows + 1] = row
          end
        end
        if other then rows[#rows + 1] = other end
        if on("stones") then
          rows[#rows + 1] = { method = "EVOLVE_ITEM", item = want[2], into = want[1] }
        end
        -- Last, so a Slowpoke of level 37 still tries Slowbro first.
        if on("level36") then
          rows[#rows + 1] = { method = "EVOLVE_LEVEL", level = 36, into = want[1] }
        end
        record.evolutions = rows
      end
    end
  end

  local function apply()
    local data = mod.game and mod.game.data
    if not data then return end
    if data.pokemon then setEvolutions(data.pokemon) end
    days.apply(data)
    if data.gen2Encounters then
      odds.addNewcomers(data.gen2Encounters)
      odds.liftLists(data.gen2Encounters)
    end
  end
  mod.events:on("game.ready", apply)
  mod.events:on("mod.options_changed", function(event)
    if event and event.mod == "silver_251" then apply() end
  end)

  -- ---------------------------------------------------- Snorlax, Sudowoodo

  -- Each is there once. If it was knocked out or got away, and no Pokedex entry
  -- says it was caught, it stands in its place again the next time you come by.
  local FlagIds = require("src.core.gen2.FlagIds")
  local ONCE = {
    VERMILION_CITY = { species = "SNORLAX", fought = "EVENT_FOUGHT_SNORLAX",
      hidden = "EVENT_VERMILION_CITY_SNORLAX" },
    ROUTE_36 = { species = "SUDOWOODO", fought = "EVENT_FOUGHT_SUDOWOODO",
      hidden = "EVENT_ROUTE_36_SUDOWOODO", tree = true },
  }
  -- The odd tree's sheet is a variable one. After the battle the game gives it
  -- to the twins on Route 37, so it changes back when you leave Route 36.
  local TREE_SLOT, TWIN = 4, 0x26 -- SPRITE_WEIRD_TREE, SPRITE_TWIN

  local function setSheet(world, sprite)
    if not sprite or world.variableSprites[TREE_SLOT] == sprite then return end
    world.variableSprites[TREE_SLOT] = sprite
    local save = mod.game.save
    save.variableSprites = save.variableSprites or {}
    save.variableSprites[TREE_SLOT] = sprite
    world:rebuildPeople()
  end

  local function treeSheet(world)
    for _, row in ipairs(world.initialSprites or {}) do
      if row.slot == TREE_SLOT then return row.sprite end
    end
  end

  mod.events:on("map.entered", function(event)
    local world = mod.world and mod.world:overworld()
    local save = mod.game and mod.game.save
    if not (world and world.map and world.events and save) then return end
    local flags = FlagIds.events(mod.game.data.gen2Constants)
    local tree = treeSheet(world)
    local row = ONCE[world.map.id]
    if not (row and row.tree) and tree and world.variableSprites[TREE_SLOT] == tree
        and world.events:get(flags.EVENT_FOUGHT_SUDOWOODO) then
      setSheet(world, TWIN)
    end
    if not row or not on("back") then return end
    local caught = save.pokedex and save.pokedex.caught
    -- New Game Plus keeps the Pokedex and notes in `kept` what an earlier run
    -- caught. That does not count as caught in this one.
    local run = save.newGamePlus
    local kept = type(run) == "table" and type(run.kept) == "table" and run.kept[row.species]
    if caught and caught[row.species] and not kept then return end
    if not world.events:get(flags[row.fought]) then return end
    if not world.events:get(flags[row.hidden]) then
      if row.tree then setSheet(world, tree) end
      return
    end
    for index, object in ipairs(world.map.def.objects or {}) do
      if object.eventFlag == flags[row.hidden] then
        if row.tree then setSheet(world, tree) end
        world:appearObject(index + 1)
        return
      end
    end
  end)

  mod.events:on("map.entered", function()
    -- Polished Refresh has switches of its own for the fossils.
    local data = mod.game and mod.game.data
    if data and data.gen2Encounters and odds.fossilsChanged() then
      odds.addNewcomers(data.gen2Encounters)
    end
  end)

  mod.exports.places = part("places.lua")
  mod.exports.daily = days.daily -- daily("lapras"), daily("contest")
end
