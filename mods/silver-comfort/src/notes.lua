-- NOTEPAD. Someone says something useful, and it is written down; once it has
-- happened, the note goes. What is written down is in notelist.lua, the screen in
-- notepad.lua. Other mods add their own notes with exports.notes(save), which
-- returns a list of { id, title, text, group } with what is open right now.
--
-- In the save: comfortNotes = {
--   said = { id = { line, order } }   the notes, as line numbers in notelist.lua
--   read = { id = text }              the texts that were opened; "mod:id" for
--                                     a note of another mod
--   count                             for the order }
return function(kit)
  local mod = kit.mod
  local Vm = require("src.script.gen2.Vm")
  local EngineFlags = require("src.core.gen2.EngineFlags")
  local FieldMoves = require("src.world.gen2.FieldMoves")
  local HallOfFame = require("src.core.gen2.HallOfFame")

  local OTHERS = { "polished_refresh", "silver_challenge" }
  local GROUPS = { "STORY", "LEGENDS", "RARE", "REMATCH" }

  local list, texts = kit.part("notelist.lua"), kit.part("texts.lua")
  local notes, heard = {}, {}
  for _, group in ipairs(GROUPS) do
    for _, row in ipairs(list[group] or {}) do
      local note = { id = row[1], title = row[2], gone = row[3], group = group, lines = {} }
      notes[note.id] = note
      for i = 4, #row do
        note.lines[i - 3] = row[i][2]
        for name in row[i][1]:gmatch("%S+") do
          heard[texts[name]] = { note = note, line = i - 3 }
        end
      end
    end
  end

  local Notes = { groups = GROUPS, list = notes, texts = texts, heard = heard }
  local game
  mod.events:on("game.ready", function(event) game = event and event.game or game end)

  -- ------------------------------------------------- what has happened

  local eventIndex
  local function event(name)
    if not eventIndex then
      eventIndex = {}
      for i, flag in ipairs(game.data.gen2Constants.eventFlagOrder) do eventIndex[flag] = i - 1 end
    end
    local at = eventIndex[name]
    return at ~= nil and game.world.events:get(at) == true
  end

  local special = {}
  function special.league(save) return HallOfFame.hasEntered(save) end
  -- Elm phones twice with the same words: for the Master Ball after the eighth
  -- badge, for the ticket after the League.
  function special.elm_gift(save)
    return event("EVENT_GOT_MASTER_BALL_FROM_ELM")
      and (event("EVENT_GOT_SS_TICKET_FROM_ELM") or not special.league(save))
  end
  -- Red's flag is also set before the League, while nobody stands there yet.
  function special.red(save) return special.league(save) and event("EVENT_RED_IN_MT_SILVER") end
  for _, name in ipairs(FieldMoves.JOHTO_BADGES) do
    special[name] = function(save) return FieldMoves.hasBadge(save, name) end
  end
  for i, name in ipairs(FieldMoves.KANTO_BADGES) do
    special[name] = function(save)
      local owned = save.player.kantoBadges or {}
      return owned[name] == true or owned[i] == true
    end
  end

  local function so(save, word)
    if special[word] then return special[word](save) end
    if word:find("^EVENT_") then return event(word) end
    if word:find("^ENGINE_") then
      return (save.engineFlags or {})[EngineFlags.id(word)] == true
    end
    local kind, what = word:match("^(%l+):(%S+)$")
    if kind == "caught" then
      -- In New Game Plus the old Pokedex comes along. Silver Challenge marks what
      -- this run hasn't caught yet.
      local run = save.newGamePlus
      if type(run) == "table" and type(run.kept) == "table" and run.kept[what] then return false end
      return ((save.pokedex or {}).caught or {})[what] and true or false
    elseif kind == "without" then
      return ((save.inventory or {})[what] or 0) == 0
    end
    error("notelist.lua: " .. word)
  end
  function Notes.gone(save, note)
    if note.group == "LEGENDS" and kit.has("polished_refresh") then return true end
    for _, words in ipairs(note.gone) do
      local all = true
      for word in words:gmatch("%S+") do all = all and so(save, word) end
      if all then return true end
    end
    return false
  end

  -- ------------------------------------------------------- the notes

  local function book(save)
    local b = save.comfortNotes
    if type(b) ~= "table" then b = {} save.comfortNotes = b end
    b.said, b.read, b.count = b.said or {}, b.read or {}, b.count or 0
    return b
  end

  local function hear(key)
    local hit = heard[key]
    local save = hit and game and game.world and game.save
    if not save or Notes.gone(save, hit.note) then return end
    local b = book(save)
    local before = b.said[hit.note.id]
    if before and before[1] >= hit.line then return end
    b.count = b.count + 1
    b.said[hit.note.id] = { hit.line, b.count }
  end

  -- Silver 251 can have Lapras in Union Cave every day.
  local function daily(id)
    local other = list.DAILY[id] and mod.find("silver_251")
    local ask = other and other.exports and other.exports.daily
    if type(ask) ~= "function" then return false end
    local ok, yes = pcall(ask, id)
    return ok and yes == true
  end

  local function own(save, out)
    if type(save.comfortNotes) ~= "table" then return end
    local b, mine = book(save), {}
    for id, said in pairs(b.said) do
      local note = notes[id]
      if not note or Notes.gone(save, note) then
        -- Polished Refresh may be off again another day.
        if not (note and note.group == "LEGENDS" and kit.has("polished_refresh")) then
          b.said[id] = nil
        end
      else
        local line = math.min(said[1], #note.lines)
        local other = daily(id) and list.DAILY[id]
        mine[#mine + 1] = { id = id, title = other and other[1] or note.title, group = note.group,
          text = other and other[line + 1] or note.lines[line], order = said[2] }
      end
    end
    table.sort(mine, function(a, b2) return a.order > b2.order end)
    for _, note in ipairs(mine) do out[#out + 1] = note end
  end

  local told = {}
  local function theirs(save, out)
    for _, id in ipairs(OTHERS) do
      local other = mod.find(id)
      local ask = other and other.exports and other.exports.notes
      if type(ask) == "function" then
        local ok, given = pcall(ask, save)
        if not ok and not told[id] then
          told[id] = true
          mod.log:warn("notes of %s: %s", id, tostring(given))
        end
        for _, note in ipairs(ok and type(given) == "table" and given or {}) do
          if type(note) == "table" and note.id and note.title and note.text then
            out[#out + 1] = { id = id .. ":" .. tostring(note.id), title = tostring(note.title),
              text = tostring(note.text), group = note.group }
          end
        end
      end
    end
  end

  -- The open notes, group by group, the newest first. `fresh`: not opened yet.
  function Notes.open(save)
    local all, out, known = {}, {}, {}
    theirs(save, all)
    own(save, all)
    local read = (type(save.comfortNotes) == "table" and save.comfortNotes.read) or {}
    for _, group in ipairs(GROUPS) do known[group] = true end
    for _, group in ipairs(GROUPS) do
      for _, note in ipairs(all) do
        if not known[note.group] then note.group = "STORY" end
        if note.group == group then
          note.fresh = read[note.id] ~= note.text
          out[#out + 1] = note
        end
      end
    end
    return out
  end

  function Notes.markRead(save, note)
    note.fresh = false
    book(save).read[note.id] = note.text
  end
  -- Forgets which texts were opened of the notes that are gone.
  function Notes.tidy(save, open)
    if type(save.comfortNotes) ~= "table" then return end
    local here = {}
    for _, note in ipairs(open) do here[note.id] = true end
    local read = book(save).read
    for id in pairs(read) do if not here[id] then read[id] = nil end end
  end

  -- ------------------------------------------------------- listening

  local showText = Vm.showText
  function Vm:showText(key, ...)
    if key and heard[key] and kit.on("notes") then
      local ok, err = pcall(hear, key)
      if not ok then mod.log:warn("notes: %s", tostring(err)) end
    end
    return showText(self, key, ...)
  end

  -- After a conversation: is there an unread note that wasn't there after the last
  -- one? Another mod may add its note just before the phone rings.
  local known, whose
  local function look()
    local now = {}
    for _, note in ipairs(Notes.open(game.save)) do now[note.id] = note end
    return now
  end
  local function listen(name, done)
    mod.events:on(name, function()
      if not (kit.on("notes") and game and game.world and game.save) then return end
      local ok, err = pcall(done)
      if not ok then mod.log:warn("notes: %s", tostring(err)) end
    end)
  end
  listen("script.started", function()
    if whose ~= game.save then known, whose = look(), game.save end
  end)
  listen("script.ended", function()
    if whose ~= game.save then return end
    local now = look()
    for id, note in pairs(now) do
      if note.fresh and not (known[id] and known[id].text == note.text) then Notes.wrote = true end
    end
    known = now
  end)

  kit.part("notepad.lua")(kit, Notes)
end
