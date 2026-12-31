-- The old Rocket story of 1.0 in every state, and the hints for the notepad.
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
  local M = save.modData.polished_refresh or {} save.modData.polished_refresh = M
  local ids2 = { 1932 }
  local function states(name, flags, badge, champion, want)
    for f = 1960, 1998 do w.events:set(f, false) end
    M.story_heardBlaine = nil save.player.kantoBadges.VOLCANO = badge or nil save.inventory.MASTER_BALL = nil
    for _, f in ipairs(flags) do w.events:set(f, true) end
    save.hallOfFame = { count = champion and 1 or 0 }
    at("VIRIDIAN_FOREST", 14, 43, "left") local r = 0 for _, o in ipairs(w.npcs) do if tostring(o.def.sprite):match("ROCKET") then r = r + 1 end end expect(name .. " no rockets", r == 0)
    at("PEWTER_CITY", 14, 9, "up") for _, o in ipairs(w.npcs) do if tostring(o.def.sprite):match("ROCKET") then expect("pewter rocket", false) end end
    at("CINNABAR_ISLAND", 12, 13, "right") talk(name) local notes = game.mods.exports.polished_refresh.notes() for _, x in ipairs(notes) do if x.id == "lab" then print("     note", x.text) end end
    expect(name .. " master ball", has("MASTER_BALL") == want.ball)
    at("CINNABAR_ISLAND", 8, 6, "up") step("up") U.wait(60) expect(name .. " way in", (w.map.id == "CINNABAR_VOLCANO_1F") == want.open)
    if want.open then at("CINNABAR_OLD_LAB", 11, 4, "up") talk(name .. "_tank") expect(name .. " done", get(1987))
      at("CINNABAR_ISLAND", 12, 13, "right") talk(name .. "_again") expect(name .. " one ball", has("MASTER_BALL") == (want.total or 1)) end
  end
  states("nothing", {}, false, true, { ball = 0, open = false })
  states("badge", {}, true, true, { ball = 0, open = true })
  states("forest", { 1984, 1964, 1965 }, false, true, { ball = 0, open = true })
  states("boss", { 1984, 1985, 1986, 1964, 1995 }, true, true, { ball = 0, open = true })
  states("done", { 1984, 1985, 1986, 1987, 1996 }, true, true, { ball = 1, open = true })
  states("reward", { 1984, 1985, 1986, 1987, 1988, 1997 }, true, true, { ball = 0, open = true, total = 0 })
  -- the notepad, over the whole story
  local N = game.mods.exports.polished_refresh.notes
  local function ids() local t = {} for _, x in ipairs(N(save)) do t[#t + 1] = x.id assert(#x.title <= 16, x.title) if #x.text > 130 then print("LONG", #x.text, x.text) end print("     ", x.group, x.title, x.text) end return table.concat(t, " ") end
  local function reset() for k in pairs(M) do if k ~= "carried" then M[k] = nil end end save.pokedex.caught = {} for f = 1940, 1998 do w.events:set(f, false) end save.hallOfFame = { count = 0 } save.player.badges = {} save.player.kantoBadges = {} end
  local function check(keys, caught, want, champ) for _, k in ipairs(keys) do M[k] = M[k] or true end for _, c in ipairs(caught) do save.pokedex.caught[c] = true end if champ ~= nil then save.hallOfFame = { count = champ and 1 or 0 } end
    local got = ids() expect("notes '" .. want .. "' got '" .. got .. "'", got == want) end
  reset() check({}, {}, "")
  check({ "story_heardBell", "story_lyraHello" }, {}, "bell elm") flag("EVENT_CLEARED_RADIO_TOWER") M.story_lyraFirst = true
  check({ "story_sawBeasts" }, {}, "beasts") check({ "roams_RAIKOU" }, { "ENTEI", "SUICUNE" }, "roams_RAIKOU") check({ "story_heardHoOh" }, {}, "roams_RAIKOU trust") check({}, { "RAIKOU" }, "trust") check({}, {}, "trust", true)
  check({ "story_rainbowWing" }, {}, "hooh") check({}, { "HO_OH" }, "")
  check({ "story_metLawrence" }, {}, "ferry") check({ "story_orangeTicket", "story_lawrenceZapdos" }, {}, "zapdos") check({ "story_lawrenceAngry" }, { "ZAPDOS" }, "shrine") check({ "story_silverWing" }, {}, "lugia") check({ "roams_LUGIA" }, {}, "roams_LUGIA") check({}, { "LUGIA" }, "")
  check({ "story_seaMap" }, {}, "seamap") check({ "story_sailedFaraway" }, {}, "mew") check({}, { "MEW" }, "")
  M.story_gsBall = 1 check({}, {}, "gsball") M.story_gsBall = 2 check({}, {}, "gsball") M.story_gsBall = 3 check({}, {}, "gsball") M.story_gsBall = 4 check({}, {}, "")
  check({ "story_lyraWarning" }, {}, "slowpoke", false) flag("EVENT_CLEARED_SLOWPOKE_WELL") check({ "story_lyraCoin" }, {}, "yellow") M.story_petrelGate = true
  check({ "story_lyraMortar" }, {}, "mahogany") johto("GLACIER") check({ "story_lyraGoodbye" }, {}, "league") check({ "story_lyraSetsOut" }, {}, "lyra", true) M.story_lyraTour = 9 check({}, {}, "lyra") check({ "story_lyraChampion" }, {}, "")
  print("legends of", (function() local n = 0 for _ in pairs(M) do n = n + 1 end return n end)())
  finish()
end
