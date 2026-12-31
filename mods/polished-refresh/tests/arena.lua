-- The BATTLE TOWER and the BATTLE FACTORY: the way in, seven battles in a row, BATTLE POINTS and what they buy.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local FI = require("src.core.gen2.FlagIds")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local save, data, w = game.save, game.data, game.world
  local n, fails = 0, 0
  local function shot(name) U.wait(1) n = n + 1 U.shot(game, ("%s/%03d_%s.png"):format(S, n, name)) end
  local function newParty(species, level) save.party = { Mon.new(data, species or "GENGAR", level or 100, { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } }) }
    save.party[1].moves = { { id = "AEROBLAST", pp = 40, maxPp = 40 } } end
  newParty()
  local weak = false
  local function heal() if weak then return end for _, m in ipairs(save.party) do m.hp = m.maxHp m.status = nil for _, v in ipairs(m.moves) do v.pp = 40 end end end
  local function idle() return not w:busy() and not game.stack:top() and not w.fade and not w.queuedScript end
  local texts, fights = {}, {}
  local answer = "a"
  local function run(label, limit)
    local calm, seen = 0, nil
    for f = 1, limit or 24000 do
      local s = game.stack:top()
      if s and type(s.battle) == "table" and s.battle.enemyParty and seen ~= s.battle then seen = s.battle local t = "" for _, m in ipairs(seen.enemyParty) do t = t .. m.species .. m.level .. " " end fights[#fights + 1] = t print("     " .. label, "FIGHT", t) U.wait(150) shot(label .. "_battle") end
      if s and s.battle and f % 10 == 0 then heal() end
      if w.textbox and not texts[label] then texts[label] = true U.wait(60) shot(label) end
      if idle() then calm = calm + 1 if calm > 40 then return true end else calm = 0 end
      if f % 4 == 0 and not idle() then U.tap(game, s and s.phase == "ask-switch" and "b" or answer) end
      U.wait(1)
    end
    print("FAIL STUCK", label, w.map.id, w.player.cellX, w.player.cellY) shot("stuck_" .. label) love.event.quit(1) U.wait(50) return false
  end
  local function where() return w.map.id .. " " .. w.player.cellX .. "," .. w.player.cellY end
  local function at(map, x, y, dir) w:setMap(map, x, y, dir) U.wait(30) run(map) end
  local function step(dir) U.hold(game, dir, 14) U.wait(20) end
  local function talk(label) U.tap(game, "a") U.wait(6) run(label) end
  local function expect(what, ok) if not ok then fails = fails + 1 end print(ok and "ok  " or "FAIL", what, ok and "" or where()) end
  local ids = FI.events(data.gen2Constants)
  local ev = w.events
  local function flag(name, v) ev:set(ids[name], v ~= false) end
  local function get(name) return ev:get(type(name) == "number" and name or ids[name]) end
  local function mine() return save.modData.polished_refresh or {} end
  local function st(k) return mine()["story_" .. k] end
  local function person(name) for _, p in ipairs(w.npcs) do if p.def.name == "LAIRS_" .. name then return p end end end
  local function beside(name) local p = person(name) if not p then return false end
    for _, d in ipairs({ { 0, 1, "up" }, { -1, 0, "right" }, { 1, 0, "left" }, { 0, -1, "down" } }) do
      local x, y = p.cellX + d[1], p.cellY + d[2]
      if w.map:isWalkable(x, y) and not w.map:warpAt(x, y) and not w:npcAtCell(x, y) then w:setMap(w.map.id, x, y, d[3]) U.wait(30) return true end end end
  local function has(item) return (save.inventory or {})[item] or 0 end
  local function johto(...) for _, b in ipairs({ ... }) do save.player.badges[b] = true end end
  save.player.badges = save.player.badges or {} save.player.kantoBadges = save.player.kantoBadges or {}
  local function finish() print(fails == 0 and "ALL OK" or "FAILS " .. fails) love.event.quit(fails == 0 and 0 or 1) end
  local FM = require("src.world.gen2.FieldMoves")
  local function grid(x0, y0, x1, y1) for y = y0, y1 do local s = "" for x = x0, x1 do s = s .. (w:npcAtCell(x, y) and "N" or w.map:warpAt(x, y) and "W" or w.map:isWalkable(x, y) and "." or "#") end print(s) end end
  local function door(label, map, x, y, inside)
    at(map, x, y + 1, "up") step("up") U.wait(60) expect(label .. " in", w.map.id == inside) shot(label)
    local wp = w.map.def.warps[1] at(inside, wp.x, wp.y - 1, "down") step("down") step("down") U.wait(60) expect(label .. " out", w.map.id == map and w.player.cellY == y + 1) end
  save.silverTougherTrainers = { level = "off" }
  local N = game.mods.exports.polished_refresh.notes local function note(id) for _, x in ipairs(N()) do if x.id == id then assert(#x.title <= 16, x.title) print("     note", x.title, "|", x.text) return x.text end end return nil end
  local seen, clash = {}, 0 for id, d in pairs(w.maps) do if type(d) == "table" and d.group and d.map then local k = d.group * 1000 + d.map if seen[k] then clash = clash + 1 print("CLASH", id, seen[k]) end seen[k] = id end end
  expect("every map has its own number", clash == 0)
  -- every move and species of the new teams exists
  local bad = 0 for _, class in pairs(data.gen2Trainers.classes) do for _, t in pairs(class.trainers or {}) do if type(t) == "table" and type(t.id) == "string" and (t.id:find("^LAIRS_") or t.id:find("^SILVER_ROAD_")) then
    for _, m in ipairs(t.party) do if not data.pokemon[m.species] then bad = bad + 1 print("BAD species", m.species) end for _, mv in ipairs(m.moves or {}) do if not data.moves[mv] then bad = bad + 1 print("BAD move", mv, t.name) end end end end end end
  expect("teams are made of real POKéMON and moves", bad == 0)
  local function shopOf(label, list)
    save.money = 99999 local before = table.concat(w.marts.lists[1], ",")
    U.tap(game, "a") U.wait(30) for f = 1, 400 do local top = game.stack:top() if top and top.entries then break end if f % 8 == 0 then U.tap(game, "a") end U.wait(2) end
    local top = game.stack:top() expect(label .. " open", top and top.entries ~= nil) if top and top.entries then local t = "" for _, e in ipairs(top.entries) do t = t .. e.id .. ":" .. tostring(e.price) .. " " end print("     stock", t) expect(label .. " stock", t:find(list)) end
    U.wait(30) shot(label) for f = 1, 200 do if idle() then break end if f % 6 == 0 then U.tap(game, "b") end U.wait(2) end run(label .. "_close")
    expect("mart list is the game's again", table.concat(w.marts.lists[1], ",") == before)
  end

  local function reach(x0, y0, x1, y1)
    local seen, q = { [y0 * 1000 + x0] = true }, { { x0, y0 } }
    for _, c in ipairs(q) do
      if c[1] == x1 and c[2] == y1 then return true end
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do
        local x, y = c[1] + d[1], c[2] + d[2]
        if not seen[y * 1000 + x] and w.map:inBounds(x, y) and w.map:cellCollision(x, y) == 0 then seen[y * 1000 + x] = true q[#q + 1] = { x, y } end
      end
    end
    return false
  end
  local function surf() w:applyPlayerState(FM.PLAYER_SURF) U.wait(5) end
  local function has3(item) return has(item) end
  -- Plays a scene and gives these answers to its questions, in order; after them always YES.
  local function answers(label, list, limit)
    local asked, calm, open = 0, 0, false
    for f = 1, limit or 12000 do
      local s = game.stack:top()
      if s and s.battle and f % 10 == 0 then heal() end
      if w.choicebox and not open then open = true asked = asked + 1 end
      if not w.choicebox then open = false end
      if idle() then calm = calm + 1 if calm > 40 then return asked end else calm = 0 end
      if f % 4 == 0 and not idle() then
        local key = "a"
        if w.choicebox and list[asked] == false then key = "b" end
        U.tap(game, s and s.phase == "ask-switch" and "b" or key)
      end
      U.wait(1)
    end
    print("FAIL STUCK", label, where()) fails = fails + 1 return asked
  end
  local function objectAt(x, y) for _, p in ipairs(w.npcs) do if p.cellX == x and p.cellY == y then return p end end end
  -- Stands next to whoever is at x,y, looking at them.
  local function face(map, x, y)
    w:setMap(map, x, y + 1, "up") U.wait(30)
    for _, d in ipairs({ { 0, 1, "up" }, { -1, 0, "right" }, { 1, 0, "left" }, { 0, -1, "down" } }) do
      local px, py = x + d[1], y + d[2]
      if w.map:cellCollision(px, py) == 0 and not w.map:warpAt(px, py) and not w:npcAtCell(px, py) then w:setMap(map, px, py, d[3]) U.wait(30) return true end
    end
    print("FAIL nobody can stand beside", map, x, y) fails = fails + 1
  end


  local ROOMS = { "TOWER_GATE", "TOWER_OUTSIDE", "TOWER_1F", "TOWER_2F", "TOWER_ELEVATOR", "TOWER_HALLWAY", "TOWER_ROOM", "FACTORY_1F", "FACTORY_HALLWAY", "FACTORY_ROOM" }
  -- everybody stands on free floor, away from the doors, and no door is walled in by people
  local people = 0
  for _, name in ipairs(ROOMS) do
    local id = "LAIRS_" .. name
    local def = w.maps[id] expect(name .. " exists", def ~= nil)
    local first = def.warps[1]
    w:setMap(id, first.x, first.y, "up") U.wait(20)
    local taken = {}
    for _, p in ipairs(w.npcs) do
      people = people + 1
      local key = p.cellX .. "," .. p.cellY
      if w.map:cellCollision(p.cellX, p.cellY) ~= 0 or w.map:warpAt(p.cellX, p.cellY) or taken[key] then expect(name .. " person at " .. key .. " stands on free floor", false) end
      taken[key] = true
    end
    for _, b in ipairs(def.bgEvents or {}) do
      if w.map:cellCollision(b.x, b.y) == 0 then expect(name .. " sign at " .. b.x .. "," .. b.y .. " is on something", false) end
    end
    -- flood from the first door
    local seen, q = {}, {}
    for _, d in ipairs({ { 0, -1 }, { 0, 1 }, { 1, 0 }, { -1, 0 } }) do local x, y = first.x + d[1], first.y + d[2]
      if w.map:inBounds(x, y) and w.map:cellCollision(x, y) == 0 and not taken[x .. "," .. y] then seen[y * 1000 + x] = true q[#q + 1] = { x, y } end end
    for _, c in ipairs(q) do for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do local x, y = c[1] + d[1], c[2] + d[2]
      if not seen[y * 1000 + x] and w.map:inBounds(x, y) and (w.map:cellCollision(x, y) == 0 or false) and not taken[x .. "," .. y] then seen[y * 1000 + x] = true q[#q + 1] = { x, y } end end end
    for i, wp in ipairs(def.warps) do
      local ok = seen[wp.y * 1000 + wp.x]
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do ok = ok or seen[(wp.y + d[2]) * 1000 + wp.x + d[1]] end
      if not ok then expect(name .. " door " .. i .. " can be reached", false) end
    end
    for _, p in ipairs(w.npcs) do
      local ok = false
      for _, d in ipairs({ { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0, -1 } }) do ok = ok or seen[(p.cellY + d[2]) * 1000 + p.cellX + d[1]]
        -- across a counter counts too
        or w.map:cellCollision(p.cellX + d[1], p.cellY + d[2]) == 0x90 and seen[(p.cellY + 2 * d[2]) * 1000 + p.cellX + 2 * d[1]] end
      if not ok then expect(name .. " person at " .. p.cellX .. "," .. p.cellY .. " can be talked to", false) end
    end
  end

  expect("both houses have their people (" .. people .. ")", people >= 28)
  -- the teams are made of real POKéMON, moves and things to hold
  local A = game.mods.exports.polished_refresh.arena()
  local bad, kinds = 0, {}
  for _, list in ipairs({ A.pool, A.palmer, A.thorton }) do for _, row in ipairs(list) do
    kinds[row[1]] = true
    if not data.pokemon[row[1]] then bad = bad + 1 print("BAD species", row[1]) end
    if not data.items[row[2]] then bad = bad + 1 print("BAD item", row[2]) end
    local n = 0 for id in row[3]:gmatch("[%u%d_]+") do n = n + 1 if not data.moves[id] then bad = bad + 1 print("BAD move", id, row[1]) end end
    if n ~= 4 then bad = bad + 1 print("BAD count", row[1]) end
  end end
  for _, goods in ipairs(A.goods) do for _, one in ipairs(goods) do if not data.items[one[1]] then bad = bad + 1 print("BAD goods", one[1]) end end end
  for _, one in ipairs(A.who) do if not data.gen2Trainers.classes[one[1]] then bad = bad + 1 print("BAD class", one[1]) end end
  local count = 0 for _ in pairs(kinds) do count = count + 1 end
  expect("the pool holds real POKéMON, moves and items (" .. count .. " kinds)", bad == 0 and count >= 70)

  -- Plays a scene with battles. mode "win": theirs hang by a thread; "lose": yours do.
  local mode = "win"
  local told = {}
  local function play(label, limit)
    local calm, seen, other, menus, lastMenu = 0, nil, false, 0, nil
    for f = 1, limit or 60000 do
      local s = game.stack:top()
      local b = s and type(s.battle) == "table" and s.battle
      if b and b.enemyParty and seen ~= b then
        seen = b
        local t = "" for _, m in ipairs(b.enemyParty) do t = t .. m.species .. m.level .. " " end
        fights[#fights + 1] = { text = t, foe = b.enemyParty, mine = b.party, name = b.trainer and b.trainer.name, tower = b.inBattleTowerBattle, first = b.party[1] }
        print("     " .. label, "FIGHT", b.trainer and b.trainer.name, t)
        if mode == "win" then for _, m in ipairs(b.enemyParty) do m.hp = 1 end end
        if not texts[label .. "_battle"] then texts[label .. "_battle"] = true U.wait(200) shot(label .. "_battle") end
      end
      if seen and seen.over and not told[seen] then told[seen] = true if (seen.outcome == "win") ~= (mode == "win") then
        local t = "" for _, m in ipairs(seen.party) do t = t .. m.species .. " " .. m.hp .. "/" .. m.maxHp .. " " .. m.moves[1].id .. m.moves[1].pp .. " " end print("     outcome", seen.outcome, seen.turn, t) end end
      -- the battles are real, so the test tips them: in "win" yours are quick and well and theirs hang by a thread
      if b and f % 2 == 0 then
        for _, m in ipairs(b.party) do if mode == "win" then if m.hp > 0 then m.hp = m.maxHp end m.status = nil m.stats.speed = 999 elseif m.hp > 1 then m.hp = 1 end end
        if mode == "win" then for _, m in ipairs(b.enemyParty) do if m.hp > 1 then m.hp = 1 end end end
      end
      if w.textbox and not texts[label] then texts[label] = true U.wait(60) shot(label) end
      if s and not s.battle and not (seen and not seen.over) and s ~= lastMenu and s.screenId == "Gen2ScriptMenu" then
        lastMenu = s menus = menus + 1
        if menus <= 3 or (label == "factory" and menus <= 8) then U.wait(12) shot(label .. "_menu" .. menus) end
      end
      if idle() then calm = calm + 1 if calm > 40 then return true end else calm = 0 end
      if f % 4 == 0 and not idle() then
        -- the list of who comes in next, after one of yours has fainted
        if s and seen and not seen.over and (tostring(s.screenId):find("Party") or not s.battle) then U.tap(game, f % 8 == 0 and "a" or "down")
        elseif s and s.phase == "refuse-move" then other = true U.tap(game, "a")
        elseif s and s.phase == "moves" and other then other = false U.tap(game, "down")
        else U.tap(game, s and s.phase == "ask-switch" and "b" or answer) end
      end
      U.wait(1)
    end
    local s = game.stack:top() print("STUCK TOP", s and s.screenId, s and s.phase, s and s.battle and "battle", seen and seen.over, s and s.index, s and s.cursor)
    print("FAIL STUCK", label, where()) fails = fails + 1 shot("stuck_" .. label) love.event.quit(1) U.wait(50) return false
  end
  local function strong(n)
    save.party = {}
    for i = 1, n or 3 do
      save.party[i] = Mon.new(data, ({ "LAPRAS", "SNORLAX", "BLISSEY", "PIDGEY" })[i], ({ 60, 72, 66, 5 })[i], { dvs = { attack = 15, defense = 15, speed = 15, special = 15 } })
      save.party[i].moves = { { id = "AEROBLAST", pp = 5, maxPp = 5 } }
      save.party[i].item = "GOLD_BERRY"
    end
  end

  -- the way in
  at("ROUTE_40", 9, 6, "up") shot("route40") step("up") U.wait(60) expect("a gatehouse on ROUTE 40", w.map.id == "LAIRS_TOWER_GATE") shot("gate")
  at("LAIRS_TOWER_GATE", 4, 6, "down") step("down") step("down") U.wait(60) expect("and back out", w.map.id == "ROUTE_40" and w.player.cellX == 9 and w.player.cellY == 6)
  at("LAIRS_TOWER_GATE", 4, 1, "up") step("up") U.wait(60) expect("behind it the tower", w.map.id == "LAIRS_TOWER_OUTSIDE") shot("outside")
  at("LAIRS_TOWER_OUTSIDE", 9, 12, "up") shot("tower")
  at("LAIRS_TOWER_OUTSIDE", 9, 10, "up") step("up") U.wait(60) expect("the lobby", w.map.id == "LAIRS_TOWER_1F") shot("lobby")
  expect("the lobby does not become the place to wake up", save.blackoutMap ~= "LAIRS_TOWER_OUTSIDE")
  at("LAIRS_TOWER_1F", 1, 7, "left") step("left") U.wait(60) expect("a lounge upstairs", w.map.id == "LAIRS_TOWER_2F") shot("lounge")
  face("LAIRS_TOWER_1F", 10, 5) talk("desk") expect("the desk explains the rules", st("towerTold")) expect("a note for the tower", (note("tower") or ""):find("Seven wins"))
  at("LAIRS_TOWER_1F", 11, 1, "up") step("up") U.wait(60) expect("the lift", w.map.id == "LAIRS_TOWER_ELEVATOR") shot("lift")
  face("LAIRS_TOWER_ELEVATOR", 3, 1) talk("lift") U.wait(40) expect("goes up to the hallway", w.map.id == "LAIRS_TOWER_HALLWAY" and w.player.cellX == 11) shot("hallway")
  step("up") U.wait(60) expect("and the hallway's lift door leads back", w.map.id == "LAIRS_TOWER_ELEVATOR")
  step("down") step("down") U.wait(60) expect("down to the lobby", w.map.id == "LAIRS_TOWER_1F")
  for _, x in ipairs({ 5, 7, 9, 13, 15 }) do at("LAIRS_TOWER_HALLWAY", x, 1, "up") step("up") U.wait(60) if w.map.id ~= "LAIRS_TOWER_ROOM" then expect("door at " .. x .. " opens", false) end end
  shot("room") step("down") step("down") U.wait(60) expect("the room leads back to the hallway", w.map.id == "LAIRS_TOWER_HALLWAY")

  -- too few
  strong(2) face("LAIRS_TOWER_ROOM", 1, 2) U.tap(game, "a") U.wait(6) play("few") expect("two are too few", #fights == 0 and not st("towerTried"))
  -- seven wins with three of four
  strong(4) local party = save.party local chosen = { party[1], party[2], party[3] }
  party[1].hp, party[1].status, party[1].moves[1].pp = 7, "PSN", 2
  local money, exp = save.player.money, party[1].experience
  face("LAIRS_TOWER_ROOM", 1, 2) U.tap(game, "a") U.wait(6) play("run", 90000)
  expect("seven battles", #fights == 7)
  local ok, names = true, {}
  for _, f in ipairs(fights) do
    names[f.name] = true
    ok = ok and f.tower and #f.foe == 3 and #f.mine == 3 and f.first ~= chosen[1] and f.first.species == chosen[1].species and f.mine[3].species == chosen[3].species
    for _, m in ipairs(f.mine) do ok = ok and m.level == 50 and m.item == "GOLD_BERRY" and m.moves[1].id == "AEROBLAST" end
    for _, m in ipairs(f.foe) do ok = ok and m.level == 50 and m.item ~= nil and #m.moves == 4 end
    local k = {} for _, m in ipairs(f.foe) do if k[m.species] then ok = false end k[m.species] = true end
  end
  local different = 0 for _ in pairs(names) do different = different + 1 end
  expect("by tower rules, three against your first three, everybody at level 50 (" .. different .. " different trainers)", ok and different >= 3)
  expect("3 BATTLE POINTS and a run to your name", st("bp") == 3 and st("towerRuns") == 1 and st("towerBest") == 1)
  expect("no money, no experience", save.player.money == money and party[1].experience == exp)
  expect("your own POKéMON are as they were", save.party == party and #party == 4 and party[1].level == 60 and party[2].level == 72 and party[1].hp == 7 and party[1].status == "PSN" and party[1].moves[1].pp == 2 and party[1].item == "GOLD_BERRY")
  party[1].hp, party[1].status = party[1].maxHp, nil
  expect("you stay in the room", w.map.id == "LAIRS_TOWER_ROOM" and person("ARENA_FOE") == nil) shot("after")
  -- from here on with Silver Challenge's HARD, if that mod is on: it must leave these teams alone
  save.silverTougherTrainers = { level = "hard" }
  -- a loss
  mode = "lose" fights = {}
  for _, m in ipairs(party) do m.moves = { { id = "SPLASH", pp = 40, maxPp = 40 } } end
  face("LAIRS_TOWER_ROOM", 1, 2) U.tap(game, "a") U.wait(6) play("loss", 90000)
  expect("a loss ends the run and the streak, nothing else", #fights == 1 and st("towerRuns") == 0 and st("towerBest") == 1 and st("bp") == 3 and w.map.id == "LAIRS_TOWER_ROOM" and party[1].hp == party[1].maxHp)
  -- the TYCOON
  mode = "win" fights = {}
  for _, m in ipairs(party) do m.moves = { { id = "AEROBLAST", pp = 5, maxPp = 5 } } end
  mine().story_towerRuns = 1
  face("LAIRS_TOWER_ROOM", 1, 2) U.tap(game, "a") U.wait(6) play("second", 90000)
  expect("the second run warns of PALMER", #fights == 7 and st("towerRuns") == 2 and st("bp") == 6 and fights[7].name ~= "TYCOON PALMER")
  fights = {}
  face("LAIRS_TOWER_ROOM", 1, 2) U.tap(game, "a") U.wait(6) play("palmer", 90000)
  expect("PALMER is the last of the third run", #fights == 7 and fights[7].name == "TYCOON PALMER" and fights[7].text:find("DRAGONITE50 SNORLAX50 TYRANITAR50"))
  expect("6 BP and a LUCKY EGG", st("bp") == 12 and st("towerRuns") == 3 and st("towerBoss") and st("towerPrize") and has("LUCKY_EGG") == 1)
  expect("the tower's note is gone", note("tower") == nil)

  -- what the points buy
  local function buy(x, y, map, item)
    face(map, x, y) U.tap(game, "a") U.wait(6)
    for f = 1, 6000 do if has(item) >= 1 then break end
      local top = game.stack:top()
      if top and top.screenId == "Gen2ScriptMenu" and not texts["list_" .. item] then texts["list_" .. item] = true U.wait(12) shot("list_" .. item) end
      if f % 4 == 0 and not idle() then U.tap(game, "a") end U.wait(1) end
    U.wait(30) shot("shop_" .. item)
    for f = 1, 6000 do if idle() then break end if f % 4 == 0 then U.tap(game, "b") end U.wait(1) end
    U.wait(40)
  end
  buy(17, 5, "LAIRS_TOWER_1F", "HP_UP") expect("a tonic for 1 BP", has("HP_UP") == 1 and st("bp") == 11)
  buy(18, 5, "LAIRS_TOWER_1F", "PP_UP") expect("a PP UP for 2 BP", has("PP_UP") == 1 and st("bp") == 9)
  mine().story_bp = 0
  face("LAIRS_TOWER_1F", 17, 5) U.tap(game, "a") U.wait(6)
  for f = 1, 300 do if f % 4 == 0 and not idle() then U.tap(game, "a") end U.wait(1) end
  for f = 1, 6000 do if idle() then break end if f % 4 == 0 then U.tap(game, "b") end U.wait(1) end
  expect("nothing without points", has("HP_UP") == 1 and st("bp") == 0)

  -- the FACTORY
  door("factory", "VERMILION_CITY", 19, 5, "LAIRS_FACTORY_1F")
  face("LAIRS_FACTORY_1F", 12, 3) talk("factory desk") expect("the desk explains", st("factoryTold")) expect("a note for the factory", (note("factory") or ""):find("Seven wins"))
  at("LAIRS_FACTORY_1F", 13, 1, "up") step("up") U.wait(60) expect("stairs to the machines", w.map.id == "LAIRS_FACTORY_HALLWAY") shot("machines")
  at("LAIRS_FACTORY_HALLWAY", 5, 1, "up") step("up") U.wait(60) expect("and to the battle floor", w.map.id == "LAIRS_FACTORY_ROOM") shot("floor")
  step("left") step("right") U.wait(60) expect("the ladder leads back", w.map.id == "LAIRS_FACTORY_HALLWAY")
  fights = {} strong(2) party = save.party
  local dex = 0 for _ in pairs(save.pokedex.caught) do dex = dex + 1 end
  face("LAIRS_FACTORY_ROOM", 6, 5) U.tap(game, "a") U.wait(6) play("factory", 120000)
  expect("seven battles with borrowed POKéMON", #fights == 7)
  ok = true local swapped = 0
  for i, f in ipairs(fights) do
    ok = ok and f.tower and #f.foe == 3 and #f.mine == 3
    for _, m in ipairs(f.foe) do ok = ok and m.level == 50 end
    for _, m in ipairs(f.mine) do ok = ok and m.level == 50 and m ~= party[1] and m ~= party[2] end
    if i > 1 and f.first == fights[i - 1].foe[1] and f.first.hp > 0 then swapped = swapped + 1 end
  end
  expect("all at level 50, none of them yours", ok)
  expect("after a win one of theirs can be taken (" .. swapped .. " swaps)", swapped == 6)
  local dex2 = 0 for _ in pairs(save.pokedex.caught) do dex2 = dex2 + 1 end
  expect("your own party waits untouched and the POKéDEX counts nothing", save.party == party and #party == 2 and dex2 == dex)
  expect("3 BP and a run", st("bp") == 3 and st("factoryRuns") == 1)
  mine().story_factoryRuns = 2 fights = {}
  face("LAIRS_FACTORY_ROOM", 6, 5) U.tap(game, "a") U.wait(6) play("thorton", 120000)
  expect("THORTON is the last of the third run", #fights == 7 and fights[7].name == "HEAD THORTON" and fights[7].text:find("SCIZOR50 PORYGON250 STARMIE50"))
  expect("6 BP and a MASTER BALL", st("bp") == 9 and st("factoryPrize") and has("MASTER_BALL") == 1)
  mode = "lose" fights = {}
  face("LAIRS_FACTORY_ROOM", 6, 5) U.tap(game, "a") U.wait(6) play("factory loss", 120000)
  expect("a loss in the factory costs the streak only", #fights == 1 and st("factoryRuns") == 0 and st("factoryBest") == 3 and save.party == party and w.map.id == "LAIRS_FACTORY_ROOM")
  finish()
end
