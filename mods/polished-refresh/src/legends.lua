-- The story of the legendaries, in the order Polished Crystal tells it: a
-- collector on the trail of the three birds, the guardian of the sea, the
-- beasts and the rainbow in the TIN TOWER, two hidden islands, and a ball
-- that brings back the voice of the forest.
return function(kit)
  local mod, S, L = kit.mod, kit.Stage, kit.legends
  local say, ask, sfx, wait, walk, get, set = S.say, S.ask, S.sfx, S.wait, S.walk, S.get, S.set
  local BIRDS, BEASTS = { "ARTICUNO", "ZAPDOS", "MOLTRES" }, { "RAIKOU", "ENTEI", "SUICUNE" }
  local caught, met = kit.isCaught, kit.isMet
  local world = S.world

  local function all(list, test) for _, id in ipairs(list) do if not test(id) then return false end end return true end
  local function flag(name) return kit.flag(world(), name) end
  local champion = kit.champion
  local function key(vm, name)
    sfx("Sfx_KeyItem")
    say(vm, "{PLAYER} received the " .. name .. "!")
  end
  local function item(id, event)
    local data, save = mod.game.data, mod.game.save
    require("src.inventory.Bag").add(save, id, 1, data)
    local flags = require("src.core.gen2.FlagIds").events(data.gen2Constants)
    if flags[event] then world().events:set(flags[event], true) end
  end
  -- A legendary that waits in its place and fights when you speak to it.
  local function lair(species, sprite, palette, map, x, y, open, voice, after)
    S.actor { id = species, map = map, x = x, y = y, sprite = sprite, palette = palette, stance = "alive",
      when = function() return not met(species) and open() end,
      talk = function(vm, npc)
        S.cry(species)
        S.hop(vm, npc, 1)
        wait(vm, 30)
        say(vm, S.name(species) .. ": " .. voice)
        local how = S.fight(vm, species, species)
        if not how then return "end" end
        if after then return after(vm, how) end
      end }
  end
  local function always() return true end

  ----------------------------------------------------------------
  -- LAWRENCE III and the three winged mirages
  ----------------------------------------------------------------
  local function lawrence(vm) return S.arrive(vm, "LAWRENCE", "SPRITE_GENTLEMAN", "BLUE") end

  S.trigger("VERMILION_CITY", function()
    if get("metLawrence") or not S.way() then return end
    return S.play(function(vm)
      set("metLawrence")
      say(vm, "???: ...Not on that island, either. Nothing but sand and old stones...")
      local man, back = lawrence(vm)
      sfx("Sfx_Bump")
      say(vm, "???: Oh! Pardon me. My mind was far out at sea.\fI am LAWRENCE, the third of that name. I collect."
        .. "\fNot coins, not stamps. Legends! POKéMON that others only know from songs."
        .. "\fI took the SEAGALLOP FERRY all the way to SHAMOUTI ISLAND. One was said to live there. I didn't find so much as a feather."
        .. "\fNo matter. There are other trails. Farewell!")
      S.depart(vm, "LAWRENCE", man, back)
    end)
  end)

  S.trigger("ROUTE_10_NORTH", function(x, y)
    if get("lawrenceZapdos") or not get("metLawrence") or y < 10 or not flag("EVENT_RESTORED_POWER_TO_KANTO")
      or met("ZAPDOS") or not S.way() then return end
    return S.play(function(vm)
      set("lawrenceZapdos")
      local man, back = lawrence(vm)
      say(vm, "LAWRENCE: We meet again! I came here for the bird of fire. A false trail, I'm afraid.")
      S.cry("ZAPDOS")
      wait(vm, 50)
      say(vm, "LAWRENCE: But listen! Up there, on the roof of ROCK TUNNEL. Do you see the sparks?"
        .. "\fZAPDOS, the bird of lightning! The power is back on, and it has come home."
        .. "\fIt's all yours. A collector has no use for a second one. You see, I already own this!")
      S.dark(vm)
      local x, y2 = man and man.cellX or 0, man and man.cellY or 0
      S.remove("LAWRENCE")
      local bird = S.put("LAWRENCE_BIRD", "SPRITE_MOLTRES", "BROWN", x, y2, "alive")
      S.light(vm)
      S.cry("ZAPDOS")
      wait(vm, 30)
      say(vm, "LAWRENCE: Take me up, ZAPDOS! The bird of fire is still out there somewhere!")
      sfx("Sfx_Fly")
      S.glide(vm, bird, 0, -120, 60, 3)
      S.remove("LAWRENCE_BIRD")
      say(vm, "There must be a way up to the roof from inside ROCK TUNNEL.")
    end)
  end)

  -- Once all three are yours, he turns up where the last trail ends.
  local function angry()
    if get("lawrenceAngry") or not all(BIRDS, caught) then return end
    return S.play(function(vm)
      set("lawrenceAngry") set("metLawrence")
      local man, back = lawrence(vm)
      say(vm, "LAWRENCE: No... It can't be. You caught it?\fARTICUNO. ZAPDOS. MOLTRES. All three of the winged mirages, with one trainer?"
        .. "\fDo you know how long I looked for MOLTRES? I never even saw its shadow!"
        .. "\fTell me. Do you know who keeps the peace out at sea? They say it comes to whoever has mastered fire, ice and lightning."
        .. "\fThen we settle this where it began. SHAMOUTI ISLAND, the ruined shrine behind the forest."
        .. "\fTake the SEAGALLOP FERRY from VERMILION CITY. I'll be waiting!")
      if back then S.walk(vm, man, back:match("%a+")) end
      sfx("Sfx_WarpTo")
      S.glide(vm, man, 0, -110, 40)
      S.remove("LAWRENCE")
    end)
  end
  local seen = {}
  for _, bird in ipairs(BIRDS) do
    for _, list in ipairs({ { L[bird].map }, L[bird].roams }) do
      for _, map in ipairs(list) do if not seen[map] then seen[map] = true S.trigger(map, angry) end end
    end
  end
  local function afterBird(vm) if all(BIRDS, caught) then wait(vm, 30) end end

  lair("ARTICUNO", "MOLTRES", "BLUE", "LAIRS_SEAFOAM_LAIR", 13, 9, always, "Gyaoo!", afterBird)
  lair("ZAPDOS", "MOLTRES", "BROWN", "LAIRS_ROCK_TUNNEL_ROOF", 13, 9, always, "Gyaoo!", afterBird)
  lair("MOLTRES", "MOLTRES", "RED", "LAIRS_VOLCANO_LAIR", 20, 14, always, "Gyaoo!", afterBird)

  local TEAM = S.team("GENTLEMAN", "LAWRENCE", "ARTICUNO 70 BLIZZARD AGILITY FLY REFLECT,"
    .. "CHARIZARD 66 FLAMETHROWER WING_ATTACK SLASH EARTHQUAKE,DRAGONITE 68 OUTRAGE THUNDER FIRE_BLAST SURF,"
    .. "TYRANITAR 67 CRUNCH ROCK_SLIDE EARTHQUAKE FIRE_BLAST,MURKROW 66 DRILL_PECK FAINT_ATTACK SHADOW_BALL HAZE,"
    .. "ZAPDOS 70 THUNDERBOLT DRILL_PECK AGILITY LIGHT_SCREEN")
  local AGAIN = S.team("GENTLEMAN", "LAWRENCE", "ARTICUNO 75 BLIZZARD AGILITY FLY REFLECT,"
    .. "CHARIZARD 71 FLAMETHROWER WING_ATTACK SLASH EARTHQUAKE,DRAGONITE 73 OUTRAGE THUNDER FIRE_BLAST SURF,"
    .. "TYRANITAR 72 CRUNCH ROCK_SLIDE EARTHQUAKE FIRE_BLAST,PORYGON2 71 TRI_ATTACK ICE_BEAM THUNDERBOLT RECOVER,"
    .. "ZAPDOS 75 THUNDERBOLT DRILL_PECK AGILITY LIGHT_SCREEN")
  local LOST = kit.words("My collection... My beautiful collection!")
  local LOST_AGAIN = kit.words("You really do care for them. It shows.")

  S.actor { id = "SHRINE_LAWRENCE", map = "LAIRS_SHRINE_RUINS", x = 11, y = 7, sprite = "GENTLEMAN", palette = "BLUE",
    when = function() return get("lawrenceAngry") and not get("silverWing") end,
    talk = function(vm, man)
      say(vm, "LAWRENCE: You came. Good.\fThis shrine was built for the guardian of the sea. A storm broke it, and nobody put the stones back."
        .. "\fWhoever holds the three winged mirages can call the guardian. That should have been me!"
        .. "\fMy finest pieces against yours. Show me what a collection can do!")
      if not S.duel(vm, TEAM, LOST) then return "end" end
      S.meet(man)
      say(vm, "LAWRENCE: I see it now. Mine sat in glass cases. Yours looked at you before every move."
        .. "\fYou don't collect them. You travel with them, as friends.\fThen this should be yours. It's the only thing I ever found on this island.")
      set("silverWing")
      item("SILVER_WING", "EVENT_GOT_SILVER_WING")
      key(vm, "SILVER WING")
      say(vm, "LAWRENCE: It draws the guardian to those who have mastered the three birds."
        .. "\fIn the WHIRL ISLANDS of JOHTO there's a chamber under a waterfall. Take the wing there."
        .. "\fAs for me, I'll start over. With one POKéMON, perhaps, and no glass. Farewell!")
      sfx("Sfx_WarpTo")
      S.glide(vm, man, 0, -110, 40)
      S.remove("SHRINE_LAWRENCE")
    end }
  S.actor { id = "FARAWAY_LAWRENCE", map = "LAIRS_FARAWAY_ISLAND", x = 6, y = 9, sprite = "GENTLEMAN", palette = "BLUE",
    stance = "right", when = function() return get("silverWing") end,
    talk = function(vm, man)
      if not ask(vm, "LAWRENCE: {PLAYER}! What a quiet island. I came to look, not to catch.\fMy friends would like to stretch their wings. Another battle?") then
        return say(vm, "LAWRENCE: Then let's enjoy the view.")
      end
      if not S.duel(vm, AGAIN, LOST_AGAIN) then return "end" end
      say(vm, "LAWRENCE: Splendid! I haven't had this much fun since I was a boy.")
    end }

  S.actor { id = "SHRINE_ELDER", map = "LAIRS_SHRINE_RUINS", x = 7, y = 9, sprite = "GRAMPS", palette = "BROWN", stance = "right",
    when = always, talk = function(vm)
      if kit.elderTalk and kit.elderTalk(vm) then return end
      say(vm, "Our shrine stood here for a thousand years. One storm, and it was gone."
        .. "\fThe guardian would have kept the storm away, as it always did. I wonder where it went.")
    end }
  S.actor { id = "SHRINE_LADY", map = "LAIRS_SHRINE_RUINS", x = 15, y = 12, sprite = "BEAUTY", palette = "RED", stance = "left",
    when = always, talk = function(vm) say(vm, "I came for the beach, and then I heard it: a POKéMON that talks like you and me!"
      .. "\fIt told me to mind the steps.") end }
  for i, at in ipairs({ { 8, 5 }, { 14, 5 }, { 6, 13 }, { 17, 8 } }) do
    S.actor { id = "RUBBLE" .. i, map = "LAIRS_SHRINE_RUINS", x = at[1], y = at[2], sprite = "ROCK", stance = "still", when = always,
      talk = function(vm) say(vm, "A broken stone. Somebody carved waves into it, long ago.") end }
  end
  S.actor { id = "SHAMOUTI_KID", map = "LAIRS_SHAMOUTI_ISLAND", x = 11, y = 13, sprite = "TWIN", palette = "RED", stance = "around",
    when = always, talk = function(vm) say(vm, "Are you from the big land? A man in a long coat was here, too. He asked every grandma about birds!") end }
  S.actor { id = "SHAMOUTI_FISHER", map = "LAIRS_SHAMOUTI_ISLAND", x = 19, y = 8, sprite = "FISHER", stance = "right",
    when = always, talk = function(vm) say(vm, "Fire, ice and lightning have their islands. The sea keeps the peace between them. That's how our song goes.") end }

  ----------------------------------------------------------------
  -- The SEAGALLOP FERRY
  ----------------------------------------------------------------
  local STOPS = {
    { id = "VERMILION", name = "VERMILION CITY", map = "LAIRS_FERRY_VERMILION", x = 4, y = 4 },
    { id = "SHAMOUTI", name = "SHAMOUTI ISLAND", map = "LAIRS_FERRY_SHAMOUTI", x = 4, y = 4 },
    { id = "FARAWAY", name = "the island on the OLD SEA MAP", map = "LAIRS_FARAWAY_ISLAND", x = 9, y = 12, secret = true },
  }
  local function sail(vm, stop)
    S.dark(vm)
    sfx("Sfx_Boat")
    wait(vm, 90)
    kit.warp(stop.map, stop.x, stop.y, "down")
    wait(vm, 20)
    S.light(vm)
  end
  local function ferry(here)
    return function(vm)
      if not get("orangeTicket") then
        say(vm, "SAILOR: Ahoy! This is the SEAGALLOP FERRY, fastest boat in KANTO.\fNo ticket? Hm. Wait a moment."
          .. "\fThe gentleman who just left bought one for the way back and didn't need it. Take it, before the gulls do!")
        set("orangeTicket")
        key(vm, "ORANGE TICKET")
      end
      for _, stop in ipairs(STOPS) do
        if stop.id ~= here and (not stop.secret or get("seaMap")) and (not stop.when or stop.when()) then
          if stop.secret and not get("sailedFaraway") then
            say(vm, "SAILOR: What's that you've got? An OLD SEA MAP! I don't know that island. It's on none of my charts!")
          end
          if stop.first and not get("sailed" .. stop.id) then say(vm, stop.first) end
          if ask(vm, "SAILOR: Sail to " .. stop.name .. "?") then
            if stop.secret then set("sailedFaraway") end
            if stop.first then set("sailed" .. stop.id) end
            say(vm, "SAILOR: All aboard!")
            return sail(vm, stop)
          end
        end
      end
      say(vm, here == "FARAWAY" and "SAILOR: No hurry. Not a soul here but us." or "SAILOR: Come back when the sea calls you!")
    end
  end
  kit.STOPS, kit.ferry = STOPS, ferry
  S.actor { id = "SAILOR_VERMILION", map = "LAIRS_FERRY_VERMILION", x = 4, y = 2, sprite = "SAILOR", palette = "BLUE", when = always, talk = ferry("VERMILION") }
  S.actor { id = "SAILOR_SHAMOUTI", map = "LAIRS_FERRY_SHAMOUTI", x = 4, y = 2, sprite = "SAILOR", palette = "BLUE", when = always, talk = ferry("SHAMOUTI") }
  S.actor { id = "SAILOR_FARAWAY", map = "LAIRS_FARAWAY_ISLAND", x = 9, y = 14, sprite = "SAILOR", palette = "BLUE", stance = "up", when = always, talk = ferry("FARAWAY") }

  ----------------------------------------------------------------
  -- LUGIA
  ----------------------------------------------------------------
  lair("LUGIA", "LUGIA", "BLUE", "WHIRL_ISLAND_LUGIA_CHAMBER", 9, 5, function() return get("silverWing") end, "Gyaaas!")
  S.trigger("WHIRL_ISLAND_LUGIA_CHAMBER", function()
    if get("sawLugia") or not get("silverWing") or met("LUGIA") then return end
    return S.play(function(vm)
      set("sawLugia")
      sfx("Sfx_Shine")
      say(vm, "The SILVER WING trembles in your hand!")
      S.shake(vm, 40)
      S.cry("LUGIA")
      wait(vm, 60)
      say(vm, "The guardian of the sea has heard you!")
    end)
  end)

  ----------------------------------------------------------------
  -- The beasts in the TIN TOWER, EUSINE, and the rainbow
  ----------------------------------------------------------------
  local TOWER = "TIN_TOWER_1F"
  local function bell() return flag("EVENT_CLEARED_RADIO_TOWER") end
  local function waiting()
    if not bell() then return {} end
    local list = {}
    for _, id in ipairs(BEASTS) do if not met(id) then list[#list + 1] = id end end
    return list
  end
  local SPOT = { RAIKOU = { 6, 12, "right 2", "BROWN", "Grrroar!" }, ENTEI = { 13, 12, "left 2", "RED", "Bwoooh!" },
    SUICUNE = { 9, 10, "down 1", "BLUE", "Shaaah!" } }
  if SPOT.SUICUNE then SPOT.SUICUNE[2], SPOT.SUICUNE[3] = 11, "down 1" end

  local function beast(vm, species)
    local npc, spot = S.npc(species), SPOT[species]
    S.cry(species)
    S.hop(vm, npc, 1)
    if npc and npc.cellX == spot[1] and npc.cellY == spot[2] then
      local dir = spot[3]:match("%a+")
      local steps = 0
      for _ = 1, tonumber(spot[3]:match("%d+")) do
        local d = ({ right = { 1, 0 }, left = { -1, 0 }, down = { 0, 1 } })[dir]
        local x, y, p = npc.cellX + d[1], npc.cellY + d[2], world().player
        if (x == p.cellX and y == p.cellY) or not S.free(x, y) then break end
        walk(vm, npc, dir) steps = steps + 1
      end
    end
    wait(vm, 20)
    say(vm, S.name(species) .. ": " .. spot[5])
    return S.fight(vm, species, species)
  end
  local function beasts(vm, first)
    local list = waiting()
    if first then
      for i, id in ipairs(list) do if id == first then table.remove(list, i) table.insert(list, 1, id) end end
    end
    for i, id in ipairs(list) do
      if i > 1 and not ask(vm, S.name(id) .. " steps forward!\fAre you ready?") then
        say(vm, S.name(id) .. " waits. It has all the time in the world.")
        return
      end
      if not beast(vm, id) then return "end" end
    end
  end
  for _, id in ipairs(BEASTS) do
    local spot = SPOT[id]
    S.actor { id = id, map = TOWER, x = spot[1], y = spot[2], sprite = "GROWLITHE", palette = spot[4], stance = "alive",
      when = function() return bell() and not met(id) end,
      talk = function(vm) return beasts(vm, id) end }
  end

  local function sage(i, x, y, text)
    S.actor { id = "SAGE" .. i, map = TOWER, x = x, y = y, sprite = "SAGE", palette = "BROWN",
      when = function() return get("beastsMet") end, talk = text }
  end
  local function giveWing(vm)
    say(vm, "SAGE: RAIKOU, ENTEI and SUICUNE walk beside you, and you stood at the top of the LEAGUE without losing yourself."
      .. "\fFor this day we kept what fell from the sky when the western tower went up in flames.")
    set("rainbowWing")
    item("RAINBOW_WING", "EVENT_GOT_RAINBOW_WING")
    key(vm, "RAINBOW WING")
    S.shake(vm, 80)
    kit.sync()
    world():refreshMapImages()
    sfx("Sfx_WallOpen")
    wait(vm, 30)
    say(vm, "SAGE: The tower is shaking! Look, the stairs!\fIt's back on the roof, after all this time. Go! It's waiting for you!")
  end
  local function ready() return all(BEASTS, caught) and champion() and not get("rainbowWing") and not met("HO_OH") end
  sage(1, 6, 12, function(vm)
    if ready() then return giveWing(vm) end
    say(vm, "SAGE: Two towers once stood in ECRUTEAK. A silver bird rested on one, a bird of many colors on the other."
      .. "\fThe silver bird left for the sea when its tower burned.")
  end)
  sage(2, 9, 11, function(vm)
    if ready() then return giveWing(vm) end
    if met("HO_OH") then return say(vm, "SAGE: The bells are ringing again. I had almost forgotten the sound.") end
    if get("rainbowWing") then return say(vm, "SAGE: Climb to the roof. The bird of many colors is waiting for you.") end
    set("heardHoOh")
    if not all(BEASTS, caught) then
      return say(vm, "SAGE: Three POKéMON died in the fire. The bird of many colors gave them life again: RAIKOU, ENTEI and SUICUNE."
        .. "\fIt will show itself to somebody whom all three of them trust.")
    end
    say(vm, "SAGE: All three trust you! One thing is missing.\fTest your heart against the ELITE FOUR. Then come back to us.")
  end)
  sage(3, 13, 12, function(vm)
    if ready() then return giveWing(vm) end
    say(vm, "SAGE: It flies over the world and looks for a trainer with a pure heart. Wherever it passes, people see a rainbow.")
  end)

  S.trigger(TOWER, function(x, y)
    if y > 14 then return end
    local list = waiting()
    if #list > 0 and not kit.beastsPaused then
      kit.beastsPaused = true
      return S.play(function(vm)
        if not get("sawBeasts") then
          set("sawBeasts")
          sfx("Sfx_Shine")
          say(vm, "The CLEAR BELL rings out, all by itself!")
          say(vm, #list > 1 and "The legendary beasts have come to the tower. They're looking at you!"
            or S.name(list[1]) .. " has come to the tower. It's looking at you!")
        end
        return beasts(vm)
      end)
    end
    if #list == 0 and bell() and all(BEASTS, met) and not get("beastsMet") then
      return S.play(function(vm)
        local man, back = S.arrive(vm, "EUSINE", "SPRITE_SUPER_NERD", "PINK")
        say(vm, "???: Magnificent! I saw it all from the door!\fForgive me. I'm EUSINE, from CELADON. I've been chasing SUICUNE for ten years."
          .. "\fTen years, and it came to you. I wanted to be angry, but how could I? That was the finest battle I've ever seen.")
        S.dark(vm)
        set("beastsMet")
        S.refresh()
        S.light(vm)
        say(vm, "SAGE: The bell was heard all over ECRUTEAK. The beasts came down from the hills to look for a trainer. For you.")
        say(vm, "EUSINE: Then perhaps the POKéMON of the rainbow will come home, too! I'd give anything to see that day."
          .. "\f{PLAYER}, thank you. I'll keep my eyes on the sky!")
        S.depart(vm, "EUSINE", man, back)
      end)
    end
    if met("HO_OH") and not get("eusineBye") and get("beastsMet") then
      return S.play(function(vm)
        set("eusineBye")
        local man, back = S.arrive(vm, "EUSINE", "SPRITE_SUPER_NERD", "PINK")
        say(vm, "EUSINE: {PLAYER}! There was a rainbow over the whole city! It was up there, wasn't it? HO-OH!"
          .. "\fMy grandfather told me about it every night. He was right, all along."
          .. "\fI'm going home to tell everybody. Maybe I'll look for a legend of my own now. Farewell!")
        S.depart(vm, "EUSINE", man, back)
      end)
    end
  end)

  lair("HO_OH", "HO_OH", "RED", "TIN_TOWER_ROOF", 9, 5, function() return get("rainbowWing") end, "Shaoooh!")

  -- Nobody passes the SAGES of the tower without its bell.
  for i, x in ipairs({ 4, 5 }) do
    S.actor { id = "GUARD" .. i, map = "ECRUTEAK_TIN_TOWER_ENTRANCE", x = x, y = 7, sprite = "SAGE", palette = "BROWN",
      when = function()
        local p = world().player
        return not bell() and kit.badge("FOG") and p and p.cellY > 7
      end,
      talk = function(vm) set("heardBell") say(vm, "SAGE: MORTY sent word that you're a fine trainer.\fBut the TIN TOWER opens only for the sound of a CLEAR BELL. Do you carry one? No? Then I'm sorry.") end }
  end

  ----------------------------------------------------------------
  -- MEWTWO, MEW and the OLD SEA MAP
  ----------------------------------------------------------------
  lair("MEWTWO", "MONSTER", "PINK", "LAIRS_CERULEAN_LAIR", 15, 7, always, "Mew!")
  S.actor { id = "SEA_MAP", map = "LAIRS_MANSION_B1F", x = 3, y = 5, sprite = "PAPER", palette = "BROWN", stance = "still",
    when = function() return not get("seaMap") end,
    talk = function(vm)
      set("seaMap")
      S.remove("SEA_MAP")
      key(vm, "OLD SEA MAP")
      say(vm, "An island is drawn on it, far from everything. In the corner somebody wrote: \"It wants to play.\""
        .. "\fA sailor might be able to read this.")
    end }
  S.actor { id = "DIARY1", map = "LAIRS_MANSION_1F", x = 5, y = 5, sprite = "PAPER", palette = "BROWN", stance = "still", when = always,
    talk = function(vm) say(vm, "A diary, scorched at the edges:\f\"Summer. Our guide led us to a clearing in the jungle. It was there, pink and small, and it laughed at us.\f\"We have a name for it now: MEW.\"") end }
  S.actor { id = "DIARY2", map = "LAIRS_MANSION_B1F", x = 14, y = 8, sprite = "PAPER", palette = "BROWN", stance = "still", when = always,
    talk = function(vm) say(vm, "A diary, scorched at the edges:\f\"Winter. MEW has a child, if you can call it that. We wrote MEWTWO on the tank.\f\"Autumn. It broke the third door today. None of us can hold it, and it knows...\"") end }
  S.actor { id = "MEW", map = "LAIRS_FARAWAY_JUNGLE", x = 11, y = 9, sprite = "FAIRY", palette = "PINK", stance = "wander",
    when = function() return not met("MEW") end,
    talk = function(vm, npc)
      S.cry("MEW")
      S.hop(vm, npc, 2)
      say(vm, "MEW: Mew! Mew!")
      say(vm, "It turns a somersault and looks at you. It wants to play!")
      if not S.fight(vm, "MEW", "MEW") then return "end" end
    end }

  ----------------------------------------------------------------
  -- CELEBI: the GS BALL, KURT and the shrine
  ----------------------------------------------------------------
  -- While another mod with a CELEBI story is on, that story goes first.
  local function ours() return not mod.find("gmarcs_gen2_celebi_time_travel") end
  local function ball() return get("gsBall") or 0 end
  local function today() return world():weekday() end

  S.actor { id = "TEALA", map = "GOLDENROD_POKECENTER_1F", x = 8, y = 3, sprite = "LINK_RECEPTIONIST", palette = "RED",
    when = function() return ours() and champion() end,
    talk = function(vm)
      say(vm, "Welcome to the WONDER TRADE desk! I'm TEALA. Our new machine trades POKéMON with people far away.")
      if ball() > 0 or met("CELEBI") then return say(vm, "The machine is being checked at the moment. We still don't know what it did that day!") end
      if not ask(vm, "TEALA: Would you like to be the first to try it?") then return say(vm, "TEALA: Come back anytime!") end
      say(vm, "TEALA: Then put a BALL on the plate, please.")
      sfx("Sfx_GiveTrademon")
      wait(vm, 60)
      S.flash(vm, 2)
      sfx("Sfx_GetTrademon")
      wait(vm, 60)
      say(vm, "TEALA: And here's your new... Huh? What's this?\fThe trade partner is called {PLAYER}. You traded with yourself?"
        .. "\fBut you're standing right here! The machine is made to reach far places.\fUnless... it reached through time?"
        .. "\fYour own POKéMON is back, safe and sound. But this BALL came with it.")
      set("gsBall", 1)
      key(vm, "GS BALL")
      say(vm, "TEALA: It has the letters G and S on it, and it won't open. Maybe somebody who makes BALLS can tell you more.")
    end }

  function kit.interrupt(w, npc)
    if not (w.map.id == "KURTS_HOUSE" and npc.def.sprite == "SPRITE_KURT" and ours()) then return false end
    if ball() == 1 and kit.flag(w, "EVENT_CLEARED_SLOWPOKE_WELL") then
      return S.play(function(vm)
        S.meet(npc)
        say(vm, "KURT: Hm? What have you got there, {PLAYER}?")
        say(vm, "{PLAYER} showed KURT the GS BALL.")
        say(vm, "KURT: I've made BALLS all my life, and I've never seen one like this!\fLet me have a good look at it. Come back tomorrow.")
        set("gsBall", 2) set("gsDay", today())
      end)
    elseif ball() == 2 then
      return S.play(function(vm)
        S.meet(npc)
        if get("gsDay") == today() then return say(vm, "KURT: I'm still checking your GS BALL. Come back tomorrow!") end
        say(vm, "KURT: {PLAYER}! I took it apart in my mind a hundred times. There's no lid, no seam, no...")
        for _ = 1, 3 do sfx("Sfx_BallWobble") wait(vm, 30) end
        say(vm, "KURT: It moved! It has been doing that since last night, and every time the wind comes from the forest!\fSomething is up. Come with me!")
        set("gsBall", 2.5)
        sfx("Sfx_Fly")
        S.dark(vm)
        sfx("Sfx_ExitBuilding")
        if vm.disappearFn then vm.disappearFn(npc.def.index + 1) end
        S.light(vm)
      end)
    end
    return false
  end
  S.trigger("AZALEA_TOWN", function()
    if ball() ~= 2.5 or not ours() then return end
    return S.play(function(vm)
      local man, back = S.arrive(vm, "KURT_OUT", "SPRITE_KURT", "BROWN")
      say(vm, "KURT: Do you hear that? The whole ILEX FOREST is restless. I haven't felt that since I was a boy."
        .. "\fHere, take your BALL back. It doesn't want to be with me.")
      set("gsBall", 3)
      key(vm, "GS BALL")
      say(vm, "KURT: Why would the forest be restless? There's only trees in there. Trees, and that little shrine...")
      S.depart(vm, "KURT_OUT", man, back)
    end)
  end)

  local function hasCelebi()
    for _, mon in ipairs(mod.game.save.party or {}) do if mon.species == "CELEBI" and not mon.egg then return true end end
    return false
  end
  local SHRINE = "ILEX_FOREST"

  local function release(vm)
    if not ask(vm, "An old shrine. Somebody still sweeps it for the guardian of the wood. There's a round hole in the door.\fInsert the GS BALL?") then return end
    set("gsBall", 4)
    say(vm, "The GS BALL fits. It clicks into place!")
    sfx("Sfx_WallOpen")
    S.shake(vm, 50)
    S.flash(vm, 3)
    local p = world().player
    local npc = S.put("CELEBI", "SPRITE_FAIRY", "GREEN", p.cellX, p.cellY - 1, "alive")
    S.glide(vm, npc, -60, -8, 70, 4)
    S.cry("CELEBI")
    wait(vm, 40)
    say(vm, "CELEBI: Biii!")
    local how = S.fight(vm, "CELEBI", "CELEBI")
    if not how then return "end" end
    local man, back = S.arrive(vm, "KURT_OUT", "SPRITE_KURT", "BROWN")
    say(vm, "KURT: The trees have gone quiet. What was that light?")
    say(vm, how == "caught" and "KURT: The voice of the forest! And it went with you, of its own will.\fTreat it well, {PLAYER}. My grandfather said it only comes when the future is bright."
      or "KURT: The voice of the forest! It's still here, somewhere between the trees.\fIf you're patient, {PLAYER}, it will show itself again.")
    if how == "caught" then say(vm, "KURT: Bring it back here one day. I believe this shrine isn't only a shrine.") end
    S.depart(vm, "KURT_OUT", man, back)
  end

  local GIOVANNI = S.team("EXECUTIVEM", "GIOVANNI", "NIDOKING 64 EARTHQUAKE SLUDGE_BOMB ICE_BEAM THUNDERBOLT,"
    .. "DUGTRIO 62 EARTHQUAKE SLASH ROCK_SLIDE SLUDGE_BOMB,MURKROW 60 DRILL_PECK FAINT_ATTACK SHADOW_BALL HAZE,"
    .. "KANGASKHAN 60 RETURN EARTHQUAKE CRUNCH ROCK_SLIDE,RHYDON 62 EARTHQUAKE ROCK_SLIDE MEGAHORN SURF,"
    .. "NIDOQUEEN 64 EARTHQUAKE SLUDGE_BOMB FIRE_BLAST CRUNCH")
  local ARMOR = S.team("EXECUTIVEM", "GIOVANNI", "MEWTWO 70 PSYCHIC_M SHADOW_BALL RECOVER BARRIER")
  local LOST_BOSS = kit.words("How can this be? Not again! Not by a child!")
  local LOST_ARMOR = kit.words("What?! The armor! It's coming apart!")

  local function leap(vm, map, x, y, dir)
    S.cry("CELEBI")
    S.flash(vm, 2)
    sfx("Sfx_WarpTo")
    world():screenFade("outWhite")
    wait(vm, 40)
    kit.warp(map, x, y, dir)
    wait(vm, 30)
    world():screenFade("inWhite")
    wait(vm, 30)
  end
  local function past(vm)
    local rival = (mod.game.save.rival or {}).name or "???"
    local home = { x = world().player.cellX, y = world().player.cellY, dir = world().player.facing }
    sfx("Sfx_Shine")
    say(vm, "The shrine is glowing!")
    local p = world().player
    local celebi = S.put("CELEBI", "SPRITE_FAIRY", "GREEN", p.cellX, p.cellY - 1, "alive")
    S.cry("CELEBI")
    S.hop(vm, celebi, 3)
    say(vm, "CELEBI came out of its BALL! It's dancing around the shrine!")
    local lyra = S.arrive(vm, "LYRA", "SPRITE_LYRA", "RED")
    say(vm, "LYRA: {PLAYER}? It's me, LYRA, from NEW BARK TOWN! Is that... CELEBI?"
      .. "\fThere's a legend about this shrine. They say CELEBI can cross time here, and take along the people it likes.")
    S.cry("CELEBI")
    say(vm, "LYRA: It's looking at us. Do you think it wants to...")
    S.remove("CELEBI")
    S.remove("LYRA")

    -- Three years ago, on the way to VICTORY ROAD.
    leap(vm, "LAIRS_PAST_ROUTE_22", 22, 5, "right")
    lyra = S.put("LYRA", "SPRITE_LYRA", "RED", 21, 5, "right")
    say(vm, "LYRA: Where are we? This looks like ROUTE 22, but it's so quiet. Shh! Somebody's there!")
    local boss = S.put("BOSS", "SPRITE_ROCKET", "BROWN", 27, 4, "right")
    local son = S.put("SON", "SPRITE_RIVAL", "RED", 26, 4, "right")
    wait(vm, 30)
    say(vm, rival .. ": You said you were the strongest in the world! And you lost to a kid!")
    S.face(boss, "left")
    say(vm, "???: Listen, son. TEAM ROCKET is finished today, not forever.\fI'll go alone. I'll train where nobody knows me, and one day I'll build it all again.")
    say(vm, rival .. ": Then you're just running away! You're all cowards. Alone you're nothing, so you hide in a crowd!"
      .. "\fI won't be like you. I'll be strong all by myself!")
    walk(vm, boss, "right 5")
    S.remove("BOSS")
    wait(vm, 30)
    S.face(son, "left")
    walk(vm, son, "down 1 left 3")
    sfx("Sfx_Bump")
    say(vm, rival .. ": What are you looking at?! Out of my way!")
    S.walkPlayer(vm, "up 1")
    S.facePlayer("down")
    walk(vm, lyra, "up 1")
    S.face(lyra, "down")
    walk(vm, son, "left 4")
    S.remove("SON")
    say(vm, "LYRA: That was " .. rival .. ", but younger! And the man called him his son. So his father is... GIOVANNI?!"
      .. "\f{PLAYER}, this is the past! CELEBI brought us three years back!")
    S.cry("CELEBI")
    say(vm, "LYRA: The light again! Hold on!")
    S.remove("LYRA")

    -- The day of the RADIO TOWER, behind a waterfall.
    leap(vm, "LAIRS_GIOVANNI_CAVE", 13, 10, "up")
    boss = S.put("BOSS", "SPRITE_ROCKET", "BROWN", 13, 5, "up")
    say(vm, "A radio crackles in the dark.")
    say(vm, "RADIO: ...TEAM ROCKET speaking! The whole tower is ours, from GOLDENROD to all of JOHTO! GIOVANNI! Boss! If you can hear this, come home!")
    say(vm, "GIOVANNI: Three years... So they kept faith. It's time.")
    wait(vm, 20)
    S.face(boss, "down")
    walk(vm, boss, "down 3")
    say(vm, "GIOVANNI: Who's there? A child, in this cave?\fThose eyes. You look at me just like the one who beat me back then."
      .. "\fNobody will stand between me and my TEAM. Not this time!")
    if not S.duel(vm, GIOVANNI, LOST_BOSS) then return "end" end
    S.put("BOSS", "SPRITE_ROCKET", "BROWN", 13, 8, "down")
    boss = S.npc("BOSS")
    say(vm, "GIOVANNI: All that training, and I'm back where I started.\fThey're calling for a boss who isn't there anymore. Let them call.")
    S.dark(vm)
    S.remove("BOSS")
    S.light(vm)
    say(vm, "RADIO: ...Boss? ...GIOVANNI? ...Please answer...")
    say(vm, "So that's why he never came to the RADIO TOWER.")

    -- Long before all that, on CINNABAR ISLAND.
    leap(vm, "LAIRS_PAST_LAB", 11, 13, "up")
    boss = S.put("BOSS", "SPRITE_ROCKET", "BROWN", 11, 8, "up")
    local two = S.put("TWO", "SPRITE_MONSTER", "PINK", 11, 5, "alive")
    local one = S.put("SCI1", "SPRITE_SCIENTIST", "BLUE", 8, 6, "right")
    local other = S.put("SCI2", "SPRITE_SCIENTIST", "BLUE", 14, 6, "left")
    say(vm, "SCIENTIST: The armor holds, sir. MEWTWO's power is up again. We can't measure it anymore.")
    say(vm, "GIOVANNI: Good. Then we need a real test. A living opponent.")
    S.face(boss, "down")
    wait(vm, 20)
    say(vm, "GIOVANNI: And here's one, right on time. I don't know how you got in here, and I don't care.\fMEWTWO! Show me what you were made for!")
    if not S.duel(vm, ARMOR, LOST_ARMOR) then return "end" end
    boss, two = S.put("BOSS", "SPRITE_ROCKET", "BROWN", 11, 8, "down"), S.put("TWO", "SPRITE_MONSTER", "PINK", 11, 5, "alive")
    one, other = S.put("SCI1", "SPRITE_SCIENTIST", "BLUE", 8, 6, "right"), S.put("SCI2", "SPRITE_SCIENTIST", "BLUE", 14, 6, "left")
    S.cry("MEWTWO")
    S.shake(vm, 50)
    say(vm, "MEWTWO: Who am I? Why am I here?\fI am nobody's weapon!")
    S.flash(vm, 2)
    sfx("Sfx_Psychic")
    say(vm, "SCIENTIST: The armor! It's tearing it off! Run!")
    walk(vm, one, "left 5")
    walk(vm, other, "right 5")
    S.remove("SCI1") S.remove("SCI2")
    S.face(boss, "up")
    say(vm, "GIOVANNI: Stop! I made you! You obey me!")
    S.cry("MEWTWO")
    sfx("Sfx_Psychic")
    walk(vm, boss, "left 6")
    S.shake(vm, 60)
    say(vm, "The walls are coming down! There's fire everywhere!")
    set("timeTravel")
    leap(vm, SHRINE, home.x, home.y, home.dir)

    lyra = S.arrive(vm, "LYRA", "SPRITE_LYRA", "RED")
    say(vm, "LYRA: {PLAYER}! You're back! CELEBI brought me home, and then you were gone, and I was so worried!"
      .. "\fGIOVANNI, MEWTWO, the lab... So that's how it all began.\fThe past can't be changed. But we know it now, and that's worth something."
      .. "\fI should get home, too. Grandpa must be looking for me. Take care of CELEBI!")
    S.dark(vm)
    S.remove("LYRA")
    S.light(vm)
  end

  mod.content.text:register("LAIRS_SHRINE_PLAIN", kit.wrap("An old shrine. Somebody still sweeps it for the guardian of the wood."))
  mod.commands:register(mod.id .. ":shrine", function(ctx)
    local vm = ctx.vm
    if ball() == 3 and not met("CELEBI") then return release(vm) end
    if hasCelebi() and not get("timeTravel") then return past(vm) end
    return say(vm, "An old shrine. Somebody still sweeps it for the guardian of the wood.")
  end)
  mod.content.map_scripts:register("LAIRS_SHRINE", { { op = "modcommand", verb = mod.id .. ":shrine", args = {} }, { op = "end" } })
  function kit.shrine(data)
    if not ours() then return end
    for _, sign in ipairs(data.gen2Maps[SHRINE].bgEvents) do
      if sign.x == 8 and sign.y == 22 then sign.scriptKey = "LAIRS_SHRINE" end
    end
  end
  -- The past has no way out but the story, so nobody may be left there.
  kit.PAST = { LAIRS_PAST_ROUTE_22 = true, LAIRS_GIOVANNI_CAVE = true, LAIRS_PAST_LAB = true }
end
