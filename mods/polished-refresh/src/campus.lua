-- CELADON UNIVERSITY, which Polished Crystal has and Silver does not. It is
-- behind the door of the house left of CELADON GYM. Which rooms there are and
-- who is found in them follows Polished Crystal; the rooms themselves, the
-- teams and every word are our own.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, get, set, sfx = S.say, S.ask, S.get, S.set, S.sfx
  local trainer, person, talk = R.trainer, R.person, R.talk
  local world = S.world
  local function always() return true end

  -- Event flags 2220 to 2249. Never renumber these.
  local F = {}
  for i, name in ipairs({ "COREY", "RAYMOND", "NEESHA", "FERGUS" }) do F[name] = 2219 + i end
  kit.CAMPUS_FLAGS = F
  local FOUR = { F.COREY, F.RAYMOND, F.NEESHA, F.FERGUS }
  local function beaten()
    local n = 0
    for _, flag in ipairs(FOUR) do if kit.eventSet(flag) then n = n + 1 end end
    return n
  end
  kit.campusFour = beaten

  local function act(name) return R.script({ { op = "faceplayer" }, R.act(name) }) end
  -- Somebody who hands over one thing, once.
  local function gift(name, item, first, later)
    R.acts[name] = function(vm)
      if get(name) then return say(vm, later) end
      say(vm, first)
      if S.give(vm, item) then set(name) end
    end
    return act(name)
  end

  local PLACES = {}
  ----------------------------------------------------------------
  -- The two halls
  ----------------------------------------------------------------
  PLACES.UNI_1F = {
    person(16, 15, "SPRITE_RECEPTIONIST", "down", "GREEN", talk("Welcome to CELADON UNIVERSITY. Visitors may walk in anywhere, as long as they do not answer for the students."
      .. "\fClassrooms are up the hall, the LIBRARY and the stairs are on the right, the LOUNGE is on the left. The PRINCIPAL sits at the far end.")),
    person(6, 6, "SPRITE_SUPER_NERD", "right", "BLUE", talk("I am waiting for CLASSROOM 1 to empty.\fThe man who teaches there sings. Nobody told him that he teaches.")),
    person(10, 9, "SPRITE_LASS", "down", "RED", talk("Four students here have never lost to a visitor. We call them the FOUR.\fOne eats, one swims, one sits in the LOUNGE, one never leaves CLASSROOM 4.")),
    person(22, 6, "SPRITE_COOLTRAINER_M", "down", "RED", talk("Type charts, held items, the right move at the right time.\fYou can learn all of it from a book. Then somebody's RATTATA bites you anyway.")),
    person(14, 10, "SPRITE_YOUNGSTER", "left", "BLUE", talk("I came with my big sister for the open day. That was in spring.\fI think she forgot me. The food is good though.")),
    person(8, 15, "SPRITE_POKEFAN_M", "right", "BROWN", talk("My daughter studies here. I carry her books and I am not allowed to say hello in the hall.")),
    person(23, 14, "SPRITE_COOLTRAINER_F", "down", "GREEN", talk("The LIBRARY has a book on every POKéMON there is. All 251.\fSomebody keeps writing more numbers in the margin. We rub them out.")),
  }
  PLACES.UNI_2F = {
    person(2, 3, "SPRITE_COOLTRAINER_F", "right", "BLUE", gift("uniWater", "FRESH_WATER",
      "The HYPER TEST makes my mouth dry. I bring a crate of water every time.\fYou look thirsty too. Take one.",
      "Three more questions and I would have passed. I always say that.")),
    person(5, 3, "SPRITE_COOLTRAINER_M", "left", "RED", talk("PROF. WESTWOOD wrote half of what the POKéDEX says. Ask him anything.\fDo not ask him about SLOWBRO. We lost a whole afternoon.")),
    person(17, 2, "SPRITE_YOUNGSTER", "down", "BLUE", talk("The POOL is through that door. Bring nothing made of paper.")),
    person(4, 10, "SPRITE_BUG_CATCHER", "down", "GREEN", talk("PROF. WILLOW has students all over the world who send him POKéMON.\fHe says thank you and sends back a sweet. I want that job.")),
    person(14, 10, "SPRITE_LASS", "up", "RED", talk("I felt faint in the lecture, so the nurse let me lie down for an hour.\fI feel faint quite often now.")),
    person(21, 11, "SPRITE_YOUNGSTER", "left", "GREEN", talk("The stairs go down to the hall. I tell everybody. Nobody asked me to.")),
  }

  ----------------------------------------------------------------
  -- The four classrooms. A strange man holds the first.
  ----------------------------------------------------------------
  local odd = S.team("IMAKUNI", "IMAKUNI", "PSYDUCK 45,SLOWPOKE 45,FARFETCH_D 45,MR__MIME 46")
  local oddLost = kit.words("La la la... oh. That was the last verse.")
  S.actor { id = "UNI_IMAKUNI", map = "LAIRS_UNI_CLASS_1", x = 6, y = 7, sprite = "ROCKER", palette = "RED", stance = "left",
    when = always, talk = function(vm)
      if get("imakuniGift") then return say(vm, "IMAKUNI: You again! I have written a song about losing to you. It has forty verses.") end
      if not get("imakuniBeaten") then
        say(vm, "IMAKUNI: Who am I? What am I? Why is this room full of desks?\fI came in to dance and they all sat down and took notes.")
        if not ask(vm, "IMAKUNI: You look confused. I like that in a person. Battle me?") then
          return say(vm, "IMAKUNI: No? Then I will go on with the lesson. La la la...")
        end
        if not S.duel(vm, odd, oddLost) then return "end" end
        set("imakuniBeaten")
      end
      say(vm, "IMAKUNI: Wonderful! My head has stopped spinning for the first time in years.\fTake this. I eat them when I no longer know which way is up.")
      if S.give(vm, "BITTER_BERRY") then set("imakuniGift") end
    end }
  PLACES.UNI_CLASS_1 = {
    person(2, 5, "SPRITE_LASS", "up", "GREEN", talk("He sang for an hour about a PSYDUCK with a headache.\fI wrote all of it down. It may be in the exam.")),
    person(5, 5, "SPRITE_SUPER_NERD", "up", "BLUE", talk("Is he the teacher? Nobody else came, so we stayed.")),
    person(4, 9, "SPRITE_YOUNGSTER", "up", "RED", talk("I think this is ART. It says MATHS on my timetable.")),
  }
  PLACES.UNI_CLASS_2 = {
    person(3, 1, "SPRITE_TEACHER", "down", "BLUE", talk("Today: why ICE is weak to so much and still worth training.\fSit anywhere. Not there. That is the cold seat.")),
    person(4, 5, "SPRITE_YOUNGSTER", "up", "RED", talk("FIRE, FIGHTING, ROCK and STEEL all beat ICE. I wrote it on my hand.")),
    person(2, 7, "SPRITE_TWIN", "up", "PURPLE", talk("My big brother studies here. I am only here because nobody was home.")),
    person(5, 7, "SPRITE_LASS", "up", "GREEN", talk("An ICE POKéMON with a WATER move covers three of its four weaknesses. See? I listen.")),
    person(3, 9, "SPRITE_COOLTRAINER_M", "up", "RED", talk("I sit at the back so I can leave first. It has never once worked.")),
  }
  PLACES.UNI_CLASS_3 = {
    person(3, 1, "SPRITE_TEACHER", "down", "GREEN", talk("Speed decides who moves first. Paralysis cuts it to a quarter.\fThat is the whole lesson. The rest of the hour is questions.")),
    person(4, 5, "SPRITE_TWIN", "up", "RED", talk("QUICK ATTACK goes first even if you are slow. That is my question and my answer.")),
    person(3, 7, "SPRITE_LASS", "right", "BLUE", talk("He is copying my notes. I am copying his. Neither of us wrote anything.")),
    person(4, 7, "SPRITE_SUPER_NERD", "left", "BROWN", talk("Shh. I am pretending to copy her notes.")),
  }
  PLACES.UNI_CLASS_4 = {
    person(3, 1, "SPRITE_TEACHER", "down", "RED", talk("A burn halves ATTACK. So you burn the strong one, not the clever one.\fRAYMOND, stop staring at the visitors.")),
    trainer { 6, 3, "SPRITE_COOLTRAINER_M", "left", 3, "COOLTRAINERM", "RAYMOND", "ELECTABUZZ 50,RHYDON 50,SCIZOR 52", F.RAYMOND,
      "A visitor in the front row? Then you are today's practical.", "Marked down!",
      "I am one of the FOUR. The others are easy to find: follow the smell of food, the sound of water and the snoring." },
    person(2, 5, "SPRITE_BUG_CATCHER", "up", "GREEN", talk("I only know BUG POKéMON. There is no class for that. I checked every door.")),
    person(3, 7, "SPRITE_FISHER", "up", "BLUE", talk("I am sixty-one. I always wanted to know why my GYARADOS is afraid of PIKACHU.")),
    person(5, 7, "SPRITE_LASS", "up", "PURPLE", talk("The cold seat is in CLASSROOM 2. The warm seat is here. I found it first.")),
    person(4, 9, "SPRITE_YOUNGSTER", "up", "BLUE", gift("uniSpecial", "X_SPECIAL",
      "My father sends me a box of these every week instead of a letter.\fTake one. Take the letter too if you find it.",
      "Still no letter. Another box, though.")),
  }

  ----------------------------------------------------------------
  -- LOUNGE, LIBRARY and the PRINCIPAL
  ----------------------------------------------------------------
  PLACES.UNI_LOUNGE = {
    trainer { 6, 6, "SPRITE_COOLTRAINER_F", "left", 3, "COOLTRAINERF", "NEESHA", "NINETALES 50,VAPOREON 50,GENGAR 52", F.NEESHA,
      "You woke me. That costs a battle.", "Now I am awake for good.",
      "I am one of the FOUR. I study best asleep. My marks agree with me." },
    person(3, 1, "SPRITE_LASS", "down", "RED", talk("NEESHA sleeps on that chair between lessons. And in them, I think.")),
    person(1, 3, "SPRITE_YOUNGSTER", "right", "BLUE", gift("uniElixer", "ELIXER",
      "I bought this for the exam and then the exam was written. On paper!\fYou have it. My POKéMON are fine. I am the tired one.",
      "Next term I will read the timetable properly.")),
    person(1, 6, "SPRITE_SUPER_NERD", "right", "BROWN", talk("These tables are the best place in CELADON to trade rumours.\fHere is one: a tower by the sea west of OLIVINE takes on all comers. Seven battles in a row.")),
    person(0, 9, "SPRITE_POKEFAN_F", "right", "GREEN", talk("And here is another: in VERMILION you can battle with POKéMON that are not even yours. They lend them out like books.")),
  }
  PLACES.UNI_LIBRARY_1F = {
    person(4, 5, "SPRITE_LASS", "left", "GREEN", talk("Shelf one: KANTO. Shelf two: JOHTO. Shelf three is somebody's lunch.")),
    person(1, 8, "SPRITE_GENTLEMAN", "right", "BROWN", talk("I have read at this table since before the GYM next door had a roof.")),
    person(11, 4, "SPRITE_COOLTRAINER_M", "down", "PURPLE", gift("uniClaw", "QUICK_CLAW",
      "I read that the first move wins one battle in five. So I bought two of these.\fThen I read the page again. It said one battle in fifty. Take the spare.",
      "Always read the page twice.")),
    person(7, 10, "SPRITE_TEACHER", "left", "BLUE", talk("Quiet, please. And no POKéMON on the tables. The last SNORLAX is still here somewhere.")),
    person(12, 9, "SPRITE_GAMEBOY_KID", "up", "BLUE", talk("I am reading. It is a book about a game. That counts.")),
  }
  PLACES.UNI_LIBRARY_2F = {
    person(10, 2, "SPRITE_LASS", "down", "RED", talk("Upstairs are the old books. Some are so old that MEW is in them as a rumour.")),
    person(12, 8, "SPRITE_TWIN", "left", "BLUE", talk("I am looking for a book with pictures. There are none. I have looked for two days.")),
    person(8, 5, "SPRITE_SUPER_NERD", "left", "BROWN", talk("This desk has a note carved in it: THE THIRD LEGENDARY BIRD SLEEPS IN A VOLCANO.\fSomebody carved under it: WHICH ONE?")),
    person(3, 6, "SPRITE_COOLTRAINER_F", "up", "GREEN", talk("A book up here says that an EGG once came out of nothing, on a stage in the snow.\fThe next page is torn out. Of course it is.")),
    person(13, 10, "SPRITE_YOUNGSTER", "left", "RED", talk("I hide here from the swimming teacher.")),
  }
  -- 1.7.1 moved the library's shelves. Whoever saved in the 1.7.0 library and
  -- now stands in a shelf, a table or a reader is put beside the way in.
  for map, cell in pairs({ LAIRS_UNI_LIBRARY_1F = { 4, 10, "up" }, LAIRS_UNI_LIBRARY_2F = { 10, 1, "down" } }) do
    S.trigger(map, function(x, y)
      local w = world()
      local stuck = w.map:cellCollision(x, y) ~= 0
      for _, warp in ipairs(w.map.def.warps or {}) do if warp.x == x and warp.y == y then stuck = false end end
      for _, object in ipairs(w.map.def.objects or {}) do if object.x == x and object.y == y then stuck = true end end
      if not stuck then return end
      return S.play(function(vm)
        S.dark(vm)
        kit.warp(map, cell[1], cell[2], cell[3])
        S.wait(vm, 20)
        S.light(vm)
        say(vm, "The library has moved its shelves.")
      end)
    end)
  end

  R.acts.uniPrincipal = function(vm)
    if not get("uniCandy") then
      say(vm, "PRINCIPAL: A visitor! Sit. No, do not sit, there is only my chair.\fThis university teaches one thing: to think before the battle and not after it. Here, something sweet for the walk round.")
      if S.give(vm, "RARE_CANDY") then set("uniCandy") end
      return
    end
    local n = beaten()
    if n < 4 then
      set("heardFour")
      return say(vm, "PRINCIPAL: Four of my students have never lost to a visitor. I am proud of that and a little tired of it."
        .. "\fBeat all four and I will have something for you. You have beaten " .. n .. ".")
    end
    if get("uniPrize") then return say(vm, "PRINCIPAL: The FOUR study harder since you came. Come back in a term and do it again.") end
    say(vm, "PRINCIPAL: All four! They will be unbearable now. They will say they let you win.\fThis has lain in my drawer for thirty years. A POKéMON that holds it is hard to hit. I never found out why. Perhaps you will.")
    if S.give(vm, "BRIGHTPOWDER") then set("uniPrize") end
  end
  PLACES.UNI_PRINCIPAL = { person(2, 2, "SPRITE_GENTLEMAN", "down", "BROWN", act("uniPrincipal")) }

  ----------------------------------------------------------------
  -- Upstairs: CAFETERIA, HYPER TEST, POOL, two offices and the nurse
  ----------------------------------------------------------------
  R.acts.uniBaker = function(vm)
    if get("uniLeftovers") then return say(vm, "Soup is at twelve. Bread is when it is ready. Do not ask about the pudding.") end
    if not ask(vm, "I cook for four hundred and there is always some left over.\fA POKéMON that holds my LEFTOVERS gets a little stronger every turn. One box, ¥9800. Want it?") then
      return say(vm, "Then SNORLAX gets it. SNORLAX always gets it.")
    end
    local w = world()
    local have = w:money(0) or 0
    if have < 9800 then return say(vm, "That is not ¥9800. I can count. I count four hundred plates a day.") end
    if not S.give(vm, "LEFTOVERS") then return end
    w:setMoney(0, have - 9800)
    sfx("Sfx_Transaction")
    set("uniLeftovers")
  end
  PLACES.UNI_CAFETERIA = {
    trainer { 11, 3, "SPRITE_COOLTRAINER_M", "down", 2, "COOLTRAINERM", "COREY", "ARCANINE 50,EXEGGUTOR 50,STARMIE 52", F.COREY,
      "Between second and third helping I take on a visitor.", "I should have had the third helping first.",
      "I am one of the FOUR. I think best with my mouth full. Ask the cook." },
    person(4, 2, "SPRITE_COOLTRAINER_F", "right", "RED", talk("COREY has had lunch since eleven. It is the same lunch.")),
    person(10, 2, "SPRITE_BEAUTY", "left", "GREEN", talk("I teach here. In this room I am only somebody who wants soup.")),
    person(0, 6, "SPRITE_YOUNGSTER", "right", "GREEN", gift("uniLemonade", "LEMONADE",
      "They gave me two by mistake and I am too honest to drink both.\fYou drink the other. Then it was not a mistake.",
      "Honest and thirsty. That is me.")),
    person(8, 6, "SPRITE_LASS", "right", "BLUE", talk("Bring a tray back and the cook smiles. Nobody has seen it twice.")),
    person(0, 4, "SPRITE_POKEFAN_F", "right", "RED", act("uniBaker")),
  }
  -- Five statements, yes or no. All five right earns a MAGIKARP that knows DRAGON RAGE.
  local QUIZ = {
    { "A WATER STONE turns EEVEE into VAPOREON.", true },
    { "MAGIKARP becomes GYARADOS at level 15.", false },
    { "A GROUND move cannot touch a FLYING POKéMON.", true },
    { "The GYM LEADER of this city trains POISON POKéMON.", false },
    { "A sleeping POKéMON is easier to catch than one that is awake.", true },
  }
  kit.QUIZ = QUIZ
  local function karp()
    local data, save = mod.game.data, mod.game.save
    if #save.party >= 6 then return false end
    local mon = world():givePoke(data.pokemon.MAGIKARP.index, 10, 0)
    if not mon then return false end
    mon.moves = {}
    for i, id in ipairs({ "SPLASH", "DRAGON_RAGE" }) do mon.moves[i] = { id = id, pp = data.moves[id].pp, maxPp = data.moves[id].pp } end
    return true
  end
  R.acts.uniTest = function(vm)
    if not get("heardTest") then
      set("heardTest")
      say(vm, "WESTWOOD: Ah. I am WESTWOOD V. My family has got the POKéDEX wrong for five generations, and I mean to be the first to get it right."
        .. "\fThis is my HYPER TEST. Five statements. You say yes or no. Nobody has to wait a day to try again. My father did that and nobody came back.")
    end
    if get("uniKarp") then return say(vm, "WESTWOOD: You passed, and my MAGIKARP went with you. I am breeding another. It only knows SPLASH so far. I am being patient.") end
    if get("testPassed") then
      if karp() then
        set("uniKarp")
        sfx("Sfx_CaughtMon")
        return say(vm, "WESTWOOD: There. Be kind to it. It breathes fire, in a small way.")
      end
      return say(vm, "WESTWOOD: Your prize is still in its bowl. Make room in your party and come back.")
    end
    if not ask(vm, "WESTWOOD: Will you take the HYPER TEST?") then return say(vm, "WESTWOOD: Wise. Revise first. I never did.") end
    local right = 0
    for i, one in ipairs(QUIZ) do
      if ask(vm, "Statement " .. i .. ".\f" .. one[1] .. "\fIs that so?") == one[2] then right = right + 1 end
    end
    if right < #QUIZ then
      sfx("Sfx_Wrong")
      return say(vm, "WESTWOOD: " .. right .. " out of " .. #QUIZ .. ". That is how the POKéDEX was written, too.\fTry again whenever you like.")
    end
    set("testPassed")
    sfx("Sfx_Item")
    say(vm, "WESTWOOD: Five out of five! Then you shall have what no book believes in: a MAGIKARP that knows DRAGON RAGE."
      .. "\fIt took me eleven years to teach it. Do not ask how.")
    if karp() then
      set("uniKarp")
      sfx("Sfx_CaughtMon")
      return say(vm, "WESTWOOD: There. Be kind to it. It breathes fire, in a small way.")
    end
    say(vm, "WESTWOOD: Oh. Your party is full. It will wait in its bowl. Come back with a free place.")
  end
  PLACES.UNI_TEST = {
    person(4, 2, "SPRITE_SCIENTIST", "down", "BROWN", act("uniTest")),
    person(5, 7, "SPRITE_SCIENTIST", "left", "BLUE", talk("I mark the tests. There are only two marks: passed, and the POKéDEX.")),
    person(2, 6, "SPRITE_TWIN", "down", "RED", talk("I said yes to everything.")),
    person(2, 8, "SPRITE_TWIN", "up", "RED", talk("I said no to everything. We both failed. Different questions, though.")),
  }
  PLACES.UNI_POOL = {
    trainer { 4, 3, "SPRITE_SWIMMER_GUY", "down", 1, "SWIMMERM", "FERGUS", "GOLDUCK 50,LAPRAS 50,KINGDRA 52", F.FERGUS,
      "You walked all the way round to me? Then you get a battle and wet shoes.", "Glub.",
      "I am one of the FOUR. I do my reading under water. The books do not last, but I remember them." },
    person(9, 5, "SPRITE_LASS", "left", "GREEN", talk("FERGUS has been in there since breakfast. His fingers look like SHUCKLE.")),
    person(0, 8, "SPRITE_POKEFAN_F", "right", "BLUE", talk("No running, no SURF, no WHIRLPOOL. I had to add that last one in spring.")),
  }
  PLACES.UNI_WESTWOOD = {
    person(4, 3, "SPRITE_TWIN", "left", "RED", gift("uniBar", "RAGECANDYBAR",
      "Grandpa WESTWOOD is in the test room. I am guarding his sweets.\fYou may have one if you do not tell. Two if you do. No, wait.",
      "I counted again. There is one missing. It was you!")),
  }
  PLACES.UNI_WILLOW = {
    person(1, 2, "SPRITE_SCIENTIST", "down", "BLUE", talk("WILLOW: Hello! I study where POKéMON live, all over the world, and I do it from this chair."
      .. "\fTrainers send me what they catch too many of. I send a sweet back. It is the fairest trade in science.")),
    person(4, 3, "SPRITE_SCIENTIST", "left", "RED", talk("I open the professor's post. Today: forty PIDGEY and a postcard.")),
  }
  R.acts.uniNurse = function(vm)
    if not ask(vm, "You look worn out, and so do your POKéMON. Shall I see to them?") then
      return say(vm, "Then sit a while. That is medicine too.")
    end
    S.dark(vm)
    world():healParty()
    sfx("Sfx_FullHeal")
    S.wait(vm, 40)
    S.light(vm)
    say(vm, "There. All of them are fit again. No running in the hall.")
  end
  PLACES.UNI_NURSE = { person(4, 2, "SPRITE_NURSE", "down", "RED", act("uniNurse")) }

  for id, objects in pairs(PLACES) do
    for i, object in ipairs(objects) do object.index = i end
    mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
  end

  -- Things to read: { place, x, y, words }.
  local SIGNS = {}
  for _, one in ipairs({
    { "UNI_1F", 14, 0, "PRINCIPAL'S OFFICE\fKnock first. Then wait. Then knock again." },
    { "UNI_1F", 2, 4, "CLASSROOM 1" }, { "UNI_1F", 8, 4, "CLASSROOM 2" }, { "UNI_1F", 20, 4, "CLASSROOM 3" },
    { "UNI_1F", 26, 4, "CLASSROOM 4" }, { "UNI_1F", 2, 12, "STUDENT LOUNGE" }, { "UNI_1F", 20, 12, "LIBRARY\fSilence." },
    { "UNI_1F", 26, 13, "A shelf of cups. CELADON UNIVERSITY has won the QUIZ BOWL nine times and lost it once, to a SLOWPOKE." },
    { "UNI_1F", 27, 13, "A shelf of cups. CELADON UNIVERSITY has won the QUIZ BOWL nine times and lost it once, to a SLOWPOKE." },
    { "UNI_2F", 6, 0, "CAFETERIA" }, { "UNI_2F", 12, 0, "HYPER TEST ROOM\fPROF. WESTWOOD V" }, { "UNI_2F", 20, 0, "POOL" },
    { "UNI_2F", 2, 8, "PROF. WILLOW" }, { "UNI_2F", 6, 8, "NURSE" }, { "UNI_2F", 18, 8, "PROF. WESTWOOD V\fIf I am out, I am in the test room." },
    { "UNI_CLASS_1", 4, 0, "The board is covered in notes of music. Under them: WHO AM I? Nobody has answered." },
    { "UNI_CLASS_2", 4, 0, "ICE is weak to FIRE, FIGHTING, ROCK and STEEL.\fICE resists only ICE.\fHomework: love it anyway." },
    { "UNI_CLASS_3", 4, 0, "Who is faster moves first.\fParalysis: a quarter of the SPEED.\fQUICK ATTACK does not care." },
    { "UNI_CLASS_4", 4, 0, "A burn halves ATTACK and hurts every turn.\fPoison only hurts.\fSleep does neither and wins more battles than both." },
    { "UNI_LIBRARY_1F", 6, 3, "POKéMON OF KANTO, in 151 small books. Number 151 is a blank book with a ribbon in it." },
    { "UNI_LIBRARY_1F", 8, 3, "POKéMON OF JOHTO, numbers 152 to 251. The last one has leaves pressed between its pages." },
    { "UNI_LIBRARY_1F", 7, 7, "TIMETABLES OF THE MAGNET TRAIN, bound in leather. Every train in it is on time." },
    { "UNI_LIBRARY_1F", 12, 7, "A HISTORY OF THE BATTLE TOWER. Chapter one: Seven in a row. Chapter two: Then seven more." },
    { "UNI_LIBRARY_2F", 1, 5, "TALES FROM THE ORANGE ISLANDS. Somebody has drawn three birds on the cover, and a fourth, bigger, under the sea." },
    { "UNI_LIBRARY_2F", 13, 5, "ON FOSSILS. A note falls out: Ask at the museum in PEWTER or at the RUINS OF ALPH." },
    { "UNI_LIBRARY_2F", 4, 9, "THE RENTAL QUESTION: can a trainer win with POKéMON met five minutes ago? VERMILION says yes." },
    { "UNI_TEST", 2, 1, "A bowl. In it a MAGIKARP breathes a small blue flame at you, then looks embarrassed." },
    { "UNI_WESTWOOD", 4, 1, "Five shelves of POKéDEX drafts. Each WESTWOOD crossed out the one before." },
    { "UNI_WILLOW", 2, 1, "Boxes of letters from trainers. Most begin: I caught too many." },
  }) do SIGNS[#SIGNS + 1] = { "LAIRS_" .. one[1], R.sign(one[2], one[3], one[4]) } end
  kit.CAMPUS_SIGNS = SIGNS

  local function build(data)
    local maps = data.gen2Maps
    for _, one in ipairs(SIGNS) do
      local def, known = maps[one[1]], false
      for _, b in ipairs(def.bgEvents) do known = known or b == one[2] end
      if not known then def.bgEvents[#def.bgEvents + 1] = one[2] end
    end
  end
  return { build = build }
end
