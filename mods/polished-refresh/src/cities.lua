-- What the cities of KANTO lost between the games and get back here: the MUSEUM
-- of PEWTER CITY, the upper floors of SILPH CO., the SAFARI ZONE of FUCHSIA CITY
-- and the cellars under the GAME CORNER of CELADON CITY, where three trainers
-- from far away have moved in. Polished Crystal has all four; what is said and
-- done in them here is our own.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, wait, get, set, sfx = S.say, S.ask, S.wait, S.get, S.set, S.sfx
  local trainer, ball, person, talk = R.trainer, R.ball, R.person, R.talk
  local world = S.world
  local function always() return true end

  -- Event flags 2130 to 2159. Never renumber these.
  local F = {}
  for i, name in ipairs({ "SH1", "SN1", "SN2", "SE1", "SE2", "SW1", "SW2", "SH_ITEM", "SN_ITEM", "SE_ITEM", "SE_ITEM2", "SW_ITEM",
      "H1A", "H1B", "H2A", "H2B", "H3A", "H3B", "H1_ITEM", "H2_ITEM", "H3_ITEM", "H4_ITEM" }) do F[name] = 2129 + i end

  -- A shop of our own: the game knows 34 shops, so this one borrows the list of the first while it is open.
  local function shop(items)
    local marts = world().marts
    local lists = marts and marts.lists
    if not lists then return end
    local stock, mine = lists[1], {}
    for i, id in ipairs(items) do mine[i] = id end
    lists[1] = mine
    coroutine.yield({ kind = "mart", martType = 0, martId = 0 })
    lists[1] = stock
  end
  local function rest(vm)
    S.dark(vm)
    world():healParty()
    sfx("Sfx_FullHeal")
    wait(vm, 70)
    S.light(vm)
  end

  local PLACES = {}
  ----------------------------------------------------------------
  -- The PEWTER MUSEUM OF SCIENCE
  ----------------------------------------------------------------
  PLACES.PEWTER_MUSEUM_1F = {
    person(13, 2, "SPRITE_RECEPTIONIST", "down", "BLUE", talk("Welcome to the PEWTER MUSEUM OF SCIENCE! We were closed for three years."
      .. "\fAdmission is free until people remember that we exist.\fFossils are on this floor. The sky is upstairs.")),
    person(2, 7, "SPRITE_GRAMPS", "up", "BROWN", talk("I carried stones out of MT.MOON for this house when I was a boy. Forty years of stones."
      .. "\fNow a machine wakes them up, and they walk out by themselves.")),
    person(16, 5, "SPRITE_YOUNGSTER", nil, "BLUE", talk("Our whole class is here. I lost them at the KABUTOPS.\fDon't tell the teacher where I am!")),
  }
  S.actor { id = "DR_FLINT", map = "LAIRS_PEWTER_MUSEUM_1F", x = 4, y = 2, sprite = "SCIENTIST", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      if not get("metFlint") then
        set("metFlint")
        say(vm, "DR.FLINT: Quiet, please, the exhibits are... Oh. A trainer! That is different."
          .. "\fI learned my craft from DR.CORA at the RUINS OF ALPH. She sent me her second machine when the museum opened again."
          .. "\fBones in a glass case are fine. But the children like them better breathing!")
      end
      local any = kit.wakeFossils(vm, "DR.FLINT")
      if any == nil then return end
      if not any then
        say(vm, get("fossilLab") and "DR.FLINT: Whatever you pull out of the dig under UNION CAVE, DR.CORA or I can wake up. Whoever is nearer!"
          or "DR.FLINT: Our stones came from MT.MOON, long ago. These days the good ones turn up in JOHTO: in a dig under UNION CAVE, DR.CORA writes."
            .. "\fBring me one, and what wakes up is yours.")
      end
    end }
  PLACES.PEWTER_MUSEUM_2F = {
    person(3, 6, "SPRITE_TWIN", "up", "RED", talk("The shuttle is so small! How did the people fit inside?")),
    person(16, 6, "SPRITE_POKEFAN_F", nil, "RED", talk("I bring every class I teach up here. They run past the stars and stop at the stone. Every single time.")),
  }
  S.actor { id = "STONE_KEEPER", map = "LAIRS_PEWTER_MUSEUM_2F", x = 14, y = 2, sprite = "SCIENTIST", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      if get("museumStone") then
        return say(vm, "The big one stays in its case. It hums at night, the guard says. I have never stayed long enough to hear it.")
      end
      say(vm, "This stone fell on MT.MOON before there was a PEWTER CITY. The CLEFAIRY have danced around the crater ever since."
        .. "\fWhen we opened the crates again after three years, there were small ones in the straw. Chips of the same rock."
        .. "\fA museum can show one stone. A trainer can use one!")
      if S.give(vm, "MOON_STONE") then set("museumStone") end
    end }

  ----------------------------------------------------------------
  -- SILPH CO., second and third floor
  ----------------------------------------------------------------
  function R.acts.silphGuard(vm)
    if kit.flag(mod.game.world, "EVENT_GOT_UP_GRADE") then
      return say(vm, "The upper floors are open to visitors again. Offices on the second floor, the company shop on the third."
        .. "\fPlease don't press any buttons you can't read.")
    end
    say(vm, "Three years the stairs were for employees only. Head office changed its mind: \"Let the customers see what we make.\""
      .. "\fSo go on up! And as you travelled so far to see us, take this. Our newest.")
    if S.give(vm, "UP_GRADE") then kit.setFlag("EVENT_GOT_UP_GRADE", true) end
  end
  PLACES.SILPH_2F = {
    person(6, 3, "SPRITE_SCIENTIST", nil, "BLUE", talk("I write the manual for the UP-GRADE. Page one: \"Do not feed.\" You would be surprised.")),
    person(4, 7, "SPRITE_GENTLEMAN", "left", "BROWN", talk("In my day TEAM ROCKET stood on every floor of this building. A boy with a cap threw them all out."
      .. "\fThey say he went up a mountain afterwards and never came down.")),
    person(8, 8, "SPRITE_SCIENTIST", "up", "BLUE", talk("The MASTER BALL was built two floors above us. Only a handful were ever made."
      .. "\fNo, I don't have one. Everybody asks.")),
  }
  local SILPH_STOCK = { "ULTRA_BALL", "MAX_POTION", "FULL_RESTORE", "MAX_REPEL", "ESCAPE_ROPE", "UP_GRADE" }
  kit.SILPH_STOCK = SILPH_STOCK
  S.actor { id = "SILPH_CLERK", map = "LAIRS_SILPH_3F", x = 4, y = 2, sprite = "CLERK", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      say(vm, "Welcome to the SILPH CO. company shop! Straight from the people who make it.")
      shop(SILPH_STOCK)
      say(vm, "Thank you! Tell them in JOHTO where you got it.")
    end }
  PLACES.SILPH_3F = {
    person(2, 5, "SPRITE_SCIENTIST", "right", "BLUE", talk("An UP-GRADE turns a PORYGON into something newer. We sell them now. The first batch we gave away, and nobody believed it worked.")),
  }
  S.actor { id = "SILPH_TESTER", map = "LAIRS_SILPH_3F", x = 12, y = 6, sprite = "SUPER_NERD", palette = "BLUE", stance = "left",
    when = always, talk = function(vm)
      if get("silphGift") then
        return say(vm, "Does it help? Write down every lucky hit, please. The lab wants numbers, not stories.")
      end
      say(vm, "You there! You look like you battle a lot. I test what the lab builds, and I can't battle to save my life."
        .. "\fTake this and use it. It is a lens. A POKéMON that looks through it sees where to hit.")
      if S.give(vm, "SCOPE_LENS") then set("silphGift") end
    end }
  S.actor { id = "SILPH_RUMOR", map = "LAIRS_SILPH_3F", x = 8, y = 8, sprite = "GENTLEMAN", palette = "RED", stance = "up",
    when = always, talk = function(vm)
      set("heardHideout")
      say(vm, "I own the GAME CORNER in CELADON CITY. Honest business now! The old tenants left a cellar four floors deep."
        .. "\fThree trainers from far away rent it from me, to train where nobody watches. Red, blue and yellow, they call themselves."
        .. "\fThe way down? Behind the poster on the back wall, where it always was. Old habits.")
    end }

  ----------------------------------------------------------------
  -- The SAFARI ZONE
  ----------------------------------------------------------------
  S.actor { id = "SAFARI_OFFICER", map = "SAFARI_ZONE_FUCHSIA_GATE_BETA", x = 0, y = 4, sprite = "OFFICER", palette = "GREEN", stance = "right",
    when = always, talk = function(vm)
      if get("wardenBeaten") then
        return say(vm, "Welcome back to the SAFARI ZONE! The WARDEN speaks of you. He has not lost a battle in his own garden for twenty years.")
      end
      set("heardWarden")
      say(vm, "Welcome to the SAFARI ZONE! Yes, we are open. The WARDEN came home from his travels, looked at the weeds and unlocked the gate himself."
        .. "\fNo fee and no time limit any more. \"Let them walk\", he said. Catch what you like, with your own BALLS."
        .. "\fHe is in there somewhere. He has a house in the western thicket that is not on our map. On purpose, I think.")
    end }
  PLACES.SAFARI_HUB = {
    trainer { 17, 13, "SPRITE_POKEFAN_M", "left", 3, "POKEFANM", "ROLAND", "NIDOKING 44,NIDOQUEEN 44", F.SH1,
      "I came here as a boy with thirty SAFARI BALLS!", "And I caught nothing then, either.",
      "They used to count your steps in here. Five hundred, and a bell rang. I still hear it." },
    person(8, 17, "SPRITE_LASS", nil, "GREEN", talk("Three areas around this one. Everybody runs north to the big pond.\fI like the west. Nobody goes there, so everything else does.")),
    ball(20, 7, "NUGGET", F.SH_ITEM),
  }
  PLACES.SAFARI_NORTH = {
    trainer { 9, 7, "SPRITE_YOUNGSTER", "right", 4, "BIRD_KEEPER", "ALBAN", "DODRIO 44,FEAROW 44,PIDGEOT 45", F.SN1,
      "Don't step there! That's a DODUO nest!", "You stepped on my pride instead.",
      "DODUO don't fly, so the fence never bothered them. They have been here longer than the WARDEN." },
    trainer { 20, 13, "SPRITE_BEAUTY", "up", 4, "BEAUTY", "ESTELLE", "PARASECT 44,VENOMOTH 45,VILEPLUME 45", F.SN2,
      "Careful with the spores. They stain!", "Now I'm the one covered in dust.",
      "At dusk the whole meadow glows a little. It's the PARAS. Don't breathe too deep." },
    person(11, 4, "SPRITE_FISHER", "right", "BLUE", talk("There is something long and blue in this pond. I have seen its tail three times.\fNo rod. The WARDEN doesn't allow hooks. You would have to swim out.")),
    ball(3, 9, "PROTEIN", F.SN_ITEM),
  }
  PLACES.SAFARI_EAST = {
    trainer { 12, 8, "SPRITE_YOUNGSTER", "down", 3, "CAMPER", "FELIX", "TAUROS 44,TAUROS 44,KANGASKHAN 45", F.SE1,
      "Stand still! If you run, the TAUROS run!", "I ran.",
      "A herd of TAUROS crosses these meadows every evening. You feel it in your feet before you see it." },
    trainer { 5, 13, "SPRITE_LASS", "right", 4, "PICNICKER", "WANDA", "EXEGGCUTE 43,CHANSEY 44,EXEGGUTOR 45", F.SE2,
      "Sh! I've been following a CHANSEY all morning!", "There it goes. Thanks a lot!",
      "A CHANSEY only shows itself to people who aren't looking for it. I look much too hard." },
    ball(20, 6, "CARBOS", F.SE_ITEM), ball(3, 3, "FULL_RESTORE", F.SE_ITEM2),
  }
  PLACES.SAFARI_WEST = {
    trainer { 11, 9, "SPRITE_SUPER_NERD", "right", 3, "POKEMANIAC", "IGOR", "RHYDON 45,LICKITUNG 44,KANGASKHAN 45", F.SW1,
      "A house! I saw a roof between the trees, I swear!", "Maybe I need glasses.",
      "North-west, behind the trees. The only way in is through the tall grass. Who builds a house like that?" },
    trainer { 16, 15, "SPRITE_BUG_CATCHER", "up", 3, "BUG_CATCHER", "TOMMY", "SCYTHER 45,PINSIR 45", F.SW2,
      "These two are the kings of the thicket!", "Long live the new king...",
      "SCYTHER and PINSIR never share a tree. If you find one, the other is on the far side of the pond." },
    ball(5, 17, "MAX_REVIVE", F.SW_ITEM),
  }
  PLACES.SAFARI_REST = {
    person(2, 5, "SPRITE_COOLTRAINER_M", "right", "BLUE", talk("I walked every area twice and saw one KANGASKHAN, from behind.\fMy feet say it was worth it. Ask me again tomorrow.")),
  }
  S.actor { id = "REST_KEEPER", map = "LAIRS_SAFARI_REST", x = 5, y = 3, sprite = "GRANNY", palette = "GREEN", stance = "left",
    when = always, talk = function(vm)
      if not ask(vm, "Sit down, sit down! The WARDEN pays me to make tea for anybody who walks in.\fShall your POKéMON have a rest, too?") then
        return say(vm, "Then just the tea. Mind the step on your way out.")
      end
      rest(vm)
      say(vm, "There. All of them look like new. Now go and find something big!")
    end }
  local WARDEN = S.team("WARDEN", "ELIAS", "TAUROS 48 RETURN EARTHQUAKE HORN_ATTACK SCARY_FACE,"
    .. "SCYTHER 48 WING_ATTACK SLASH SWORDS_DANCE PURSUIT,PINSIR 48 SUBMISSION GUILLOTINE SWORDS_DANCE RETURN,"
    .. "CHANSEY 49 EGG_BOMB SOFTBOILED SING ICE_BEAM,KANGASKHAN 50 RETURN DIZZY_PUNCH EARTHQUAKE BITE,"
    .. "DRAGONAIR 50 SURF THUNDERBOLT DRAGONBREATH SLAM")
  local WARDEN_LOST = kit.words("Ha! Wonderful! Just like the old days!")
  S.actor { id = "WARDEN", map = "LAIRS_SAFARI_SECRET", x = 2, y = 4, sprite = "GRAMPS", palette = "BROWN", stance = "right",
    when = always, talk = function(vm)
      if not get("metWarden") then
        set("metWarden")
        say(vm, "WARDEN: Well, well. Somebody found the house! Twenty years ago I gave a prize to whoever got this far."
          .. "\fI am ELIAS, the WARDEN. I went abroad to see how other countries keep their POKéMON. Do you know what I learned?"
          .. "\fThey keep them best where nobody sells tickets. So I came home and threw away the turnstile.")
      end
      if not get("wardenBeaten") then
        if not ask(vm, "WARDEN: Every one of mine was born inside this fence. Would you like to see what the SAFARI ZONE grows?") then
          return say(vm, "WARDEN: No hurry. The kettle is always on in this house.")
        end
        if not S.duel(vm, WARDEN, WARDEN_LOST) then return "end" end
        set("wardenBeaten")
        say(vm, "WARDEN: You let them fight the way they wanted to. That is rarer than a CHANSEY."
          .. "\fThe prize, then! I brought it back from my travels. A king of some island wore it on his head, or so the man at the market said.")
        if S.give(vm, "KINGS_ROCK") then set("wardenGift") end
        return
      elseif not get("wardenGift") then
        say(vm, "WARDEN: There you are. I kept your prize on the shelf.")
        if S.give(vm, "KINGS_ROCK") then set("wardenGift") end
        return
      end
      if not ask(vm, "WARDEN: The garden grows, and so do mine. Another round?") then
        return say(vm, "WARDEN: Then walk the long way back. The east is at its best in the evening.")
      end
      if not S.duel(vm, WARDEN, WARDEN_LOST) then return "end" end
      say(vm, "WARDEN: Every time you come, the young ones watch from the window. You are good for business. If I still had a business!")
    end }

  ----------------------------------------------------------------
  -- The old hideout under the GAME CORNER
  ----------------------------------------------------------------
  function R.acts.poster(vm)
    local known = get("liftFound")
    if not ask(vm, known and "The switch behind the poster.\fPress it?"
        or "A poster of the GAME CORNER as it used to look.\fOne corner sticks out from the wall. There is a switch behind it!\fPress it?") then return end
    set("liftFound")
    sfx("Sfx_EnterDoor")
    say(vm, "A piece of the wall slides aside. Stairs lead down into the dark.")
    S.dark(vm)
    kit.warp("LAIRS_HIDEOUT_B1F", 4, 3, "down")
    wait(vm, 20)
    S.light(vm)
  end
  PLACES.HIDEOUT_B1F = {
    trainer { 14, 3, "SPRITE_SUPER_NERD", "left", 4, "SUPER_NERD", "OTIS", "MAGNETON 54,ELECTRODE 54,PORYGON2 55", F.H1A,
      "Password! ...Just kidding. There hasn't been one for three years.", "Access granted.",
      "The machines down here still run. Nobody knows what they did, so nobody dares to switch them off." },
    trainer { 4, 11, "SPRITE_BLACK_BELT", "right", 4, "BLACKBELT_T", "GORO", "HITMONLEE 54,HITMONCHAN 54,MACHAMP 55", F.H1B,
      "No windows, no clocks, no excuses! Best gym in KANTO!", "And no luck.",
      "The three at the bottom let anybody train here, as long as you clean up after yourself." },
    ball(15, 7, "ELIXER", F.H1_ITEM),
  }
  PLACES.HIDEOUT_B2F = {
    trainer { 9, 5, "SPRITE_SUPER_NERD", "left", 3, "JUGGLER", "FARO", "MR__MIME 55,ELECTRODE 55,ALAKAZAM 56", F.H2A,
      "Four floors of echo! Listen to this!", "...That one fell flat.",
      "Red, blue and yellow argue about everything. Except training. Then they are one team with three heads." },
    trainer { 14, 11, "SPRITE_COOLTRAINER_F", "right", 3, "COOLTRAINERF", "IRENE", "NINETALES 55,DEWGONG 55,RAICHU 56", F.H2B,
      "I'm trying out for all three teams at once.", "None of them will take me now!",
      "CANDELA trusts her gut, BLANCHE trusts the numbers and SPARK trusts whatever hatched last. Pick one? I can't." },
    ball(16, 3, "RARE_CANDY", F.H2_ITEM),
  }
  PLACES.HIDEOUT_B3F = {
    trainer { 6, 11, "SPRITE_SCIENTIST", "up", 2, "SCIENTIST", "LINUS", "MAGNETON 56,MUK 56,WEEZING 56,PORYGON2 57", F.H3A,
      "I used to work here. Different employer. Don't ask.", "I asked for that.",
      "We built things down here that should not have been built. I came back to take them apart, one screw at a time." },
    trainer { 12, 5, "SPRITE_YOUNGSTER", "down", 4, "PSYCHIC_T", "EZRA", "HYPNO 56,STARMIE 57,ESPEON 57", F.H3B,
      "You're going down to them. I can tell.", "I could tell that, too.",
      "One floor more. They stand in a triangle and never turn their backs to each other. It's a habit, not a quarrel." },
    ball(3, 13, "MAX_REVIVE", F.H3_ITEM),
  }
  PLACES.HIDEOUT_B4F = { ball(3, 3, "PP_UP", F.H4_ITEM) }
  local LEADERS = {
    { id = "CANDELA", class = "CANDELA", x = 9, y = 5, sprite = "COOLTRAINER_F", palette = "RED", stance = "down", gift = "CHARCOAL",
      team = "ARCANINE 62 FLAMETHROWER EXTREMESPEED CRUNCH IRON_TAIL,MAGMAR 62 FIRE_BLAST THUNDERPUNCH CONFUSE_RAY PSYCHIC_M,"
        .. "HOUNDOOM 63 FLAMETHROWER CRUNCH SOLARBEAM SUNNY_DAY,RAPIDASH 62 FIRE_BLAST STOMP DOUBLE_EDGE AGILITY,"
        .. "FLAREON 63 FLAMETHROWER SHADOW_BALL RETURN SAND_ATTACK,CHARIZARD 65 FLAMETHROWER WING_ATTACK EARTHQUAKE SLASH",
      hello = "CANDELA: A challenger! Finally somebody who walks in instead of sneaking in."
        .. "\fI'm CANDELA. Team red. I say a POKéMON is as strong as the heart of whoever stands behind it. No chart can measure that.",
      asks = "CANDELA: So let me see yours. All of it! Ready?", again = "CANDELA: Back for more? That's the spirit. Ready?",
      no = "CANDELA: Then come back when the fire is lit.", lost = "Now THAT is heart!",
      won = "CANDELA: You burn hotter than anything down here. Take this, so you keep it that way.",
      after = "CANDELA: That was better than the last one. And the last one was good!" },
    { id = "SPARK", class = "SPARK", x = 6, y = 10, sprite = "COOLTRAINER_M", palette = "BROWN", stance = "up", gift = "MAGNET",
      team = "ELECTABUZZ 62 THUNDERPUNCH ICE_PUNCH FIRE_PUNCH LIGHT_SCREEN,RAICHU 62 THUNDERBOLT SURF QUICK_ATTACK DOUBLE_TEAM,"
        .. "AMPHAROS 63 THUNDERBOLT FIRE_PUNCH THUNDER_WAVE LIGHT_SCREEN,ELECTRODE 62 THUNDERBOLT SWIFT EXPLOSION MIRROR_COAT,"
        .. "JOLTEON 63 THUNDERBOLT PIN_MISSILE DOUBLE_KICK THUNDER_WAVE,VENUSAUR 65 SLUDGE_BOMB GIGA_DRAIN SLEEP_POWDER EARTHQUAKE",
      hello = "SPARK: Hey! Mind the eggs. No, there are no eggs here today. I checked twice."
        .. "\fI'm SPARK, team yellow. I hatch them, I raise them, and then I just know when one is ready. Don't ask me how.",
      asks = "SPARK: Mine say they're ready right now. Shall we?", again = "SPARK: Again? Great! Mine were hoping.",
      no = "SPARK: No problem. Trust your gut. I always do.", lost = "Ha! I knew you had it!",
      won = "SPARK: See, my gut said you'd win. It also said to give you this. It pulls things together.",
      after = "SPARK: Every round I learn something. I couldn't tell you what, but I do." },
    { id = "BLANCHE", class = "BLANCHE", x = 13, y = 10, sprite = "COOLTRAINER_F", palette = "BLUE", stance = "up", gift = "NEVERMELTICE",
      team = "DEWGONG 62 SURF ICE_BEAM REST HEADBUTT,JYNX 62 ICE_BEAM PSYCHIC_M LOVELY_KISS DREAM_EATER,"
        .. "CLOYSTER 63 SURF ICE_BEAM SPIKES EXPLOSION,LAPRAS 63 SURF ICE_BEAM THUNDERBOLT CONFUSE_RAY,"
        .. "VAPOREON 63 SURF ICE_BEAM ACID_ARMOR BITE,BLASTOISE 65 SURF ICE_BEAM EARTHQUAKE RAPID_SPIN",
      hello = "BLANCHE: One moment. I am writing down how long you took for the stairs. ...Faster than most."
        .. "\fI am BLANCHE. Team blue. A battle is a question, and with enough care every question has one best answer. I look for it.",
      asks = "BLANCHE: You would be a new entry in my notes. May I?", again = "BLANCHE: A second set of numbers is worth more than the first. May I?",
      no = "BLANCHE: Noted. The offer does not expire.", lost = "...Remarkable. I must start a new page.",
      won = "BLANCHE: My notes did not predict this. That is the best kind of result. Take this. It has never melted, and I have tested it.",
      after = "BLANCHE: The numbers improve on both sides. Thank you." },
  }
  kit.LEADERS = LEADERS
  local function beaten()
    local n = 0
    for _, one in ipairs(LEADERS) do if get("beat" .. one.id) then n = n + 1 end end
    return n
  end
  kit.leadersBeaten = beaten
  for _, one in ipairs(LEADERS) do
    local team, lost = S.team(one.class, one.id, one.team), kit.words(one.lost)
    S.actor { id = one.id, map = "LAIRS_HIDEOUT_B4F", x = one.x, y = one.y, sprite = one.sprite, palette = one.palette, stance = one.stance,
      when = always, talk = function(vm)
        if not get("met" .. one.id) then
          set("met" .. one.id)
          say(vm, one.hello)
        end
        local first = not get("beat" .. one.id)
        if not first and not get("gift" .. one.id) then
          if S.give(vm, one.gift) then set("gift" .. one.id) end
          return
        end
        if not ask(vm, first and one.asks or one.again) then return say(vm, one.no) end
        if not S.duel(vm, team, lost) then return "end" end
        if not first then return say(vm, one.after) end
        set("beat" .. one.id)
        say(vm, one.won)
        if S.give(vm, one.gift) then set("gift" .. one.id) end
        if beaten() == 3 then
          say(vm, "The three look at each other across the room. For once nobody argues."
            .. "\fCANDELA: All three of us. In our own cellar!\fSPARK: Told you.\fBLANCHE: You did not. I have it in writing."
            .. "\fCANDELA: Come back whenever you like. The door behind the poster is always open for you.")
        end
      end }
  end

  kit.wild({
    SAFARI_HUB = "NIDORINA 38 NIDORINO 38 EXEGGCUTE 39 RHYHORN 40 PARASECT 39 CHANSEY 41 TAUROS 41",
    SAFARI_NORTH = "NIDORINA 39 RHYHORN 40 VENONAT 39 VENOMOTH 41 PARASECT 40 KANGASKHAN 42 CHANSEY 42",
    SAFARI_EAST = "DODUO 38 NIDORINO 39 EXEGGCUTE 40 DODRIO 42 TAUROS 41 TAUROS 42 KANGASKHAN 42",
    SAFARI_WEST = "VENONAT 39 EXEGGCUTE 40 TANGELA 41 LICKITUNG 41 RHYHORN 41 SCYTHER 43 PINSIR 43",
  }, {
    SAFARI_HUB = "PSYDUCK 38 SLOWPOKE 38 GOLDUCK 41", SAFARI_NORTH = "PSYDUCK 39 DRATINI 40 DRAGONAIR 44",
    SAFARI_EAST = "SLOWPOKE 39 PSYDUCK 39 SLOWBRO 42", SAFARI_WEST = "POLIWAG 38 POLIWHIRL 40 DRATINI 40",
  })

  for id, objects in pairs(PLACES) do
    for i, object in ipairs(objects) do object.index = i end
    mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
  end

  -- A sign of the game that says "closed" gets new words; one that isn't there is put up.
  local SIGNS = {
    { "PEWTER_CITY", 15, 9, "PEWTER MUSEUM OF SCIENCE\fOpen again! Fossils on the first floor, the sky on the second." },
    { "FUCHSIA_CITY", 17, 5, "SAFARI ZONE\fThe WARDEN is back. The gate is open, and so is the grass." },
    { "FUCHSIA_CITY", 25, 15, "SAFARI ZONE OFFICE\fThe office stays closed. The ZONE itself is north of here, and open!" },
  }
  for i, sign in ipairs(SIGNS) do sign.key = R.read(sign[4]) end
  local guard, poster = R.script({ { op = "faceplayer" }, R.act("silphGuard") }), R.script({ R.act("poster") })
  -- Two people of FUCHSIA CITY who used to say that the WARDEN is abroad and the ZONE closed.
  local TOWN = {
    { "SAFARI_ZONE_WARDENS_HOME", "SPRITE_LASS", 2, 4, talk("Grandpa is back from overseas! He unlocked the gate, said hello to the TAUROS first and to me second."
      .. "\fHe hardly sleeps here. He has a hut somewhere in the ZONE. I bring him clean socks when I can find it.") },
    { "FUCHSIA_CITY", "SPRITE_TEACHER", 16, 14, talk("The SAFARI ZONE is open again! The whole town smells of TAUROS, and nobody minds a bit.") },
  }

  local function build(data)
    local maps = data.gen2Maps
    for _, sign in ipairs(SIGNS) do
      local def, found = maps[sign[1]], false
      for _, b in ipairs(def.bgEvents) do
        if b.x == sign[2] and b.y == sign[3] then b.scriptKey, found = sign.key, true end
      end
      if not found then def.bgEvents[#def.bgEvents + 1] = { x = sign[2], y = sign[3], kind = 0, script = 0, scriptKey = sign.key } end
    end
    -- FUCHSIA CITY always had the door of the SAFARI ZONE in its list; the wall only lacked the door itself.
    local fuchsia = maps.FUCHSIA_CITY
    local i = 1 * fuchsia.width + 9 + 1
    if fuchsia.blocks[i] == 0x7d then fuchsia.blocks[i] = 0x3a end
    local gate = maps.SAFARI_ZONE_FUCHSIA_GATE_BETA
    for n = 1, 2 do
      if gate.warps[n] then gate.warps[n].destMap, gate.warps[n].destWarp = "LAIRS_SAFARI_HUB", n end
    end
    -- The guard of SILPH CO. steps away from the stairs, and the poster in the GAME CORNER hides a switch.
    for _, object in ipairs(maps.SILPH_CO_1F.objects) do
      if object.sprite == "SPRITE_OFFICER" and object.x == 13 and object.y == 1 then object.x, object.scriptKey = 12, guard end
    end
    for _, one in ipairs(TOWN) do
      for _, object in ipairs(maps[one[1]].objects) do
        if object.sprite == one[2] and object.x == one[3] and object.y == one[4] then object.scriptKey = one[5] end
      end
    end
    for _, b in ipairs(maps.CELADON_GAME_CORNER.bgEvents) do
      if b.x == 9 and b.y == 0 then b.scriptKey = poster end
    end
  end
  return { build = build }
end
