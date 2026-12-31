-- The islands of the SEAGALLOP FERRY: all of SHAMOUTI ISLAND with its beaches,
-- its tunnel and the three small isles of fire, ice and lightning, VALENCIA
-- ISLAND with the lab of PROF.IVY, and NAVEL ROCK, where the currents turn.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, wait, get, set, sfx = S.say, S.ask, S.wait, S.get, S.set, S.sfx
  local trainer, ball, person, talk = R.trainer, R.ball, R.person, R.talk
  local world = S.world
  local function always() return true end
  local function key(vm, name)
    sfx("Sfx_KeyItem")
    say(vm, "{PLAYER} received the " .. name .. "!")
  end

  -- Event flags 2100 to 2129. Never renumber these.
  local F = {}
  for i, name in ipairs({ "BB1", "BB2", "BB3", "BB_PEARL", "BB_STAR", "TU1", "TU2", "TU3", "TU_ELIXER", "TU_CANDY",
      "WB1", "WB_PPUP", "WB_BERRY", "RB1", "RB2", "RB_REVIVE", "RB_NUGGET", "CO1", "CO2", "CO3", "FIRE", "ICE", "LIGHTNING",
      "FI_ITEM", "IC_ITEM", "LI_ITEM", "NAVEL_BALL", "NAVEL_ASH", "NAVEL_ELIXER", "VA_ITEM" }) do F[name] = 2099 + i end

  ----------------------------------------------------------------
  -- SHAMOUTI ISLAND, the town
  ----------------------------------------------------------------
  local PLACES = {}
  PLACES.SHAMOUTI_ISLAND = {
    person(30, 12, "SPRITE_LASS", nil, "RED", talk("The hotel is full of people waiting for the festival. Nobody can tell me the day."
      .. "\f\"When the song is whole again\", they say. What kind of date is that?")),
    person(25, 11, "SPRITE_GRAMPS", "down", "BROWN", talk("East of town lies BEAUTIFUL BEACH, and behind the tunnel WARM BEACH. To the west it's all rocks."
      .. "\fSouth there is nothing but water and the three small islands. You'll need a POKéMON that swims.")),
    person(34, 19, "SPRITE_FISHER", "up", "BLUE", talk("The fruit on this island grows nowhere else. The woman in the shop climbs for every single one.")),
  }
  PLACES.SHAMOUTI_CENTER = {
    person(7, 4, "SPRITE_GENTLEMAN", "left", "BLUE", talk("I came over from VERMILION for one night. That was three weeks ago.\fDon't look at the sea too long. It keeps you.")),
    person(1, 6, "SPRITE_COOLTRAINER_F", "right", "RED", talk("Three small islands and one keeper on each. They battle anybody who lands, and they are good.\fI'd heal up first.")),
  }
  PLACES.SHAMOUTI_HOTEL = {
    person(0, 5, "SPRITE_GRANNY", "right", "BROWN", talk("When I was a girl the song had three verses and an ending. Now the children only know the verses."
      .. "\fThe ending was not sung. It was carried: three things, up to the shrine.")),
    person(6, 3, "SPRITE_GENTLEMAN", "down", "BLUE", talk("A fellow with a long coat had the best room before me. He left it full of bird feathers. Ordinary ones! He threw them all away.")),
    person(3, 7, "SPRITE_TEACHER", nil, "GREEN", talk("PROF.IVY on VALENCIA ISLAND wrote the book I'm reading. The ferry stops there, too. Did you know?")),
  }
  S.actor { id = "HOTEL_DESK", map = "LAIRS_SHAMOUTI_HOTEL", x = 3, y = 5, sprite = "RECEPTIONIST", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      if not ask(vm, "Welcome to the SHAMOUTI HOTEL! Guests of the island rest for free.\fWould you like a room for a while?") then
        return say(vm, "Then enjoy the view. All three islands, from every window!")
      end
      S.dark(vm)
      world():healParty()
      sfx("Sfx_FullHeal")
      wait(vm, 70)
      S.light(vm)
      say(vm, "Good morning! Or evening. The sea makes everybody lose count.\fYour POKéMON look rested.")
    end }

  -- The TOURIST HOUSE: a stamp for each beach, and a prize for all three.
  local BEACHES = { { "BEAUTIFUL_BEACH", "BEAUTIFUL BEACH" }, { "WARM_BEACH", "WARM BEACH" }, { "ROCKY_BEACH", "ROCKY BEACH" } }
  local function stamps()
    local left = {}
    for _, beach in ipairs(BEACHES) do if not get("stamp" .. beach[1]) then left[#left + 1] = beach[2] end end
    return left
  end
  kit.stampsLeft = stamps
  for _, beach in ipairs(BEACHES) do
    S.trigger("LAIRS_" .. beach[1], function()
      if get("stamp" .. beach[1]) or not get("stampCard") then return end
      return S.play(function(vm)
        set("stamp" .. beach[1])
        sfx("Sfx_Tally")
        say(vm, "{PLAYER} pressed a stamp of " .. beach[2] .. " onto the STAMP CARD!")
      end)
    end)
  end
  S.actor { id = "TOURIST_GUIDE", map = "LAIRS_SHAMOUTI_TOURIST", x = 4, y = 2, sprite = "RECEPTIONIST", palette = "RED", stance = "down",
    when = always, talk = function(vm)
      if get("stampPrize") then
        return say(vm, "GUIDE: Three beaches, one island, and you've seen all of it. Almost. Nobody has seen all of the sea!")
      end
      if not get("stampCard") then
        set("stampCard")
        say(vm, "GUIDE: Welcome to SHAMOUTI ISLAND! First time here? Then take one of these.")
        key(vm, "STAMP CARD")
        return say(vm, "GUIDE: The island has three beaches: BEAUTIFUL BEACH in the east, WARM BEACH behind the tunnel, and ROCKY BEACH in the west."
          .. "\fSet foot on each and the card stamps itself. Don't ask me how. Bring it back full and there's a prize!")
      end
      local left = stamps()
      if #left > 0 then
        return say(vm, "GUIDE: Let me see the card. Still missing: " .. table.concat(left, ", ") .. ".\fNo hurry. The beaches aren't going anywhere.")
      end
      say(vm, "GUIDE: All three stamps! You walked the whole island. Here is the prize, as promised!")
      if not S.give(vm, "LUCKY_EGG") then return end
      set("stampPrize")
      say(vm, "GUIDE: A CHANSEY on WARM BEACH leaves one every summer. The POKéMON that holds it grows up faster.")
    end }
  PLACES.SHAMOUTI_TOURIST = {
    person(1, 6, "SPRITE_POKEFAN_M", "right", "BROWN", talk("I have the card, I have the hat, I have the sunburn. I'm still missing the beach behind the tunnel.")),
    person(6, 2, "SPRITE_TWIN", nil, "GREEN", talk("The big map on the wall has a hole in the sea. Somebody cut an island out of it!")),
  }

  -- The fruit seller. Her goods stand in for a mart's while her shop is open.
  local FRUIT = { "BERRY", "GOLD_BERRY", "PSNCUREBERRY", "PRZCUREBERRY", "BURNT_BERRY", "ICE_BERRY", "MINT_BERRY",
    "BITTER_BERRY", "MIRACLEBERRY", "MYSTERYBERRY" }
  kit.FRUIT = FRUIT
  S.actor { id = "FRUIT_SELLER", map = "LAIRS_SHAMOUTI_MERCHANT", x = 2, y = 3, sprite = "GRANNY", palette = "GREEN", stance = "down",
    when = always, talk = function(vm)
      say(vm, "Fruit of the island! Picked this morning, every one. Have a look.")
      local marts = world().marts
      local lists = marts and marts.lists
      if not lists then return end
      local stock, mine = lists[1], {}
      for i, id in ipairs(FRUIT) do mine[i] = id end
      lists[1] = mine
      coroutine.yield({ kind = "mart", martType = 0, martId = 0 })
      lists[1] = stock
      say(vm, "Come back when they're eaten!")
    end }
  PLACES.SHAMOUTI_MERCHANT = {
    person(6, 4, "SPRITE_YOUNGSTER", "left", "BLUE", talk("Grandma says a MYSTERYBERRY is the only fruit that makes a POKéMON remember how to do things.")),
  }

  ----------------------------------------------------------------
  -- The beaches and the tunnel between them
  ----------------------------------------------------------------
  PLACES.BEAUTIFUL_BEACH = {
    trainer { 10, 10, "SPRITE_BEAUTY", "down", 3, "BEAUTY", "NORA", "CLEFABLE 45,BELLOSSOM 45,NINETALES 46", F.BB1,
      "You're standing in my sun!", "Now I'm standing in your shade.",
      "This is the only beach where the sand squeaks. Walk slowly and listen!" },
    trainer { 18, 12, "SPRITE_SAILOR", "left", 4, "SAILOR", "HUGO", "POLIWRATH 46,MACHAMP 46", F.BB2,
      "Shore leave! And you look like a battle!", "Back to scrubbing decks.",
      "The ferry captain won't sail south of the three islands. Says the water there runs in a circle." },
    trainer { 6, 15, "SPRITE_COOLTRAINER_M", "right", 3, "COOLTRAINERM", "KAI", "SLOWBRO 46,EXEGGUTOR 47,ARCANINE 47", F.BB3,
      "Champions come here to rest. I come here to catch them resting!", "Rested or not, you're strong.",
      "The tunnel in the cliff leads to WARM BEACH. Somebody over there plays the old song all day." },
    ball(26, 4, "BIG_PEARL", F.BB_PEARL), ball(5, 17, "STAR_PIECE", F.BB_STAR),
    person(24, 9, "SPRITE_FISHING_GURU", "right", "BLUE", talk("The house? A collector of shells lives there. He only comes home when a storm has been.")),
  }
  PLACES.SHAMOUTI_TUNNEL = {
    trainer { 8, 4, "SPRITE_POKEFAN_M", "down", 3, "HIKER", "TOBIAS", "GRAVELER 45,ONIX 46,MACHOKE 46", F.TU1,
      "Hear the echo? That's me, saying you lose!", "The echo lied.",
      "People cut this tunnel by hand, to carry something from beach to beach. The walls still show every stroke." },
    trainer { 30, 5, "SPRITE_SUPER_NERD", "left", 4, "POKEMANIAC", "ALBIN", "NIDOKING 47,KANGASKHAN 47", F.TU2,
      "Don't step there! Or there! These are footprints!", "You stepped on all of them...",
      "Something big comes through here at night. Bigger than my KANGASKHAN. I only ever find the tracks." },
    trainer { 27, 9, "SPRITE_SUPER_NERD", "up", 3, "SUPER_NERD", "RUPERT", "MAGNETON 46,ELECTRODE 46,PORYGON 46", F.TU3,
      "My compass spins in here. So will your head!", "Now mine is spinning.",
      "It always points south-east in the end. To the island of lightning, I suppose." },
    ball(5, 10, "MAX_ELIXER", F.TU_ELIXER), ball(34, 3, "RARE_CANDY", F.TU_CANDY),
  }
  S.actor { id = "STONE_CUTTER", map = "LAIRS_SHAMOUTI_TUNNEL", x = 17, y = 7, sprite = "POKEFAN_M", palette = "BROWN", stance = "down",
    when = always, talk = function(vm)
      if get("cutterGift") then
        return say(vm, "STONE CUTTER: Three bowls I cut, one for each island. Carried them over myself, when my back was younger.")
      end
      say(vm, "STONE CUTTER: Mind the dust. I'm mending the wall where the tide gets in."
        .. "\fMy family has cut stone here since the shrine was new. The bowls on the three islands are ours, too."
        .. "\fYou're going out there? Then take this. It never chipped, whatever I did to it.")
      if S.give(vm, "HARD_STONE") then set("cutterGift") end
    end }
  PLACES.WARM_BEACH = {
    trainer { 14, 9, "SPRITE_FISHER", "left", 3, "FISHER", "OLAF", "SEAKING 45,OCTILLERY 46,GYARADOS 47", F.WB1,
      "Quiet! You're scaring the... oh, never mind. Battle!", "And there go the fish.",
      "The water here is warm even in winter. Something under the island keeps it so." },
    ball(4, 5, "PP_UP", F.WB_PPUP), ball(20, 7, "MIRACLEBERRY", F.WB_BERRY),
    person(16, 6, "SPRITE_GRAMPS", "down", "BROWN", talk("I built the hut for shade and now the whole beach uses it. That's how it should be.")),
  }
  -- MARIS plays the island's song. She is the one who tells you what it means.
  S.actor { id = "MARIS", map = "LAIRS_WARM_BEACH", x = 9, y = 10, sprite = "LASS", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      if get("songDone") then
        return say(vm, "MARIS: I play the ending now, too. I made it up, but nobody has complained.")
      end
      sfx("Sfx_Pokeflute")
      wait(vm, 100)
      say(vm, "MARIS: That was the song of SHAMOUTI. Three verses: fire, ice and lightning. Then it just stops."
        .. "\fGrandmother says the ending was never played. It was done."
        .. "\fOn each of the three small islands a treasure lies in a stone bowl. One of red glass, one of blue, one of yellow."
        .. "\fWhen all three are carried to the shrine in the forest, the song is whole, and the sea shows the way to the rock where all currents turn."
        .. "\fNobody has done it since the storm. The keepers on the islands don't let just anybody land.")
      set("heardSong")
    end }
  PLACES.ROCKY_BEACH = {
    trainer { 6, 8, "SPRITE_BLACK_BELT", "right", 3, "BLACKBELT_T", "GORO", "PRIMEAPE 46,HITMONTOP 46,MACHAMP 47", F.RB1,
      "I break one rock a day. Today it's you!", "The rock won.",
      "Some of these rocks split if a POKéMON hits them right. What's under them, the tide brought." },
    trainer { 17, 13, "SPRITE_YOUNGSTER", "left", 4, "BIRD_KEEPER", "FINN", "FEAROW 45,DODRIO 46,PIDGEOT 47", F.RB2,
      "My birds won't fly south from here. Let's see if they'll fight!", "They won't do that either.",
      "They turn back halfway to the three islands, every time. Something out there is bigger than them." },
    ball(3, 7, "MAX_REVIVE", F.RB_REVIVE), ball(19, 4, "NUGGET", F.RB_NUGGET),
  }
  S.actor { id = "WAVE_COUNTER", map = "LAIRS_ROCKY_BEACH", x = 9, y = 15, sprite = "FISHING_GURU", palette = "GREEN", stance = "down",
    when = always, talk = function(vm)
      if not get("heardCounter") then
        set("heardCounter")
        return say(vm, "Seven hundred and three... seven hundred and... Now you made me lose count!\fI count the waves. Somebody has to."
          .. "\fEvery seventh one comes from the south, against the wind. From the rock where the currents turn. Mark my words.")
      end
      say(vm, "One. Two. Three... Go on, go on. I'm counting.")
    end }

  ----------------------------------------------------------------
  -- The coast and the three isles
  ----------------------------------------------------------------
  PLACES.SHAMOUTI_COAST = {
    trainer { 12, 6, "SPRITE_SWIMMER_GUY", "right", 4, "SWIMMERM", "DIRK", "TENTACRUEL 46,QWILFISH 46,KINGLER 47", F.CO1,
      "Three islands, and I've swum around each!", "I should have stayed on one.",
      "The island of fire is the western one. You can feel the water get warm." },
    trainer { 26, 12, "SPRITE_SWIMMER_GIRL", "left", 4, "SWIMMERF", "LIV", "CORSOLA 46,STARMIE 47,LANTURN 47", F.CO2,
      "I dive for red glass. You haven't seen any, have you?", "I'll find my own.",
      "The southern island is all ice inside. Step on it and you slide until something stops you." },
    trainer { 30, 19, "SPRITE_SWIMMER_GUY", "up", 3, "SWIMMERM", "ARNE", "MANTINE 46,DEWGONG 47", F.CO3,
      "Keep clear of the east island when the sky is dark!", "And of you, at any time.",
      "Lightning strikes that rock every evening. The keeper in there doesn't even blink." },
  }
  local ISLES = {
    { key = "Fire", flag = "FIRE", map = "FIRE_ISLE", name = "TREASURE OF FIRE", palette = "RED", x = 11, y = 2,
      look = "A sphere of red glass rests in a stone bowl. It's warm, like a stone left in the sun.",
      keeper = { 11, 10, "SPRITE_FISHER", "down", 2, "FIREBREATHER", "IGNAZ", "MAGMAR 50,ARCANINE 50,HOUNDOOM 52",
        "The fire in this rock has burned since before the song. Show me you won't put it out!", "You burn brighter.",
        "Take the treasure, if the bowl lets go of it. It is meant to travel." },
      item = { 17, 3, "FIRE_STONE", "FI_ITEM" } },
    { key = "Ice", flag = "ICE", map = "ICE_ISLE", name = "TREASURE OF ICE", palette = "BLUE", x = 10, y = 2,
      look = "A sphere of blue glass rests in a stone bowl. Your breath turns to mist around it.",
      keeper = { 14, 4, "SPRITE_ROCKER", "left", 3, "BOARDER", "FRITJOF", "JYNX 50,PILOSWINE 50,DEWGONG 52",
        "Nobody crosses my ice without falling once. Let's see how you fall!", "I fell first.",
        "The bowl is at the back wall. Careful with it. Cold things break easily." },
      item = { 10, 9, "NEVERMELTICE", "IC_ITEM" } },
    { key = "Lightning", flag = "LIGHTNING", map = "LIGHTNING_ISLE", name = "TREASURE OF LIGHTNING", palette = "BROWN", x = 24, y = 2,
      look = "A sphere of yellow glass rests in a stone bowl. Your hair stands on end when you lean over it.",
      keeper = { 18, 6, "SPRITE_ROCKER", "left", 3, "GUITARIST", "VOLKER", "ELECTABUZZ 50,AMPHAROS 50,JOLTEON 52",
        "Hear that hum? The whole rock is one big string. Let's play it loud!", "You're out of my league.",
        "The treasure sits behind me. It hums the third verse, if you listen long enough." },
      item = { 5, 9, "THUNDERSTONE", "LI_ITEM" } },
  }
  kit.ISLES = ISLES
  local function orbs() local n = 0 for _, isle in ipairs(ISLES) do if get("orb" .. isle.key) then n = n + 1 end end return n end
  kit.orbs = orbs
  for _, isle in ipairs(ISLES) do
    local k = isle.keeper
    PLACES[isle.map] = {
      trainer { k[1], k[2], k[3], k[4], k[5], k[6], k[7], k[8], F[isle.flag], k[9], k[10], k[11], palette = isle.palette },
      ball(isle.item[1], isle.item[2], isle.item[3], F[isle.item[4]]),
    }
    S.actor { id = "ORB_" .. isle.flag, map = "LAIRS_" .. isle.map, x = isle.x, y = isle.y, sprite = "POKE_BALL", palette = isle.palette,
      stance = "still", when = function() return not get("orb" .. isle.key) end,
      talk = function(vm)
        if not ask(vm, isle.look .. "\fTake it?") then return end
        set("orb" .. isle.key)
        S.remove("ORB_" .. isle.flag)
        key(vm, isle.name)
        local n = orbs()
        say(vm, n == 3 and "That makes all three. The shrine lies in the forest north of the town."
          or get("heardSong") and "The song says it belongs in the shrine, with the other two."
          or "It must belong somewhere. Somebody on the island will know.")
      end }
  end

  -- The elder of the shrine. legends.lua asks this before he says his old line.
  function kit.elderTalk(vm)
    if get("songDone") then
      say(vm, "ELDER: The stones still lie where the storm threw them. But the song is whole, and the guardian will hear it."
        .. "\fThat is enough for an old man.")
      return true
    end
    local n = orbs()
    if n == 0 then
      if not get("heardSong") then return false end
      say(vm, "ELDER: MARIS played you the song? Then you know more than most.\fFire, ice and lightning. A bowl on each island, and three empty places here."
        .. "\fI am too old for the keepers. You are not.")
      return true
    end
    if n < 3 then
      say(vm, "ELDER: Is that... You carry " .. (n == 1 and "one" or "two") .. " of the treasures!\fThe shrine has three places. Bring them all, and we shall see what the sea does.")
      return true
    end
    say(vm, "ELDER: All three. I did not think I would live to see it.\fPut them down here, between the broken stones. Gently.")
    sfx("Sfx_Shine")
    S.flash(vm, 2)
    sfx("Sfx_Pokeflute")
    wait(vm, 110)
    say(vm, "Red, blue and yellow light runs over the old stones. Far away something answers, low, like wind in a shell.")
    S.shake(vm, 30)
    say(vm, "ELDER: Did you hear? That was the ending. The song is whole!"
      .. "\fLook at the water in the bowls. It turns. All of it, one way: south-east. It is drawing the way to NAVEL ROCK."
      .. "\fOur fathers read the sea like this and wrote it down. Here. Their chart is no use to me, but the ferry man can read it.")
    set("songDone")
    set("tideChart")
    key(vm, "TIDE CHART")
    say(vm, "ELDER: Nobody has set foot on that rock since the storm. Whatever waits at the top has waited long.")
    return true
  end

  ----------------------------------------------------------------
  -- VALENCIA ISLAND
  ----------------------------------------------------------------
  PLACES.VALENCIA_ISLAND = {
    person(6, 15, "SPRITE_TWIN", nil, "RED", talk("PROF.IVY knows every POKéMON on the island by name. Even the WEEDLE!")),
    person(21, 12, "SPRITE_BUG_CATCHER", "up", "GREEN", talk("The BUTTERFREE here have a different pattern on their wings. The PROF. says it's what they eat. I say it's the sun.")),
    person(16, 16, "SPRITE_POKEFAN_M", "left", "BROWN", talk("Mainland trainers always ask where the GYM is. There isn't one. There's a lab, a beach and a lot of time.")),
    ball(5, 16, "GOLD_BERRY", F.VA_ITEM),
  }
  PLACES.IVYS_LAB = {
    person(1, 8, "SPRITE_SCIENTIST", "right", "BLUE", talk("We measure the same VILEPLUME every morning. On this island they grow a head taller than in KANTO.")),
    person(8, 9, "SPRITE_SCIENTIST", "up", "BLUE", talk("PROF.OAK sends us questions by mail. The PROF. sends back seashells. It's a kind of friendship.")),
  }
  PLACES.VALENCIA_HOUSE = {
    person(2, 4, "SPRITE_GRANNY", "right", "BROWN", talk("When the lab lights burn all night, I bring soup over. Scientists forget to eat. So do trainers, by the look of you.")),
    person(6, 5, "SPRITE_YOUNGSTER", nil, "GREEN", talk("I want to be an assistant at the lab! You have to be able to tell forty kinds of grass apart.")),
  }
  local IVY = S.team("IVY", "IVY", "VILEPLUME 54 PETAL_DANCE SLEEP_POWDER MOONLIGHT ACID,"
    .. "BUTTERFREE 53 PSYCHIC_M GUST STUN_SPORE GIGA_DRAIN,RATICATE 53 HYPER_FANG CRUNCH QUICK_ATTACK DOUBLE_EDGE,"
    .. "LANTURN 54 SURF THUNDERBOLT CONFUSE_RAY RAIN_DANCE,TANGELA 54 GIGA_DRAIN SLEEP_POWDER SLAM GROWTH,"
    .. "GYARADOS 56 SURF BITE DRAGON_RAGE THRASH")
  local IVY_LOST = kit.words("Remarkable! I must write this down!")
  S.actor { id = "PROF_IVY", map = "LAIRS_IVYS_LAB", x = 4, y = 2, sprite = "TEACHER", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      if not get("metIvy") then
        set("metIvy")
        say(vm, "Oh! A trainer from the mainland! I'm PROF.IVY. Welcome to the edge of the map."
          .. "\fI study how POKéMON change from island to island. Same kind, different food, different sea, and in a hundred years they hardly know each other.")
      end
      if not get("ivyBeaten") then
        if not ask(vm, "PROF.IVY: I have notes on how island POKéMON battle, and none on yours. Would you help science along?") then
          return say(vm, "PROF.IVY: A pity. The offer stands as long as the island does.")
        end
        if not S.duel(vm, IVY, IVY_LOST) then return "end" end
        set("ivyBeaten")
        say(vm, "PROF.IVY: Six pages of notes in one battle! Yours don't wait for orders. They finish your thought."
          .. "\fThat is worth more than a thank you.")
        if S.give(vm, "LEFTOVERS") then set("ivyGift") end
      elseif not get("ivyGift") then
        say(vm, "PROF.IVY: There you are. I kept it for you.")
        if S.give(vm, "LEFTOVERS") then set("ivyGift") end
      end
      set("heardIvy")
      say(vm, get("songDone") and "PROF.IVY: The water in my tanks turned by itself this week, all one way. So somebody finished the song of SHAMOUTI. Was that you?"
          .. "\fThen go and see NAVEL ROCK for me. And bring back notes!"
        or "PROF.IVY: One thing puzzles me. Every current in these islands bends around one point south-east of here, a bare rock. NAVEL ROCK, the old charts say."
          .. "\fNo boat finds the way in. The people of SHAMOUTI knew it once. It's in a song of theirs, if you can believe that.")
    end }

  ----------------------------------------------------------------
  -- NAVEL ROCK
  ----------------------------------------------------------------
  PLACES.NAVEL_CAVE = {
    ball(33, 2, "MASTER_BALL", F.NAVEL_BALL), ball(33, 19, "SACRED_ASH", F.NAVEL_ASH), ball(5, 19, "MAX_ELIXER", F.NAVEL_ELIXER),
  }
  local LEAF = S.team("LEAF", "LEAF", "VENUSAUR 78 SLUDGE_BOMB GIGA_DRAIN SLEEP_POWDER SYNTHESIS,"
    .. "CLEFABLE 75 RETURN ICE_BEAM THUNDERBOLT MOONLIGHT,LAPRAS 77 SURF ICE_BEAM THUNDERBOLT CONFUSE_RAY,"
    .. "ARCANINE 77 FLAMETHROWER EXTREMESPEED CRUNCH IRON_TAIL,KANGASKHAN 76 RETURN EARTHQUAKE ROCK_SLIDE SHADOW_BALL,"
    .. "DRAGONITE 78 OUTRAGE WING_ATTACK THUNDER SURF")
  local LEAF_LOST = kit.words("...That was worth the wait.")
  S.actor { id = "LEAF", map = "LAIRS_NAVEL_PEAK", x = 13, y = 9, sprite = "COOLTRAINER_F", palette = "GREEN", stance = "down",
    when = always, talk = function(vm)
      if not get("metLeaf") then
        set("metLeaf")
        say(vm, "???: ...Footsteps. So the song was finished after all."
          .. "\fI'm LEAF. I left PALLET TOWN a long time ago, on the same road as two boys you may have met."
          .. "\fThey went looking for the strongest trainer. I went looking for the quietest place. This is it."
          .. "\fEvery current in the sea turns around this rock, and up here you can feel it turn.")
      end
      if ask(vm, "LEAF: Your POKéMON climbed all the way up. Shall I look after them first?") then
        world():healParty()
        sfx("Sfx_FullHeal")
        wait(vm, 60)
        say(vm, "LEAF: There. The sea air does the rest.")
      end
      if not ask(vm, get("leafBeaten") and "LEAF: Again? I hoped you'd ask." or "LEAF: Nobody has come up here in years. Will you battle me?") then
        return say(vm, "LEAF: Then sit a while. The view is the same either way.")
      end
      if not S.duel(vm, LEAF, LEAF_LOST) then return "end" end
      local first = not get("leafBeaten")
      set("leafBeaten")
      say(vm, first and "LEAF: So that's what the mainland has been up to."
          .. "\fI used to think being strong and being quiet were two different roads. You make them look like one."
          .. "\fCome back whenever the world gets loud. I'll be here, and so will they."
        or "LEAF: Better every time. Mine say thank you. I can tell.")
    end }

  ----------------------------------------------------------------
  -- The ferry
  ----------------------------------------------------------------
  local stops = kit.STOPS
  if stops then
    table.insert(stops, { id = "VALENCIA", name = "VALENCIA ISLAND", map = "LAIRS_VALENCIA_ISLAND", x = 11, y = 19 })
    table.insert(stops, { id = "NAVEL", name = "NAVEL ROCK", map = "LAIRS_NAVEL_ROCK", x = 10, y = 14,
      when = function() return get("tideChart") end,
      first = "SAILOR: A TIDE CHART of the old islanders! Let me see... So that is how the water runs. I can sail that!" })
    S.actor { id = "SAILOR_VALENCIA", map = "LAIRS_VALENCIA_ISLAND", x = 12, y = 21, sprite = "SAILOR", palette = "BLUE", stance = "up",
      when = always, talk = kit.ferry("VALENCIA") }
    S.actor { id = "SAILOR_NAVEL", map = "LAIRS_NAVEL_ROCK", x = 11, y = 17, sprite = "SAILOR", palette = "BLUE", stance = "up",
      when = always, talk = kit.ferry("NAVEL") }
  end

  ----------------------------------------------------------------
  -- Wild POKéMON
  ----------------------------------------------------------------
  kit.wild({
    BEAUTIFUL_BEACH = "EXEGGCUTE 42 KRABBY 41 KINGLER 43 PERSIAN 43 FARFETCH_D 42 SLOWPOKE 42 CHANSEY 44",
    WARM_BEACH = "KRABBY 42 KINGLER 44 SHUCKLE 43 CORSOLA 43 SLOWPOKE 42 SLOWBRO 44 CHANSEY 45",
    ROCKY_BEACH = "GEODUDE 42 GRAVELER 44 SANDSLASH 43 MANKEY 42 PRIMEAPE 44 SKARMORY 44 RHYHORN 44",
    SHAMOUTI_TUNNEL = "GOLBAT 43 GRAVELER 43 ONIX 44 MACHOKE 44 MAROWAK 44 DUNSPARCE 43 WOBBUFFET 45",
    FIRE_ISLE = "SLUGMA 46 MAGCARGO 48 PONYTA 46 GROWLITHE 46 MAGMAR 48 RAPIDASH 49 HOUNDOUR 47",
    ICE_ISLE = "SEEL 46 DEWGONG 48 SWINUB 46 PILOSWINE 48 SNEASEL 47 JYNX 48 DELIBIRD 47",
    LIGHTNING_ISLE = "MAGNEMITE 46 MAGNETON 48 VOLTORB 46 ELECTRODE 48 PIKACHU 46 ELECTABUZZ 48 FLAAFFY 47",
    VALENCIA_ISLAND = "BUTTERFREE 40 VENONAT 39 GLOOM 40 VILEPLUME 42 PARAS 39 RATICATE 40 TANGELA 41",
    NAVEL_CAVE = "GOLBAT 55 GRAVELER 55 MACHOKE 56 ONIX 56 WOBBUFFET 57 GOLEM 58 STEELIX 58",
  }, {
    BEAUTIFUL_BEACH = "TENTACOOL 40 TENTACRUEL 43 STARYU 42", WARM_BEACH = "TENTACOOL 40 CORSOLA 43 MANTINE 44",
    ROCKY_BEACH = "TENTACOOL 40 KRABBY 42 KINGLER 44", SHAMOUTI_COAST = "TENTACRUEL 44 MANTINE 45 LANTURN 46",
    VALENCIA_ISLAND = "TENTACOOL 38 HORSEA 40 SEADRA 42", NAVEL_ROCK = "TENTACRUEL 55 LANTURN 56 SEADRA 57",
    NAVEL_CAVE = "GOLDUCK 55 SLOWBRO 56 LANTURN 57",
  })

  for id, objects in pairs(PLACES) do
    local def = mod.content.maps:get("LAIRS_" .. id)
    if id ~= "SHAMOUTI_ISLAND" and def then
      for i, object in ipairs(objects) do object.index = i end
      mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
    end
  end

  local function build(data)
    local maps = data.gen2Maps
    R.place(maps.LAIRS_SHAMOUTI_ISLAND, PLACES.SHAMOUTI_ISLAND)
    -- The nurse and her healing are the game's own.
    local center, like = maps.LAIRS_SHAMOUTI_CENTER, maps.CIANWOOD_POKECENTER_1F
    if #center.objects == #PLACES.SHAMOUTI_CENTER then
      for _, object in ipairs(like.objects) do
        if object.sprite == "SPRITE_NURSE" then
          local nurse = {}
          for k, v in pairs(object) do nurse[k] = v end
          R.place(center, { nurse })
        end
      end
    end
    -- Rocks a POKéMON can smash, like the ones in CIANWOOD CITY.
    local beach = maps.LAIRS_ROCKY_BEACH
    for _, object in ipairs(maps.CIANWOOD_CITY.objects) do
      if object.sprite == "SPRITE_ROCK" and not beach.rocks then
        beach.rocks = true
        for _, at in ipairs({ { 8, 10 }, { 16, 6 }, { 13, 15 }, { 4, 12 } }) do
          local rock = {}
          for k, v in pairs(object) do rock[k] = v end
          rock.x, rock.y, rock.eventFlag = at[1], at[2], 65535
          R.place(beach, { rock })
        end
      end
    end
    -- Where you wake up after losing, once you have been to the POKéMON CENTER of SHAMOUTI.
    local spawns = data.gen2Landmarks and data.gen2Landmarks.spawns
    if spawns and not spawns.LAIRS_SHAMOUTI then
      spawns.LAIRS_SHAMOUTI = { id = "LAIRS_SHAMOUTI", index = 200, map = "LAIRS_SHAMOUTI_ISLAND", x = 33, y = 10 }
    end
  end
  return { build = build }
end
