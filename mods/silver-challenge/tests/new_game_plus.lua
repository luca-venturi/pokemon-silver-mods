-- A whole new run: menu, choices, what comes along, save files, obedience, a third run.
-- NGP_LATER=1 picks "LATER" and an empty Pokedex; NGP_OTHER=1 adds an ordinary Gyarados.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local Save = require("src.core.gen2.Save")
local SaveData = require("src.core.SaveData")
local Ser = require("src.core.SaveSerializer")
local S = os.getenv("POKEPORT_SHOT_DIR")
local LATER, OTHER = os.getenv("NGP_LATER"), os.getenv("NGP_OTHER")
return function(game)
  U.wait(45)
  local function shot(n) U.wait(1) assert(U.shot(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function ids() local o = {} for _, s in ipairs(SaveData.listSlots("silver")) do o[#o+1] = s.id .. (s.exists and "+" or "-") .. tostring(s.name) end return table.concat(o, " ") .. " active=" .. tostring(SaveData.activeSlot("silver")) end
  local function raw(id) return SaveData.readSlotSource("silver", id) end
  local function top() local t = game.stack:top() return t end
  print("mods:") for _, m in ipairs(game.modStatus and game.modStatus.loaded or {}) do io.write(m.id, " ") end print()
  local save, data, w = game.save, game.data, game.world
  -- the old game
  w:setMap("NEW_BARK_TOWN", 8, 8, "down") U.wait(30)
  save.player.name = "GOLD" save.player.money = 500000 save.player.coins = 77 save.mom.savedMoney = 1234
  save.party = { Mon.new(data, "FERALIGATR", 65), Mon.new(data, "ALAKAZAM", 65) }
  for _, m in ipairs(save.party) do m.otId = save.player.id end
  save.party[2].item = "FLOWER_MAIL"
  save.boxes[1] = { Mon.new(data, "CHARIZARD", 65), Mon.new(data, "ARTICUNO", 65), Mon.new(data, "GYARADOS", 30, { dvs = { attack = 14, defense = 10, speed = 10, special = 10 } }) }
  save.boxes[1][2].item, save.boxes[1][3].item = "LEFTOVERS", "MAX_REPEL"
  save.party[3] = Mon.new(data, "LUGIA", 70) save.party[3].item, save.party[3].otId = "NUGGET", save.player.id
  if OTHER then save.boxes[5] = { Mon.new(data, "GYARADOS", 40, { dvs = { attack = 9, defense = 9, speed = 9, special = 9 } }) } end
  save.boxes[3] = { Mon.new(data, "PIDGEY", 5) }
  save.boxes[4] = { Mon.new(data, "ESPEON", 50, { nickname = "SUNNY", item = "TWISTEDSPOON" }), Mon.new(data, "PIKACHU", 40, { nickname = "PIKACHU" }) }
  save.boxNames[1] = "BEST"
  save.dayCare = { man = { mon = Mon.new(data, "DITTO", 30) }, lady = {} }
  save.inventory = { ULTRA_BALL = 40, HM_SURF = 1, BICYCLE = 1, TM_ICE_BEAM = 1, RARE_CANDY = 3 } save.pcItems = { MAX_REPEL = 5, RED_SCALE = 1 }
  for _, b in ipairs({ "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }) do save.player.badges[b] = true end
  save.pokedex.seen = { ARTICUNO = true, PIDGEY = true, HO_OH = true, GYARADOS = true } save.pokedex.caught = { ARTICUNO = true, LUGIA = true, PIDGEY = true, GYARADOS = true, SNORLAX = true }
  save.unownDex = { "A", "B", "C" }
  save.sapphireLeaders = { round = 2, done = { FALKNER = true }, league = 1 }
  save.modData = save.modData or {} save.modData.silver_legends_10 = { beatRed = true, roams_MEW = true } save.modData.polished_refresh = { carried = true, story_gsBall = 4, story_rainbowWing = true, roams_MEW = true }
  w.events:set(1987, true) w.events:set(1984, true)
  save.modData.modern_ui_suite = { shinyDex = { DITTO = true, GYARADOS = true, LUGIA = true } }
  w.events:set(1998, true) w.events:set(30, true)
  local before = save
  game:showMainMenu() U.wait(20) shot("0-none")
  for _, i in ipairs(top().list.items) do assert(i.value ~= "new_game_plus", "offered too early") end
  assert(game:writeSave()) game:showMainMenu() U.wait(20)
  for _, i in ipairs(top().list.items) do assert(i.value ~= "new_game_plus", "offered before the League") end
  save.visitedSpawns = { SPAWN_GOLDENROD = true, GOLDENROD_CITY = true, SPAWN_CELADON = true, CELADON_CITY = true }
  save.hallOfFame = { count = 1, teams = {} } assert(game:writeSave()) print("old", ids())
  local first = SaveData.activeSlot("silver") local bytes = raw(first)
  local oldId = Ser.decode(bytes).meta.playthroughId
  local function pickRow(v) for _ = 1, 9 do local l = top().list if l.items[l.index].value == v then return end tap("down", 4) end error("no row " .. v) end
  game:showMainMenu() U.wait(20) pickRow("new_game_plus") shot("1-title") tap("a", 20) shot("2-screen")
  assert(top().screenId == "SilverNewGamePlus", tostring(top().screenId))
  tap("b") assert(top().screenId == "Gen2MainMenu", "b goes back") pickRow("new_game_plus") tap("a", 20)
  local scr = top()
  if LATER then tap("a") shot("2-later") end
  local function row(k) for _ = 1, 9 do if scr.rows[scr.index].key == k then return end tap("down", 4) end error(k) end
  if LATER then row("dex") tap("right") shot("2-dex") end
  local hasLevel = #scr.rows == 6
  if hasLevel then row("level") tap("right") shot("3-level") end
  row(nil) shot("4-start") tap("a") shot("5-sure") tap("a", 30)
  print("top", top() and top().screenId)
  local s = game.save assert(s ~= before) assert(s.newGamePlus and s.newGamePlus.run == 1)
  assert(raw(first) == bytes, "old file changed")
  -- through Oak's speech
  for i = 1, 4000 do local t = top() if not t and game.world and game.world.map then break end if i % 6 == 0 then U.tap(game, i % 60 == 0 and "start" or "a") end U.wait(1) end
  print("world", game.world.map.id, s.player.name, s.player.id, "money", s.player.money, s.player.coins)
  -- the message
  for i = 1, 400 do if top() then break end U.wait(1) end U.wait(60) shot("6-hello") tap("a", 60) tap("a", 60) tap("a",60) shot("6-hello2")
  for i = 1, 60 do U.tap(game, "a") U.wait(8) end assert(not s.newGamePlus.say, "message not said")
  local function names() local o = {} for i = 1, 14 do for _, m in ipairs(s.boxes[i] or {}) do o[#o + 1] = i .. ":" .. m.species .. "@" .. tostring(m.item) end end return table.concat(o, " ") end
  print("boxes", names(), "party", #s.party, "cur", s.currentBox, s.boxNames[1], "mail", #s.mail.box)
  for _, k in ipairs({ "inventory", "pcItems" }) do io.write(k, ": ") for id, n in pairs(s[k]) do io.write(id, "=", tostring(n), " ") end print() end
  io.write("caught: ") for id in pairs(s.pokedex.caught) do io.write(id, " ") end print()
  local come = names() for _, id in ipairs({ "ARTICUNO", "LUGIA", "GYARADOS@MAX" }) do assert(not come:find(id), id) end
  assert((come:find("5:MAGIKARP") ~= nil) == (OTHER ~= nil and not LATER), "ordinary Gyarados")
  if not LATER then
    assert(come:find("2:TOTODILE") and come:find("2:ABRA") and come:find("1:CHARMANDER") and come:find("4:EEVEE@TWISTEDSPOON") and come:find("4:PICHU"), "first stages")
    for i = 1, 14 do for _, m in ipairs(s.boxes[i] or {}) do assert(m.level <= 8 and m.otId == s.player.id and m.otName == s.player.name and not m.traded, m.species) end end
    assert(s.boxes[4][1].nickname == "SUNNY" and not s.boxes[4][2].nickname and s.pokedex.caught.PICHU and s.newGamePlus.kept.PICHU)
  end
  if LATER then local w8 = {} for _, l in ipairs({ s.newGamePlus.waiting.party, unpack(s.newGamePlus.waiting.boxes) }) do for _, m in ipairs(l) do w8[#w8 + 1] = m.species end end w8 = table.concat(w8, " ") print("waiting", w8) assert(not w8:find("ARTICUNO") and not w8:find("LUGIA") and not w8:find("GYARADOS")) end
  assert(s.pcItems.LEFTOVERS == 1 and s.pcItems.NUGGET == 1 and s.pcItems.MAX_REPEL == 6, "held items")
  local listed = {} for _, id in ipairs(s.pcOrder) do listed[id] = true end assert(listed.LEFTOVERS and listed.NUGGET and listed.MAX_REPEL, "item PC order")
  local c, seen = s.pokedex.caught, s.pokedex.seen
  if LATER then assert(not next(c) and not s.newGamePlus.kept, "empty Pokedex")
  else
    assert(c.PIDGEY and c.SNORLAX and not c.ARTICUNO and not c.LUGIA and seen.ARTICUNO and seen.LUGIA and seen.HO_OH and seen.GYARADOS and #s.unownDex == 3, "Pokedex")
    assert((c.GYARADOS or false) == (OTHER ~= nil))
    local shiny = s.modData.modern_ui_suite.shinyDex assert(shiny.DITTO and not shiny.LUGIA and not shiny.GYARADOS, "shiny list")
  end
  do local F = require("src.world.gen2.FieldMoves") if F.hasVisitedSpawn then for _, k in ipairs({ "GOLDENROD_CITY", "CELADON_CITY", "SPAWN_GOLDENROD", "SPAWN_CELADON" }) do local ok, v = pcall(F.hasVisitedSpawn, s, k, data) assert(not (ok and v), k) end end end -- shops of Silver Comfort grow with these
  assert(s.player.id ~= before.player.id) assert(s.hallOfFame.count == 0) assert(next(s.player.badges) == nil)
  assert(not game.world.events:get(1998) and not game.world.events:get(30), "story flags")
  for k in pairs(s.modData.polished_refresh or {}) do assert(k == "carried", k) end assert(not game.world.events:get(1987) and not game.world.events:get(1984), "rocket story") print("STORIES RESTARTED")
  if not LATER then
    local api = require("src.mods.Runtime") assert(s.newGamePlus.kept.SNORLAX)
    -- Silver 251 from 1.0.1 puts a lost Snorlax back until this run has caught it
    local has251 for _, m in ipairs(game.modStatus.loaded) do has251 = has251 or m.id == "silver_251" end
    local flags = require("src.core.gen2.FlagIds").events(data.gen2Constants)
    local home, hx, hy = game.world.map.id, game.world.player.cellX, game.world.player.cellY
    local function snorlax()
      game.world.events:set(flags.EVENT_FOUGHT_SNORLAX, true) game.world.events:set(flags.EVENT_VERMILION_CITY_SNORLAX, true)
      game.world:setMap("VERMILION_CITY", 20, 20, "down") U.wait(30)
      local back = not game.world.events:get(flags.EVENT_VERMILION_CITY_SNORLAX)
      -- Polished Refresh tells a story here; let it end
      for _ = 1, 300 do if not (game.world:busy() or top()) then break end tap("a", 8) end U.wait(60)
      return back
    end
    if has251 then assert(snorlax(), "Snorlax comes back") end
    api.emit("pokemon.caught", { species = "SNORLAX", game = game })
    if has251 then
      assert(not snorlax(), "caught, so it stays away") print("SNORLAX FINE")
      game.world.events:set(flags.EVENT_FOUGHT_SNORLAX, false) game.world:setMap(home, hx, hy, "down") U.wait(30)
    end
    assert(not s.newGamePlus.kept.SNORLAX and s.newGamePlus.kept.PIDGEY)
  end
  assert(not (s.modData.silver_legends_10 or {}).beatRed and not (s.modData.silver_legends_10 or {}).roams_MEW)
  assert(not s.sapphireLeaders or (s.sapphireLeaders.round == 1 and not s.sapphireLeaders.done.FALKNER))
  assert(not s.inventory.HM_SURF and not s.inventory.BICYCLE and not s.pcItems.RED_SCALE and s.inventory.ULTRA_BALL == 40)
  if hasLevel then assert(s.silverTougherTrainers.level == "expert") end
  -- a failed write leaves everything as it was
  local fsw = SaveData.persistenceFs() local W = fsw.write
  if pcall(function() fsw.write = function(p, ...) if p:find("^saves/") then return false, "full" end return W(p, ...) end end) then
    assert(not game:writeSave()) fsw.write = W print("failed write", ids()) assert(SaveData.activeSlot("silver") == first)
  end
  -- first save, by the menu
  game:openStartMenuItem("save") U.wait(30) assert(top().screenId == "Gen2SaveMenu", tostring(top().screenId)) U.wait(80) shot("7-save")
  for i = 1, 900 do if not top() or top().screenId ~= "Gen2SaveMenu" then break end if i % 40 == 0 then U.tap(game, "a") end U.wait(1) end
  print("saved", ids()) assert(raw(first) == bytes, "old file changed by the first save")
  local second = SaveData.activeSlot("silver") assert(second ~= first)
  local n = Ser.decode(raw(second)) assert(n.newGamePlus.run == 1 and n.meta.playthroughId ~= oldId, "ids")
  local ids2 = SaveData.loadOptions().playthroughIds print("bound", ids2 and ids2.silver and ids2.silver[second] == n.meta.playthroughId, ids2 and ids2.silver and ids2.silver[first] == oldId)
  assert(game:writeSave()) assert(raw(first) == bytes) assert(SaveData.activeSlot("silver") == second)
  if LATER then
    s.hallOfFame.count = 1 game.stack:clear() for i = 1, 400 do if top() then break end U.wait(1) end U.wait(80) shot("8-back") for i = 1, 40 do U.tap(game, "a") U.wait(8) end
    print("after league", names(), s.newGamePlus.waiting) assert(#s.boxes[1] == 1 and not s.newGamePlus.waiting) assert(game:writeSave())
  end
  -- back to the old game
  game:showMainMenu() U.wait(20) shot("9-title")
  local other for _, i in ipairs(top().list.items) do if i.value == "new_game_plus_file" then other = true end end
  if other then pickRow("new_game_plus_file") tap("a", 40) shot("9b") tap("a", 60) print("loaded", game.save.player.name, game.world.map.id) assert(game.save.player.name == "GOLD" and #game.save.party == 3) end
  assert(raw(first) == bytes)
  -- obedience, then a third run out of the second
  do
    SaveData.setActiveSlot("silver", second) local x = Save.load(nil, data) game:continueGame(x) U.wait(30)
    local m = x.boxes[1][1] assert(m.otId and (m.otId ~= x.player.id) == (LATER ~= nil), "ot")
    if not LATER then m = Mon.new(data, "FERALIGATR", 65) m.otId = x.player.id end -- grown up in this run
    local B = require("src.battle.gen2.Battle") local no = 0
    local fake = setmetatable({ player = m, enemy = m, save = x, emit = function() end, volatile = function() return {} end, useMove = function() end, confusionSelfHit = function() end, monName = function() return "X" end, romText = function() return "" end, moveDisabled = function() return false end, sideOf = function() return "player" end }, { __index = B })
    for _ = 1, 400 do if fake:checkObedience(m.moves[1].id) then no = no + 1 end end m.status = nil
    x.player.badges.RISING = true local all = 0 for _ = 1, 100 do if fake:checkObedience(m.moves[1].id) then all = all + 1 end end x.player.badges.RISING = nil
    print("disobeys of 400", no, "with the 8th badge, of 100", all) assert(all == 0 and (LATER and no > 250 or not LATER and no == 0))
    x.party = { Mon.new(data, "CYNDAQUIL", 5), m } table.remove(x.boxes[1], 1)
    x.hallOfFame.count = 1 assert(game:writeSave()) local b2 = raw(second)
    game:showMainMenu() U.wait(20) pickRow("new_game_plus") tap("a", 20) for _ = 1, 9 do local t = top() if not t.rows[t.index].key then break end tap("down", 4) end tap("a") tap("a", 30)
    local z = game.save print("third", z.newGamePlus.run, #z.boxes[1], #z.boxes[2], #z.boxes[3], #(z.boxes[4] or {})) assert(z.newGamePlus.run == 2)
    assert(game:writeSave()) print(ids()) assert(raw(first) == bytes and raw(second) == b2)
    game:showMainMenu() U.wait(20) shot("a-three")
  end
  print("OK all") love.event.quit(0)
end
