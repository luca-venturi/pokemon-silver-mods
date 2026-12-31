-- LYRA lives next door in NEW BARK TOWN and helps PROF. ELM. She sets out on the
-- same morning as you, turns up along the way, and in the end goes for the
-- BADGES herself. Losing a battle against her costs nothing.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, sfx, wait, walk, get, set = S.say, S.sfx, S.wait, S.walk, S.get, S.set
  local world, badge, champion = S.world, kit.badge, kit.champion
  local function flag(name) return kit.flag(world(), name) end
  local function team(class, list) return { R.class(class), R.team(class, "LYRA", list) } end

  ----------------------------------------------------------------
  -- Her POKéMON: the one that you and the thief leave behind
  ----------------------------------------------------------------
  local LINES = {
    CHIKORITA = { ball = 8, event = "EVENT_CHIKORITA_POKEBALL_IN_ELMS_LAB", name = "CLOVER", "CHIKORITA", "BAYLEEF", "MEGANIUM" },
    CYNDAQUIL = { ball = 6, event = "EVENT_CYNDAQUIL_POKEBALL_IN_ELMS_LAB", name = "EMBER", "CYNDAQUIL", "QUILAVA", "TYPHLOSION" },
    TOTODILE = { ball = 7, event = "EVENT_TOTODILE_POKEBALL_IN_ELMS_LAB", name = "SPLASH", "TOTODILE", "CROCONAW", "FERALIGATR" },
  }
  -- You took -> what is left once the thief has been there.
  local LEFT = { CYNDAQUIL = "CHIKORITA", CHIKORITA = "TOTODILE", TOTODILE = "CYNDAQUIL" }
  local function hers()
    for yours, left in pairs(LEFT) do if flag("EVENT_GOT_" .. yours .. "_FROM_ELM") then return left end end
    return "CHIKORITA"
  end

  local OTHER = { CHIKORITA = { "MARILL", "AZUMARILL", "ARCANINE" }, CYNDAQUIL = { "SUNKERN", "SUNFLORA", "AZUMARILL" },
    TOTODILE = { "GROWLITHE", "GROWLITHE", "SUNFLORA" } }
  local BEST = {
    CHIKORITA = "MEGANIUM 72 RAZOR_LEAF BODY_SLAM SYNTHESIS LIGHT_SCREEN",
    CYNDAQUIL = "TYPHLOSION 72 FLAMETHROWER EARTHQUAKE THUNDERPUNCH SWIFT",
    TOTODILE = "FERALIGATR 72 SURF CRUNCH ICE_PUNCH SLASH" }
  local FRIEND = {
    CHIKORITA = "ARCANINE 70 FLAMETHROWER EXTREMESPEED CRUNCH IRON_TAIL",
    CYNDAQUIL = "SUNFLORA 70 GIGA_DRAIN SUNNY_DAY SOLARBEAM SLUDGE_BOMB",
    TOTODILE = "SUNFLORA 70 GIGA_DRAIN SUNNY_DAY SOLARBEAM SLUDGE_BOMB" }
  local TEAMS = {}
  for id, line in pairs({ CHIKORITA = LINES.CHIKORITA, CYNDAQUIL = LINES.CYNDAQUIL, TOTODILE = LINES.TOTODILE }) do
    local other = OTHER[id]
    TEAMS[id] = {
      team("LYRA", line[1] .. " 5"),
      team("LYRA", "PIDGEY 14,MAREEP 14," .. other[1] .. " 15," .. line[2] .. " 17"),
      team("LYRA", "PIDGEOTTO 27,FLAAFFY 27," .. other[2] .. " 28," .. line[2] .. " 30"),
      team("LYRA", "PIDGEOT 37,GIRAFARIG 36," .. other[2] .. " 37," .. other[3] .. " 37,AMPHAROS 38," .. line[3] .. " 40"),
      team("LYRA", "PIDGEOT 69 FLY STEEL_WING RETURN MUD_SLAP,GIRAFARIG 68 PSYCHIC_M CRUNCH THUNDERBOLT AGILITY,"
        .. FRIEND[id] .. ",AZUMARILL 70 SURF ICE_PUNCH RETURN RAIN_DANCE,AMPHAROS 71 THUNDERBOLT FIRE_PUNCH THUNDER_WAVE LIGHT_SCREEN,"
        .. BEST[id]),
    }
  end
  -- Not used here: the entry that Silver Challenge fills with its own team.
  local rematch = R.team("LYRA", "LYRA", "MEGANIUM 75")

  local LOST = R.words("You got me!")
  local WON = R.words("Did I really win?")
  local function battle(vm, number) return S.spar(vm, TEAMS[hers()][number], LOST, WON) end

  -- For Silver Challenge. Read it while the game runs.
  local busy = false
  mod.exports.lyra = { sprite = "SPRITE_LYRA", class = "LYRA", member = rematch, winText = LOST,
    starter = function() return LINES[hers()][3] end,
    ready = function() return kit.johtoOn and champion() and not busy end }

  if not kit.johtoOn then return end
  local function come(vm) return S.arrive(vm, "LYRA", "SPRITE_LYRA", "RED") end
  local function leave(vm, npc, back) S.depart(vm, "LYRA", npc, back) end
  -- One scene that starts by itself the first time `when` is true on `map`.
  local function scene(map, name, when, play)
    S.trigger(map, function(x, y)
      if get(name) or not when(x, y) or not S.way() then return end
      return S.play(function(vm)
        busy = true
        local npc, back = come(vm)
        local kept = play(vm, npc, back)
        if kept ~= false then set(name) end
        leave(vm, npc, back)
        busy = false
      end)
    end)
  end
  mod.events:on("map.entered", function() busy = false end)

  ----------------------------------------------------------------
  -- The first morning
  ----------------------------------------------------------------
  local function hasPokemon() return flag("EVENT_GOT_A_POKEMON_FROM_ELM") end
  scene("NEW_BARK_TOWN", "lyraHello", function() return not hasPokemon() end, function(vm)
    say(vm, "LYRA: There you are, sleepyhead! I rang at your door, but your mom said you were still in bed."
      .. "\fPROF.ELM wants to see us. Both of us! He's been smiling at three BALLS on his table for a week."
      .. "\fI'll run ahead. The lab is the big house right over there!")
  end)
  local function waiting() return get("lyraHello") and not get("lyraFirst") end
  S.actor { id = "LYRA_LAB", map = "ELMS_LAB", x = 3, y = 4, sprite = "LYRA", palette = "RED", stance = "up", when = waiting,
    talk = function(vm) say(vm, "LYRA: You go first! I've been in here every day, and I still can't decide.") end }
  S.trigger("ELMS_LAB", function()
    if not (waiting() and hasPokemon()) or flag("EVENT_GOT_MYSTERY_EGG_FROM_MR_POKEMON") then return end
    return S.play(function(vm)
      local me = hers()
      local line = LINES[me]
      local npc = S.npc("LYRA_LAB") or S.put("LYRA_LAB", "SPRITE_LYRA", "RED", 3, 4, "up")
      say(vm, "LYRA: So that's your partner! Then I'll take... Yes. I'll take this one!")
      if npc.cellY == 4 then
        walk(vm, npc, "right " .. (line.ball - npc.cellX))
        S.face(npc, "up")
        wait(vm, 10)
      end
      for _, ball in ipairs(world().npcs) do
        if ball.def.sprite == "SPRITE_POKE_BALL" and ball.def.x == line.ball and vm.disappearFn then vm.disappearFn(ball.def.index + 1) break end
      end
      kit.setFlag(line.event, true)
      sfx("Sfx_CaughtMon")
      say(vm, "LYRA received " .. S.name(line[1]) .. "!")
      S.cry(line[1])
      wait(vm, 40)
      say(vm, "LYRA: Hello, you! I'm going to call you " .. line.name .. ".\f{PLAYER}, they've been sitting in those BALLS for days. Let's give them something to do!")
      S.meet(npc)
      local won = battle(vm, 1)
      say(vm, (won and "LYRA: You two look like you've known each other for years!" or "LYRA: We won! Well done, " .. line.name .. "! Yours did great, too.")
        .. "\fThere, now both of them are fit again.\fI promised PROF.ELM to count the POKéMON on ROUTE 29. See you out there!")
      walk(vm, npc, "left " .. math.max(0, npc.cellX - 5) .. " down 7")
      sfx("Sfx_ExitBuilding")
      S.remove("LYRA_LAB")
      set("lyraFirst")
    end)
  end)

  ----------------------------------------------------------------
  -- Along the way
  ----------------------------------------------------------------
  scene("ELMS_LAB", "lyraWitness", function()
    return get("lyraFirst") and flag("EVENT_GOT_MYSTERY_EGG_FROM_MR_POKEMON") and flag("EVENT_COP_IN_ELMS_LAB")
      and not flag("EVENT_GAVE_MYSTERY_EGG_TO_ELM")
  end, function(vm)
    say(vm, "LYRA: {PLAYER}! I saw the OFFICER outside. He thought it was you! Can you believe it?"
      .. "\fI told him about the boy with the red hair. He stood at the window of the lab all morning, and I thought he was shy!"
      .. "\fPoor PROF.ELM. Tell him what you found, he needs some good news.")
  end)
  scene("ROUTE_29", "lyraBalls", function() return get("lyraFirst") and flag("EVENT_GAVE_MYSTERY_EGG_TO_ELM") and not badge("ZEPHYR") end,
    function(vm)
      say(vm, "LYRA: Wait for me! You're really going to take on the GYMS? All eight of them?"
        .. "\fThen you need company. Make a POKéMON tired first, and don't throw before it's hurt. That's how I caught mine!")
      if not S.give(vm, "POKE_BALL", 5) then return false end
      say(vm, "LYRA: PROF.ELM won't miss them. Good luck!")
    end)
  scene("ROUTE_32", "lyraWarning", function() return get("lyraFirst") and badge("ZEPHYR") and not badge("HIVE") end, function(vm)
    say(vm, "LYRA: {PLAYER}! Is that a BADGE? It's so shiny!\fHave you been to the POKéMON CENTER in VIOLET CITY? PROF.ELM's assistant is looking for you."
      .. "\fI've just come from AZALEA TOWN. There should be SLOWPOKE on every corner, and I counted none. Not one!"
      .. "\fSomebody in black told me to stop counting. He had the coldest eyes I've ever seen. Please be careful.")
    if not S.give(vm, "SUPER_POTION", 3) then return false end
  end)
  scene("ROUTE_34", "lyraDayCare", function(x, y) return get("lyraFirst") and badge("HIVE") and not badge("FOG") and math.abs(y - 16) <= 4 end,
    function(vm, npc)
      say(vm, "LYRA: {PLAYER}! What a surprise!\fThis is my grandparents' place, the DAY-CARE. They raise POKéMON for people who are in a hurry."
        .. "\fGrandpa says that I spoil " .. LINES[hers()].name .. ". I say he should see us battle. Will you help me show him?")
      local won = battle(vm, 2)
      S.meet(npc)
      say(vm, (won and "LYRA: Grandpa is laughing behind the window! He likes you.\f" or "LYRA: Did you see that, Grandpa?!\f")
        .. "You can leave two POKéMON with them. If those two like each other... well, ask Grandma. She tells it better."
        .. "\fAnd I heard about the SLOWPOKE WELL. That was you, wasn't it? I knew it!")
    end)
  S.actor { id = "LYRA_CAFE", map = "OLIVINE_CAFE", x = 5, y = 5, sprite = "LYRA", palette = "RED", stance = "around",
    when = function() return get("lyraDayCare") and not get("lyraCoin") end,
    talk = function(vm)
      say(vm, "LYRA: {PLAYER}! Sit down! The sailors here eat three plates each, and I've nearly kept up.\fI found this between the seats. I asked everybody, and it belongs to nobody.")
      if not S.give(vm, "AMULET_COIN") then return end
      set("lyraCoin")
      say(vm, "LYRA: Let a POKéMON carry it, and you'll win more money.\fNext I'm off to CIANWOOD. There's a cave in the cliffs north of the town, and behind it a forest full of PIKACHU!"
        .. "\fBut they say it's closed. By people in black. Of course.")
      S.dark(vm)
      S.remove("LYRA_CAFE")
      S.light(vm)
    end }
  scene("ROUTE_42", "lyraMortar", function() return get("lyraFirst") and badge("STORM") and not badge("GLACIER") end, function(vm, npc)
    say(vm, "LYRA: Hello, {PLAYER}! I'm counting again. The POKéMON around MT.MORTAR have been nervous for days, and PROF.ELM wants to know why."
      .. "\fThere's a signal in the air, he says. It gives me a headache.\fA battle would clear my head. Ready?")
    local won = battle(vm, 3)
    S.meet(npc)
    say(vm, won and "LYRA: You're getting really good. I have to run just to keep up!" or "LYRA: I've been training at night. Don't tell PROF.ELM!")
    if not S.give(vm, "ULTRA_BALL", 5) then return false end
    say(vm, "LYRA: The next GYM is in MAHOGANY TOWN. There's a shop there where everybody whispers. I don't like it.\fTake care of yourself, all right?")
  end)
  scene("NEW_BARK_TOWN", "lyraGoodbye", function() return get("lyraFirst") and badge("RISING") and not champion() end, function(vm, npc)
    say(vm, "LYRA: Eight BADGES. You really did it.\fRemember that morning? We both left from here. And while I counted POKéMON on ROUTE 29, you got all the way to the top."
      .. "\fBeyond the water is the road to the LEAGUE. Before you go, let me see how far you've come. Everything you've got!")
    local won = battle(vm, 4)
    S.meet(npc)
    say(vm, (won and "LYRA: Nobody is going to stop you. Nobody!" or "LYRA: Don't you dare go easy on the ELITE FOUR like that!")
      .. "\f...I'm not crying. It's the wind. It's always windy here.\fGo and become the CHAMPION, {PLAYER}!")
  end)

  ----------------------------------------------------------------
  -- After you have become CHAMPION she sets out herself
  ----------------------------------------------------------------
  scene("ELMS_LAB", "lyraSetsOut", champion, function(vm)
    say(vm, "LYRA: {PLAYER}! The CHAMPION, in our lab!\fI watched it on TV. The whole town did. I screamed so loud that " .. LINES[hers()].name .. " hid under the bed."
      .. "\fPROF.ELM, I have to tell you something. I can't count POKéMON for you anymore. Not for a while."
      .. "\fI want to know how far we can go, " .. LINES[hers()].name .. " and I. All eight GYMS, and then the LEAGUE!"
      .. "\fWish me luck! I'll start with FALKNER in VIOLET CITY.")
  end)
  local TOUR = {
    { "VIOLET_CITY", 19, 18, "VIOLET CITY", "FALKNER's birds are so fast! I looked up the whole time, and now my neck hurts.\fBut look: the ZEPHYR BADGE! My very first one!" },
    { "AZALEA_TOWN", 12, 16, "AZALEA TOWN", "BUGSY knows everything about bugs. We talked for an hour before we remembered to battle.\fThe HIVE BADGE is mine. And the SLOWPOKE are all back. I counted!" },
    { "GOLDENROD_CITY", 25, 8, "GOLDENROD CITY", "WHITNEY's MILTANK rolled right over us. Twice!\fThe third time we won, and then she cried, and then I cried, too. PLAIN BADGE!" },
    { "ECRUTEAK_CITY", 7, 28, "ECRUTEAK CITY", "I can't stand the dark. MORTY's GYM has no floor!\fBut he was kind. He said that he saw me coming before I knew it myself. FOG BADGE!" },
    { "CIANWOOD_CITY", 9, 44, "CIANWOOD CITY", "CHUCK stands under a waterfall, just because he can. His wife brought us both dinner.\fSTORM BADGE! Five already!" },
    { "OLIVINE_CITY", 11, 12, "OLIVINE CITY", "JASMINE hardly says a word, and then this giant STEELIX comes out!\fShe still asks about AMPHY's medicine and the trainer who brought it. MINERAL BADGE!" },
    { "MAHOGANY_TOWN", 7, 14, "MAHOGANY TOWN", "I slid across PRYCE's floor for half the morning. He watched and didn't smile. I think.\fGLACIER BADGE! Only one to go!" },
    { "BLACKTHORN_CITY", 17, 12, "BLACKTHORN CITY", "CLAIR didn't want to give it to me at first. Was she like that with you, too?\fBut here it is. The RISING BADGE. That makes eight, {PLAYER}. Eight!" },
  }
  local function tour() return get("lyraTour") or 1 end
  function kit.tour() return TOUR[tour()] and TOUR[tour()][4] end
  for i, stop in ipairs(TOUR) do
    S.actor { id = "LYRA_TOUR" .. i, map = stop[1], x = stop[2], y = stop[3], sprite = "LYRA", palette = "RED",
      when = function() return get("lyraSetsOut") and tour() == i end,
      talk = function(vm)
        say(vm, "LYRA: {PLAYER}! You found me!\f" .. stop[5])
        set("lyraTour", i + 1)
        local nextStop = TOUR[i + 1]
        say(vm, nextStop and "LYRA: Next is " .. nextStop[4] .. ". Come and see me there!"
          or "LYRA: You know what comes next. I'll see you at the INDIGO PLATEAU!")
        S.dark(vm)
        S.remove("LYRA_TOUR" .. i)
        S.light(vm)
      end }
  end
  -- TUESDAY, THURSDAY and SATURDAY; your rival has the days between.
  local function herDay() local day = world():weekday() return day == 2 or day == 4 or day == 6 end
  S.actor { id = "LYRA_LEAGUE", map = "INDIGO_PLATEAU_POKECENTER_1F", x = 8, y = 10, sprite = "LYRA", palette = "RED",
    when = function() return get("lyraSetsOut") and tour() > #TOUR and (not get("lyraChampion") or herDay()) end,
    talk = function(vm, npc)
      if not get("lyraChampion") then
        say(vm, "LYRA: You're here. Good. I wanted you to hear it from me.\fWILL, KOGA, BRUNO, KAREN and LANCE. This morning. All five."
          .. "\fThey wrote my name down right under yours. LYRA of NEW BARK TOWN, CHAMPION!\fBut there's still one name above mine. So, from one CHAMPION to another:"
          .. "\fI challenge you, {PLAYER}!")
        local won = battle(vm, 5)
        S.meet(npc)
        set("lyraChampion")
        return say(vm, won and "LYRA: Still you! It's always been you.\fDo you know what? I don't mind. I've seen every town in JOHTO, and I'm not the girl who counts POKéMON anymore."
          .. "\fI'm here on TUESDAYS, THURSDAYS and SATURDAYS. And if I get stronger, I'll come and find you!"
          or "LYRA: I... we won? We beat {PLAYER}?!\f" .. LINES[hers()].name .. ", we did it! Oh, I have to call Grandpa!"
          .. "\fI'm here on TUESDAYS, THURSDAYS and SATURDAYS. You'll want to win this back, I know you!")
      end
      if not S.ask(vm, "LYRA: Hi, {PLAYER}! CHAMPION against CHAMPION again?") then return say(vm, "LYRA: Then let's just watch the others for a while.") end
      local won = battle(vm, 5)
      say(vm, won and "LYRA: One of these days, {PLAYER}. One of these days!" or "LYRA: Hah! You were thinking about lunch, admit it!")
    end }

  ----------------------------------------------------------------
  -- Her house
  ----------------------------------------------------------------
  S.actor { id = "LYRA_DAD", map = "PLAYERS_NEIGHBORS_HOUSE", x = 6, y = 5, sprite = "POKEFAN_M", palette = "GREEN",
    when = function() return true end,
    talk = function(vm)
      if get("lyraChampion") then
        say(vm, "Two CHAMPIONS from two houses, wall to wall! I tell everybody at work.\f"
          .. (herDay() and "LYRA is at the INDIGO PLATEAU today." or "LYRA is up in her room. Go on up!"))
      elseif get("lyraSetsOut") then
        local stop = TOUR[tour()]
        say(vm, "LYRA wants to win all eight BADGES! Just like you did, {PLAYER}.\f"
          .. (stop and "She called from " .. stop[4] .. ". Look for her near the GYM." or "She called from the INDIGO PLATEAU! My little girl!"))
      elseif waiting() or not get("lyraFirst") and not hasPokemon() then
        say(vm, "Good morning, {PLAYER}! LYRA ran off to the lab already. She didn't even finish her breakfast!")
      else
        say(vm, "Hello, {PLAYER}! LYRA is out for PROF.ELM again, counting POKéMON.\fHer room is upstairs. She won't mind, as long as you don't touch the PC.")
      end
    end }
  local function home() return get("lyraChampion") and not herDay() end
  S.actor { id = "LYRA_HOME", map = "LAIRS_LYRAS_ROOM", x = 4, y = 3, sprite = "LYRA", palette = "RED", when = home,
    talk = function(vm)
      say(vm, "LYRA: {PLAYER}! Mind the bed, " .. LINES[hers()].name .. " sleeps under it. Yes, still.\fYou look tired. Sit down for a moment!")
      S.dark(vm)
      world():healParty()
      sfx("Sfx_FullHeal")
      wait(vm, 60)
      S.light(vm)
      say(vm, "LYRA: There, all fit again! Come by whenever you like.")
    end }
  S.actor { id = "LYRA_BIRD", map = "LAIRS_LYRAS_ROOM", x = 6, y = 3, sprite = "BIRD", palette = "BROWN", stance = "alive", when = home,
    talk = function(vm, npc) S.cry("PIDGEOT") S.hop(vm, npc, 1) say(vm, "PIDGEOT: Pijooo!") end }

  -- Her sister at home, who envies her.
  function kit.neighbours(data)
    for _, one in ipairs(data.gen2Maps.PLAYERS_NEIGHBORS_HOUSE.objects) do
      for _, row in ipairs(not one.owner and data.gen2Scripts[one.scriptKey] or {}) do
        local text = row.text and data.gen2Text[row.text]
        if text and not text:find("LYRA", 1, true) then
          data.gen2Text[row.text] = text:gsub("{DONE}$", "") .. "\f" .. kit.wrap("My little sister LYRA helps out at the lab already. I'm so jealous!")
          return
        end
      end
    end
  end
end
