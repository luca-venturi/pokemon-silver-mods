-- The FOSSIL LAB, the dig under UNION CAVE and the two traders in CIANWOOD CITY.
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
  local function grid(x0, y0, x1, y1) for y = y0, y1 do local s = "" for x = x0, x1 do s = s .. (w:npcAtCell(x, y) and "N" or w.map:warpAt(x, y) and "W" or w.map:isWalkable(x, y) and "." or "#") end print(s) end end
  -- VIOLET CITY has no lab any more; DR.CORA works in the RESEARCH CENTER
  local C = "RUINS_OF_ALPH_RESEARCH_CENTER"
  at("VIOLET_CITY", 3, 9, "up") shot("violet") step("up") step("up") U.wait(60) expect("no house in VIOLET", w.map.id == "VIOLET_CITY" and w.player.cellY >= 8) print(where())
  local v = data.gen2Maps.VIOLET_CITY expect("trees again", v.blocks[2 * v.width + 1 + 1] == 0x05 and v.blocks[3 * v.width + 2 + 1] == 0x05)
  local doors = 0 for _, wp in ipairs(v.warps) do if wp.destMap == "LAIRS_FOSSIL_LAB" then doors = doors + 1 end end expect("no door", doors == 0)
  at("RUINS_OF_ALPH_OUTSIDE", 17, 12, "up") U.wait(10) local ro = data.gen2Maps.RUINS_OF_ALPH_OUTSIDE.warps[6] at("RUINS_OF_ALPH_OUTSIDE", ro.x, ro.y + 1, "up") step("up") U.wait(60) expect("research center", w.map.id == C) shot("center") grid(0, 0, 7, 7)
  expect("doctor", beside("DR_CORA")) shot("cora") talk("cora") expect("met", st("fossilLab")) talk("cora2")
  -- a save made in the lab of 1.2
  at("LAIRS_FOSSIL_LAB", 4, 6, "left") run("moved") expect("moved into the real center", where() == C .. " 4,6") print(where()) shot("moved")
  at("LAIRS_FOSSIL_LAB", 4, 5, "left") run("moved2") expect("not into somebody", where() == C .. " 3,6") print(where())
  local lw = data.gen2Maps.LAIRS_FOSSIL_LAB.warps[1] expect("old door leads to the RUINS", lw.destMap == "RUINS_OF_ALPH_OUTSIDE" and lw.destWarp == 6)
  at(C, 2, 6, "down") step("down") step("down") U.wait(60) expect("out to the RUINS", w.map.id == "RUINS_OF_ALPH_OUTSIDE") print(where())
  -- the dig
  at("UNION_CAVE_1F", 14, 27, "right") shot("ladder") step("right") U.wait(60) expect("dig", w.map.id == "LAIRS_FOSSIL_DIG") print(where()) shot("dig")
  step("left") step("right") U.wait(60) expect("back up", w.map.id == "UNION_CAVE_1F") print(where())
  at("UNION_CAVE_1F", 14, 26, "right") step("right") step("right") expect("past the ladder", where() == "UNION_CAVE_1F 16,26")
  local function sight(label, x, y, face, dir, id) at("LAIRS_FOSSIL_DIG", x, y, face) step(dir) run(label) expect(label, get(id)) end
  sight("boris", 12, 18, "up", "up", 2024) sight("edwin", 32, 20, "up", "up", 2025) sight("anselm", 32, 12, "up", "up", 2026)
  for _, f in ipairs({ { "HELIX", "OMANYTE" }, { "DOME", "KABUTO" }, { "AMBER", "AERODACTYL" } }) do
    at("LAIRS_FOSSIL_DIG", 20, 16, "up") expect("rock " .. f[1], beside("FOSSIL_" .. f[1])) shot("rock") talk("rock" .. f[1]) expect("holds " .. f[1], st("fossil" .. f[1]))
    expect("rock gone", not person("FOSSIL_" .. f[1]))
  end
  local N = game.mods.exports.polished_refresh.notes local function note() for _, x in ipairs(N()) do if x.id == "fossil" then print("     note", x.text) return x.text end end return "" end
  expect("note: bring", note():find("HELIX FOSSIL"))
  -- waking them up
  for i = 2, 6 do save.party[i] = Mon.new(data, "RATTATA", 5, {}) end
  at(C, 2, 6, "up") beside("DR_CORA") talk("full") expect("full party keeps the fossil", st("fossilHELIX") and #save.party == 6)
  for i = 6, 2, -1 do save.party[i] = nil end
  beside("DR_CORA") talk("wake") shot("woke")
  local got = {} for _, m in ipairs(save.party) do got[m.species] = m.level end
  expect("three woke up at 15", got.OMANYTE == 15 and got.KABUTO == 15 and got.AERODACTYL == 15 and #save.party == 4) expect("caught in the dex", save.pokedex.caught.AERODACTYL)
  expect("fossils used", not st("fossilHELIX") and not st("fossilDOME") and not st("fossilAMBER")) expect("note gone", note() == "")
  save.newGamePlus = { run = 1, kept = { KABUTO = true } } expect("note for a kept one", note():find("KABUTO")) save.newGamePlus = nil
  at("LAIRS_FOSSIL_DIG", 20, 16, "up") expect("rock is back", beside("FOSSIL_HELIX"))
  local F = game.mods.exports.polished_refresh.fossils() expect("mark for Silver 251", F.OMANYTE and F.KABUTO and F.AERODACTYL)
  local function note2() for _, x in ipairs(N()) do if x.id == "students" then assert(#x.title <= 16) return x.text end end end
  -- the traders
  for i = 2, 4 do save.party[i] = nil end save.party[2] = Mon.new(data, "MACHOP", 22, {}) save.party[3] = Mon.new(data, "MANKEY", 19, {})
  at("CIANWOOD_CITY", 19, 46, "up") shot("traders") answer = "a"
  local function trade(x, label)
    local want = label == "lee" and "MACHOP" or "MANKEY"
    table.sort(save.party, function(a, b) return (a.species == want and 0 or 1) < (b.species == want and 0 or 1) end)
    at("CIANWOOD_CITY", x, 46, "up") U.tap(game, "a") U.wait(10)
    for f = 1, 3000 do if idle() and f > 200 then break end if f % 5 == 0 then U.tap(game, "a") end U.wait(2) if f == 60 or f == 250 or f == 500 then shot("trade_" .. label) end end
  end
  expect("no note before", not note2()) trade(19, "lee") expect("note: one left", note2() and note2():find("HITMONCHAN") and not note2():find("HITMONLEE")) print("     note", note2()) local sp = {} for _, m in ipairs(save.party) do sp[m.species] = m end
  print("party", (function() local t = "" for _, m in ipairs(save.party) do t = t .. m.species .. m.level .. " " end return t end)())
  expect("Hitmonlee at 22", sp.HITMONLEE and sp.HITMONLEE.level == 22 and not sp.MACHOP)
  trade(21, "chan") sp = {} for _, m in ipairs(save.party) do sp[m.species] = m end
  expect("Hitmonchan at 19", sp.HITMONCHAN and sp.HITMONCHAN.level == 19 and not sp.MANKEY) print(sp.HITMONCHAN and sp.HITMONCHAN.nickname, sp.HITMONCHAN and sp.HITMONCHAN.otName)
  expect("once each", save.tradeFlags[40] and save.tradeFlags[41]) expect("note done", not note2()) at("CIANWOOD_CITY", 19, 46, "up") talk("after")
  finish()
end
