-- CELADON UNIVERSITY: the rooms, the four best students, the HYPER TEST and the gifts.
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

  local UNI = { "UNI_1F", "UNI_2F", "UNI_LIBRARY_1F", "UNI_LIBRARY_2F", "UNI_PRINCIPAL", "UNI_WESTWOOD", "UNI_WILLOW", "UNI_NURSE", "UNI_LOUNGE",
    "UNI_CAFETERIA", "UNI_TEST", "UNI_POOL", "UNI_CLASS_1", "UNI_CLASS_2", "UNI_CLASS_3", "UNI_CLASS_4" }
  -- everybody stands on free floor, away from the doors, and no door is walled in by people
  local people = 0
  for _, name in ipairs(UNI) do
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
      if not seen[y * 1000 + x] and w.map:inBounds(x, y) and (w.map:cellCollision(x, y) == 0 or name == "UNI_POOL" and w.map:isWalkable(x, y)) and not taken[x .. "," .. y] then seen[y * 1000 + x] = true q[#q + 1] = { x, y } end end end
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
  expect("the university has its people (" .. people .. ")", people >= 60)

  -- the door in CELADON CITY, and every door inside leads back where it came from
  door("university", "CELADON_CITY", 3, 29, "LAIRS_UNI_1F")
  for _, name in ipairs(UNI) do
    local id = "LAIRS_" .. name
    for i, wp in ipairs(w.maps[id].warps) do
      local to = w.maps[wp.destMap]
      local back = to and to.warps[wp.destWarp]
      if not (back and (wp.destMap == "CELADON_CITY" or back.destMap == id)) then expect(name .. " door " .. i .. " has a way back", false) end
    end
  end
  at("LAIRS_UNI_1F", 25, 13, "up") step("up") U.wait(60) expect("stairs lead up", w.map.id == "LAIRS_UNI_2F") shot("upstairs")
  at("LAIRS_UNI_1F", 9, 5, "up") step("up") U.wait(60) expect("classroom 2", w.map.id == "LAIRS_UNI_CLASS_2") shot("classroom")
  step("down") step("down") U.wait(60)
  at("LAIRS_UNI_CLASS_2", 3, 14, "down") step("down") step("down") U.wait(60) expect("and back into the hall", w.map.id == "LAIRS_UNI_1F" and w.player.cellX == 9)
  at("LAIRS_UNI_2F", 21, 1, "up") step("up") U.wait(60) expect("the pool", w.map.id == "LAIRS_UNI_POOL") shot("pool")
  at("LAIRS_UNI_1F", 21, 13, "up") step("up") U.wait(60) expect("the library", w.map.id == "LAIRS_UNI_LIBRARY_1F") shot("library")
  at("LAIRS_UNI_LIBRARY_1F", 10, 1, "up") step("up") U.wait(60) expect("the library upstairs", w.map.id == "LAIRS_UNI_LIBRARY_2F") shot("library2")

  -- the PRINCIPAL and the four
  face("LAIRS_UNI_PRINCIPAL", 2, 2) talk("principal") expect("a RARE CANDY for the walk round", has("RARE_CANDY") == 1 and st("uniCandy")) shot("principal")
  talk("principal2") expect("he tells of the four", st("heardFour") and has("BRIGHTPOWDER") == 0)
  expect("a note for the four", note("uniFour") ~= nil)
  local FOUR = { { "LAIRS_UNI_CLASS_4", 5, 3, "right", 2221, "ELECTABUZZ" }, { "LAIRS_UNI_LOUNGE", 5, 6, "right", 2222, "NINETALES" },
    { "LAIRS_UNI_CAFETERIA", 11, 4, "up", 2220, "ARCANINE" }, { "LAIRS_UNI_POOL", 4, 4, "up", 2223, "GOLDUCK" } }
  for i, one in ipairs(FOUR) do
    local before = #fights
    w:setMap(one[1], one[2], one[3], one[4]) U.wait(40) run("four" .. i)
    if #fights == before then talk("four" .. i .. "b") end
    expect("student " .. i .. " battles with " .. one[6], #fights == before + 1 and fights[#fights]:find(one[6]) and get(one[5]))
  end
  shot("four")
  expect("the note sends you back to him", (note("uniFour") or ""):find("has something"))
  face("LAIRS_UNI_PRINCIPAL", 2, 2) talk("principal3") expect("BRIGHTPOWDER for beating all four", has("BRIGHTPOWDER") == 1 and st("uniPrize"))
  talk("principal4") expect("only once", has("BRIGHTPOWDER") == 1)
  expect("the note is gone", note("uniFour") == nil)

  -- the man in classroom 1
  local before = #fights
  at("LAIRS_UNI_CLASS_1", 5, 7, "right") expect("IMAKUNI stands there", person("UNI_IMAKUNI") ~= nil)
  talk("imakuni") expect("IMAKUNI battles and gives a BITTER BERRY", #fights == before + 1 and fights[#fights]:find("PSYDUCK") and has("BITTER_BERRY") == 1 and st("imakuniGift")) shot("imakuni")
  talk("imakuni2") expect("only once", #fights == before + 1 and has("BITTER_BERRY") == 1)

  -- the HYPER TEST
  face("LAIRS_UNI_TEST", 4, 2) U.tap(game, "a") U.wait(6)
  local asked = answers("test wrong", { true, true, true, true, true, true })
  expect("a note for the test", (note("uniTest") or ""):find("Five right"))
  expect("saying yes to everything fails the test (" .. asked .. " questions)", asked == 6 and not st("testPassed") and #save.party == 1)
  U.tap(game, "a") U.wait(6) answers("test no", { false }) expect("you need not take it", not st("testPassed"))
  for i = 2, 6 do save.party[i] = Mon.new(data, "RATTATA", 5) end
  U.tap(game, "a") U.wait(6) answers("test right", { true, true, false, true, false, true })
  expect("the right answers pass, and a full party makes the prize wait", st("testPassed") and not st("uniKarp") and #save.party == 6) shot("test")
  for i = 6, 2, -1 do save.party[i] = nil end
  talk("test prize") local karp = save.party[2]
  expect("a MAGIKARP at level 10", karp and karp.species == "MAGIKARP" and karp.level == 10 and st("uniKarp"))
  expect("that knows DRAGON RAGE", karp and #karp.moves == 2 and karp.moves[2].id == "DRAGON_RAGE" and karp.moves[2].pp == 10)
  expect("and is in the POKéDEX", save.pokedex.caught.MAGIKARP == true)
  talk("test after") expect("only one", #save.party == 2)
  expect("the test's note is gone", note("uniTest") == nil)
  save.party[2] = nil

  -- gifts, the cook and the nurse
  for _, one in ipairs({ { "LAIRS_UNI_2F", 2, 3, "FRESH_WATER" }, { "LAIRS_UNI_CLASS_4", 4, 9, "X_SPECIAL" }, { "LAIRS_UNI_LOUNGE", 1, 3, "ELIXER" },
    { "LAIRS_UNI_LIBRARY_1F", 11, 4, "QUICK_CLAW" }, { "LAIRS_UNI_CAFETERIA", 0, 6, "LEMONADE" }, { "LAIRS_UNI_WESTWOOD", 4, 3, "RAGECANDYBAR" } }) do
    local had = has(one[4])
    face(one[1], one[2], one[3]) talk("gift " .. one[4]) talk("gift again " .. one[4])
    expect(one[4] .. " is given once", has(one[4]) == had + 1)
  end
  save.player.money = 9000
  face("LAIRS_UNI_CAFETERIA", 0, 4) talk("cook poor") expect("the cook wants her money", has("LEFTOVERS") == 0 and save.player.money == 9000)
  save.player.money = 20000
  talk("cook") expect("LEFTOVERS for 9800", has("LEFTOVERS") == 1 and save.player.money == 10200 and st("uniLeftovers")) shot("cook")
  talk("cook again") expect("one box only", has("LEFTOVERS") == 1 and save.player.money == 10200)
  save.party[1].hp = 3 save.party[1].status = "PSN" save.party[1].moves[1].pp = 1
  weak = true
  face("LAIRS_UNI_NURSE", 4, 2) talk("nurse") expect("the nurse heals", save.party[1].hp == save.party[1].maxHp and save.party[1].status == nil and save.party[1].moves[1].pp > 1) shot("nurse")
  weak = false
  -- something to read
  at("LAIRS_UNI_LIBRARY_1F", 6, 4, "up") talk("book") expect("books can be read", texts["book"])
  -- a save made in the 1.7.0 library, on a cell that is now a shelf
  at("LAIRS_UNI_LIBRARY_1F", 6, 3, "down") U.wait(120) run("moved")
  expect("a save inside a new shelf is put beside the door", w.map.id == "LAIRS_UNI_LIBRARY_1F" and w.player.cellX == 4 and w.player.cellY == 10)
  at("LAIRS_UNI_LIBRARY_2F", 2, 9, "down") U.wait(120) run("moved2")
  expect("and upstairs beside the stairs", w.map.id == "LAIRS_UNI_LIBRARY_2F" and w.player.cellX == 10 and w.player.cellY == 1)
  at("LAIRS_UNI_LIBRARY_2F", 6, 7, "down") U.wait(60)
  expect("a save on free floor stays", w.player.cellX == 6 and w.player.cellY == 7)
  at("LAIRS_UNI_LIBRARY_1F", 4, 11, "down") U.wait(40)
  expect("the door mat is no shelf", w.map.id ~= "LAIRS_UNI_LIBRARY_1F" or (w.player.cellX == 4 and w.player.cellY == 11))
  at("LAIRS_UNI_1F", 14, 1, "up") talk("plate") expect("door plates can be read", texts["plate"])
  finish()
end
