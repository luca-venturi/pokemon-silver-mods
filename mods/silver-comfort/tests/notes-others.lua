-- Notes from Polished Refresh and Silver Challenge in the notepad, a mod whose list
-- is broken, and New Game Plus, which starts with an empty notepad.
-- Run with silver-comfort, polished-refresh and silver-challenge, and with silver-251 for its part.
local U = require("tests.drivers.util")
local Ser = require("src.core.SaveSerializer")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local w, save, bad = game.world, game.save, 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function shot(n) U.wait(2) assert(U.still(game, S .. "/" .. n .. ".png")) end
  local function top() return game.stack:top() end
  local exports = game.mods.exports
  local FM = require("src.world.gen2.FieldMoves")
  local function open() game.stack:clear() game:openStartMenu() U.wait(5) for _, i in ipairs((top().list or top()).items) do if i.id == "silver_notepad" then i.onSelect() break end end U.wait(3) return top() end
  local function ids() local o = {} for _, n in ipairs(open().notes) do o[#o + 1] = n.group .. "/" .. n.id end return table.concat(o, " ") end
  w:setMap("CHERRYGROVE_CITY", 20, 10, "down") U.wait(40)
  check("nothing yet", ids() == "", ids())

  -- Silver Challenge's own notes, when it has them
  local ask = exports.silver_challenge.notes print("T", "ok", "silver_challenge has notes", ask ~= nil)
  if ask then
    for _, b in ipairs(FM.JOHTO_BADGES) do save.player.badges[b] = true end
    save.player.kantoBadges = {} for _, b in ipairs(FM.KANTO_BADGES) do save.player.kantoBadges[b] = true end
    require("src.core.gen2.HallOfFame").record(save).entered = true
    save.sapphireLeaders = { round = 1, done = {}, league = 0, called = "FALKNER" }
    check("a leader asks", ids() == "REMATCH/silver_challenge:challenge_leader", ids()) shot("1-challenge") U.tap(game, "a") U.wait(5) shot("2-challenge-note")
    save.sapphireLeaders.done.FALKNER = true check("and is beaten", ids() == "", ids())
  end

  -- what the interface promises
  local own = exports.polished_refresh.notes print("T", "ok", "polished_refresh has notes", own ~= nil)
  local given = { { id = "a", title = "ONE", text = "First.", group = "LEGENDS" }, { id = "b", title = "TWO", text = "Second.", group = "ODD" }, { id = "c" } }
  exports.polished_refresh.notes = function() return given end
  check("groups", ids() == "STORY/polished_refresh:b LEGENDS/polished_refresh:a", ids())
  U.tap(game, "a") U.wait(5) check("read is kept", save.comfortNotes.read["polished_refresh:b"] == "Second.")
  save.comfortNotes = { count = 1, said = { slowpoke = { 1, 1 } }, read = {} } given[2].id = "slowpoke"
  local both = open() U.tap(game, "a") U.wait(3) U.tap(game, "right") U.wait(3) both = open().notes
  check("the same id twice, read apart", #both == 3 and not both[1].fresh and not both[2].fresh, #both) given[2].id = "b"
  save.comfortNotes = { read = { ["polished_refresh:b"] = "Second." } }
  given = { given[1] } check("gone when the other mod says so", ids() == "LEGENDS/polished_refresh:a" and save.comfortNotes.read["polished_refresh:b"] == nil, ids())
  exports.polished_refresh.notes = function() error("broken") end check("a broken list does no harm", ids() == "", ids())
  exports.polished_refresh.notes = function() return "nonsense" end check("nor does nonsense", ids() == "", ids())
  exports.polished_refresh.notes = own

  -- Silver 251, when it is in, has Lapras every day
  local days = exports.silver_251 and exports.silver_251.daily
  if days then
    save.comfortNotes = { count = 1, said = { lapras = { 1, 1 } }, read = {} }
    local n = open().notes[1] check("Lapras every day", days("lapras") and n.title == "ROARS IN A CAVE" and not n.text:find("Friday"), n.text) shot("3-lapras")
    exports.silver_251.daily = function() return false end n = open().notes[1]
    check("or on Fridays", n.title == "ROARS ON FRIDAY" and n.text:find("Friday") ~= nil) exports.silver_251.daily = days
    save.comfortNotes = nil
  end

  -- New Game Plus
  save.pokedex.caught.LAPRAS = true save.comfortNotes = { count = 1, said = { lapras = { 1, 1 } }, read = {} }
  save.newGamePlus = { run = 1, kept = { LAPRAS = true } } check("caught in the last run only", ids() == "RARE/lapras", ids())
  save.newGamePlus = nil check("caught in this one", ids() == "", ids()) save.pokedex.caught.LAPRAS = nil
  save.comfortNotes = { count = 1, said = { ruins = { 1, 1 } }, read = {} }
  check("one note", ids() == "STORY/ruins", ids()) game.stack:clear()
  save.player.name = "TESTER" save.hallOfFame = { count = 1, teams = {} } save.sapphireLeaders = nil
  save.party = { require("src.battle.gen2.Mon").new(game.data, "FERALIGATR", 65) } save.party[1].otId = save.player.id
  assert(game:writeSave()) game:showMainMenu() U.wait(20)
  local l = top().list for _ = 1, 9 do if l.items[l.index].value == "new_game_plus" then break end U.tap(game, "down") U.wait(5) end
  check("NEW GAME PLUS on the title", l.items[l.index].value == "new_game_plus") U.tap(game, "a") U.wait(20)
  for _ = 1, 12 do if not top().rows or not top().rows[top().index].key then break end U.tap(game, "down") U.wait(5) end U.tap(game, "a") U.wait(10) U.tap(game, "a") U.wait(30)
  check("a new run", game.save ~= save and game.save.newGamePlus ~= nil) check("with an empty notepad", game.save.comfortNotes == nil)
  local file = Ser.decode(require("src.core.SaveData").readSlotSource("silver", require("src.core.SaveData").activeSlot("silver")))
  check("the old file keeps its notes", file.comfortNotes.said.ruins ~= nil)
  print(bad == 0 and "OK all" or "FAIL " .. bad) love.event.quit(bad == 0 and 0 or 1)
end
