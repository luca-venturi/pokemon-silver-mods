-- The notes for Silver Comfort's notepad.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local save = game.save
  local loader = require("src.mods.Runtime").loader or game.mods
  local exports for _, h in pairs({ loader, game.mods, game.modLoader }) do exports = exports or type(h) == "table" and h.exports and h.exports.silver_challenge end
  local Ser = require("src.core.SaveSerializer")
  local FM = require("src.world.gen2.FieldMoves")
  for _, b in ipairs(FM.JOHTO_BADGES) do save.player.badges[b] = true end
  save.player.kantoBadges = {} for _, b in ipairs(FM.KANTO_BADGES) do save.player.kantoBadges[b] = true end
  local function notes()
    local before = Ser.encode(save)
    local out = {}
    for _, n in ipairs(exports.notes(save)) do
      assert(#n.title <= 16 and #n.text <= 120 and not n.text:find("\n") and not (n.title .. n.text):find("[^%w %.:',]"), n.text .. " " .. #n.text)
      print(n.id, n.title, n.text, n.group) out[#out + 1] = n.id:gsub("challenge_", "")
    end
    assert(Ser.encode(save) == before, "changes nothing")
    return table.concat(out, " ")
  end
  assert(notes() == "", "before the League")
  require("src.core.gen2.HallOfFame").record(save).entered = true
  assert(notes() == "", "nobody has phoned")
  local all = { "FALKNER", "BUGSY", "WHITNEY", "MORTY", "CHUCK", "JASMINE", "PRYCE", "CLAIR", "BROCK", "MISTY", "LT_SURGE", "ERIKA", "JANINE", "SABRINA", "BLAINE", "BLUE" }
  local s = { round = 1, done = {}, league = 0 } save.sapphireLeaders = s
  assert(notes() == "")
  for _, class in ipairs(all) do s.called = class assert(notes() == "leader", class) s.done[class] = true assert(notes() == "") end
  s.league, s.tell, s.rival, s.waiting = 1, true, true, true assert(notes() == "", "rival is a surprise")
  s.lost = "RIVAL2" assert(notes() == "rival") s.lost, s.rival = nil, nil assert(notes() == "")
  s.tell = nil assert(notes() == "league")
  s.red, s.redDue, s.seen = 1, true, true assert(notes() == "", "Oak has not phoned yet")
  s.seen = nil assert(notes() == "red") s.redDue = nil assert(notes() == "")
  save.newGamePlus = { run = 1, waiting = { party = {}, boxes = {} } } assert(notes() == "waiting")
  -- losing to Red, then winning
 
  save.newGamePlus = nil s.redDue = true
  require("src.mods.Runtime").emit("battle.ended", { result = "lose", battle = { trainer = { classId = "RED" } } }) assert(notes() == "red")
  require("src.mods.Runtime").emit("battle.ended", { result = "win", battle = { trainer = { classId = "RED" } } }) assert(notes() == "")
  print("OK all") love.event.quit(0)
end
