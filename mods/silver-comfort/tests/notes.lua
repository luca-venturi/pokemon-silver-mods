-- The notepad: every note can be written, says what it should, fits the screen and
-- goes when it has happened. Also what it asks of the other mods.
local U = require("tests.drivers.util")
local Chrome = require("src.ui.gen2.Chrome")
local Vm = require("src.script.gen2.Vm")
local Ser = require("src.core.SaveSerializer")
local EngineFlags = require("src.core.gen2.EngineFlags")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local w, save, data, mods = game.world, game.save, game.data, game.mods
  mods.modOptions.silver_comfort = mods.modOptions.silver_comfort or {}
  local opt, bad = mods.modOptions.silver_comfort, 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function shot(n) U.wait(2) assert(U.still(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function top() return game.stack:top() end
  local dir for _, h in pairs(mods.loaded or mods.mods or {}) do if type(h) == "table" and h.id == "silver_comfort" then dir = h.path or h.dir end end
  dir = dir or "mods/silver_comfort"
  local function part(n) return assert(love.filesystem.load(dir .. "/" .. n))() end
  local list, texts = part("notelist.lua"), part("texts.lua")
  w:setMap("CHERRYGROVE_CITY", 20, 10, "down") U.wait(40)
  local FM = require("src.world.gen2.FieldMoves")
  local others = 0 for _, id in ipairs({ "polished_refresh", "silver_challenge" }) do if mods.modOptions[id] or love.filesystem.getInfo("mods/" .. id) then others = others + 1 end end
  local refresh = love.filesystem.getInfo("mods/polished_refresh") ~= nil

  -- What a text does, without the conversation around it.
  local vm = w.vm
  check("the game's texts", vm and vm.text and next(vm.text) ~= nil)
  local function say(name) local co = coroutine.create(function() Vm.showText(vm, texts[name]) end) assert(coroutine.resume(co)) end
  local function said() local n = 0 for _ in pairs((save.comfortNotes or {}).said or {}) do n = n + 1 end return n end
  local function open()
    game.stack:clear() game:openStartMenu() U.wait(5)
    for _, i in ipairs((top().list or top()).items) do if i.id == "silver_notepad" then i.onSelect() break end end
    U.wait(3) return top()
  end
  local function has(id) local p = open() for _, n in ipairs(p.notes or {}) do if n.id == id then return n end end end

  local pad = open() check("a new save has no notes", #pad.notes == 0 and said() == 0) shot("1-empty") game.stack:clear()

  -- flags
  local index = {} for i, n in ipairs(data.gen2Constants.eventFlagOrder) do index[n] = i - 1 end
  local function set(word, on)
    if word:find("^EVENT_") then assert(index[word], word) w.events:set(index[word], on and true or false)
    elseif word:find("^ENGINE_") then save.engineFlags = save.engineFlags or {} save.engineFlags[EngineFlags.id(word)] = on or nil
    elseif word:find("^caught:") then save.pokedex.caught[word:sub(8)] = on or nil
    elseif word:find("^without:") then save.inventory[word:sub(9)] = not on and 1 or nil
    elseif word == "league" then require("src.core.gen2.HallOfFame").record(save).entered = on
    elseif word == "red" then set("league", on) set("EVENT_RED_IN_MT_SILVER", on)
    elseif word == "elm_gift" then set("EVENT_GOT_MASTER_BALL_FROM_ELM", on) set("EVENT_GOT_SS_TICKET_FROM_ELM", on)
    else for i, n in ipairs(FM.JOHTO_BADGES) do if n == word then save.player.badges[n] = on or nil return end end
      for i, n in ipairs(FM.KANTO_BADGES) do if n == word then save.player.kantoBadges = save.player.kantoBadges or {} save.player.kantoBadges[n] = on or nil return end end error(word) end
  end
  local set0 = set
  local function all(note, on) for w1 in note[3][1]:gmatch("%S+") do set0(w1, on) end end

  local count, most, longest, seen = 0, 0, "", {}
  for _, group in ipairs({ "STORY", "RARE", "LEGENDS" }) do for _, note in ipairs(list[group]) do
    local id = note[1]
    assert(not seen[id], id) seen[id] = true
    assert(#note[2]:gsub("é", "e") <= 16, note[2])
    all(note, false) for _, words in ipairs(note[3]) do for w1 in words:gmatch("%S+") do set0(w1, false) end end
    if group == "LEGENDS" and refresh then
      say(note[4][1]:match("%S+")) check("left to Polished Refresh: " .. id, not has(id))
    else
      for i = 4, #note do
        local text = note[i][2]
        assert(#text:gsub("é", "e") <= 120, id .. " " .. #text)
        if id == "lapras" and game.mods.exports.silver_251 then goto next end
        local lines = Chrome.wrap(text, 18) if #lines > most then most, longest = #lines, id end
        for name in note[i][1]:gmatch("%S+") do
          assert(texts[name] and vm.text[texts[name]], name)
          save.comfortNotes = nil say(name)
          local n = has(id) assert(n and n.text == text, id .. " " .. name) count = count + 1
        end
        ::next::
      end
      if #note > 4 then say(note[4][1]:match("%S+")) check("no step back: " .. id, (has(id) or {}).text == note[#note][2] or id == "lapras" and game.mods.exports.silver_251 ~= nil) end
      all(note, true) assert(not has(id), "still there: " .. id) assert(not save.comfortNotes.said[id])
      say(note[4][1]:match("%S+")) assert(said() == 0, "written again: " .. id)
      all(note, false)
    end
  end end
  check("texts that write a note", count > 100, count) check("fits the screen", most <= 8, most, longest)
  game.stack:clear() save.comfortNotes = nil

  -- the screen
  for _, n in ipairs({ "ElmText_Intro", "JasmineCianwoodPharmacyText", "Route36LassText", "LakeOfRageCooltrainerFText", "PokemaniacLarryAfterBattleText", "TinTowerSageText", "Route24RocketAfterBattleText", "OakYesKantoBadgesText" }) do say(n) end
  game:openStartMenu() U.wait(10) shot("2-start") game.stack:clear()
  pad = open() local own = #pad.notes check("all there", own >= (refresh and 7 or 8), own) shot("3-list")
  check("the newest story first", pad.notes[1].id == "kanto_badges" or others > 0, pad.notes[1].id)
  tap("down") tap("a") check("reading", pad.reading and not pad.notes[2].fresh) shot("4-note") tap("right") shot("5-next") tap("b") check("back in the list", not pad.reading)
  for _ = 1, own - 3 do tap("down", 3) end shot("6-end") tap("down") check("round", pad.index == 1)
  tap("b", 20) check("back to START", top() and top() ~= pad and top().notes == nil)
  local copy = Ser.decode(Ser.encode(save)) check("in the save file", copy.comfortNotes.said.lighthouse[1] == 4 and copy.comfortNotes.read[pad.notes[2].id] ~= nil)
  set0("EVENT_LAKE_OF_RAGE_RED_GYARADOS", true) check("gone once it happened", not has("gyarados") and has("lapras")) set0("EVENT_LAKE_OF_RAGE_RED_GYARADOS", false)

  -- switched off
  opt.notes = false game.stack:clear() local before = said() say("KurtsHouseKurtMakingBallsMustWaitText") check("off: nothing is written", said() == before)
  game:openStartMenu() local row for _, i in ipairs((top().list or top()).items) do row = row or i.id == "silver_notepad" end check("off: not in START", not row) opt.notes = nil game.stack:clear()

  -- a real conversation: the teacher in Cherrygrove, before the MAP CARD
  save.comfortNotes = nil set0("ENGINE_MAP_CARD", false)
  local person for _, o in pairs(w.objects or w.npcs or {}) do if type(o) == "table" and (o.sprite == "TEACHER" or o.sprite == "SPRITE_TEACHER" or tostring(o.spriteId or ""):find("TEACHER")) then person = o end end
  local px, py = 27, 12
  if person then px, py = person.x or person.cellX or px, person.y or person.cellY or py end
  print("T", "ok", "teacher", person ~= nil, px, py)
  w:setMap("CHERRYGROVE_CITY", px, py + 1, "up") U.wait(40) tap("a", 60) shot("7-talk")
  for _ = 1, 12 do if not w.textbox then break end tap("a", 30) end
  check("talking wrote it", save.comfortNotes and save.comfortNotes.said.map_card ~= nil) U.wait(10) shot("8-sign") local t = love.timer.getTime() while love.timer.getTime() - t < 2.2 do U.wait(1) end shot("9-sign-gone")
  print(bad == 0 and "OK all" or "FAIL " .. bad) love.event.quit(bad == 0 and 0 or 1)
end
