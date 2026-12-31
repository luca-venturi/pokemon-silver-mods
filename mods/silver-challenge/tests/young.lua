-- Every species through carry.lua: first stage, level 8, usable moves, what stays. Then a run begun with 1.0.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local data, save, world = game.data, game.save, game.world
  local Mon, Boxes = require("src.battle.gen2.Mon"), require("src.core.gen2.Boxes")
  local Save, Screen = require("src.core.gen2.Save"), nil
  local dir = os.getenv("MOD_SRC") or "mods/silver_challenge"
  local source = love.filesystem.read(dir .. "/carry.lua") or assert(io.open(dir .. "/carry.lua")):read("*a")
  local Carry = assert(load(source))()
  local lib = { Mon = Mon, Boxes = Boxes, Mail = require("src.core.gen2.Mail"), Bag = require("src.inventory.Bag"),
    baseForm = require("src.core.gen2.Breeding").baseForm, keptNickname = require("src.core.gen2.Evolution").keptNickname,
    isShiny = function(m) return Mon.isShiny(m.dvs) end }
  local ids, legends = {}, 0
  for id, def in pairs(data.pokemon) do if type(def) == "table" and def.dex and def.baseStats then ids[#ids + 1] = id end end
  table.sort(ids) assert(#ids == 251, #ids)
  local into = {} for _, id in ipairs(ids) do for _, e in ipairs(data.pokemon[id].evolutions or {}) do into[e.into] = true end end
  local function run(make)
    local old, new = Save.newGame(data), Save.newGame(data)
    old.player.id, new.player.id, new.player.name = 100, 200, "NEW"
    local given = {}
    old.boxes = {}
    for i, id in ipairs(ids) do
      local mon = make(id, i) mon.otId, mon.ot, mon.otName = i % 3 == 0 and 55 or 100, "OLD", "OLD" mon.traded = i % 3 == 0 or nil
      local b = math.ceil(i / 20) old.boxes[b] = old.boxes[b] or {} table.insert(old.boxes[b], mon)
      if Carry.stays(mon) then legends = legends + 1 else given[#given + 1] = mon end
    end
    Carry.apply(new, old, { pokemon = "young", dex = true, items = true, money = true }, data, lib)
    Carry.sign(new, Boxes)
    local got = {} for i = 1, Boxes.NUM_BOXES do for _, m in ipairs(Boxes.box(new, i)) do got[#got + 1] = m end end
    assert(#got == #given, #got .. " of " .. #given)
    return given, got, new
  end
  local given, got = run(function(id, i)
    return Mon.new(data, id, 70, { nickname = i % 2 == 0 and "PAL" or data.pokemon[id].name, item = "BERRY",
      statExp = { hp = 9999, attack = 9999, defense = 9999, speed = 9999, special = 9999 },
      dvs = id == "GYARADOS" and { attack = 10, defense = 10, speed = 10, special = 10 } or i % 5 == 0 and { attack = 15, defense = 10, speed = 10, special = 10 } or nil })
  end)
  assert(legends == 11, legends)
  for i, m in ipairs(got) do
    local was = given[i]
    assert(not into[m.species], m.species .. " is not a first stage")
    assert(m.level == 8 and #m.moves > 0 and m.hp == m.maxHp and m.item == "BERRY" and m.statExp.attack == 0, m.species)
    assert(m.experience == Mon.experienceForLevel(Mon.growthFor(data, data.pokemon[m.species].growthRate), 8), "experience")
    assert(m.nickname == (was.nickname == "PAL" and "PAL" or nil), "nickname")
    assert(m.otId == 200 and m.ot == "NEW" and m.otName == "NEW" and not m.traded, "owner")
    assert(m.unownLetter == was.unownLetter and Mon.isShiny(m.dvs) == Mon.isShiny(was.dvs), "letter, shininess")
    if m.gender ~= was.gender then print("gender", was.species, was.gender, m.species, m.gender) end
    for _, k in ipairs({ "attack", "defense", "speed", "special" }) do assert(m.dvs[k] == was.dvs[k]) end
  end
  given, got = run(function(id) local m = Mon.new(data, id, 5) m.moves[1].pp = 1 return m end)
  for i, m in ipairs(got) do assert(m.level == 5 and not into[m.species]) if m.species == given[i].species then assert(m == given[i]) end end
  print("families fine", #got)

  -- begun with 1.0: strong outsiders in the PC, others waiting for the League, the greeting still to come
  local croc, zap = Mon.new(data, "FERALIGATR", 65), Mon.new(data, "ZAPDOS", 65)
  croc.otId, croc.otName, zap.otId = save.player.id + 1, "OLD", save.player.id + 1
  save.boxes[1] = { croc } save.party = { Mon.new(data, "PIDGEY", 5) }
  save.newGamePlus = { run = 1, say = "pc", waiting = { party = { zap }, boxes = {} } }
  world:setMap("CIANWOOD_CITY", 10, 45, "down") U.wait(60)
  for _ = 1, 40 do U.tap(game, "b") U.wait(8) end
  assert(not save.newGamePlus.say and save.newGamePlus.waiting and croc.level == 65 and croc.otName == "OLD" and croc.otId ~= save.player.id)
  save.hallOfFame.count = 1 U.wait(60) for _ = 1, 40 do U.tap(game, "b") U.wait(8) end
  local back for i = 1, Boxes.NUM_BOXES do for _, m in ipairs(Boxes.box(save, i)) do back = back or m == zap end end
  assert(back and zap.level == 65 and not save.newGamePlus.waiting, "waiting ones come back as they were")
  print("OK all") love.event.quit(0)
end
