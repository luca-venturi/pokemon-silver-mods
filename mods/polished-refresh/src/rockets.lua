-- The four who lead TEAM ROCKET: PROTON, PETREL, ARIANA and ARCHER. They are the
-- nameless EXECUTIVES of the game's own story, and beyond CIANWOOD CITY they
-- run a business of their own, on ROUTES 47 and 48 in front of YELLOW FOREST.
-- A game that is past the RADIO TOWER already meets the ones who never went home.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, wait, get, set = S.say, S.ask, S.wait, S.get, S.set
  local person, trainer, ball, says = R.person, R.trainer, R.ball, R.says
  local on = kit.johtoOn
  local world = S.world

  -- Event flags of their own. Never renumber these.
  local F = { NO_ROCKETS = 2000, NO_PEOPLE = 2001, CLEARED = 2002, G1 = 2003, G2 = 2004, G3 = 2005, G4 = 2006, G5 = 2007,
    HIKER = 2008, CAMPER = 2009, LASS = 2010, SARAH = 2011, ISABEL = 2012, KATHRYN = 2013, SOPHIE = 2014,
    CAVE1 = 2016, CAVE2 = 2017, R47 = 2018, SEED = 2019, STONE = 2020, ETHER = 2021, MUSHROOM = 2022, R48 = 2023 }
  local LATER = 32
  local function flag(name) return kit.flag(world(), name) end
  local function towerDone() return flag("EVENT_CLEARED_RADIO_TOWER") end
  local function cleared() return world().events:get(F.CLEARED) end
  local function occupied() return not cleared() end
  local function team(class, name, list, later) return { R.class(class), R.team(class, name, list, later or 0) } end

  ----------------------------------------------------------------
  -- The game's own events: names, faces and what they say
  ----------------------------------------------------------------
  -- The words are put where the game's scripts look for them, found by the battle.
  local ROLES = {
    { class = "EXECUTIVEM", member = 4, name = "PETREL", map = "TEAM_ROCKET_BASE_B3F", x = 8, y = 3, tint = "PINK",
      before = "???: Welcome to my office! I am the great GIOVANNI!"
        .. "\f...You're not bowing. Is it the voice? It's the voice, isn't it?"
        .. "\fPETREL's the name. Master of disguise! Somebody has to be the boss until the boss comes back, so I practice."
        .. "\fNobody sees me rehearse and walks out of here!",
      lost = "And I almost had the voice right!",
      after = "ARIANA will laugh at me for a week.\fDon't bother with the door upstairs. It takes a password, and the only other one who knows it is that MURKROW, and..."
        .. "\fForget that I said that!" },
    { class = "EXECUTIVEF", member = 2, name = "ARIANA",
      before = "What? You brought a friend? And I took you for the lonely type.\fI'm ARIANA. While GIOVANNI is away, it's my word that counts down here."
        .. "\fDo you know what that transmitter cost? Let me show you what happens to children who play with other people's machines!",
      lost = "Tch. You're wasted on the good side. With us you'd be an EXECUTIVE by now." },
    { class = "EXECUTIVEM", member = 2, name = "PROTON", map = "RADIO_TOWER_4F", x = 14, y = 1, tint = "GREEN",
      seen = "PROTON: You. From the SLOWPOKE WELL. I told you that I never forget a face.\fThis time I won't be so gentle!",
      lost = "Twice. I'll remember that, too.",
      after = "PROTON: The others do this for GIOVANNI. I do it because I enjoy it.\fGo on, climb up to ARCHER. He's been waiting for this day for three years. He won't let you spoil it." },
    { class = "EXECUTIVEM", member = 3, name = "PETREL",
      before = "Wrong! It's me, PETREL! The best DIRECTOR this place has ever had, if you ask the staff."
        .. "\fA week in his chair, and nobody noticed a thing! The real one is well hidden.\fWant to know where? Then make me talk!",
      lost = "All right, all right! I'm talking!",
      after = "The real DIRECTOR sits in the UNDERGROUND WAREHOUSE, past every shop of the UNDERGROUND.\fYou'll never get through there. Too many of us, and too many doors!" },
    { class = "EXECUTIVEF", member = 1, name = "ARIANA",
      seen = "ARIANA: You found us again. MAHOGANY TOWN was your lucky day, sweetie. There won't be a second one!",
      lost = "Again?! By a kid?!",
      after = "ARIANA: You have a gift, {PLAYER}. A pity that you give it away for free.\fARCHER is in the back. He's the one who kept us together. If you break him, there's nobody left." },
    { class = "EXECUTIVEM", member = 1, name = "ARCHER", map = "RADIO_TOWER_5F", x = 13, y = 5, tint = "BLUE",
      before = "So this is the child that PROTON, PETREL and ARIANA told me about.\fI'm ARCHER. When GIOVANNI left, I promised him that there would be a TEAM ROCKET to come back to."
        .. "\fFrom this tower our voice reaches every radio in JOHTO. Wherever he is, he'll hear that we're ready."
        .. "\fThree years I've worked for this one broadcast. You will not cut it short!",
      lost = "GIOVANNI... Can you hear us?",
      after = "...Nothing. We called and called, and he didn't answer.\fThen he isn't coming back. I think I've known it for a while."
        .. "\fHe ended it once, and now I end it again. TEAM ROCKET is no more. Go home, all of you.\fFarewell, {PLAYER}." },
  }
  -- The one who gives orders in the SLOWPOKE WELL.
  local WELL = { map = "SLOWPOKE_WELL_B1F", x = 5, y = 2 }
  local wellTeam = on and R.team("EXECUTIVEM", "PROTON", "ZUBAT 10,KOFFING 12")

  local function objectAt(def, x, y)
    for _, one in ipairs(def and def.objects or {}) do if one.x == x and one.y == y and not one.owner then return one end end
  end
  local function firstText(rows, from)
    for i = from or 1, #(rows or {}) do if rows[i].op == "writetext" then return rows[i].text end end
  end
  local function build(data)
    if not on then return end
    local text, maps, classes = data.gen2Text, data.gen2Maps, data.gen2Trainers.classes
    local function put(key, words) if key and words and text[key] then text[key] = kit.wrap(words) else return words and mod.log:warn("a line of TEAM ROCKET found no place") end end
    for _, one in ipairs(ROLES) do
      local class = classes[one.class]
      class.name = "EXECUTIVE"
      class.trainers[one.member].name = one.name
      if one.tint then
        local who = objectAt(maps[one.map], one.x, one.y)
        if who then who.palette = R.PAL[one.tint] end
      end
      if one.seen then
        for _, def in pairs(maps) do
          for _, who in ipairs(def.objects or {}) do
            local t = who.trainer
            if t and t.class == class.index and t.member == one.member then
              put(t.seenText, one.seen) put(t.winText, one.lost) put(firstText(data.gen2Scripts[t.scriptKey]), one.after)
            end
          end
        end
      else
        for _, rows in pairs(data.gen2Scripts) do
          if type(rows) == "table" then
            local before, lost
            for i, row in ipairs(rows) do
              if row.op == "writetext" then before = row.text elseif row.op == "winlosstext" then lost = row.winText end
              if row.op == "loadtrainer" and row.class == class.index and row.member == one.member then
                put(before, one.before) put(lost, one.lost)
                if one.after then put(firstText(rows, i), one.after) end
                break
              end
            end
          end
        end
      end
    end
    local boss = objectAt(maps[WELL.map], WELL.x, WELL.y)
    local t = boss and boss.trainer
    if t then
      put(t.seenText, "PROTON: Who let a child down here?\fI'm PROTON. They call me the coldest man in TEAM ROCKET.\fSLOWPOKETAIL sells for a fortune, and the SLOWPOKE hardly notice. You will notice what I do to people who bother me!")
      put(t.winText, "Hm. Interesting.")
      put(firstText(data.gen2Scripts[t.scriptKey]), "PROTON: TEAM ROCKET broke up three years ago. That's what the papers said, isn't it?"
        .. "\fFour of us never stopped. We've got plans that this hole in the ground isn't even a part of.\fWe'll meet again. I never forget a face. Everybody out!")
      t.class, t.member, boss.palette = R.class("EXECUTIVEM"), wellTeam, R.PAL.GREEN
    else
      mod.log:warn("PROTON found nobody in the SLOWPOKE WELL to replace")
    end
  end

  ----------------------------------------------------------------
  -- ROUTE 47, the cave and YELLOW FOREST
  ----------------------------------------------------------------
  local people = {
    CLIFF_CAVE = {
      trainer { 12, 4, "SPRITE_ROCKET", "left", 3, "GRUNTM", "GRUNT", "RATICATE 26,ZUBAT 26,GOLBAT 27", F.G1,
        "This cave is closed! Says who? Says me!", "Okay, it's open!",
        "Do you know what a PIKACHU sells for in GOLDENROD? Neither do I. They don't tell me anything.", hide = F.NO_ROCKETS, later = LATER },
      trainer { 25, 4, "SPRITE_ROCKET", "down", 4, "GRUNTM", "GRUNT", "KOFFING 27,EKANS 27,ARBOK 28", F.G2,
        "You got past all the others?! What do we pay them for?", "What do they pay me for?",
        "The big customers land by boat, at night. You didn't hear that from me.", hide = F.NO_ROCKETS, later = LATER },
      ball(4, 10, "SUPER_REPEL", F.CAVE1), ball(33, 10, "HARD_STONE", F.CAVE2) },
    ROUTE_47 = {
      trainer { 31, 5, "SPRITE_ROCKET", "right", 4, "GRUNTM", "GRUNT", "GRIMER 26,RATICATE 28", F.G3,
        "Nice view, isn't it? Now turn around and enjoy it on the way back!", "I was enjoying it, too!",
        "YELLOW FOREST belongs to TEAM ROCKET now. So does everything yellow in it.", hide = F.NO_ROCKETS, later = LATER },
      trainer { 19, 5, "SPRITE_ROCKET_GIRL", "right", 4, "GRUNTF", "GRUNT", "ODDISH 26,GLOOM 27,ARBOK 28", F.G4,
        "Did you come to save the cute little PIKACHU? How sweet!", "Not sweet at all!",
        "ARCHER says that it's only business. He never looks into the crates.", hide = F.NO_ROCKETS, later = LATER },
      trainer { 10, 4, "SPRITE_ROCKET", "right", 4, "GRUNTM", "GRUNT", "DROWZEE 27,HAUNTER 28", F.G5,
        "Last stop, kid!", "Next stop: home.",
        "Two of our people wait behind this cave. They talk a lot. Bring some time.", hide = F.NO_ROCKETS, later = LATER },
      trainer { 31, 5, "SPRITE_POKEFAN_M", "right", 3, "HIKER", "DEVON", "GEODUDE 27,ONIX 28,GRAVELER 29", F.HIKER,
        "Rock on the left, sea on the right! What more does a man want?", "A better team, maybe!",
        "I sat in CIANWOOD for days while those crooks blocked the cave. Thanks for clearing it!", hide = F.NO_PEOPLE, later = LATER },
      trainer { 19, 5, "SPRITE_YOUNGSTER", "right", 3, "CAMPER", "GARRET", "SANDSLASH 28,MARILL 28", F.CAMPER,
        "My tent has the best view in JOHTO!", "The wind blew my tent away!",
        "At night you can see the lighthouse of OLIVINE from here.", hide = F.NO_PEOPLE, later = LATER },
      trainer { 10, 4, "SPRITE_LASS", "right", 3, "LASS", "EDDA", "JIGGLYPUFF 27,SNUBBULL 28,PIKACHU 28", F.LASS,
        "I've just been to YELLOW FOREST! Look who came along!", "He's still so little!",
        "PIKACHU in that forest walk right up to you if you stand still.", hide = F.NO_PEOPLE, later = LATER },
      ball(17, 10, "PEARL", F.R47) },
    ROUTE_48 = { ball(21, 14, "FULL_HEAL", F.R48) },
    YELLOW_FOREST = {
      trainer { 18, 28, "SPRITE_LASS", "left", 3, "LASS", "SARA", "PIKACHU 28,CLEFAIRY 28", F.SARAH,
        "Our whole class is here! And I'm the best battler in it!", "Don't tell the class!",
        "We each have to find three kinds of POKéMON. I've found PIKACHU, PIKACHU and PIKACHU.", hide = F.NO_PEOPLE, later = LATER },
      trainer { 22, 18, "SPRITE_LASS", "left", 3, "LASS", "ISOBEL", "BELLOSSOM 29,PIKACHU 28", F.ISABEL,
        "Shh! You'll wake the little ones!", "Now they're all awake!",
        "They sleep in a pile, and every one of them sparks a little.", hide = F.NO_PEOPLE, later = LATER },
      trainer { 30, 22, "SPRITE_TEACHER", "left", 4, "TEACHER", "KATHRIN", "STANTLER 29,FURRET 29,GRANBULL 30", F.KATHRYN,
        "Twenty children, one forest, and I've counted nineteen! You don't look like the one I'm missing.", "Nineteen, twenty... Oh! It was me!",
        "We had to cancel last month's trip, because of those awful people in black.", hide = F.NO_PEOPLE, later = LATER },
      trainer { 17, 6, "SPRITE_LASS", "left", 4, "PICNICKER", "SOFIE", "PICHU 26,PIKACHU 29,FLAAFFY 30", F.SOPHIE,
        "Everybody loves PIKACHU, but have you ever met a PICHU?", "Too much spark!",
        "A PICHU becomes a PIKACHU when it's really happy. Isn't that the best reason to grow up?", hide = F.NO_PEOPLE, later = LATER },
      ball(3, 5, "MIRACLE_SEED", F.SEED), ball(28, 15, "THUNDERSTONE", F.STONE), ball(3, 30, "MAX_ETHER", F.ETHER),
      ball(37, 23, "BIG_MUSHROOM", F.MUSHROOM) },
  }

  -- Two who never give up, and a MEOWTH with opinions.
  local JESSIE = team("GRUNTF", "JESSIE", "EKANS 27,LICKITUNG 28,ARBOK 30", LATER)
  local JAMES = team("GRUNTM", "JAMES", "KOFFING 27,WEEPINBELL 28,WEEZING 30", LATER)
  local JESSIE_LOST, JAMES_LOST = R.words("My hair! You'll pay for that!"), R.words("I knew it would end like this!")
  local function there() return on and occupied() and not get("jessieJames") end
  S.actor { id = "JESSIE", map = "LAIRS_ROUTE_48", x = 13, y = 8, sprite = "ROCKET_GIRL", palette = "PINK", stance = "right", when = there }
  S.actor { id = "JAMES", map = "LAIRS_ROUTE_48", x = 13, y = 9, sprite = "ROCKET", palette = "BLUE", stance = "right", when = there }
  S.actor { id = "MEOWTH", map = "LAIRS_ROUTE_48", x = 12, y = 8, sprite = "MONSTER", palette = "BROWN", stance = "right", when = there }
  S.trigger("LAIRS_ROUTE_48", function(x)
    if x > 17 or not there() then return end
    return S.play(function(vm)
      local jessie, james, cat = S.npc("JESSIE"), S.npc("JAMES"), S.npc("MEOWTH")
      S.meet(james) S.meet(jessie)
      say(vm, "JESSIE: Stop right there! You smell like trouble!\fJAMES: You smell like the sea, actually. It's quite nice."
        .. "\fMEOWTH: Never mind da smell! Dat's da kid! Da one from all da reports!"
        .. "\fJESSIE: A whole forest full of PIKACHU! Do you have any idea how long we've dreamed of this?\fJAMES: We only ever wanted one. Now we can have the whole set!"
        .. "\fJESSIE: And no twerp is going to take it away from us!")
      if not S.duel(vm, JESSIE, JESSIE_LOST) then return "end" end
      S.meet(james)
      say(vm, "JAMES: Oh dear. I suppose that's my turn, then.")
      if not S.duel(vm, JAMES, JAMES_LOST) then return "end" end
      set("jessieJames")
      say(vm, "MEOWTH: I told youse! Didn't I tell youse?\fJESSIE: Why does it always end the same way?\fJAMES: At least we get to travel a lot!")
      S.sfx("Sfx_Fly")
      for i = 0, 40 do
        for _, npc in ipairs({ jessie, james, cat }) do if npc then npc.spriteYOffset = -i * 4 end end
        wait(vm, 1)
      end
      for _, id in ipairs({ "JESSIE", "JAMES", "MEOWTH" }) do S.remove(id) end
      S.sfx("Sfx_Shine")
      say(vm, "A small light twinkles high up in the sky.")
    end)
  end)

  local ARCHER = team("EXECUTIVEM", "ARCHER", "HAUNTER 29 HYPNOSIS NIGHT_SHADE CONFUSE_RAY SHADOW_BALL,"
    .. "RATICATE 30 HYPER_FANG CRUNCH QUICK_ATTACK SCARY_FACE,WEEZING 30 SLUDGE SMOKESCREEN SELFDESTRUCT TACKLE,"
    .. "HOUNDOOM 32 FLAMETHROWER BITE FAINT_ATTACK SMOG", LATER + 2)
  local ARCHER_LOST = R.words("How tiresome.")
  S.actor { id = "ARCHER", map = "LAIRS_ROUTE_48", x = 9, y = 4, sprite = "ROCKET", palette = "BLUE",
    when = function() return on and occupied() end,
    talk = function(vm)
      if towerDone() then
        say(vm, "ARCHER: {PLAYER}. So we do meet again.\fI ended TEAM ROCKET in the RADIO TOWER, and I meant it. Then I came here to tell my people."
          .. "\fNobody had told them, you see. They went on selling PIKACHU, week after week. They were proud of it."
          .. "\fI couldn't say it. I've stood in front of this door ever since.\fPerhaps it takes you to end it. Come!")
      else
        say(vm, "ARCHER: You must be the child who chased PROTON out of the SLOWPOKE WELL.\fMy name is ARCHER. Behind me lies YELLOW FOREST, and every PIKACHU in it is already sold."
          .. "\fA team needs money before it can do great things. Nothing personal.\fStep aside, or be moved aside!")
      end
      if not S.duel(vm, ARCHER, ARCHER_LOST) then return "end" end
      if towerDone() then
        say(vm, "ARCHER: Then it's done. I'll send them home myself, and this time I'll say it out loud."
          .. "\fGIOVANNI taught us to take. Nobody taught us how to stop.\fThe PIKACHU are yours to open the crates for. Farewell, {PLAYER}.")
      else
        say(vm, "ARCHER: ...Keep your forest. It was only small change.\fWe have something much bigger in the making, and you're far too late to stop it."
          .. "\fListen to the radio, {PLAYER}. You'll hear from us.")
      end
      S.dark(vm)
      kit.setFlag(F.CLEARED, true)
      S.remove("ARCHER")
      S.remove("JESSIE") S.remove("JAMES") S.remove("MEOWTH")
      R.recast()
      S.light(vm)
      say(vm, "The door behind ARCHER is open.")
    end }

  -- In the gatehouse sits an OFFICER who isn't one.
  local PETREL = team("EXECUTIVEM", "PETREL", "ZUBAT 28,RATICATE 29,KOFFING 29,WEEZING 31", LATER + 2)
  local PETREL_LOST = R.words("And the hat suited me so well!")
  local function guarded() return on and cleared() and not get("petrelGate") end
  S.actor { id = "FALSE_OFFICER", map = "LAIRS_YELLOW_GATE", x = 3, y = 4, sprite = "OFFICER", palette = "BLUE", stance = "right", when = guarded }
  S.trigger("LAIRS_YELLOW_GATE", function(x, y)
    if y > 5 or not guarded() then return end
    return S.play(function(vm)
      local man = S.npc("FALSE_OFFICER")
      S.meet(man)
      say(vm, "OFFICER: Halt! Well done out there, citizen. The law thanks you.\fEntrance to the forest is 5000. The crates in the back are, uh, evidence. Don't open the evidence."
        .. "\fEvidence: Pika?")
      wait(vm, 20)
      say(vm, "OFFICER: ...Oh, for crying out loud.")
      S.sfx("Sfx_BallPoof")
      S.flash(vm, 1)
      S.remove("FALSE_OFFICER")
      man = S.put("PETREL", "SPRITE_ROCKET", "PINK", 3, 4, "right")
      S.meet(man)
      say(vm, "PETREL: PETREL, master of disguise! I had the uniform, the hat, even the little whistle!"
        .. (towerDone() and "\fARCHER may hang his head. I say the show goes on! One last performance!"
          or "\fARCHER leaves, and I'm left with the crates. Typical! Then I'll settle this myself!"))
      if not S.duel(vm, PETREL, PETREL_LOST) then return "end" end
      set("petrelGate")
      say(vm, "PETREL: Fine! Take them! They bite, they spark, and they eat all day long!"
        .. (towerDone() and "\fI'm done with crime. I'll try the theater in GOLDENROD. You'll read about me!"
          or "\fNext time you won't know me. Nobody ever does. It could be anyone, even your own DIRECTOR!"))
      S.dark(vm)
      S.remove("PETREL")
      S.cry("PIKACHU")
      wait(vm, 50)
      S.cry("PIKACHU")
      wait(vm, 50)
      R.recast()
      S.refresh()
      S.light(vm)
      say(vm, "You opened the crates. One PIKACHU after another ran back into the forest!")
    end)
  end)
  local function free() return not on or cleared() and get("petrelGate") end
  S.actor { id = "GATE_OFFICER", map = "LAIRS_YELLOW_GATE", x = 3, y = 4, sprite = "OFFICER", palette = "BLUE", stance = "right",
    when = free, talk = function(vm)
      say(vm, "Welcome to YELLOW FOREST! No fee, no crates. And yes, I'm a real one.\fIt's a maze in there, but the PIKACHU will keep you company.") end }
  S.actor { id = "GATE_NURSE", map = "LAIRS_YELLOW_GATE", x = 7, y = 4, sprite = "NURSE", palette = "RED", stance = "left",
    when = free, talk = function(vm)
      say(vm, "I look after the PIKACHU that came back from the crates.\fYour POKéMON did so much for them. Let me have a look at yours, too!")
      S.dark(vm)
      world():healParty()
      S.sfx("Sfx_FullHeal")
      wait(vm, 60)
      S.light(vm)
      say(vm, "There! All of them are well again. Come by whenever you like.")
    end }
  for i, at in ipairs({ { 20, 28 }, { 24, 23 }, { 12, 6 }, { 6, 21 } }) do
    S.actor { id = "PIKACHU" .. i, map = "LAIRS_YELLOW_FOREST", x = at[1], y = at[2], sprite = "FAIRY", palette = "BROWN", stance = "wander",
      when = free, talk = function(vm, npc)
        S.cry("PIKACHU") S.hop(vm, npc, 2)
        say(vm, "PIKACHU: Pika! Pikachu!")
      end }
  end

  -- A father on his travels, and a girl with a straw hat.
  local WALKER = team("BIRD_KEEPER", "WALKER", "NOCTOWL 30,PIDGEOT 31,AERODACTYL 31,SKARMORY 33", LATER)
  local WALKER_LOST = R.words("Down from the sky, all of them!")
  S.actor { id = "WALKER", map = "LAIRS_YELLOW_FOREST", x = 10, y = 3, sprite = "GENTLEMAN", palette = "BLUE",
    when = function() return free() and not get("walker") end,
    talk = function(vm)
      say(vm, "WALKER: Hello, young friend. They call me WALKER. The GYM of VIOLET CITY was mine, until I left it to my son FALKNER."
        .. "\fHe wrote to me about you. He can't stand losing, so it was a long letter.\fI've no BADGE to give away anymore. But I'd like to see what he saw.")
      if not S.duel(vm, WALKER, WALKER_LOST) then return "end" end
      say(vm, "WALKER: Now I understand every page of that letter. This is for you.")
      if not S.give(vm, "SHARP_BEAK") then return say(vm, "WALKER: Make some room, and I'll wait here.") end
      set("walker")
      say(vm, "WALKER: Birds don't fly because they must. They fly because they want to.\fIf you see FALKNER, tell him that his father is proud. He won't believe it from me. Farewell!")
      S.sfx("Sfx_Fly")
      S.dark(vm)
      S.remove("WALKER")
      S.light(vm)
    end }
  local YELLOW = team("YELLOW", "YELLOW", "RATICATE 32,BUTTERFREE 31,DODRIO 33,GRAVELER 32,OMASTAR 32,PIKACHU 35", LATER)
  local YELLOW_LOST = R.words("Ahaha! That was fun!")
  S.actor { id = "YELLOW", map = "LAIRS_YELLOW_FOREST", x = 33, y = 3, sprite = "YELLOW", palette = "BROWN", when = free,
    talk = function(vm)
      if not get("yellow") then
        say(vm, "YELLOW: Oh, hello! I'm YELLOW. I come from VIRIDIAN, over in KANTO.\fThis forest feels like the one at home. I caught my very first POKéMON there. A trainer in a red cap helped me."
          .. "\fHe said: if you're good to them, they'll be your friends forever.\fYours look at you the way mine look at me. Would they like to play?")
      elseif not ask(vm, "YELLOW: You came back! Would you like to play again?") then
        return say(vm, "YELLOW: Then let's just sit here for a while.")
      end
      if not S.duel(vm, YELLOW, YELLOW_LOST) then return "end" end
      if get("yellow") then return say(vm, "YELLOW: They're getting along so well!") end
      say(vm, "YELLOW: Your friends had fun, too. I can tell! Here, this is from PIKACHU and me.")
      if not S.give(vm, "LIGHT_BALL") then return end
      set("yellow")
      say(vm, "YELLOW: It makes a PIKACHU much, much stronger. But they're strong because they like you. The ball only helps.")
    end }

  for id, objects in pairs(people) do
    local def = mod.content.maps:get("LAIRS_" .. id)
    for i, object in ipairs(objects) do object.index = i end
    mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
    assert(def, id)
  end

  local function sync()
    local events = world() and world().events or mod.game.world.events
    local rockets = on and not events:get(F.CLEARED)
    kit.setFlag(F.NO_ROCKETS, not rockets)
    kit.setFlag(F.NO_PEOPLE, rockets)
  end
  return { build = build, sync = sync }
end
