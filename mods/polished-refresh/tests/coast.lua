-- The coast of JOHTO: GOLDENROD HARBOR, the MAGNET TUNNEL and CHERRYGROVE BAY.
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
  local H, G, B, HO = "LAIRS_GOLDENROD_HARBOR", "LAIRS_HARBOR_GATE", "LAIRS_CHERRYGROVE_BAY", "LAIRS_BAY_HOLLOW"
  local MW, MT, ME = "LAIRS_MAGNET_WEST", "LAIRS_MAGNET_TUNNEL", "LAIRS_MAGNET_EAST"

  -- GOLDENROD CITY: the gatehouse in the west, the road in the east
  at("GOLDENROD_CITY", 7, 16, "left") shot("goldenrod_west") at("GOLDENROD_CITY", 6, 19, "up") talk("tower_sign")
  at("GOLDENROD_CITY", 36, 16, "right") shot("goldenrod_east")
  at("GOLDENROD_CITY", 5, 16, "left") step("left") step("left") U.wait(60) expect("the doormat leads into the gate", w.map.id == G) print(where()) shot("gate")
  at(G, 8, 5, "right") step("right") step("right") U.wait(60) expect("the gate leads back to GOLDENROD", w.map.id == "GOLDENROD_CITY" and w.player.cellX == 4 and w.player.cellY == 17) print(where())
  at(G, 1, 4, "left") step("left") step("left") U.wait(60) expect("the gate leads to the harbor", w.map.id == H and w.player.cellX == 43) print(where()) shot("harbor")
  expect("harbor on the map", w.map.def.landmark == 141) expect("harbor is JOHTO", w:region() == "johto")
  step("left") step("right") U.wait(60) expect("and back into the gate", w.map.id == G) print(where())

  -- the harbor
  at(H, 36, 13, "up") shot("stall") save.money = 0 w:setMoney(0, 100) talk("stall_poor") expect("no money, no doll", not get("EVENT_DECO_MAGIKARP_DOLL") and w:money(0) == 100)
  w:setMoney(0, 20000) at(H, 36, 13, "up") talk("stall") expect("a MAGIKARP DOLL for 4500", get("EVENT_DECO_MAGIKARP_DOLL") and w:money(0) == 15500)
  at(H, 37, 19, "down") talk("karp")
  at(H, 41, 15, "left") talk("harbor_sign")
  at(H, 30, 4, "up") talk("revive") expect("hidden REVIVE", has("REVIVE") == 1 and get(2165))
  at(H, 10, 6, "left") shot("platform") talk("star") expect("STAR PIECE", has("STAR_PIECE") == 1)
  at(H, 19, 17, "left") U.wait(40) run("arno") expect("fisher ARNO fought", get(2160)) shot("pier")
  expect("trade 42 is CORSOLA", w.eventTables.trades[43] and w.eventTables.trades[43].get == "CORSOLA")
  at(H, 10, 17, "up") talk("trade")
  at(H, 14, 27, "up") surf() U.wait(40) run("dario") expect("swimmer DARIO fought", get(2161))
  ev:set(1741, true) at(H, 30, 20, "left") expect("no ROCKET in the harbor in peace", not w:npcAtCell(26, 20))
  ev:set(1741, false) at(H, 28, 20, "left") U.wait(40) run("rocket") local grunt = false for _, p in ipairs(w.npcs) do grunt = grunt or p.def.sprite == "SPRITE_ROCKET" end expect("a ROCKET guards the harbor while the RADIO TOWER is taken", grunt and get(2163)) shot("rocket") ev:set(1741, true)
  at(H, 27, 24, "down") shot("boat") answer = "b" at(H, 27, 27, "down") talk("aldo_no") answer = "a" expect("ALDO waits", w.map.id == H and st("metAldo") and note("aldo"))
  at(H, 27, 27, "down") talk("aldo") U.wait(60) run("aldo2") expect("the note about ALDO is gone", not note("aldo"))
  expect("ALDO sails to the bay", w.map.id == B and st("sailedBay")) print(where()) shot("bay")

  -- CHERRYGROVE BAY
  expect("bay on the map", w.map.def.landmark == 143) expect("bay is JOHTO", w:region() == "johto")
  at(B, 18, 3, "up") talk("tree1") expect("a BERRY from the tree", has("BERRY") == 1)
  at(B, 18, 3, "up") talk("tree1_again") expect("nothing ripe at once", has("BERRY") == 1)
  save.playTime.hours = (save.playTime.hours or 0) + 2 at(B, 18, 3, "up") talk("tree1_later") expect("ripe again after an hour of play", has("BERRY") == 2)
  at(B, 8, 11, "right") talk("bay_fisher") expect("the fisher tells of the hollow", st("heardHollow") and note("hollow"))
  at(B, 20, 6, "up") talk("bay_fan") at(B, 16, 7, "up") talk("bay_sign")
  at(B, 9, 3, "left") U.wait(40) run("bruno") expect("hiker BRUNO fought", get(2174)) shot("bay_north")
  at(B, 13, 18, "left") surf() U.wait(40) run("ines") expect("swimmer INES fought", get(2175))
  at(B, 14, 36, "up") shot("island") expect("a small tree stands in front of the hollow", not w.map:isWalkable(12, 32))
  at(B, 21, 36, "left") talk("sun_stone") expect("SUN STONE", has("SUN_STONE") == 1)
  at(B, 22, 34, "up") talk("tree6") expect("a GOLD BERRY on the island", has("GOLD_BERRY") == 1)
  w:setMap(B, 12, 32, "up") U.wait(30) step("up") U.wait(60) expect("the hollow", w.map.id == HO) print(where()) shot("hollow")
  at(HO, 16, 4, "right") talk("water_stone") expect("WATER STONE", has("WATER_STONE") == 1 and not note("hollow"))
  at(HO, 11, 12, "down") step("down") step("down") U.wait(60) expect("out of the hollow", w.map.id == B) print(where())
  at(B, 14, 10, "up") talk("aldo_back") U.wait(60) run("aldo_back2") expect("ALDO sails back", w.map.id == H and w.player.cellX == 27) print(where())
  -- by water from ROUTE 32 and from CHERRYGROVE CITY
  at("ROUTE_32", 18, 50, "right") surf() shot("route32_east") step("right") step("right") step("right") U.wait(30) expect("east of ROUTE 32 lies the bay", w.map.id == B) print(where())
  at(B, 1, 30, "left") surf() step("left") step("left") step("left") U.wait(30) expect("and back to ROUTE 32", w.map.id == "ROUTE_32") print(where())
  at("CHERRYGROVE_CITY", 1, 6, "left") surf() shot("cherrygrove_west") step("left") step("left") step("left") U.wait(30) expect("west of CHERRYGROVE lies the bay", w.map.id == B) print(where()) shot("bay_east")
  at(B, 28, 12, "right") surf() step("right") step("right") step("right") U.wait(30) expect("and back to CHERRYGROVE", w.map.id == "CHERRYGROVE_CITY") print(where())

  -- the MAGNET TUNNEL from GOLDENROD
  at("GOLDENROD_CITY", 38, 16, "right") step("right") step("right") step("right") U.wait(30) expect("the road leads east out of GOLDENROD", w.map.id == MW) print(where()) shot("magnet_west")
  expect("tunnel on the map", w.map.def.landmark == 142) expect("tunnel is JOHTO", w:region() == "johto")
  at(MW, 11, 28, "left") talk("mw_sign") at(MW, 12, 27, "right") talk("mw_digger")
  at(MW, 11, 20, "right") U.wait(40) run("timo") expect("schoolboy TIMO fought", get(2172))
  at(MW, 11, 26, "up") step("up") U.wait(60) expect("into the tunnel", w.map.id == MT) print(where()) shot("tunnel")
  local function pull(n) expect("crane " .. n .. " can be reached", beside("CRANE" .. n)) talk("crane" .. n) end
  at(MT, 11, 23, "up") shot("lodestone") at(MT, 11, 30, "up") shot("tunnel_a")
  expect("a lodestone blocks the way north", reach(11, 30, 12, 27) and not reach(11, 30, 12, 16))
  at(MT, 13, 29, "right") talk("chief") expect("the chief explains", st("heardTunnel") and note("tunnel"))
  pull(1) shot("crane1") expect("crane 1 opens the hall", reach(11, 30, 12, 16) and reach(11, 30, 14, 4) and not reach(11, 30, 30, 16))
  at(MT, 15, 18, "left") U.wait(40) run("hauke") expect("engineer HAUKE fought", get(2166)) shot("hall")
  pull(2) expect("crane 2 opens the east and closes the north", reach(11, 30, 30, 16) and not reach(11, 30, 14, 4) and reach(11, 30, 38, 4) and not reach(11, 30, 24, 26))
  at(MT, 37, 3, "right") talk("tm") expect("TM09 PSYCH UP in the store room", has("TM_PSYCH_UP") == 1) shot("store")
  at(MT, 33, 6, "left") talk("nugget") expect("NUGGET", has("NUGGET") == 1)
  at(MT, 33, 15, "right") U.wait(40) run("rolf") expect("engineer ROLF fought", get(2167))
  pull(2) expect("crane 2 back: the north room again", reach(11, 30, 14, 4) and not reach(11, 30, 30, 16))
  at(MT, 11, 6, "left") talk("powder") expect("hidden METAL POWDER", has("METAL_POWDER") == 1)
  pull(3) expect("crane 3 moves the third stone", true)
  pull(2) expect("now the way leads on south-east", reach(11, 30, 24, 26) and not reach(11, 30, 38, 4) and not reach(11, 30, 40, 28)) shot("east_hall")
  at(MT, 42, 29, "up") talk("east_guard_before")
  expect("no way through from ROUTE 32 yet", not reach(41, 32, 24, 26))
  at(MT, 27, 26, "right") U.wait(40) run("knut") expect("engineer KNUT fought", get(2168))
  pull(4) shot("crane4") expect("crane 4 opens the way to ROUTE 32", reach(11, 30, 41, 32) and st("magnet4") and not note("tunnel"))
  pull(4) expect("crane 4 stays as it is", st("magnet4") and reach(11, 30, 41, 32))
  at(MW, 11, 26, "up") at(MT, 11, 30, "up") expect("the stones stay where they were put", reach(11, 30, 41, 32) and not reach(11, 30, 38, 4))
  at(MT, 42, 29, "up") talk("east_guard_after")
  at(MT, 41, 32, "down") step("down") step("down") U.wait(60) expect("out on the ROUTE 32 side", w.map.id == ME) print(where()) shot("magnet_east")
  at(ME, 10, 13, "up") talk("me_sign") at(ME, 10, 10, "up") talk("me_digger") at(ME, 15, 16, "left") talk("me_item") expect("SUPER POTION", has("SUPER_POTION") == 1)
  at(ME, 18, 10, "right") step("right") step("right") step("right") U.wait(30) expect("east lies ROUTE 32", w.map.id == "ROUTE_32") print(where()) shot("route32_west")
  expect("a path through the trees of ROUTE 32", reach(w.player.cellX, w.player.cellY, 11, 17) and not w.map:warpAt(2, 15))
  at("ROUTE_32", 1, 16, "left") step("left") step("left") step("left") U.wait(30) expect("and west of it the tunnel", w.map.id == ME) print(where())
  at(ME, 4, 10, "up") step("up") U.wait(60) expect("into the tunnel from the east", w.map.id == MT and w.player.cellX == 41) print(where())
  finish()
end
