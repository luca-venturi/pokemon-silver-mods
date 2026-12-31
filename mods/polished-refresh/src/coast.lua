-- Three places of JOHTO that Polished Crystal has and Silver does not: the
-- harbor of GOLDENROD CITY behind a gatehouse at the west end of the main road,
-- the MAGNET TUNNEL between GOLDENROD CITY and ROUTE 32, and CHERRYGROVE BAY
-- between ROUTE 32 and CHERRYGROVE CITY. Where they lie and what there is to
-- find follows Polished Crystal; the maps, the people and every word are our own.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, wait, get, set, sfx = S.say, S.ask, S.wait, S.get, S.set, S.sfx
  local trainer, ball, person, talk = R.trainer, R.ball, R.person, R.talk
  local world = S.world
  local function always() return true end

  -- Event flags 2160 to 2189. Never renumber these.
  local F = {}
  for i, name in ipairs({ "HB_FISHER", "HB_SWIM1", "HB_SWIM2", "HB_ROCKET", "HB_STAR", "HB_REVIVE", "MT_ENG1", "MT_ENG2",
      "MT_ENG3", "MT_TM", "MT_POWDER", "MT_NUGGET", "MW_BOY", "ME_ITEM", "BAY_HIKER", "BAY_SWIM1", "BAY_SWIM2", "BAY_SWIM3",
      "BAY_STONE", "HOLLOW_ITEM" }) do F[name] = 2159 + i end
  kit.COAST_FLAGS = F
  -- The grunts who hold GOLDENROD CITY while the RADIO TOWER is taken over share this flag of the game's own.
  local TAKEOVER = 1741

  local PLACES = {}
  ----------------------------------------------------------------
  -- GOLDENROD HARBOR
  ----------------------------------------------------------------
  local function minutes()
    local t = mod.game.save.playTime or {}
    return (t.hours or 0) * 60 + (t.minutes or 0)
  end
  -- Things for a room at home. The game keeps each one as an event flag of its own.
  local STALL = {
    { "MAGIKARP DOLL", "EVENT_DECO_MAGIKARP_DOLL", 4500 }, { "SHELLDER DOLL", "EVENT_DECO_SHELLDER_DOLL", 6400 },
    { "TENTACOOL DOLL", "EVENT_DECO_TENTACOOL_DOLL", 6400 }, { "MAGNAPLANT", "EVENT_DECO_PLANT_1", 6400 },
    { "TROPICPLANT", "EVENT_DECO_PLANT_2", 6400 }, { "JUMBOPLANT", "EVENT_DECO_PLANT_3", 9800 },
  }
  kit.STALL = STALL
  S.actor { id = "HARBOR_SELLER", map = "LAIRS_GOLDENROD_HARBOR", x = 36, y = 12, sprite = "POKEFAN_F", palette = "RED", stance = "down",
    when = always, talk = function(vm)
      local w, left = world(), {}
      for _, one in ipairs(STALL) do if not kit.flag(w, one[2]) then left[#left + 1] = one end end
      if #left == 0 then
        return say(vm, "You bought the whole stall! Your room must look like the bottom of the sea by now.\fCome back when the next boat is in. One day.")
      end
      say(vm, "Fresh off the boat! Not fish, dear. Fish is three stalls down.\fI sell what makes a room a home. Sent straight to your house, no carrying!")
      for _, one in ipairs(left) do
        if ask(vm, "A " .. one[1] .. " for ¥" .. one[3] .. ".\fWill you take it?") then
          local have = w:money(0) or 0
          if have < one[3] then return say(vm, "Oh, dear. Your purse says no. I'll keep it under the table for you.") end
          w:setMoney(0, have - one[3])
          kit.setFlag(one[2], true)
          sfx("Sfx_Transaction")
          return say(vm, "Sold! One " .. one[1] .. ", on its way to your room.\fPut it up from the PC at home.")
        end
      end
      say(vm, "Just looking? Looking is free. Today.")
    end }
  S.actor { id = "HARBOR_KARP", map = "LAIRS_GOLDENROD_HARBOR", x = 37, y = 20, sprite = "MAGIKARP", palette = "RED", stance = "still",
    when = always, talk = function(vm)
      S.cry("MAGIKARP")
      say(vm, "MAGIKARP: Karp! Karp karp!")
    end }
  S.actor { id = "HARBOR_SAILOR", map = "LAIRS_GOLDENROD_HARBOR", x = 27, y = 28, sprite = "SAILOR", palette = "BLUE", stance = "up",
    when = always, talk = function(vm)
      if not get("metAldo") then
        set("metAldo")
        say(vm, "ALDO: Ahoy! She is small, she leaks a little, and she is mine.\fI take her down the coast to CHERRYGROVE BAY whenever somebody asks. Nobody ever asks.")
      end
      if not ask(vm, "ALDO: The bay is quiet and full of berries. Shall we cast off?") then
        return say(vm, "ALDO: Then I'll go on scraping barnacles. They never end.")
      end
      say(vm, "ALDO: Mind your head. And your feet. And the bucket.")
      S.dark(vm)
      set("sailedBay")
      kit.warp("LAIRS_CHERRYGROVE_BAY", 13, 9, "right")
      wait(vm, 20)
      S.light(vm)
      say(vm, "ALDO: CHERRYGROVE BAY! I'll wait on the sand. Take your time.")
    end }
  PLACES.GOLDENROD_HARBOR = {
    trainer { 16, 17, "SPRITE_FISHER", "right", 3, "FISHER", "ARNO", "GOLDEEN 16,POLIWAG 16,GOLDEEN 17", F.HB_FISHER,
      "Stop stamping on the planks! You are scaring the big one away!", "And there goes the bucket.",
      "The big one lives under the long pier. I have seen its shadow twice. It was probably a boat." },
    trainer { 14, 24, "SPRITE_SWIMMER_GUY", "down", 3, "SWIMMERM", "DARIO", "TENTACOOL 24,QWILFISH 25", F.HB_SWIM1,
      "From the pier to the buoys and back, forty times a day!", "I swallowed water.",
      "The buoys mark where the harbor ends. Beyond them the ferries come through, and they don't stop for swimmers." },
    trainer { 38, 28, "SPRITE_SWIMMER_GIRL", "left", 3, "SWIMMERF", "NELL", "SEEL 24,STARYU 24,HORSEA 25", F.HB_SWIM2,
      "You came down here to stare at a boat? Battle me instead!", "Fine, go and stare at the boat.",
      "ALDO has been painting that boat since I was little. One day he will run out of boat." },
    trainer { 26, 20, "SPRITE_ROCKET", "right", 2, "GRUNTM", "GRUNT", "RATICATE 24,GOLBAT 25", F.HB_ROCKET,
      "Nobody leaves town by water today. Orders!", "Fine, swim for it!",
      "We watch the roads, the gates and the harbor. Nobody told us what we are watching for.", hide = TAKEOVER },
    person(10, 16, "SPRITE_FISHER", "down", "GREEN", R.script({ { op = "faceplayer" }, { op = "opentext" },
      { op = "trade", trade = 42 }, { op = "waitbutton" }, { op = "closetext" } })),
    person(31, 5, "SPRITE_FISHER", "up", "BLUE", talk("Sssh. I am not fishing. I am listening.\fWhen the MAGNET TRAIN leaves the station, every MAGIKARP in the harbor jumps. Nobody knows why.")),
    person(36, 19, "SPRITE_POKEFAN_M", "down", "BROWN", talk("My MAGIKARP comes down to the harbor every day to look at the sea.\fI think it wants to go home. I think it also likes the snacks at the stall.")),
    person(28, 14, "SPRITE_YOUNGSTER", nil, "BLUE", talk("My teacher says GOLDENROD began as a harbor with three huts.\fThen somebody built a shop. Then somebody built a bigger shop. That's the whole history.")),
    ball(9, 6, "STAR_PIECE", F.HB_STAR),
  }

  ----------------------------------------------------------------
  -- The MAGNET TUNNEL
  ----------------------------------------------------------------
  -- Four lodestones hang under cranes. A lodestone is a block of the cave: it lies in one of two places, and
  -- the fourth one is parked under the roof for good once its crane has lifted it.
  local STONE, GROUND = 0x1d, 0x02
  local STONES = {
    { a = { 5, 10 }, b = { 4, 10 } }, { a = { 12, 8 }, b = { 7, 5 } }, { a = { 15, 10 }, b = { 17, 5 } }, { a = { 17, 13 } },
  }
  kit.STONES = STONES
  local function lay()
    local def = mod.game.data.gen2Maps.LAIRS_MAGNET_TUNNEL
    if not def then return end
    local changed = false
    local function put(at, block)
      local i = at[2] * def.width + at[1] + 1
      if def.blocks[i] ~= block then def.blocks[i], changed = block, true end
    end
    for n, stone in ipairs(STONES) do
      local moved = get("magnet" .. n) and true or false
      put(stone.a, moved and GROUND or STONE)
      if stone.b then put(stone.b, moved and STONE or GROUND) end
    end
    local w = world()
    if changed and w and w.map and w.map.id == "LAIRS_MAGNET_TUNNEL" then w:refreshMapImages() end
  end
  local CRANES = {
    { x = 12, y = 26, says = "the passage north of this room" }, { x = 16, y = 14, says = "the passage east and the passage north" },
    { x = 16, y = 2, says = "the passage south of the eastern hall and the store room" }, { x = 24, y = 24, says = "the passage east" },
  }
  for n, crane in ipairs(CRANES) do
    S.actor { id = "CRANE" .. n, map = "LAIRS_MAGNET_TUNNEL", x = crane.x, y = crane.y, sprite = "MAGNET", palette = "RED", stance = "still",
      when = always, talk = function(vm)
        if n == 4 and get("magnet4") then
          return say(vm, "CRANE 4\fThe lodestone hangs under the roof, and the lever is locked. The way to ROUTE 32 stays open.")
        end
        if not ask(vm, "CRANE " .. n .. "\fA magnet as big as a SNORLAX hangs from a rail under the roof. A plate says:"
            .. "\f\"Moves the lodestone between " .. crane.says .. ".\"\fPull the lever?") then return end
        sfx("Sfx_Strength")
        S.shake(vm, 24)
        set("magnet" .. n, not get("magnet" .. n))
        lay()
        sfx("Sfx_Boom")
        wait(vm, 20)
        if n == 4 then
          say(vm, "The crane lifts its lodestone up to the roof and holds it there. Something clicks. The lever no longer moves.")
        else
          say(vm, "Somewhere in the dark a lodestone leaves the ground, rides along the rail and comes down with a thud.")
        end
      end }
  end
  S.actor { id = "TUNNEL_CHIEF", map = "LAIRS_MAGNET_TUNNEL", x = 14, y = 29, sprite = "SCIENTIST", palette = "BLUE", stance = "left",
    when = always, talk = function(vm)
      set("heardTunnel")
      if get("magnet4") then
        return say(vm, "You cleared all four? Then you have done in an afternoon what my crew has put off since spring.\fThe tunnel is yours. Mind the MAGNEMITE.")
      end
      say(vm, "This hill is full of lodestone. It pulls the MAGNET TRAIN along, and it pulls every nail out of our boots."
        .. "\fWe meant to dig a footpath to ROUTE 32. Four lodestones lie in the way, each as big as a hut."
        .. "\fA crane hangs over each one. Pull its lever, and it carries the stone to its other resting place. That frees one passage and blocks another."
        .. "\fMy crew can't agree on the order. You are welcome to try.")
    end }
  PLACES.MAGNET_TUNNEL = {
    trainer { 12, 18, "SPRITE_SUPER_NERD", "right", 3, "ENGINEER", "HAUKE", "MAGNEMITE 18,VOLTORB 18", F.MT_ENG1,
      "Hard hats only beyond this point! A battle will do instead.", "My hat! It flew to the ceiling!",
      "Don't carry coins in here. I lost a week's pay to that wall." },
    trainer { 36, 15, "SPRITE_SUPER_NERD", "left", 3, "ENGINEER", "ROLF", "GEODUDE 18,MAGNEMITE 19,MAGNEMITE 19", F.MT_ENG2,
      "Which lever did you pull? I was standing right under it!", "Pulled down again.",
      "The store room is north of this hall. When a lodestone sits in its door, pull the lever in the north room again." },
    trainer { 30, 26, "SPRITE_SUPER_NERD", "left", 3, "ENGINEER", "KNUT", "VOLTORB 19,MAGNEMITE 20,MAGNEMITE 20", F.MT_ENG3,
      "The last crane is mine! You'll have to get past me first!", "You may pull it.",
      "Once crane number four has lifted its stone, it never lets go again. I built it that way. Nobody thanked me." },
    person(42, 28, "SPRITE_SUPER_NERD", "left", "BLUE", R.script({ { op = "faceplayer" }, R.act("eastGuard") })),
    ball(38, 3, "TM_PSYCH_UP", F.MT_TM), ball(32, 6, "NUGGET", F.MT_NUGGET),
  }
  function R.acts.eastGuard(vm)
    set("heardTunnel")
    if get("magnet4") then
      return say(vm, "Through to GOLDENROD on foot! I will never sit in that train again. It made my fillings hum.")
    end
    say(vm, "No way through from this side, I'm afraid. A lodestone as big as a hut sits in the passage."
      .. "\fThe levers are all on the GOLDENROD side. Somebody has to come through from there first.")
  end
  PLACES.MAGNET_WEST = {
    trainer { 14, 20, "SPRITE_YOUNGSTER", "left", 3, "SCHOOLBOY", "TIMO", "MAGNEMITE 14,PIDGEY 14,MAGNEMITE 15", F.MW_BOY,
      "My compass spins and spins. That means a battle is near!", "It still spins.",
      "MAGNEMITE come out of the tunnel at night and stick to the rails. The conductor sweeps them off with a broom." },
    person(13, 27, "SPRITE_SUPER_NERD", "left", "BLUE", talk("They built the MAGNET TRAIN over the hill and forgot the people who can't pay for a ticket."
      .. "\fSo we dig. On the far side lies ROUTE 32. The chief sits right inside, if you want to help.")),
  }
  PLACES.MAGNET_EAST = {
    person(10, 9, "SPRITE_SUPER_NERD", "down", "BLUE", talk("This is the ROUTE 32 end of the MAGNET TUNNEL.\fWe dug in from here until we met the last lodestone. Its crane is on the other side of it. Poor planning.")),
    ball(14, 16, "SUPER_POTION", F.ME_ITEM),
  }

  ----------------------------------------------------------------
  -- CHERRYGROVE BAY
  ----------------------------------------------------------------
  S.actor { id = "BAY_SAILOR", map = "LAIRS_CHERRYGROVE_BAY", x = 14, y = 9, sprite = "SAILOR", palette = "BLUE", stance = "down",
    when = function() return get("sailedBay") end, talk = function(vm)
      if not ask(vm, "ALDO: Back to GOLDENROD HARBOR? The tide is right. The tide is always right when I say so.") then
        return say(vm, "ALDO: No hurry. I am teaching a KRABBY to tie knots.")
      end
      S.dark(vm)
      kit.warp("LAIRS_GOLDENROD_HARBOR", 27, 27, "up")
      wait(vm, 20)
      S.light(vm)
      say(vm, "ALDO: GOLDENROD HARBOR! Mind the bucket.")
    end }
  -- Berry trees of our own: a tree bears again after an hour of play, whatever the day.
  local TREES = {
    { 18, 2, "BERRY" }, { 22, 2, "PSNCUREBERRY" }, { 6, 6, "PRZCUREBERRY" }, { 8, 34, "BURNT_BERRY" }, { 18, 34, "MYSTERYBERRY" },
    { 22, 33, "GOLD_BERRY" },
  }
  kit.BAY_TREES = TREES
  for n, tree in ipairs(TREES) do
    S.actor { id = "BAY_TREE" .. n, map = "LAIRS_CHERRYGROVE_BAY", x = tree[1], y = tree[2], sprite = "FRUIT_TREE", palette = "GREEN", stance = "still",
      when = always, talk = function(vm)
        local picked = get("berry" .. n)
        local name = mod.game.data.items[tree[3]].name
        if picked and minutes() - picked < 60 and minutes() >= picked then
          return say(vm, "A tree with fruit on it.\fNothing is ripe yet. Give it an hour or so.")
        end
        say(vm, "A tree with fruit on it.\fOh! A ripe " .. name .. "!")
        if S.give(vm, tree[3]) then set("berry" .. n, minutes()) end
      end }
  end
  S.actor { id = "BAY_FISHER", map = "LAIRS_CHERRYGROVE_BAY", x = 9, y = 11, sprite = "FISHER", palette = "GREEN", stance = "right",
    when = always, talk = function(vm)
      set("heardHollow")
      say(vm, "I row out to the island in the middle when the berries are ripe."
        .. "\fThere is a hole in the rock over there. A little tree grows right in front of it, as if somebody had planted it to hide the door."
        .. "\fI never went in. Something in there sings.")
    end }
  PLACES.CHERRYGROVE_BAY = {
    trainer { 6, 3, "SPRITE_POKEFAN_M", "right", 3, "HIKER", "BRUNO", "GEODUDE 22,ONIX 23,GRAVELER 24", F.BAY_HIKER,
      "I walked around the whole bay to get here. You came by water? That's cheating!", "My legs hurt for nothing!",
      "From ROUTE 32 you look across the water and think: one day. Then one day you are here, and there is sand in your boots." },
    trainer { 10, 18, "SPRITE_SWIMMER_GIRL", "right", 3, "SWIMMERF", "INES", "GOLDEEN 23,SEAKING 25", F.BAY_SWIM1,
      "The water in the bay is warmer than outside. Come in and lose!", "Brr. Suddenly it's cold.",
      "CHERRYGROVE is just past the rocks to the east. People there think the bay is the end of the world." },
    trainer { 22, 24, "SPRITE_SWIMMER_GUY", "left", 3, "SWIMMERM", "TOBY", "TENTACOOL 23,TENTACOOL 24,TENTACRUEL 26", F.BAY_SWIM2,
      "I am guarding the island. From whom? From you!", "The island is unguarded.",
      "The berries on the island grow back fast. I'd eat them all, if I ever got out of the water." },
    trainer { 6, 42, "SPRITE_SWIMMER_GIRL", "up", 4, "SWIMMERF", "CORA", "CORSOLA 24,STARYU 24,CORSOLA 25", F.BAY_SWIM3,
      "Past me there is nothing but open sea. Turn around, or battle!", "Turn around anyway!",
      "On clear days you can see the pier of ROUTE 32 from here, and the fishers on it who never catch anything." },
    person(20, 5, "SPRITE_POKEFAN_M", nil, "BROWN", talk("The people of CHERRYGROVE call this the garden nobody weeds.\fPick what is ripe and leave the rest. An hour or so, and the trees bear again.")),
    ball(20, 36, "SUN_STONE", F.BAY_STONE),
  }
  PLACES.BAY_HOLLOW = {
    ball(17, 4, "WATER_STONE", F.HOLLOW_ITEM),
  }

  kit.wild({
    MAGNET_WEST = "PIDGEY 13 MAGNEMITE 14 ABRA 12 DROWZEE 14 MAGNEMITE 15 VOLTORB 15 YANMA 14",
    MAGNET_TUNNEL = "ZUBAT 16 MAGNEMITE 17 GEODUDE 16 VOLTORB 17 MAGNEMITE 19 ONIX 18 MAGNETON 22",
    MAGNET_EAST = "BELLSPROUT 8 MAREEP 9 MAGNEMITE 10 EKANS 8 HOPPIP 9 MAGNEMITE 11 VOLTORB 12",
    CHERRYGROVE_BAY = "FURRET 21 PIDGEOTTO 22 SKIPLOOM 21 LEDIAN 22 ARIADOS 22 EXEGGCUTE 22 FARFETCH_D 23",
    BAY_HOLLOW = "MARILL 22 WOOPER 22 MARILL 24 QUAGSIRE 24 PSYDUCK 23 MARILL 25 AZUMARILL 26",
  }, {
    GOLDENROD_HARBOR = "TENTACOOL 18 TENTACOOL 20 SHELLDER 22", CHERRYGROVE_BAY = "TENTACOOL 20 KRABBY 22 TENTACRUEL 24",
    BAY_HOLLOW = "MARILL 22 WOOPER 22 QUAGSIRE 25",
  })

  for id, objects in pairs(PLACES) do
    for i, object in ipairs(objects) do object.index = i end
    mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
  end

  -- The trade on the long pier. Trades 40 and 41 are the students of CIANWOOD CITY.
  local TRADE = { id = 42, dialog = "TRADE_DIALOGSET_HAPPY", give = "KRABBY", get = "CORSOLA", nickname = "REEF", dvs = { 0x97, 0x76 },
    item = "MYSTIC_WATER", otId = 42611, otName = "PIET", gender = "TRADE_GENDER_EITHER" }

  -- Things hidden in the ground: { place, x, y, item, flag }.
  local HIDDEN = {
    { "GOLDENROD_HARBOR", 30, 3, "REVIVE", F.HB_REVIVE }, { "MAGNET_TUNNEL", 10, 6, "METAL_POWDER", F.MT_POWDER },
  }
  kit.COAST_HIDDEN = HIDDEN
  -- Blocks of the game's own maps: { map, x, y, what must be there, what comes there }.
  local BLOCKS = {
    -- A gatehouse at the west end of the main road of GOLDENROD CITY, and the sign of the RADIO TOWER beside it.
    { "GOLDENROD_CITY", 0, 7, 0x59, 0x18 }, { "GOLDENROD_CITY", 1, 7, 0x40, 0x19 }, { "GOLDENROD_CITY", 0, 8, 0x59, 0x1c },
    { "GOLDENROD_CITY", 1, 8, 0x44, 0x1e }, { "GOLDENROD_CITY", 2, 8, 0x77, 0x0b }, { "GOLDENROD_CITY", 3, 9, 0x01, 0x45 },
    -- The road goes on east, where a house without a door stood in the way.
    { "GOLDENROD_CITY", 17, 7, 0x18, 0x41 }, { "GOLDENROD_CITY", 18, 7, 0x19, 0x41 }, { "GOLDENROD_CITY", 17, 8, 0x1c, 0x06 },
    { "GOLDENROD_CITY", 18, 8, 0x1e, 0x06 }, { "GOLDENROD_CITY", 19, 8, 0x6a, 0x06 }, { "GOLDENROD_CITY", 19, 9, 0x68, 0x6a },
    -- Three trees on ROUTE 32 make room for a path, and the cave mouth that never led anywhere closes.
    { "ROUTE_32", 2, 8, 0x05, 0x01 }, { "ROUTE_32", 3, 8, 0x05, 0x01 }, { "ROUTE_32", 4, 8, 0x05, 0x01 }, { "ROUTE_32", 1, 7, 0x73, 0x72 },
  }
  local harborSign = R.read("RADIO TOWER\fTune in to JOHTO!\fWest: GOLDENROD HARBOR")

  local function build(data)
    local maps = data.gen2Maps
    for _, b in ipairs(BLOCKS) do
      local def = maps[b[1]]
      local i = b[3] * def.width + b[2] + 1
      if def.blocks[i] ~= b[5] then
        if def.blocks[i] ~= b[4] then mod.log:warn(b[1] .. " was changed by another mod at " .. b[2] .. "," .. b[3]) end
        def.blocks[i] = b[5]
      end
    end
    local city, gate = maps.GOLDENROD_CITY, maps.LAIRS_HARBOR_GATE
    -- The two cells of the doormat, and the two cells of the gate's east door that lead back to them.
    for n, y in ipairs({ 16, 17 }) do
      local number
      for i, w in ipairs(city.warps) do if w.x == 4 and w.y == y and w.destMap == "LAIRS_HARBOR_GATE" then number = i end end
      if not number then
        number = #city.warps + 1
        city.warps[number] = { x = 4, y = y, destMap = "LAIRS_HARBOR_GATE", destWarp = 2 + n }
      end
      gate.warps[2 + n].destMap, gate.warps[2 + n].destWarp = "GOLDENROD_CITY", number
    end
    -- The sign of the RADIO TOWER stood where the doormat is now, and so did the scout of TEAM ROCKET.
    for _, b in ipairs(city.bgEvents) do
      if b.x == 4 and b.y == 17 then b.x, b.y = 6, 18 end
    end
    for _, object in ipairs(city.objects) do
      if object.sprite == "SPRITE_ROCKET" and object.x == 4 and object.y == 16 then object.x = 6 end
    end
    for _, one in ipairs(HIDDEN) do
      local def, known = maps["LAIRS_" .. one[1]], false
      for _, b in ipairs(def.bgEvents) do known = known or b.x == one[2] and b.y == one[3] end
      if not known then
        def.bgEvents[#def.bgEvents + 1] = { x = one[2], y = one[3], kind = 7, script = 0,
          hiddenItem = { item = data.items[one[4]].index, event = one[5] } }
      end
    end
  end
  local function sync()
    lay()
    local w = world() or mod.game.world
    local rows = w and w.eventTables and w.eventTables.trades
    if rows then
      TRADE.giveIndex, TRADE.getIndex = mod.game.data.pokemon[TRADE.give].index, mod.game.data.pokemon[TRADE.get].index
      rows[TRADE.id + 1] = TRADE
    end
  end
  return { build = build, sync = sync }
end
