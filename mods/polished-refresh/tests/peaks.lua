-- The RUGGED ROAD, SNOWTOP MOUNTAIN, the SINJOH RUINS and the EMBEDDED TOWER.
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
  local GT, RS, RN, SI, SS, SC = "LAIRS_RUGGED_GATE", "LAIRS_RUGGED_SOUTH", "LAIRS_RUGGED_NORTH", "LAIRS_SNOWTOP_INSIDE", "LAIRS_SNOWTOP_SUMMIT", "LAIRS_SNOWTOP_CENTER"
  local CH, SR, SH, MS, ET = "LAIRS_SINJOH_CHAMBER", "LAIRS_SINJOH_RUINS", "LAIRS_SINJOH_HOUSE", "LAIRS_MYSTRI_STAGE", "LAIRS_EMBEDDED_TOWER"
  local ROA = "RUINS_OF_ALPH_OUTSIDE"
  local function slide(dir) U.hold(game, dir, 14) U.wait(320) end
  flag("EVENT_BEAT_PSYCHIC_NORMAN")

  -- the gatehouse on ROUTE 39 and the GO-GOGGLES
  at("ROUTE_39", 13, 5, "up") shot("route39") step("up") step("up") U.wait(60) expect("gatehouse on ROUTE 39", w.map.id == GT) shot("gate")
  for _ = 1, 6 do step("up") end run("guard") expect("no way through without goggles", w.map.id == GT and w.player.cellY >= 3 and st("heardGoggles") and note("goggles")) print(where())
  at(GT, 1, 4, "left") talk("guard_talk") at(GT, 6, 5, "right") talk("gate_girl") expect("no candy yet", has("RARE_CANDY") == 0)
  at("OLIVINE_PORT", 9, 14, "up") shot("port") talk("goggles") expect("GO-GOGGLES fished out", st("goggles") and not note("goggles"))
  at("OLIVINE_PORT", 9, 14, "up") U.wait(20) expect("the ball is gone", not w:npcAtCell(9, 13))
  at(GT, 6, 5, "right") talk("gate_girl2") expect("RARE CANDY from the girl", has("RARE_CANDY") == 1)
  at(GT, 1, 4, "left") talk("guard_talk2")
  at(GT, 4, 6, "up") for _ = 1, 7 do step("up") end U.wait(60) expect("through the gate to the RUGGED ROAD", w.map.id == RS) print(where()) shot("rugged_south")
  expect("RUGGED ROAD on the map", w.map.def.landmark == 144) expect("RUGGED ROAD is JOHTO", w:region() == "johto")
  step("down") U.wait(60) expect("and back into the gate", w.map.id == GT) print(where())
  at(GT, 4, 6, "down") step("down") step("down") U.wait(60) expect("out to ROUTE 39", w.map.id == "ROUTE_39" and w.player.cellY == 4) print(where())

  -- RUGGED ROAD
  at(RS, 19, 34, "up") talk("rugged_sign")
  at(RS, 22, 33, "up") U.wait(40) run("kuno") expect("hiker KUNO fought", get(2193))
  at(RS, 9, 24, "right") U.wait(40) run("ignaz") expect("firebreather IGNAZ fought", get(2192)) shot("rugged_mid")
  at(RS, 21, 18, "right") U.wait(40) run("wenzel") expect("hiker WENZEL fought", get(2191))
  at(RS, 9, 7, "left") U.wait(40) run("jaro") expect("bird keeper JARO fought", get(2190)) shot("rugged_top")
  at(RS, 28, 9, "up") talk("revive") expect("REVIVE", has("REVIVE") == 1)
  at(RS, 26, 13, "right") talk("stone") expect("HARD STONE", has("HARD_STONE") == 1)
  at(RS, 6, 21, "right") talk("iron") expect("hidden IRON", has("IRON") == 1)
  at(RS, 13, 20, "left") U.wait(20) expect("a rock to smash", w:npcAtCell(12, 20) ~= nil) shot("rock")
  at(RS, 18, 13, "up") talk("glove_early") expect("no belt without a brick", has("BLACKBELT_I") == 0)
  at(RS, 16, 1, "up") step("up") step("up") step("up") U.wait(30) expect("north of the road lies more road", w.map.id == RN) print(where()) shot("rugged_north")
  at(RN, 16, 16, "down") step("down") step("down") step("down") U.wait(30) expect("and back south", w.map.id == RS) print(where())
  at(RN, 11, 11, "left") U.wait(40) run("toru") expect("black belt TORU fought", get(2197))
  at(RN, 28, 11, "up") talk("camp") expect("EVERSTONE from the hiker", has("EVERSTONE") == 1 and st("campStone"))
  at(RN, 5, 4, "left") talk("xattack") expect("X ATTACK", has("X_ATTACK") == 1)
  at(RN, 27, 4, "left") talk("hyper") expect("HYPER POTION", has("HYPER_POTION") == 1)
  at(RN, 25, 9, "up") talk("brick") expect("hidden BRICK PIECE", has("BRICK_PIECE") == 1)
  at(RS, 18, 13, "up") talk("glove") expect("BLACKBELT for the brick", has("BLACKBELT_I") == 1 and has("BRICK_PIECE") == 0 and st("glove"))

  -- SNOWTOP MOUNTAIN
  at(RN, 10, 6, "up") shot("mountain") step("up") U.wait(60) expect("into the mountain", w.map.id == SI) print(where()) shot("inside")
  expect("SNOWTOP on the map", w.map.def.landmark == 145) expect("SNOWTOP is JOHTO", w:region() == "johto")
  step("down") step("down") U.wait(60) expect("and out again", w.map.id == RN) print(where())
  at(SI, 9, 20, "left") U.wait(40) run("finn") expect("boarder FINN fought", get(2200))
  at(SI, 28, 20, "right") U.wait(40) run("marit") expect("skier MARIT fought", get(2201))
  at(SI, 24, 20, "up") shot("ice") slide("up") expect("the wrong lane ends at a rock", w.player.cellX == 24 and w.player.cellY == 10) print(where())
  at(SI, 10, 20, "up") slide("up") expect("the left lane stops under a rock", w.player.cellX == 10 and w.player.cellY == 12) print(where())
  slide("right") expect("then east to the next rock", w.player.cellX == 21 and w.player.cellY == 12) print(where()) shot("ice2")
  slide("up") expect("then north off the ice", w.player.cellX == 21 and w.player.cellY == 7) print(where())
  expect("the ladder is within reach", reach(21, 7, 30, 3))
  at(SI, 9, 4, "left") talk("ether") expect("ETHER", has("ETHER") == 1)
  at(SI, 3, 26, "left") talk("ice_item") expect("NEVERMELTICE", has("NEVERMELTICE") == 1)
  at(SI, 33, 26, "left") talk("band") expect("FOCUS BAND", has("FOCUS_BAND") == 1)
  at(SI, 7, 22, "left") talk("calcium") expect("hidden CALCIUM", has("CALCIUM") == 1)
  at(SI, 20, 4, "up") shot("ami") talk("ami_early") expect("AMI waits for the five sisters", st("heardAmi") and not st("amiBeaten") and note("ami"))
  for _, s in ipairs({ "NAOKO", "SAYO", "ZUKI", "KUNI", "MIKI" }) do flag("EVENT_BEAT_KIMONO_GIRL_" .. s) end
  at(SI, 20, 4, "up") talk("ami") expect("AMI dances", st("amiBeaten") and has("PP_UP") == 1 and not note("ami"))
  at(SI, 20, 4, "up") talk("ami_after")
  at(SI, 30, 3, "right") step("right") U.wait(60) expect("up the ladder to the summit", w.map.id == SS) print(where()) shot("summit")
  expect("summit on the map", w.map.def.landmark == 145)
  step("down") step("down") shot("summit2") at(SS, 7, 6, "up") step("up") U.wait(60) expect("and down again", w.map.id == SI) print(where())
  at(SS, 21, 6, "up") step("up") U.wait(60) expect("POKéMON CENTER in the rock", w.map.id == SC) shot("center")
  local nurse = false for _, p in ipairs(w.npcs) do nurse = nurse or p.def.sprite == "SPRITE_NURSE" end expect("a nurse is in", nurse)
  at(SC, 3, 6, "down") step("down") step("down") U.wait(60) expect("out of the center", w.map.id == SS) print(where(), save.blackoutMap)
  at(SS, 16, 26, "down") talk("view") shot("view")
  at(SS, 21, 26, "right") talk("max_revive") expect("MAX REVIVE", has("MAX_REVIVE") == 1)

  -- the fifth chamber of the RUINS OF ALPH
  at(ROA, 12, 9, "up") shot("crack") talk("crack_guard") expect("a scientist guards the crack", st("heardSinjoh") and note("sinjoh") and w:npcAtCell(12, 8) ~= nil)
  for _, s in ipairs({ "HO_OH", "KABUTO", "OMANYTE", "AERODACTYL" }) do flag("EVENT_SOLVED_" .. s .. "_PUZZLE") end
  at(ROA, 12, 10, "up") U.wait(30) expect("with four puzzles done he steps aside", not w:npcAtCell(12, 8) and w:npcAtCell(13, 8) ~= nil) shot("crack_open")
  at(ROA, 12, 9, "right") step("up") at(ROA, 12, 8, "right") talk("crack_friend")
  at(ROA, 12, 8, "up") step("up") U.wait(60) expect("into the fifth chamber", w.map.id == CH) print(where()) shot("chamber")
  step("down") step("down") U.wait(60) expect("and out again", w.map.id == ROA) print(where())
  answer = "b" at(CH, 3, 5, "up") step("up") U.wait(20) run("panel_no") expect("the panel asks first", w.map.id == CH)
  answer = "a" step("down") step("up") U.wait(20) run("panel") U.wait(60) run("panel2") expect("the UNOWN carry you to the SINJOH RUINS", w.map.id == SR and st("sinjohSeen") and not note("sinjoh")) print(where()) shot("sinjoh")
  expect("SINJOH RUINS on the map", w.map.def.landmark == 146)
  at(SR, 3, 12, "left") talk("elixer") expect("MAX ELIXER", has("MAX_ELIXER") == 1)
  at(SR, 15, 16, "up") step("up") U.wait(60) expect("a cabin in the snow", w.map.id == SH) shot("cabin")
  at(SH, 2, 4, "left") talk("cabin_man")
  at(SH, 3, 6, "down") step("down") step("down") U.wait(60) expect("out of the cabin", w.map.id == SR) print(where())

  -- CYNTHIA
  at(SR, 7, 4, "up") step("up") U.wait(60) expect("onto the MYSTRI STAGE", w.map.id == MS) print(where()) shot("stage")
  at(MS, 7, 8, "up") talk("cynthia_early") expect("CYNTHIA waits for a CHAMPION", st("metCYNTHIA") and not st("beatCYNTHIA") and note("cynthia"))
  save.hallOfFame = save.hallOfFame or {} save.hallOfFame.count = 1 save.hallOfFame.entered = true
  at(MS, 7, 8, "up") talk("cynthia") U.wait(60) run("cynthia2") expect("CYNTHIA beaten", st("beatCYNTHIA") and has("TWISTEDSPOON") == 1 and not note("cynthia"))
  expect("an EGG lies on the stage", st("eggShown") and w:npcAtCell(6, 8) ~= nil and note("egg")) shot("egg")
  for i = 2, 6 do save.party[i] = Mon.new(data, "RATTATA", 5) end
  at(MS, 6, 9, "up") talk("egg_full") expect("no room for the EGG", not st("eggTaken") and #save.party == 6)
  save.party[6] = nil at(MS, 6, 9, "up") talk("egg") local e = save.party[6]
  expect("the EGG comes along", st("eggTaken") and e and e.isEgg and e.species == "TOGEPI" and not note("egg") and not w:npcAtCell(6, 8))
  if e then local mv = "" for _, m in ipairs(e.moves or {}) do mv = mv .. (type(m) == "table" and m.id or tostring(m)) .. " " end print("     egg", e.species, e.level, e.eggSteps, mv, e.shiny, Mon.isShiny and Mon.isShiny(e.dvs)) expect("it knows AEROBLAST", mv:find("AEROBLAST")) end
  for i = 2, 6 do save.party[i] = nil end
  at(MS, 7, 8, "up") talk("cynthia_again") expect("she battles again", #fights >= 2)
  at(MS, 6, 18, "down") step("down") step("down") U.wait(60) expect("off the stage", w.map.id == SR) print(where())
  at(SH, 6, 4, "up") talk("gramps") U.wait(60) run("gramps2") expect("the ABRA sends you back to the RUINS OF ALPH", w.map.id == ROA and w.player.cellX == 12 and w.player.cellY == 8) print(where())

  -- STEVEN
  local R47 = "LAIRS_ROUTE_47"
  at(R47, 20, 4, "up") shot("route47") step("up") U.wait(60) expect("a door in the cliff of ROUTE 47", w.map.id == ET) print(where()) shot("tower")
  expect("the tower lies on ROUTE 47", w.map.def.landmark == 127)
  step("down") U.wait(60) expect("and out again", w.map.id == R47) print(where())
  save.hallOfFame = nil
  at(ET, 8, 10, "up") talk("steven_early") expect("STEVEN waits for a CHAMPION", st("metSTEVEN") and not st("beatSTEVEN") and note("steven"))
  save.hallOfFame = { count = 1, entered = true }
  local before = #fights at(ET, 8, 10, "up") talk("steven") U.wait(60) run("steven2") expect("STEVEN beaten", st("beatSTEVEN") and has("METAL_COAT") == 1 and not note("steven") and #fights == before + 1)
  at(ET, 8, 10, "up") talk("steven_again") expect("he battles again", #fights == before + 2)
  for _, f in ipairs(fights) do print("     fight", f) end
  finish()
end
