-- What a new run takes along. `old` is a save read from its file, so nothing in
-- here can change the game it came from.
local Carry = {}

local MAX_MONEY, MAX_COINS = 999999, 9999
-- They stay in the old game: their stories start again, and those would count as
-- finished if the Pokedex said "caught".
local LEGENDARY = {}
for id in ("ARTICUNO ZAPDOS MOLTRES MEWTWO MEW RAIKOU ENTEI SUICUNE LUGIA HO_OH CELEBI"):gmatch("%S+") do
  LEGENDARY[id] = true
end

-- The red Gyarados of the Lake of Rage stays as well. Silver doesn't note where a
-- mon was caught, so it is known by the fixed values every one of them gets
-- there. Of the other shiny Gyarados, one in eight has the same ones.
local function isRed(mon)
  local dv = mon.dvs or {}
  return mon.species == "GYARADOS" and dv.attack == 14 and dv.defense == 10
    and dv.speed == 10 and dv.special == 10
end
function Carry.stays(mon) return LEGENDARY[mon.species] == true or isRed(mon) end

local function number(n) return math.max(0, math.floor(tonumber(n) or 0)) end

-- Puts every mon of `parcel` into the boxes: those that were boxed go back to
-- the same box, the others to the emptiest place. Nobody is left out.
function Carry.store(save, parcel, Boxes)
  local function room()
    local first
    for i = 1, Boxes.NUM_BOXES do
      local n = #Boxes.box(save, i)
      if n == 0 then return i end
      if n < Boxes.MONS_PER_BOX and not first then first = i end
    end
    return first or Boxes.NUM_BOXES
  end
  local homeless = {}
  for index = 1, Boxes.NUM_BOXES do
    local target = Boxes.box(save, index)
    local mine = #target == 0
    for _, mon in ipairs(parcel.boxes[index] or {}) do
      if mine then target[#target + 1] = mon else homeless[#homeless + 1] = mon end
    end
  end
  local target
  for _, list in ipairs({ parcel.party, homeless }) do
    target = nil
    for _, mon in ipairs(list) do
      if not target or #Boxes.box(save, target) >= Boxes.MONS_PER_BOX then target = room() end
      mon.pcSlot = nil
      table.insert(Boxes.box(save, target), mon)
    end
  end
  -- New catches go to a box with room.
  if Boxes.isFull(save, save.currentBox or 1) then save.currentBox = room() end
end

-- Everybody who comes along: boxes, party and Day-Care, and whoever was still
-- waiting for the League in the old run. `left` lists those who stay behind.
local function everyone(old, data, lib)
  local parcel, left = { boxes = {}, party = {} }, {}
  local function add(list, mon) list = Carry.stays(mon) and left or list list[#list + 1] = mon end
  for index = 1, lib.Boxes.NUM_BOXES do
    parcel.boxes[index] = {}
    for _, mon in ipairs(old.boxes and old.boxes[index] or {}) do add(parcel.boxes[index], mon) end
  end
  -- A letter has no place in a box, so it goes to the MAILBOX, or away.
  for slot, mon in ipairs(old.party or {}) do
    if lib.Mail.monHoldsMail(mon) and not lib.Mail.sendToPc(old, slot) then mon.item = nil end
    add(parcel.party, mon)
  end
  local yard = old.dayCare or {}
  for _, mon in ipairs({ yard.man and yard.man.mon or false, yard.lady and yard.lady.mon or false,
      yard.hasEgg and yard.egg or false }) do
    if mon then add(parcel.party, mon) end
  end
  for _, mon in ipairs(parcel.party) do lib.Boxes.enterBox(mon, data) end
  -- Whoever carries no trainer number was the old player's own.
  for _, list in ipairs({ parcel.party, unpack(parcel.boxes) }) do
    for _, mon in ipairs(list) do
      if mon.otId == nil then mon.otId = old.player.id end
    end
  end
  local before = type(old.newGamePlus) == "table" and old.newGamePlus.waiting
  if type(before) == "table" then
    for _, list in ipairs({ before.party or {}, unpack(before.boxes or {}) }) do
      for _, mon in ipairs(list) do add(parcel.party, mon) end
    end
  end
  return parcel, left
end

-- Everybody starts over: the first stage of the family, level 8, that form's own
-- moves, no training. Nickname, held item and the values it was born with (and
-- with them gender, shininess and an Unown's letter) stay.
local YOUNG = 8
local function young(mon, data, lib)
  if mon.isEgg then return mon end
  local species, level = lib.baseForm(data, mon.species), math.min(YOUNG, tonumber(mon.level) or YOUNG)
  if species == mon.species and level == mon.level then return mon end
  return lib.Mon.new(data, species, level, { dvs = mon.dvs, item = mon.item, pokerus = mon.pokerus,
    shiny = mon.shiny or nil, nickname = lib.keptNickname(data, mon) }) or mon
end

-- They belong to the new player, whose name is only known later (Carry.sign).
local function adopt(mon, id)
  mon.otId, mon.ot, mon.otName, mon.cartOt, mon.traded = id, nil, nil, nil, nil
end
function Carry.sign(save, Boxes)
  for i = 0, Boxes.NUM_BOXES do
    for _, mon in ipairs(i == 0 and save.party or i > 0 and Boxes.box(save, i) or {}) do
      if mon.otId == save.player.id and not mon.ot then mon.ot, mon.otName = save.player.name, save.player.name end
    end
  end
end

-- Key items and HMs open the way through the story, so they are found again.
function Carry.travels(id, data)
  local def = data.items and data.items[id]
  if not def or type(id) ~= "string" or id:find("BADGE", 1, true) or id:find("^HM_") then return false end
  return def.pocket == "ITEM" or def.pocket == "BALL" or def.pocket == "TM_HM"
end

local function items(new, old, data, bag, order, stacks)
  new[bag] = new[bag] or {}
  for id, count in pairs(old[bag] or {}) do
    if Carry.travels(id, data) and number(count) > 0 then new[bag][id] = count end
  end
  if type(old[order]) == "table" then
    new[order] = {}
    for _, id in ipairs(old[order]) do
      if new[bag][id] then table.insert(new[order], id) end
    end
  end
  if type(old[stacks]) == "table" then
    new[stacks] = {}
    for id, list in pairs(old[stacks]) do if new[bag][id] then new[stacks][id] = list end end
  end
end

-- picks: pokemon = "young" | "later" | "none"; money, items, dex = true | false
function Carry.apply(new, old, picks, data, lib)
  local before = type(old.newGamePlus) == "table" and old.newGamePlus or {}
  local run = { run = number(before.run) + 1 }
  new.newGamePlus = run
  -- With a new number, mons that come back at full strength are outsiders: they
  -- need the badges. The young ones are the player's own.
  if new.player.id == old.player.id then new.player.id = (new.player.id + 1) % 65536 end

  local parcel, left = everyone(old, data, lib)
  if picks.pokemon ~= "none" then
    new.boxNames = old.boxNames or new.boxNames
    new.sapphireWallpapers = old.sapphireWallpapers
    new.mail.box = lib.Mail.state(old).box
    run.say = picks.pokemon
    run.left = #left > 0 or nil
  end
  if picks.pokemon == "later" then run.waiting = parcel end
  if picks.money then
    local saved = old.mom and old.mom.savedMoney
    new.player.money = math.max(new.player.money or 0,
      math.min(MAX_MONEY, number(old.player.money) + number(saved)))
    new.player.coins = math.min(MAX_COINS, number(old.player.coins))
  end
  if picks.items then
    items(new, old, data, "inventory", "bagOrder", "bagStacks")
    items(new, old, data, "pcItems", "pcOrder", "pcStacks")
  end
  -- What those who stay behind were holding comes along, in the item PC.
  if picks.pokemon ~= "none" then
    for _, mon in ipairs(left) do
      if mon.item and Carry.travels(mon.item, data) then lib.Bag.pcAdd(new, mon.item, 1, data, math.huge) end
    end
  end
  if picks.dex then
    -- Those who stay behind are only "seen"; Gyarados, unless there is another.
    local fresh = {}
    for id in pairs(LEGENDARY) do fresh[id] = true end
    local red, other, shiny = false, false, false
    for _, mon in ipairs(left) do red = red or mon.species == "GYARADOS" end
    for _, list in ipairs({ parcel.party, unpack(parcel.boxes) }) do
      for _, mon in ipairs(list) do
        if mon.species == "GYARADOS" and not mon.isEgg then
          other = true
          shiny = shiny or lib.isShiny(mon)
        end
      end
    end
    fresh.GYARADOS = red and not other or nil
    local dex = old.pokedex or {}
    for id, has in pairs(dex.seen or {}) do if has then new.pokedex.seen[id] = has end end
    run.kept = {}
    for id, has in pairs(dex.caught or {}) do
      if has then
        new.pokedex.seen[id] = true
        if not fresh[id] then new.pokedex.caught[id], run.kept[id] = has, true end
      end
    end
    new.sapphireDex, new.sapphireShinyDex = old.sapphireDex, old.sapphireShinyDex
    new.unownDex = old.unownDex or new.unownDex
    new.firstUnownSeen = old.firstUnownSeen or new.firstUnownSeen
    -- The shiny list of Modern UI Suite.
    for id, bucket in pairs(old.modData or {}) do
      if type(bucket) == "table" and type(bucket.shinyDex) == "table" then
        new.modData = new.modData or {}
        local list = {}
        for species, has in pairs(bucket.shinyDex) do
          if not fresh[species] and not (species == "GYARADOS" and red and not shiny) then list[species] = has end
        end
        new.modData[id] = { shinyDex = list }
      end
    end
  end
  -- Last, because the Pokedex looks at who they were.
  if picks.pokemon == "young" then
    for _, list in ipairs({ parcel.party, unpack(parcel.boxes) }) do
      for i, mon in ipairs(list) do
        mon = young(mon, data, lib)
        adopt(mon, new.player.id)
        list[i] = mon
        if picks.dex and not mon.isEgg then
          new.pokedex.seen[mon.species] = true
          if not new.pokedex.caught[mon.species] then
            new.pokedex.caught[mon.species], run.kept[mon.species] = true, true
          end
        end
      end
    end
    run.unsigned = true
    Carry.store(new, parcel, lib.Boxes)
  end
  return new
end

return Carry
