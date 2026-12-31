-- Second half; see carry-1. Set KEEP=1 and the same save folder.
local U = require("tests.drivers.util")
local Clock = require("src.core.gen2.Clock")
local Save = require("src.core.gen2.Save")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local bad = 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function top() return game.stack:top() end
  local function pick(label) local l = top().list for _ = 1, 9 do if l.items[l.index].label == label then return end tap("down", 5) end error("no " .. label) end
  game:showMainMenu() U.wait(20) check("continue", top().hasSave ~= false) pick("SAVE FILES") tap("a", 20) assert(U.still(game, S .. "/files.png"))
  tap("a") tap("a", 40) tap("a", 90) U.wait(60)
  assert(U.still(game, S .. "/loaded.png"))
  local save = game.save check("first file", save.player.name == "ONE", save.player.name)
  local n = 0 for _ in pairs(save.inventory) do n = n + 1 end check("bag", n == 41 and save.inventory.ULTRA_BALL == 599, n, save.inventory.ULTRA_BALL)
  check("clock", Clock.hour(save) == 20 and Clock.weekday(save) == 4 and save.rtc.silverWait, Clock.hour(save), Clock.weekday(save))
  check("moves known", #save.party[1].silverTmMovesHistory >= 2) check("Pokedex", save.sapphireDex == "GEODUDE" and save.sapphireShinyDex == "GYARADOS")
  local get = function(k) local own = (game.mods.modOptions.silver_comfort or {})[k] if own ~= nil then return own end for _, r in ipairs(game.mods.optionSchemas.silver_comfort) do if r.key == k then return r.default end end end
  check("running choices", get("run_speed") == "3" and get("run_trail") == "rainbow" and get("run_safe") == "half" and get("run_bike") == true and get("run_surf") == false, get("run_speed"), get("run_trail"), get("run_safe"))
  local kept = (require("src.core.SaveData").loadOptions().modOptions.silver_comfort or {}) check("choices kept", kept.run_speed == "3")
  save.player.name = "ONE" assert(game:writeSave()) check("saves again", Save.load(nil, game.data).player.name == "ONE")
  game:showMainMenu() U.wait(20) pick("SAVE FILES") tap("a", 20) tap("down") tap("a") tap("a", 40) tap("a", 90) U.wait(60) check("second file", game.save.player.name == "TWO", game.save.player.name)
  print(bad == 0 and "OK carry-2" or "FAILED carry-2 " .. bad) love.event.quit(bad == 0 and 0 or 1)
end
