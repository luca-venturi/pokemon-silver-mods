-- Three more places that Polished Crystal has and Silver does not: the RUGGED
-- ROAD north of ROUTE 39 with SNOWTOP MOUNTAIN at its end, the SINJOH RUINS
-- behind a new chamber of the RUINS OF ALPH, and the EMBEDDED TOWER in the
-- cliff of ROUTE 47. Who waits where follows Polished Crystal; the maps, the
-- teams and every word are our own.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, wait, get, set, sfx = S.say, S.ask, S.wait, S.get, S.set, S.sfx
  local trainer, ball, person, talk = R.trainer, R.ball, R.person, R.talk
  local world = S.world
  local function always() return true end

  -- Event flags 2190 to 2219. Never renumber these.
  local F = {}
  for i, name in ipairs({ "RS_BIRD", "RS_HIKER1", "RS_FIRE", "RS_HIKER2", "RS_REVIVE", "RS_STONE", "RS_IRON", "RN_BELT",
      "RN_XATTACK", "RN_HYPER", "RN_BRICK", "SI_BOARDER", "SI_SKIER", "SI_ETHER", "SI_ICE", "SI_BAND", "SI_CALCIUM",
      "SS_REVIVE", "SR_ELIXER" }) do F[name] = 2189 + i end
  kit.PEAK_FLAGS = F

  local PLACES = {}
  ----------------------------------------------------------------
  -- The GO-GOGGLES and the gatehouse on ROUTE 39
  ----------------------------------------------------------------
  -- They float beside the pier of OLIVINE PORT and can be fished out from the planks.
  S.actor { id = "GOGGLES", map = "OLIVINE_PORT", x = 9, y = 13, sprite = "POKE_BALL", palette = "RED", stance = "still",
    when = function() return not get("goggles") end, talk = function(vm)
      sfx("Sfx_KeyItem")
      say(vm, "Something bobs in the water beside the pier.\f{PLAYER} fished out a pair of GO-GOGGLES!\fThey keep sand and snow out of the eyes.")
      set("goggles")
      S.remove("GOGGLES")
    end }
  local function guard(vm)
    if get("goggles") then
      return say(vm, "GO-GOGGLES! Then the sand is your own business.\fMind the loose rocks on the RUGGED ROAD, and say hello to the mountain for me.")
    end
    set("heardGoggles")
    say(vm, "Halt! Beyond this gate the wind throws sand in your face all day, and higher up it throws snow."
      .. "\fNobody passes without goggles. I had a spare pair. It blew off my head on the pier of OLIVINE PORT and went into the water.")
  end
  R.acts.ruggedGuard = guard
  S.trigger("LAIRS_RUGGED_GATE", function(_, y)
    if get("goggles") or y > 2 then return end
    return S.play(function(vm)
      guard(vm)
      S.walkPlayer(vm, "down 2")
    end)
  end)
  PLACES.RUGGED_GATE = {
    person(0, 4, "SPRITE_OFFICER", "right", "BLUE", R.script({ { op = "faceplayer" }, R.act("ruggedGuard") })),
    person(7, 5, "SPRITE_LASS", "left", "GREEN", R.script({ { op = "faceplayer" }, R.act("gateCandy") })),
  }
  function R.acts.gateCandy(vm)
    if get("gateCandy") then return say(vm, "The sand rattles on the roof like rain. I have decided to like it.") end
    if not get("goggles") then
      return say(vm, "I came for the beach of OLIVINE and took the wrong gate.\fNow my eyes are full of sand and my bag is full of sand. Is there sand in your bag too?")
    end
    say(vm, "Oh, goggles! You are clever. I only brought sunglasses.\fHere. I can't eat it anyway, it crunches.")
    if S.give(vm, "RARE_CANDY") then set("gateCandy") end
  end

  ----------------------------------------------------------------
  -- RUGGED ROAD
  ----------------------------------------------------------------
  function R.acts.glove(vm)
    if get("glove") then
      return say(vm, "Hah! Hah! The brick is in two halves and my hand is in one piece. Thank you again!")
    end
    say(vm, "A fighter's hand must break a brick. I have broken every brick on this road. There are none left!")
    local Bag = require("src.inventory.Bag")
    if (tonumber((mod.game.save.inventory or {}).BRICK_PIECE) or 0) < 1 then
      return say(vm, "If you find a BRICK PIECE, bring it to me. I will pay you with my own belt.")
    end
    if not ask(vm, "You carry a BRICK PIECE! Give it to me for my BLACKBELT?") then
      return say(vm, "Then I will punch the wind. It never breaks either.")
    end
    Bag.remove(mod.game.save, "BRICK_PIECE", 1, mod.game.data)
    if S.give(vm, "BLACKBELT_I") then set("glove") else Bag.add(mod.game.save, "BRICK_PIECE", 1, mod.game.data) end
  end
  function R.acts.campStone(vm)
    if get("campStone") then
      return say(vm, "Sit down a while. The fire doesn't mind who looks at it.")
    end
    say(vm, "I carried this stone up from ROUTE 39 because it felt lucky. It only felt heavy.\fYou take it. Maybe it's lucky for somebody younger.")
    if S.give(vm, "EVERSTONE") then set("campStone") end
  end
  PLACES.RUGGED_SOUTH = {
    trainer { 6, 7, "SPRITE_YOUNGSTER", "right", 3, "BIRD_KEEPER", "JARO", "MURKROW 26,FEAROW 28", F.RS_BIRD,
      "My birds fly into the wind for fun. Can yours?", "Blown away!",
      "SKARMORY nest on these rocks. Their feathers are so sharp that the wind whistles on them." },
    trainer { 24, 18, "SPRITE_POKEFAN_M", "left", 3, "HIKER", "WENZEL", "GRAVELER 27,SHUCKLE 27,DONPHAN 28", F.RS_HIKER1,
      "Road? I see rocks with a few gaps. Let's battle in a gap!", "I fell into the gap.",
      "The road is new every spring. The mountain throws the old one down the slope." },
    trainer { 12, 24, "SPRITE_FISHER", "left", 3, "FIREBREATHER", "IGNAZ", "PONYTA 27,MAGMAR 28", F.RS_FIRE,
      "In this wind I can only breathe fire downhill. Stand downhill, please!", "It went out.",
      "Sand in the mouth is the worst part of my job. No, the second worst." },
    trainer { 22, 30, "SPRITE_POKEFAN_M", "down", 3, "HIKER", "KUNO", "GRAVELER 27,GLIGAR 28", F.RS_HIKER2,
      "First battle on the RUGGED ROAD? Then let me welcome you properly!", "A fine welcome I got back.",
      "SNOWTOP MOUNTAIN is at the end of the road. You climb through the inside of it, over ice." },
    person(18, 12, "SPRITE_BLACK_BELT", "down", "BROWN", R.script({ { op = "faceplayer" }, R.act("glove") })),
    person(10, 26, "SPRITE_YOUNGSTER", nil, "GREEN", talk("I put my tent up four times. It is in OLIVINE CITY now, I think. It left without me.")),
    ball(28, 8, "REVIVE", F.RS_REVIVE), ball(27, 13, "HARD_STONE", F.RS_STONE),
  }
  PLACES.RUGGED_NORTH = {
    trainer { 8, 11, "SPRITE_BLACK_BELT", "right", 3, "BLACKBELT_T", "TORU", "HITMONTOP 28,MACHOKE 28,SNEASEL 29", F.RN_BELT,
      "I train where the air is thin. Every kick counts double up here!", "Half as good as I thought, then.",
      "My friend down the road breaks bricks. He has run out of bricks. Somebody must have dropped one up here." },
    person(28, 10, "SPRITE_POKEFAN_M", "down", "BROWN", R.script({ { op = "faceplayer" }, R.act("campStone") })),
    person(30, 12, "SPRITE_FISHER", "left", "RED", talk("The mouth of the cave breathes cold air. Stand in front of it on a hot day. There are no hot days up here.")),
    ball(4, 4, "X_ATTACK", F.RN_XATTACK), ball(26, 4, "HYPER_POTION", F.RN_HYPER),
  }

  ----------------------------------------------------------------
  -- SNOWTOP MOUNTAIN
  ----------------------------------------------------------------
  local SISTERS = { "NAOKO", "SAYO", "ZUKI", "KUNI", "MIKI" }
  local function sisters()
    local w, n = world(), 0
    for _, name in ipairs(SISTERS) do if kit.flag(w, "EVENT_BEAT_KIMONO_GIRL_" .. name) then n = n + 1 end end
    return n
  end
  kit.sisters = sisters
  local ami = S.team("KIMONO_GIRL", "AMI", "EEVEE 30 QUICK_ATTACK BITE SAND_ATTACK SWIFT,SNEASEL 32 ICY_WIND FAINT_ATTACK QUICK_ATTACK SCREECH,"
    .. "JYNX 32 ICE_PUNCH CONFUSION LOVELY_KISS SING")
  local amiLost = kit.words("...You kept your footing.")
  S.actor { id = "AMI", map = "LAIRS_SNOWTOP_INSIDE", x = 20, y = 3, sprite = "KIMONO_GIRL", palette = "BLUE", stance = "down",
    when = always, talk = function(vm)
      if get("amiBeaten") then
        if not get("amiGift") then
          if S.give(vm, "PP_UP") then set("amiGift") end
          return
        end
        return say(vm, "AMI: My sisters dance where it is warm. I dance where nobody claps.\fThe ice claps, a little, when it cracks.")
      end
      say(vm, "AMI: Five sisters dance in the theater of ECRUTEAK CITY. I am the sixth. The stage was too small for six.")
      if sisters() < 5 then
        set("heardAmi")
        return say(vm, "AMI: I dance only for somebody who has seen all five of them dance, and has beaten every one.\fCome back then. I am not going anywhere. I can't feel my feet.")
      end
      if not ask(vm, "AMI: You have beaten all five. Then you have earned the sixth dance. Shall we?") then
        return say(vm, "AMI: The ice will wait. It is good at that.")
      end
      if not S.duel(vm, ami, amiLost) then return "end" end
      set("amiBeaten")
      say(vm, "AMI: My EEVEE has not chosen what to become. Up here it does not have to.\fTake this. It lets a move last longer, like a dance one doesn't want to end.")
      if S.give(vm, "PP_UP") then set("amiGift") end
    end }
  PLACES.SNOWTOP_INSIDE = {
    trainer { 6, 20, "SPRITE_ROCKER", "right", 3, "BOARDER", "FINN", "SWINUB 28,DELIBIRD 29", F.SI_BOARDER,
      "I ride the ice sheet from wall to wall. You are in my lane!", "Wiped out.",
      "On the big ice you can't stop where you like. Start from the left end and the rocks will stop you in the right places." },
    trainer { 30, 20, "SPRITE_LASS", "left", 2, "SKIER", "MARIT", "SEEL 28,JYNX 29", F.SI_SKIER,
      "Skis off, POKé BALLS out!", "Brr. That was cold of you.",
      "Past the ice a ladder goes up to the summit. There is a POKéMON CENTER up there, dug into the rock." },
    person(24, 4, "SPRITE_LASS", "left", "BLUE", talk("That dancer has stood there since the first snow. She says her feet are fine. Her feet are blue.")),
    ball(8, 4, "ETHER", F.SI_ETHER), ball(2, 26, "NEVERMELTICE", F.SI_ICE), ball(32, 26, "FOCUS_BAND", F.SI_BAND),
  }
  S.actor { id = "SIGHTSEER", map = "LAIRS_SNOWTOP_SUMMIT", x = 16, y = 27, sprite = "ROCKER", palette = "GREEN", stance = "down",
    when = always, talk = function(vm)
      say(vm, "Look down there! No, further. That grey line is the RUGGED ROAD, and the white dots on the green are the MILTANK of ROUTE 39."
        .. "\fThe tall thing by the sea is the LIGHTHOUSE of OLIVINE CITY. At night its light sweeps right across the snow up here.")
      if ask(vm, "Want to stand at the edge and look for a while?") then
        S.dark(vm)
        wait(vm, 40)
        S.light(vm)
        say(vm, "The wind drops for a moment. All of western JOHTO lies below, as small as a map.")
      end
    end }
  PLACES.SNOWTOP_SUMMIT = {
    person(6, 12, "SPRITE_LASS", nil, "BLUE", talk("The door in the rock beside the cave is the POKéMON CENTER. The nurse says the snow kept burying the old one.")),
    person(24, 18, "SPRITE_POKEFAN_M", "down", "BROWN", talk("I climbed up to say I had done it. Now I have to climb down to say it to somebody.")),
    ball(22, 26, "MAX_REVIVE", F.SS_REVIVE),
  }
  PLACES.SNOWTOP_CENTER = {}

  ----------------------------------------------------------------
  -- The new chamber of the RUINS OF ALPH and the SINJOH RUINS
  ----------------------------------------------------------------
  local PUZZLES = { "HO_OH", "KABUTO", "OMANYTE", "AERODACTYL" }
  local function solved()
    local w, n = world(), 0
    for _, name in ipairs(PUZZLES) do if kit.flag(w, "EVENT_SOLVED_" .. name .. "_PUZZLE") then n = n + 1 end end
    return n
  end
  kit.puzzlesSolved = solved
  S.actor { id = "CRACK_GUARD", map = "RUINS_OF_ALPH_OUTSIDE", x = 12, y = 8, sprite = "SCIENTIST", palette = "BLUE", stance = "down",
    when = function() return solved() < 4 end, talk = function(vm)
      set("heardSinjoh")
      say(vm, "Careful! This crack opened in the rock last week. There is a fifth chamber behind it, and it is not on any of our plans."
        .. "\fIt answers to the other four. Every time somebody finishes one of the stone puzzles, the crack grows a little."
        .. "\fUntil all four are done I let nobody in. " .. solved() .. " of 4 so far.")
    end }
  S.actor { id = "CRACK_FRIEND", map = "RUINS_OF_ALPH_OUTSIDE", x = 13, y = 8, sprite = "SCIENTIST", palette = "BLUE", stance = "left",
    when = function() return solved() >= 4 end, talk = function(vm)
      say(vm, "All four puzzles are done, and look: the crack is a doorway now.\fThe panel inside has four UNOWN on it. I touched it and nothing happened. Maybe it does not like scientists.")
    end }
  local asked
  S.trigger("LAIRS_SINJOH_CHAMBER", function(x, y)
    if not ((x == 3 or x == 4) and y == 4) then asked = false return end
    if asked then return end
    asked = true
    return S.play(function(vm)
      say(vm, "Four shapes are cut into the old panel, each one an UNOWN.\fW... A... R... P.")
      if not ask(vm, "The stone is warm. Put a hand on it?") then return end
      for _ = 1, 4 do
        sfx("Sfx_Shine")
        wait(vm, 24)
      end
      S.shake(vm, 30)
      sfx("Sfx_WarpTo")
      S.dark(vm)
      set("sinjohSeen")
      kit.warp("LAIRS_SINJOH_RUINS", 8, 18, "up")
      wait(vm, 20)
      S.light(vm)
      if not get("sinjohHello") then
        set("sinjohHello")
        say(vm, "Snow. Broken pillars. No road leads here and none leads away.\fThis is very far from the RUINS OF ALPH.")
      end
    end)
  end)
  PLACES.SINJOH_CHAMBER = {}
  PLACES.SINJOH_RUINS = { ball(2, 12, "MAX_ELIXER", F.SR_ELIXER) }
  S.actor { id = "SINJOH_ABRA", map = "LAIRS_SINJOH_HOUSE", x = 7, y = 3, sprite = "MONSTER", palette = "BROWN", stance = "still",
    when = always, talk = function(vm)
      S.cry("ABRA")
      say(vm, "ABRA: ...Zzz.")
    end }
  S.actor { id = "SINJOH_GRAMPS", map = "LAIRS_SINJOH_HOUSE", x = 6, y = 3, sprite = "GRAMPS", palette = "GREEN", stance = "down",
    when = always, talk = function(vm)
      if not ask(vm, "Another one blown in by the UNOWN! It happens every few years.\fMy ABRA can send you back to the RUINS OF ALPH. Shall it?") then
        return say(vm, "Then warm your hands first. The ruins have stood for three thousand years. They will stand another hour.")
      end
      say(vm, "Hold still. It teleports in its sleep, so don't wake it.")
      sfx("Sfx_WarpTo")
      S.dark(vm)
      kit.warp("RUINS_OF_ALPH_OUTSIDE", 12, 8, "down")
      wait(vm, 20)
      S.light(vm)
    end }
  PLACES.SINJOH_HOUSE = {
    person(1, 4, "SPRITE_POKEFAN_M", "right", "BROWN", talk("People from three lands built the temple up the slope, each in their own way. That is why nothing in it is straight."
      .. "\fThey say something was made there once, out of nothing. I only came for the snow.")),
  }

  -- CYNTHIA on the MYSTRI STAGE and STEVEN in the EMBEDDED TOWER: a battle after the LEAGUE, a gift, and again whenever you like.
  local function egg()
    local data, save = mod.game.data, mod.game.save
    if #save.party >= 6 then return false end
    local Mon = require("src.battle.gen2.Mon")
    -- Defense, Speed and Special of 10 with an Attack of 10 make it shine.
    local mon = Mon.new(data, "TOGEPI", 5, { dvs = { attack = 10, defense = 10, speed = 10, special = 10 },
      moves = { "GROWL", "CHARM", "METRONOME", "AEROBLAST" }, hp = 0, nickname = require("src.core.gen2.Breeding").EGG_NAME })
    if not mon then return false end
    mon.isEgg, mon.eggSteps = true, data.pokemon.TOGEPI.eggSteps or 10
    Mon.stampOT(save, mon)
    save.party[#save.party + 1] = mon
    return true
  end
  kit.mystriEgg = egg
  local MASTERS = {
    { id = "CYNTHIA", map = "LAIRS_MYSTRI_STAGE", x = 7, y = 7, sprite = "KAREN", palette = "BROWN", stance = "down", gift = "TWISTEDSPOON",
      team = "TOGETIC 58 PSYCHIC_M FLAMETHROWER SOFTBOILED THUNDER_WAVE,ESPEON 58 PSYCHIC_M SHADOW_BALL MORNING_SUN REFLECT,"
        .. "GYARADOS 59 SURF ICE_BEAM THUNDERBOLT DRAGON_RAGE,HOUNDOOM 59 FLAMETHROWER CRUNCH SOLARBEAM SUNNY_DAY,"
        .. "KINGDRA 60 SURF ICE_BEAM DRAGONBREATH SMOKESCREEN,DRAGONITE 62 OUTRAGE EARTHQUAKE THUNDERBOLT ICE_BEAM",
      hello = "A stranger, here? Then the UNOWN brought you, as they brought me."
        .. "\fI am CYNTHIA. Where I come from I study the oldest stories there are. One of them ends on this very floor."
        .. "\fPeople from three lands met here and built this stage, and on it something was made that had not been before. That is all the stones will tell me.",
      notYet = "CYNTHIA: I would like to see what you can do. But you have not stood before the CHAMPION of your own land yet, have you?"
        .. "\fGo and do that first. The stage has waited three thousand years. It will wait for you.",
      asks = "CYNTHIA: A CHAMPION! Then let us give this old stage something new to remember. Will you battle me?",
      again = "CYNTHIA: The stage remembers you. So do I. Once more?",
      no = "CYNTHIA: Then listen to the snow with me for a while.", lost = "...So this is the strength of JOHTO.",
      won = "CYNTHIA: Wonderful. I have not lost like that in a long time, and I have missed it.\fTake this. It is nothing old, only useful.",
      after = "CYNTHIA: Every battle with you ends a little differently. That is the kind of story I like best." },
    { id = "STEVEN", map = "LAIRS_EMBEDDED_TOWER", x = 8, y = 9, sprite = "COOLTRAINER_M", palette = "BLUE", stance = "down", gift = "METAL_COAT",
      team = "SKARMORY 61 DRILL_PECK STEEL_WING SPIKES WHIRLWIND,FORRETRESS 60 EXPLOSION SPIKES RAPID_SPIN GIGA_DRAIN,"
        .. "STEELIX 61 EARTHQUAKE IRON_TAIL ROCK_SLIDE SCREECH,MAGNETON 60 THUNDERBOLT THUNDER_WAVE LIGHT_SCREEN SWIFT,"
        .. "AERODACTYL 62 ROCK_SLIDE EARTHQUAKE WING_ATTACK ANCIENTPOWER,TYRANITAR 63 CRUNCH ROCK_SLIDE EARTHQUAKE FIRE_BLAST",
      hello = "Oh! I did not hear you come in. The walls swallow every sound."
        .. "\fMy name is STEVEN. I collect rare stones, and a tower that somebody pushed into a cliff is the rarest stone I have ever seen."
        .. "\fAt home we have stories of pillars like this one. Something very large is supposed to sleep under them. I have looked. It is not at home.",
      notYet = "STEVEN: You have a good eye. You found the door, and most people walk past it.\fCome back when you have beaten the LEAGUE of this land. Then I will have a favor to ask, CHAMPION to CHAMPION.",
      asks = "STEVEN: So JOHTO has a new CHAMPION. I held that title once, far to the south.\fWould you battle me? The stones will not mind.",
      again = "STEVEN: I have found no sleeping giant since last time. A battle would cheer me up. Shall we?",
      no = "STEVEN: Then help me tap the walls. Hollow ones sound different.", lost = "Hard as steel, and then harder.",
      won = "STEVEN: Splendid! My STEEL POKéMON have not been dented like that for years.\fPlease take this. It comes off my own SKARMORY, so handle it by the edges.",
      after = "STEVEN: Thank you. I will write that one down between two rock samples." },
  }
  kit.MASTERS = MASTERS
  for _, one in ipairs(MASTERS) do
    local team, lost = S.team(one.id, one.id, one.team), kit.words(one.lost)
    S.actor { id = one.id, map = one.map, x = one.x, y = one.y, sprite = one.sprite, palette = one.palette, stance = one.stance,
      when = always, talk = function(vm)
        if not get("met" .. one.id) then
          set("met" .. one.id)
          say(vm, one.hello)
        end
        if not kit.champion() then return say(vm, one.notYet) end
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
        if one.id ~= "CYNTHIA" then return end
        -- The stage answers the battle.
        wait(vm, 20)
        S.dark(vm)
        sfx("Sfx_Shine")
        wait(vm, 40)
        S.shake(vm, 40)
        sfx("Sfx_Protect")
        wait(vm, 40)
        sfx("Sfx_EggCrack")
        set("eggShown")
        S.refresh()
        S.light(vm)
        say(vm, "CYNTHIA: ...Did you feel that? The floor was warm for a moment.\fLook. In the middle of the stage. That was not there before."
          .. "\fAn EGG. The stage made it, the way the story says. It lies at your feet, not at mine. I think it is meant for you.")
      end }
  end
  S.actor { id = "MYSTRI_EGG", map = "LAIRS_MYSTRI_STAGE", x = 6, y = 8, sprite = "EGG", palette = "BROWN", stance = "still",
    when = function() return get("eggShown") and not get("eggTaken") end, talk = function(vm)
      if not egg() then
        return say(vm, "The EGG is warm to the touch.\fYou have no room to carry it. Come back with a free place in your party.")
      end
      set("eggTaken")
      S.remove("MYSTRI_EGG")
      sfx("Sfx_KeyItem")
      say(vm, "{PLAYER} picked up the EGG from the MYSTRI STAGE.\fSomething inside shines through the shell.")
    end }
  PLACES.MYSTRI_STAGE = {}
  PLACES.EMBEDDED_TOWER = {}

  kit.wild({
    RUGGED_SOUTH = "GEODUDE 24 PHANPY 24 GRAVELER 26 SKARMORY 26 GLIGAR 26 GROWLITHE 25 SKARMORY 27",
    RUGGED_NORTH = "GEODUDE 25 GLIGAR 26 GRAVELER 27 SKARMORY 27 PONYTA 26 MURKROW 26 DONPHAN 28",
    SNOWTOP_INSIDE = "SWINUB 26 SWINUB 28 DELIBIRD 27 JYNX 28 STANTLER 28 SNEASEL 29 SNEASEL 30",
  }, {})

  for id, objects in pairs(PLACES) do
    for i, object in ipairs(objects) do object.index = i end
    mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
  end

  -- Things hidden in the ground: { place, x, y, item, flag }.
  local HIDDEN = {
    { "RUGGED_SOUTH", 7, 21, "IRON", F.RS_IRON }, { "RUGGED_NORTH", 25, 8, "BRICK_PIECE", F.RN_BRICK },
    { "SNOWTOP_INSIDE", 6, 22, "CALCIUM", F.SI_CALCIUM },
  }
  kit.PEAK_HIDDEN = HIDDEN
  local ROCKS = { RUGGED_SOUTH = { { 12, 20 }, { 20, 6 }, { 8, 30 }, { 26, 24 } }, RUGGED_NORTH = { { 12, 14 } } }

  local function build(data)
    local maps = data.gen2Maps
    for _, one in ipairs(HIDDEN) do
      local def, known = maps["LAIRS_" .. one[1]], false
      for _, b in ipairs(def.bgEvents) do known = known or b.x == one[2] and b.y == one[3] end
      if not known then
        def.bgEvents[#def.bgEvents + 1] = { x = one[2], y = one[3], kind = 7, script = 0,
          hiddenItem = { item = data.items[one[4]].index, event = one[5] } }
      end
    end
    -- The nurse and her healing are the game's own.
    local center = maps.LAIRS_SNOWTOP_CENTER
    if not center.nurse then
      center.nurse = true
      for _, object in ipairs(maps.SILVER_CAVE_POKECENTER_1F.objects) do
        if object.sprite == "SPRITE_NURSE" then
          local nurse = {}
          for k, v in pairs(object) do nurse[k] = v end
          R.place(center, { nurse })
        end
      end
    end
    -- Rocks a POKéMON can smash, like the ones in CIANWOOD CITY.
    for _, object in ipairs(maps.CIANWOOD_CITY.objects) do
      if object.sprite == "SPRITE_ROCK" and not maps.LAIRS_RUGGED_SOUTH.rocks then
        maps.LAIRS_RUGGED_SOUTH.rocks = true
        for id, cells in pairs(ROCKS) do
          for _, at in ipairs(cells) do
            local rock = {}
            for k, v in pairs(object) do rock[k] = v end
            rock.x, rock.y, rock.eventFlag = at[1], at[2], 65535
            R.place(maps["LAIRS_" .. id], { rock })
          end
        end
      end
    end
    -- Where you wake up after losing, once you have been to the POKéMON CENTER on the summit.
    local spawns = data.gen2Landmarks and data.gen2Landmarks.spawns
    if spawns and not spawns.LAIRS_SNOWTOP then
      spawns.LAIRS_SNOWTOP = { id = "LAIRS_SNOWTOP", index = 201, map = "LAIRS_SNOWTOP_SUMMIT", x = 21, y = 6 }
    end
  end
  return { build = build }
end
