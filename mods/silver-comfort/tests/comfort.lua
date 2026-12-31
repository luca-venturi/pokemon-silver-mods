-- Everything but running, the save files and the Pokedex: shop, TM names, shared
-- experience, Fly, WAIT, TMs, the move menu and the bag. Also with each switch off.
local U = require("tests.drivers.util")
local Mon = require("src.battle.gen2.Mon")
local Battle = require("src.battle.gen2.Battle")
local Bag = require("src.inventory.Bag")
local Clock = require("src.core.gen2.Clock")
local Screens = require("src.ui.Screens")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(45)
  local w, save, data, mods = game.world, game.save, game.data, game.mods
  mods.modOptions.silver_comfort = mods.modOptions.silver_comfort or {}
  local opt, bad = mods.modOptions.silver_comfort, 0
  local function check(name, ok, ...) print("T", ok and "ok" or "BAD", name, ...) if not ok then bad = bad + 1 end end
  local function shot(n) U.wait(2) assert(U.still(game, S .. "/" .. n .. ".png")) end
  local function tap(k, n) U.tap(game, k) U.wait(n or 10) end
  local function top() return game.stack:top() end
  w:setMap("CHERRYGROVE_CITY", 20, 10, "down") U.wait(40)
  save.player.money = 50000
  save.party = { Mon.new(data, "FERALIGATR", 40), Mon.new(data, "ALAKAZAM", 40), Mon.new(data, "PIDGEY", 40), Mon.new(data, "ONIX", 40) }
  for _, m in ipairs(save.party) do m.otId = save.player.id end

  -- shop
  save.inventory, save.bagOrder = {}, nil
  w:openMart(0, 1, function() end) U.wait(20) local m = top() shot("shop-1-top")
  tap("down") tap("down") shot("shop-2-top") tap("a", 20) shot("shop-3-list")
  check("ten items", #m.entries >= 10, #m.entries) check("free", m.entries[1].price == 0)
  tap("a", 20) for _ = 1, 4 do tap("up", 4) end shot("shop-4-many") tap("a", 90) tap("a", 60) tap("a", 60)
  check("bought", save.inventory[m.entries[1].id] == 5 and save.player.money == 50000, save.inventory[m.entries[1].id], save.player.money)
  for _ = 1, 6 do if m.phase == "top" then break end tap("b", 30) end
  tap("a", 20) check("normal shelf", m.phase == "buy" and m.entries[1].price > 0, m.entries[1].id) tap("b", 20)
  tap("up", 5) check("up from first is QUIT", m.topIndex == 4) tap("up", 5) tap("up", 5) tap("a", 20) check("sell", m.phase == "sell") shot("shop-5-sell") tap("b", 20)
  game.stack:clear() opt.shop = false
  w:openMart(0, 1, function() end) U.wait(20) shot("shop-6-off") tap("up") check("switch off: three rows", top().topIndex == 3) opt.shop = nil game.stack:clear()
  -- Celadon TMs
  w:openMart(0, 25, function() end) U.wait(20) tap("a", 20) for _ = 1, 23 do tap("down", 3) end shot("tm-shop") check("all TMs", #top().entries == 50, #top().entries) game.stack:clear()
  -- Game Corner
  local ScriptMenu = require("src.ui.gen2.ScriptMenu")
  local n = 0
  local seenHeader = {}
  local function look(t, depth) if type(t) ~= "table" or seenHeader[t] or depth > 7 then return end seenHeader[t] = true
    if type(t.items) == "table" and type(t.items[1]) == "string" and t.items[1]:find("^TM%d%d") then n = n + 1
      game.stack:push(ScriptMenu.new(game, { header = t, style = "vertical", balance = "coins", onChoose = function() end })) shot("corner-" .. n) print("T", "ok", "header", table.concat(t.items, "|"), t.left, t.top, t.right, t.bottom) game.stack:pop() end
    for _, v in pairs(t) do look(v, depth + 1) end end
  look(w.scripts or {}, 0) look(data.gen2Scripts or {}, 0) look(w.menus or {}, 0) check("corner menus", n >= 1, n)

  -- shared experience
  local function fight(share)
    opt.exp_share = share
    local party = { Mon.new(data, "FERALIGATR", 40), Mon.new(data, "ALAKAZAM", 40), Mon.new(data, "PIDGEY", 40), Mon.new(data, "ONIX", 40) }
    for _, p in ipairs(party) do p.otId = save.player.id end
    party[3].hp = 0
    local b = Battle.new({ data = data, party = party, wild = Mon.new(data, "SNORLAX", 40), save = save })
    b.participants = { [1] = true } local was = {} for i, p in ipairs(party) do was[i] = p.experience end
    b:takeEvents() b:awardExperience(b.enemy)
    local got, texts = {}, {} for i, p in ipairs(party) do got[i] = p.experience - was[i] end
    for _, e in ipairs(b:takeEvents()) do if e.text then texts[#texts + 1] = tostring(e.text):gsub("\n", "/") end end
    print("T", "ok", "exp", table.concat(got, " "), table.concat(texts, " ; ")) return got
  end
  local ok, a = pcall(fight, false) if not ok then print("T BAD", a) bad = bad + 1 else
    local b = fight(nil) check("not shared", a[1] > 0 and a[2] == 0) check("shared", b[1] == a[1] and b[2] == math.floor(a[1] / 2) and b[4] == b[2] and b[3] == 0) end

  -- TMs
  save.inventory, save.bagOrder = { TM_ICE_BEAM = 1, HM_SURF = 1, RARE_CANDY = 2 }, nil
  game:consumeItem("TM_ICE_BEAM") check("TM kept", save.inventory.TM_ICE_BEAM == 1) opt.tms = false game:consumeItem("TM_ICE_BEAM") check("TM used", not save.inventory.TM_ICE_BEAM) opt.tms = nil
  -- bag
  save.inventory, save.bagOrder = {}, nil
  local k = 0 for id, it in pairs(data.items) do if type(it) == "table" and it.pocket == "ITEM" and k < 40 then k = k + 1 Bag.add(save, id, 1, data) end end
  local held = 0 for _ in pairs(save.inventory) do held = held + 1 end check("40 kinds", held == 40, held)
  check("500 of one", Bag.add(save, "ULTRA_BALL", 99, data) and Bag.add(save, "ULTRA_BALL", 401, data) and save.inventory.ULTRA_BALL == 500, save.inventory.ULTRA_BALL)
  check("no more than 999", not Bag.add(save, "ULTRA_BALL", 500, data) and save.inventory.ULTRA_BALL == 500)
  opt.bag = false check("limits back", not Bag.add(save, "POKE_BALL", 200, data) and not Bag.add(save, "ULTRA_BALL", 1, data)) opt.bag = nil
  Screens.push(game, "Gen2PackMenu", { save = save, items = data.items, onClose = function() game.stack:pop() end }) U.wait(20) tap("right", 20) shot("bag-500") game.stack:clear()

  -- the move menu
  tap("start", 20) local menuItems = {} local t = top() for _, i in ipairs((t.list or t).items) do menuItems[#menuItems + 1] = tostring(i.label) end shot("start") print("T", "ok", "start", table.concat(menuItems, " "))
  game.stack:clear()
  Screens.push(game, "Gen2PartyMenu", { save = save, party = save.party, onClose = function() game.stack:pop() end, onCancel = function() game.stack:pop() end }) U.wait(20) tap("a", 20) shot("party-moves") game.stack:clear()

  -- WAIT
  Clock.setTime(save, 9, 0) Clock.setWeekday(save, 2) local function find(label) tap("start", 20) local l = top().list or top() for i, it in ipairs(l.items) do if it.label == label then return it end end end
  local item = find("WAIT") check("WAIT offered", item) item.onSelect() U.wait(5) shot("wait") tap("a", 200) local h = Clock.hour(save) check("waited", h == 10, h, Clock.weekday(save)) game.stack:clear()
  opt.wait = false check("WAIT off", not find("WAIT")) opt.wait = nil game.stack:clear()

  -- Fly
  local FieldMoves = require("src.world.gen2.FieldMoves") local real = FieldMoves.flyPoints
  FieldMoves.flyPoints = function(s, l, region) return { { landmark = 1, name = "A", spawn = 1 } }, region or "johto" end
  local Gear = require("src.ui.gen2.Pokegear")
  local g = setmetatable({ fly = { 1 }, flyRegion = "johto", flyIndex = 1, otherFly = { region = "kanto", rows = { 1, 2 }, index = 2 } }, { __index = Gear })
  Gear.updateFlyMap(g, { wasPressed = function(_, k2) return k2 == "right" end }) check("fly turned over", g.flyRegion == "kanto" and #g.fly == 2 and g.otherFly.region == "johto")
  FieldMoves.flyPoints = real
  print(bad == 0 and "OK comfort" or "FAILED comfort " .. bad) love.event.quit(bad == 0 and 0 or 1)
end
