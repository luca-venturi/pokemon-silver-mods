-- With New Game Plus 1.0 or Silver Challenge: a new run starts the stories again.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local Save = require("src.core.gen2.Save")
local SaveData = require("src.core.SaveData")
local Ser = require("src.core.SaveSerializer")
local S = os.getenv("POKEPORT_SHOT_DIR")
local LATER = os.getenv("NGP_LATER")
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
  save.boxes[1] = { Mon.new(data, "CHARIZARD", 65), Mon.new(data, "ARTICUNO", 65) } save.boxes[3] = { Mon.new(data, "PIDGEY", 5) }
  save.boxNames[1] = "BEST"
  save.dayCare = { man = { mon = Mon.new(data, "DITTO", 30) }, lady = {} }
  save.inventory = { ULTRA_BALL = 40, HM_SURF = 1, BICYCLE = 1, TM_ICE_BEAM = 1, RARE_CANDY = 3 } save.pcItems = { MAX_REPEL = 5, RED_SCALE = 1 }
  for _, b in ipairs({ "ZEPHYR", "HIVE", "PLAIN", "FOG", "STORM", "MINERAL", "GLACIER", "RISING" }) do save.player.badges[b] = true end
  save.pokedex.seen = { ARTICUNO = true, PIDGEY = true } save.pokedex.caught = { ARTICUNO = true, PIDGEY = true }
  save.sapphireLeaders = { round = 2, done = { FALKNER = true }, league = 1 }
  save.modData = save.modData or {} save.modData.silver_legends_10 = { beatRed = true, roams_MEW = true } save.modData.polished_refresh = { carried = true, story_gsBall = 4, story_rainbowWing = true, roams_MEW = true }
  w.events:set(1987, true) w.events:set(1984, true) w.events:set(1941, true) w.events:set(2002, true) w.events:set(2024, true) save.tradeFlags = { [40] = true } save.modData.polished_refresh.story_lyraChampion = true w.events:set(2100, true) w.events:set(2130, true) w.events:set(2151, true) w.events:set(2160, true) w.events:set(2179, true) w.events:set(2190, true) w.events:set(2208, true) w.events:set(2220, true) w.events:set(2223, true) save.modData.polished_refresh.story_bp = 9 save.modData.polished_refresh.story_towerRuns = 2 save.modData.polished_refresh.story_goggles = true save.modData.polished_refresh.story_beatCYNTHIA = true save.modData.polished_refresh.story_eggTaken = true save.tradeFlags[42] = true save.modData.polished_refresh.story_magnet1 = true save.modData.polished_refresh.story_berry1 = 5 save.modData.polished_refresh.story_wardenBeaten = true save.modData.polished_refresh.story_beatCANDELA = true w.events:set(2126, true) save.modData.polished_refresh.story_songDone = true save.modData.polished_refresh.story_tideChart = true save.blackoutMap = "LAIRS_SHAMOUTI_ISLAND"
  save.modData.modern_ui_suite = { shinyDex = { DITTO = true } }
  w.events:set(1998, true) w.events:set(30, true)
  local before = save
  game:showMainMenu() U.wait(20) shot("0-none")
  for _, i in ipairs(top().list.items) do assert(i.value ~= "new_game_plus", "offered too early") end
  assert(game:writeSave()) game:showMainMenu() U.wait(20)
  for _, i in ipairs(top().list.items) do assert(i.value ~= "new_game_plus", "offered before the League") end
  save.hallOfFame = { count = 1, teams = {} } assert(game:writeSave()) print("old", ids())
  local first = SaveData.activeSlot("silver") local bytes = raw(first)
  local oldId = Ser.decode(bytes).meta.playthroughId
  local function pickRow(v) for _ = 1, 9 do local l = top().list if l.items[l.index].value == v then return end tap("down", 4) end error("no row " .. v) end
  game:showMainMenu() U.wait(20) pickRow("new_game_plus") shot("1-title") tap("a", 20) shot("2-screen")
  assert(top().screenId == "SilverNewGamePlus")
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
  for i = 1, 400 do if top() then break end U.wait(1) end U.wait(60) shot("6-hello") print("say", s.newGamePlus.say)
  for i = 1, 60 do U.tap(game, "a") U.wait(8) end assert(not s.newGamePlus.say, "message not said")
  local function names() local o = {} for i = 1, 14 do for _, m in ipairs(s.boxes[i] or {}) do o[#o + 1] = i .. ":" .. m.species .. "@" .. tostring(m.item) end end return table.concat(o, " ") end
  print("boxes", names(), "party", #s.party, "cur", s.currentBox, s.boxNames[1], "mail", #s.mail.box)
  for _, k in ipairs({ "inventory", "pcItems" }) do io.write(k, ": ") for id, n in pairs(s[k]) do io.write(id, "=", tostring(n), " ") end print() end
  io.write("caught: ") for id in pairs(s.pokedex.caught) do io.write(id, " ") end print()
  assert(s.player.id ~= before.player.id) assert(s.hallOfFame.count == 0) assert(next(s.player.badges) == nil)
  assert(not game.world.events:get(1998) and not game.world.events:get(30), "story flags")
  for k in pairs(s.modData.polished_refresh or {}) do assert(k == "carried", k) end assert(not game.world.events:get(2130) and not game.world.events:get(2151)) assert(not game.world.events:get(2160) and not game.world.events:get(2179) and not (s.tradeFlags or {})[42], "coast") assert(not game.world.events:get(2190) and not game.world.events:get(2208), "peaks") assert(not game.world.events:get(2220) and not game.world.events:get(2223), "campus") assert(not game.world.events:get(1987) and not game.world.events:get(1984) and not game.world.events:get(1941) and not game.world.events:get(2002) and not game.world.events:get(2024) and not game.world.events:get(2100) and not game.world.events:get(2126), "event flags") assert(s.blackoutMap ~= "LAIRS_SHAMOUTI_ISLAND", "blackout place") assert(not (s.tradeFlags or {})[40], "trades") print("STORIES RESTARTED")
  assert(not (s.modData.silver_legends_10 or {}).beatRed and not (s.modData.silver_legends_10 or {}).roams_MEW)
  assert(not s.sapphireLeaders or (s.sapphireLeaders.round == 1 and not s.sapphireLeaders.done.FALKNER))
  assert(not s.inventory.HM_SURF and not s.inventory.BICYCLE and not s.pcItems.RED_SCALE and s.inventory.ULTRA_BALL == 40)
  if hasLevel then assert(s.silverTougherTrainers.level) end
  -- a failed write leaves everything as it was
  local fsw = SaveData.persistenceFs() local W = fsw.write
  if pcall(function() fsw.write = function(p, ...) if p:find("^saves/") then return false, "full" end return W(p, ...) end end) then
    assert(not game:writeSave()) fsw.write = W print("failed write", ids()) assert(SaveData.activeSlot("silver") == first)
  end
  -- first save, by the menu
  tap("start", 20) for _ = 1, 10 do local l = top().list or top() local it = l.items and l.items[l.index] if it and (it.value == "save" or it.id == "save" or it.label == "SAVE") then break end tap("down", 6) end
  tap("a", 30) assert(top().screenId == "Gen2SaveMenu", tostring(top().screenId)) U.wait(80) shot("7-save")
  for i = 1, 900 do if not top() or top().screenId ~= "Gen2SaveMenu" then break end if i % 40 == 0 then U.tap(game, "a") end U.wait(1) end
  print("saved", ids()) assert(raw(first) == bytes, "old file changed by the first save")
  local second = SaveData.activeSlot("silver") assert(second ~= first)
  local n = Ser.decode(raw(second)) assert(n.newGamePlus.run == 1 and n.meta.playthroughId ~= oldId, "ids")
  local ids2 = SaveData.loadOptions().playthroughIds print("bound", ids2 and ids2.silver and ids2.silver[second] == n.meta.playthroughId, ids2 and ids2.silver and ids2.silver[first] == oldId)
  assert(game:writeSave()) assert(raw(first) == bytes) assert(SaveData.activeSlot("silver") == second)
  if LATER then
    s.hallOfFame.count = 1 game.stack:clear() for i = 1, 400 do if top() then break end U.wait(1) end U.wait(80) shot("8-back") for i = 1, 40 do U.tap(game, "a") U.wait(8) end
    print("after league", names(), s.newGamePlus.waiting) assert(#s.boxes[1] == 2 and not s.newGamePlus.waiting) assert(game:writeSave())
  end
  -- back to the old game
  game:showMainMenu() U.wait(20) shot("9-title")
  local other for _, i in ipairs(top().list.items) do if i.value == "new_game_plus_file" then other = true end end
  if other then pickRow("new_game_plus_file") tap("a", 40) shot("9b") tap("a", 60) print("loaded", game.save.player.name, game.world.map.id) assert(game.save.player.name == "GOLD" and #game.save.party == 2) end
  assert(raw(first) == bytes)
  -- obedience, then a third run out of the second
  do
    SaveData.setActiveSlot("silver", second) local x = Save.load(nil, data) game:continueGame(x) U.wait(30)
    local m = x.boxes[1][1] assert(m.otId, "ot") local own = m.otId == x.player.id -- Silver Challenge 1.1: they are your own
    local B = require("src.battle.gen2.Battle") local no = 0
    local fake = setmetatable({ player = m, enemy = m, save = x, emit = function() end, volatile = function() return {} end, useMove = function() end, confusionSelfHit = function() end, monName = function() return "X" end, romText = function() return "" end, moveDisabled = function() return false end, sideOf = function() return "player" end }, { __index = B })
    for _ = 1, 400 do if fake:checkObedience(m.moves[1].id) then no = no + 1 end end m.status = nil
    x.player.badges.RISING = true local all = 0 for _ = 1, 100 do if fake:checkObedience(m.moves[1].id) then all = all + 1 end end x.player.badges.RISING = nil
    print("disobeys of 400", no, "with the 8th badge, of 100", all) assert(all == 0 and (own and no == 0 or not own and no > 250))
    x.party = { Mon.new(data, "CYNDAQUIL", 5), m } table.remove(x.boxes[1], 1)
    x.hallOfFame.count = 1 assert(game:writeSave()) local b2 = raw(second)
    game:showMainMenu() U.wait(20) pickRow("new_game_plus") tap("a", 20) for _ = 1, 9 do local t = top() if not t.rows[t.index].key then break end tap("down", 4) end tap("a") tap("a", 30)
    local z = game.save print("third", z.newGamePlus.run, #z.boxes[1], #z.boxes[2], #z.boxes[3], #(z.boxes[4] or {})) assert(z.newGamePlus.run == 2)
    assert(game:writeSave()) print(ids()) assert(raw(first) == bytes and raw(second) == b2)
    game:showMainMenu() U.wait(20) shot("a-three")
  end
  print("OK all") love.event.quit(0)
end
