-- Several save files: saving into a new and an old one, loading, deleting, a failed write.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local Save = require("src.core.gen2.Save")
local SaveData = require("src.core.SaveData")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local function shot(n) U.wait(1) assert(U.shot(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function ids() local o = {} for _, s in ipairs(SaveData.listSlots("silver")) do o[#o+1] = s.id .. (s.exists and "+" or "-") .. tostring(s.name) end return table.concat(o, " ") .. " active=" .. tostring(SaveData.activeSlot("silver")) end
  local function money() local b = SaveData.readSlotSource("silver", SaveData.activeSlot("silver")) local s = b and require("src.core.SaveSerializer").decode(b) return s and s.player.name, s and s.meta and s.meta.playthroughId end
  for _, s in ipairs(SaveData.listSlots("silver")) do SaveData.deleteSlot("silver", s.id) end
  local w = game.world
  w:setMap("ROUTE_30", 7, 20, "down") U.wait(60)
  game.save.party = { Mon.new(game.data, "CYNDAQUIL", 13) }
  local function savemenu() game:onStartMenuChoose("save") U.wait(6) return game.stack:top() end
  local function finish() for _ = 1, 600 do local t = game.stack:top() if not t or t.screenId ~= "Gen2SaveMenu" then break end U.wait(1) end end
  if not game.onStartMenuChoose then for k in pairs(getmetatable(game).__index) do if k:lower():find("menu") then print(k) end end end
  local function open()
    game.stack:clear() tap("start", 20)
    local t = game.stack:top()
    for _ = 1, 8 do local l = t.list or t local it = l.items and l.items[l.index] if it and (it.value == "save" or it.id == "save" or it.label == "SAVE") then break end tap("down", 6) end
    tap("a", 10) t = game.stack:top() assert(t.screenId == "Gen2SaveMenu", tostring(t.screenId)) return t
  end
  game.save.player.name = "AAA"
  local t = open() U.wait(80) shot("1-first") U.tap(game, "a") U.wait(100) finish() print("first", ids()) print(money())
  game.save.player.name = "BBB"
  open() shot("2-pick") tap("down") shot("2b-new") tap("a") finish() print("new", ids()) local n1, p1 = money() print(n1, p1)
  assert(n1 == "BBB")
  game.save.player.name = "CCC"
  t = open() print("cursor stays on current") tap("a", 100) shot("3-over") tap("a", 60) tap("a", 60) finish() print("same", ids()) n1 = money() assert(n1 == "CCC", n1)
  -- cancel
  open() tap("b") print("cancel", ids(), game.stack:top() and game.stack:top().screenId)
  -- overwrite the first file
  game.save.player.name = "DDD"
  open() tap("up") tap("a", 100) tap("a", 60) tap("a", 60) finish() print("over1", ids()) assert(money() == "DDD") assert(SaveData.activeSlot("silver") == "slot1")
  local _, p2 = money() assert(p2 ~= p1, "ids shared")
  -- failed write
  local ws = Save.save Save.save = function() return false end
  open() tap("down") tap("down") tap("a") finish() Save.save = ws print("fail", ids()) assert(SaveData.activeSlot("silver") == "slot1") assert(game.save.meta.playthroughId == p2)
  -- options written by the game keep the list
  game:persistOptions() SaveData.refreshSlotResolution() print("options", ids())
  -- title
  game:showMainMenu() U.wait(20) shot("4-title") tap("down") tap("a") shot("5-files") tap("down") tap("a") shot("6-what") tap("a", 30) shot("7-panel") tap("a", 60)
  print("loaded", game.save.player.name, ids()) assert(game.save.player.name == "CCC") U.wait(60) shot("8-world")
  game:showMainMenu() U.wait(20) tap("down") tap("a") tap("a") tap("down") tap("a") shot("9-delete") tap("b") tap("a") tap("down") tap("a") tap("up") tap("a", 20) shot("9b") print("deleted", ids())
  -- new game while a file exists: cursor on NEW FILE
  tap("b") game:showMainMenu() U.wait(10) game.save = nil
  local s = Save.newGame() game:continueGame(s) U.wait(60) s.savedAt = nil game.save.savedAt = nil
  game.save.player.name = "EEE" open() shot("10-newgame") tap("a") finish() print("newgame", ids()) assert(money() == "EEE")
  print("OK all") love.event.quit(0)
end
