-- Better stock town by town, the Master Ball and Rare Candy after the League, and
-- free evolution items that no shop buys back.
local U = require("tests.drivers.util")
local FieldMoves = require("src.world.gen2.FieldMoves")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local w, save, bad = game.world, game.save, 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function shot(n) U.wait(2) assert(U.still(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function top() return game.stack:top() end
  game.mods.modOptions.silver_comfort = game.mods.modOptions.silver_comfort or {}
  local opt = game.mods.modOptions.silver_comfort
  w:setMap("CHERRYGROVE_CITY", 20, 10, "down") U.wait(60)
  local function visit(spawn, yes)
    save.visitedSpawns = save.visitedSpawns or {} save.visitedSpawns[spawn] = yes
    for _, row in ipairs(FieldMoves.FLYPOINTS) do
      if row.spawn == spawn and row.flag then save.engineFlags = save.engineFlags or {} save.engineFlags[row.flag] = yes end
    end
    assert(FieldMoves.hasVisitedSpawn(save, spawn) == yes, spawn)
  end
  local TOWNS = { "AZALEA", "GOLDENROD", "OLIVINE", "BLACKTHORN", "INDIGO" }
  local function shelf(id, kind)
    w:openMart(kind or 0, id, function() end) U.wait(5)
    local ids = {} for _, e in ipairs(top().entries) do ids[#ids + 1] = e.id end
    local twice = {} for _, i in ipairs(ids) do assert(not twice[i], "twice " .. i) twice[i] = true end
    game.stack:clear() U.wait(2) return " " .. table.concat(ids, " ") .. " ", twice
  end
  for _, t in ipairs(TOWNS) do visit("SPAWN_" .. t, false) end
  save.hallOfFame = { count = 0, teams = {} }
  check("start", shelf(1) == " POKE_BALL POTION ANTIDOTE PARLYZ_HEAL AWAKENING ", shelf(1))
  local WANT = { AZALEA = "POTION SUPER_POTION ANTIDOTE", GOLDENROD = "POKE_BALL GREAT_BALL POTION", OLIVINE = "SUPER_POTION HYPER_POTION ANTIDOTE",
    BLACKTHORN = "GREAT_BALL ULTRA_BALL POTION SUPER_POTION HYPER_POTION MAX_POTION", INDIGO = "MAX_POTION FULL_RESTORE ANTIDOTE PARLYZ_HEAL AWAKENING FULL_HEAL" }
  for _, t in ipairs(TOWNS) do
    visit("SPAWN_" .. t, true) local s = shelf(1) check("after " .. t, s:find(" " .. WANT[t] .. " ", 1, true), s)
  end
  local _, has = shelf(3) check("Azalea repels", has.SUPER_REPEL and has.MAX_REPEL and has.CHARCOAL)
  _, has = shelf(1) check("no dear items yet", not has.MASTER_BALL and not has.RARE_CANDY)
  save.hallOfFame.count = 1
  for id = 0, 32 do
    local s, h = shelf(id)
    local balls = h.POKE_BALL or h.GREAT_BALL or h.ULTRA_BALL
    check("mart " .. id, id == 15 and not h.MASTER_BALL and not h.GREAT_BALL
      or id ~= 15 and (h.MASTER_BALL ~= nil) == (balls ~= nil) and (h.RARE_CANDY ~= nil) == (balls ~= nil), #s > 300 and "long" or s)
  end
  _, has = shelf(4, 3) check("pharmacy", has.MAX_POTION and has.FULL_RESTORE and not has.MASTER_BALL)

  -- buying
  local m_
  local function pay() for _ = 1, 8 do if m_.phase == "buy" and not m_.message and not m_.confirm then return end tap("a", 40) end end
  save.player.money = 999999 save.inventory, save.bagOrder = {}, {}
  w:openMart(0, 1, function() end) U.wait(20) local m = top() m_ = m
  tap("a", 20)
  for _ = 1, #m.entries - 2 do tap("down", 3) end shot("list")
  check("at Master Ball", m:selected().id == "MASTER_BALL" and m:selected().price == 50000)
  tap("a") tap("down", 4) check("19 at most", m.qty == 19, m.qty) shot("many") tap("up", 4) tap("a", 90) shot("ask") pay()
  check("bought", save.inventory.MASTER_BALL == 1 and save.player.money == 949999, save.player.money)
  tap("down") check("Rare Candy", m:selected().id == "RARE_CANDY" and m:selected().price == 200000)
  tap("a") tap("down", 4) check("4 at most", m.qty == 4, m.qty) shot("candy") pay()
  check("candies", save.inventory.RARE_CANDY == 4 and save.player.money == 149999, save.player.money)
  tap("a") pay() check("too dear", save.inventory.RARE_CANDY == 4 and save.player.money == 149999)
  check("no gain", m.items.MASTER_BALL.price / 2 < 50000 and m.items.RARE_CANDY.price / 2 < 200000)
  -- selling
  save.inventory.FIRE_STONE, save.inventory.POTION = 5, 5
  m.message, m.confirm = nil, nil m:enterSell()
  m:offerToSell("FIRE_STONE", 5) check("stone not bought back", m.phase == "sell" and m.message ~= nil) shot("stone") m.message = nil
  m:offerToSell("POTION", 5) check("potion sold", m.phase == "sellQuantity") game.stack:clear()
  -- switches
  opt.better_stock, opt.rare_candy = false, false _, has = shelf(1)
  check("switches off", not has.GREAT_BALL and has.MASTER_BALL and not has.RARE_CANDY) opt.better_stock, opt.rare_candy = nil, nil
  print(bad == 0 and "OK stock" or "FAILED stock") love.event.quit(bad == 0 and 0 or 1)
end
