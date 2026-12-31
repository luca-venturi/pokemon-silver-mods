-- A new run is a second save file. Until its first save it exists only in
-- memory; that save goes into a new file, never into the one it started from.
return function(kit)
  local mod = kit.mod
  local GameVersion = require("src.core.GameVersion")
  local Save = require("src.core.gen2.Save")
  local SaveData = require("src.core.SaveData")
  local Files = {}
  local fresh -- { save = the running new game, from = the file it came from }

  -- Saves of a game pack ("cart") live in their own list.
  local function api(name, ...)
    local cart = SaveData.getCart and SaveData.getCart() or nil
    if type(cart) == "string" and cart ~= "" then
      return SaveData[(name:gsub("Slot", "CartSlot"))](cart, ...)
    end
    return SaveData[name](GameVersion.get(), ...)
  end

  -- Data other mods keep outside the save is filed under this number, so a new
  -- one makes them start afresh too.
  function Files.begin(save)
    save.meta = type(save.meta) == "table" and save.meta or {}
    save.meta.playthroughId = SaveData.newPlaythroughId()
    fresh = { save = save, from = api("activeSlot") }
  end
  function Files.isFresh(save) return fresh ~= nil and fresh.save == save end

  local write = Save.save
  function Save.save(save, ...)
    if not Files.isFresh(save) then return write(save, ...) end
    local before, made = api("activeSlot"), nil
    if before == fresh.from then
      made = api("createSlot")
      if not made then return false, "no new save file" end
      api("setActiveSlot", made)
    end
    local ran, ok, err = pcall(write, save, ...)
    if ran and ok then
      fresh = nil
      pcall(api, "slotPlaythroughId", api("activeSlot"), save)
      return ok, err
    end
    -- Still unsaved: the next try must not take it for a game that has a file.
    save.savedAt = nil
    if made and before then
      api("setActiveSlot", before)
      api("deleteSlot", made)
    end
    if not ran then return false, ok end
    return ok, err
  end

  -- The next file that has a game in it, for when no other mod shows a list.
  function Files.other()
    local active, list, at = api("activeSlot"), {}, 0
    for _, slot in ipairs(api("listSlots")) do
      if slot.exists then list[#list + 1] = slot.id end
      if slot.id == active then at = #list end
    end
    if #list < 2 then return nil end
    return list[at % #list + 1]
  end
  function Files.switch(id) api("setActiveSlot", id) end

  -- The game's own question would talk about writing over the old file.
  mod.events:on("screen.pushed", function(event)
    local menu = event and event.state
    if type(menu) == "table" and menu.screenId == "Gen2SaveMenu" and Files.isFresh(menu.save) then
      menu.existed = false
    end
  end, 3000)
  return Files
end
