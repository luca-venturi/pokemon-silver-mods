-- The Pokedex keeps its place: the last Pokemon looked at, one for the full
-- list and one for the shiny list. The list of Unown letters opens with the
-- third letter, also when the scientist at the ruins was missed.
--
-- Sapphire Look up to 2.0 does the same and marks a Pokedex it looks after with
-- sapphireDexMemory. This part comes after it and leaves such a Pokedex alone.
-- The names in the save are Sapphire Look's, so the places carry over.
return function(kit)
  local mod = kit.mod
  local Unown = require("src.core.gen2.Unown")

  local function find(menu, species)
    for i, row in ipairs(menu.rows) do
      if row.species == species then
        menu.index = i
        if menu.ensureVisible then menu:ensureVisible() end
        return true
      end
    end
  end

  local function here(menu)
    local row = menu.rows and menu.rows[menu.index]
    return row and row.species
  end

  -- Search results are a list of their own and not a place to come back to.
  local function note(menu, save)
    local species = here(menu)
    if not species or menu.searchResults then return end
    if menu.modernDexShinyOnly then save.sapphireShinyDex = species
    else save.sapphireDex = species end
  end

  local function keepPlace(menu, save)
    local update = menu.update
    function menu:update(...)
      local shiny = self.modernDexShinyOnly and true or false
      if self.view == "list" then note(self, save) end
      local a, b = update(self, ...)
      local now = self.modernDexShinyOnly and true or false
      if now ~= shiny and not self.searchResults then
        find(self, now and save.sapphireShinyDex or not now and save.sapphireDex or nil)
      end
      return a, b
    end
  end

  -- Every Unown in the party and the boxes is on the list of letters, also one
  -- that another mod put there without telling the Pokedex.
  local function enlist(save)
    if type(save) ~= "table" then return end
    local function scan(mons)
      for _, mon in pairs(type(mons) == "table" and mons or {}) do
        if type(mon) == "table" and mon.species == Unown.SPECIES and not mon.isEgg then
          Unown.registerCatch(save, mon)
        end
      end
    end
    scan(save.party)
    for _, box in pairs(type(save.boxes) == "table" and save.boxes or {}) do
      if type(box) == "table" then scan(box.mons or box) end
    end
  end
  local function saveOf(event)
    local game = event and event.game or mod.game
    return event and event.save or game and game.save
  end
  for _, name in ipairs({ "save.loaded", "game.ready", "pokemon.caught" }) do
    mod.events:on(name, function(event)
      if mod.options:get("dex_memory") ~= false then enlist(saveOf(event)) end
    end, -3000)
  end

  -- Three letters open the list, whether or not the scientist came by.
  local function letters(menu, save)
    enlist(save)
    local flagged = menu.unownUnlocked
    function menu:unownUnlocked() return flagged(self) or Unown.count(save) >= 3 end
  end

  mod.events:on("screen.pushed", function(event)
    local menu = event and event.state
    if type(menu) ~= "table" or menu.screenId ~= "Gen2PokedexMenu"
        or type(menu.rows) ~= "table" or menu.newEntry
        or mod.options:get("dex_memory") == false then return end
    local save = menu.save or (menu.game and menu.game.save)
    if type(save) ~= "table" or menu.sapphireDexMemory then return end
    menu.sapphireDexMemory = true
    letters(menu, save)
    if menu.view == "entry" then return end
    if save.sapphireDex then find(menu, save.sapphireDex) end
    keepPlace(menu, save)
  end, -3000)
  mod.events:on("screen.popped", function(event)
    local menu = event and event.state
    if type(menu) ~= "table" or not menu.sapphireDexMemory or menu.newEntry then return end
    note(menu, menu.save or menu.game.save)
  end)
end
