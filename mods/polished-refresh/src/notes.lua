-- What somebody has told you and what hasn't happened yet, for a notepad.
-- `mod.exports.notes()` gives a list of { id, title, text, group }; a hint is in it
-- from the moment it was said until its event is over. Nothing here changes the save.
return function(kit)
  local mod, S = kit.mod, kit.Stage
  local get, met, caught, recall = S.get, kit.isMet, kit.isCaught, kit.recall
  local BEASTS = { "RAIKOU", "ENTEI", "SUICUNE" }
  local ORDER = { "RAIKOU", "ENTEI", "SUICUNE", "ARTICUNO", "ZAPDOS", "MOLTRES", "LUGIA", "HO_OH", "MEWTWO", "MEW", "CELEBI" }

  local function left(list, test)
    local out = {}
    for _, id in ipairs(list) do if not test(id) then out[#out + 1] = S.name(id) end end
    return out
  end
  local function join(names)
    if #names < 2 then return names[1] or "" end
    return table.concat(names, ", ", 1, #names - 1) .. " and " .. names[#names]
  end

  local function legends(note)
    local function flag(name) return kit.flag(mod.game.world, name) end
    for _, id in ipairs(ORDER) do
      if recall("roams_" .. id) and not caught(id) then
        note("roams_" .. id, S.name(id), S.name(id) .. " got away. It roams " .. kit.legends[id].near .. " now.")
      end
    end
    if get("heardBell") and not flag("EVENT_CLEARED_RADIO_TOWER") then
      note("bell", "TIN TOWER", "SAGE in ECRUTEAK: The TIN TOWER opens only for the sound of a CLEAR BELL.")
    end
    local waiting = left(BEASTS, met)
    if get("sawBeasts") and #waiting > 0 then
      note("beasts", "TIN TOWER", "The CLEAR BELL rang. On the ground floor of the TIN TOWER wait " .. join(waiting) .. ".")
    end
    if get("heardHoOh") and not get("rainbowWing") and not met("HO_OH") then
      local missing = left(BEASTS, caught)
      note("trust", "HO-OH", #missing > 0 and "SAGE in the TIN TOWER: It comes to somebody whom all three trust. Still to catch: " .. join(missing) .. "."
        or kit.champion() and "SAGE in the TIN TOWER: All three trust you. Come back to us."
        or "SAGE in the TIN TOWER: Beat the ELITE FOUR, then come back to us.")
    end
    if get("rainbowWing") and not met("HO_OH") then
      note("hooh", "HO-OH", "SAGE in the TIN TOWER: It's waiting for you on the roof.")
    end
    if get("metLawrence") and not get("orangeTicket") then
      note("ferry", "SHAMOUTI ISLAND", "LAWRENCE in VERMILION: The SEAGALLOP FERRY sails to SHAMOUTI ISLAND. A legend was said to live there.")
    end
    if get("lawrenceZapdos") and not met("ZAPDOS") then
      note("zapdos", "ZAPDOS", "LAWRENCE on ROUTE 10: It's on the roof of ROCK TUNNEL. The way up is inside.")
    end
    if get("lawrenceAngry") and not get("silverWing") then
      note("shrine", "LAWRENCE", "LAWRENCE waits behind the forest of SHAMOUTI ISLAND, by the broken shrine. The ferry leaves from VERMILION CITY.")
    end
    if get("silverWing") and not met("LUGIA") then
      note("lugia", "LUGIA", "LAWRENCE on SHAMOUTI ISLAND: Take the SILVER WING to the chamber under a waterfall in the WHIRL ISLANDS.")
    end
    if get("seaMap") and not get("sailedFaraway") then
      note("seamap", "OLD SEA MAP", "Written on the map: \"It wants to play.\" A sailor of the SEAGALLOP FERRY in VERMILION might read it.")
    elseif get("sailedFaraway") and not met("MEW") then
      note("mew", "FARAWAY ISLAND", "On the OLD SEA MAP: \"It wants to play.\" Look in the jungle of FARAWAY ISLAND.")
    end
    if not mod.find("gmarcs_gen2_celebi_time_travel") and not met("CELEBI") then
      local ball = get("gsBall") or 0
      if ball == 1 then
        note("gsball", "GS BALL", "TEALA in GOLDENROD: Somebody who makes BALLS can tell you more. KURT lives in AZALEA TOWN.")
      elseif ball == 2 then
        note("gsball", "GS BALL", "KURT in AZALEA TOWN: Let me have a good look at the GS BALL. Come back tomorrow.")
      elseif ball == 3 then
        note("gsball", "GS BALL", "KURT in AZALEA TOWN: ILEX FOREST is restless. There's only trees in there, and that little shrine.")
      end
    end
  end

  local function story(note)
    if get("heardBlaine") and not kit.eventSet(kit.LAB_DONE) then
      note("lab", "CINNABAR LAB", "BLAINE on CINNABAR: Something still hums in the cellar under the volcano. The way in is by the sign.")
    elseif get("heardBlaine") and not kit.eventSet(kit.LAB_REWARD) then
      note("lab", "BLAINE", "The hum under CINNABAR has stopped. BLAINE is waiting outside.")
    end
    if get("fossilLab") then
      local kept = mod.game.save.newGamePlus and mod.game.save.newGamePlus.kept or {}
      local have, missing = {}, {}
      for _, one in ipairs(kit.FOSSILS) do
        if get("fossil" .. one.key) then have[#have + 1] = one.name end
        if not caught(one.species) or kept[one.species] then missing[#missing + 1] = S.name(one.species) end
      end
      if #have > 0 then
        note("fossil", "DR.CORA", "DR.CORA in the RESEARCH CENTER of the RUINS OF ALPH can wake up what is in your " .. join(have) .. ".")
      elseif #missing > 0 then
        note("fossil", "FOSSILS", "DR.CORA at the RUINS OF ALPH: Fossils lie in the dig under UNION CAVE. Not woken up yet: " .. join(missing) .. ".")
      end
    end
    local trades = get("heardStudents") and kit.tradesLeft() or {}
    if #trades > 0 then
      note("students", "CIANWOOD TRADE", "Students of CHUCK in CIANWOOD CITY trade " .. join(trades) .. ".")
    end
    if get("stampCard") and not get("stampPrize") then
      local beaches = kit.stampsLeft()
      note("stamps", "STAMP CARD", #beaches > 0 and "GUIDE on SHAMOUTI ISLAND: Set foot on every beach for a prize. Still to visit: " .. join(beaches) .. "."
        or "The STAMP CARD is full. The GUIDE in the TOURIST HOUSE of SHAMOUTI ISLAND has a prize for it.")
    end
    if (get("heardSong") or kit.orbs() > 0) and not get("songDone") then
      local bowls = {}
      for _, isle in ipairs(kit.ISLES) do if not get("orb" .. isle.key) then bowls[#bowls + 1] = isle.key:lower() end end
      note("song", "SONG OF SHAMOUTI", #bowls == 0 and "You carry all three treasures. The shrine lies in the forest north of the town of SHAMOUTI."
        or (get("heardSong") and "MARIS on WARM BEACH: " or "") .. "The three treasures of SHAMOUTI belong in the shrine in the forest. Still in a bowl on its island, south of the town: "
          .. join(bowls) .. ".")
    elseif get("heardIvy") and not get("songDone") then
      note("song", "NAVEL ROCK", "PROF.IVY on VALENCIA: Every current bends around NAVEL ROCK. The way in is in a song of SHAMOUTI ISLAND.")
    end
    if get("tideChart") and not get("sailedNAVEL") then
      note("navel", "TIDE CHART", "ELDER of SHAMOUTI: The ferry man can read the TIDE CHART. It shows the way to NAVEL ROCK.")
    elseif get("sailedNAVEL") and not get("metLeaf") then
      note("navel", "NAVEL ROCK", "ELDER of SHAMOUTI: Whatever waits at the top of NAVEL ROCK has waited long.")
    end
    if get("heardWarden") and not get("wardenBeaten") then
      note("warden", "SAFARI ZONE", get("metWarden") and "The WARDEN of the SAFARI ZONE waits for a battle in his house in the western thicket."
        or "OFFICER at the SAFARI ZONE: The WARDEN has a house in the western thicket that is not on the map.")
    end
    if (get("heardHideout") or get("liftFound")) and kit.leadersBeaten() < 3 then
      local left = {}
      for _, one in ipairs(kit.LEADERS) do if not get("beat" .. one.id) then left[#left + 1] = one.id end end
      note("hideout", "CELADON CELLAR", get("liftFound") and "Three trainers train on the lowest floor under the GAME CORNER of CELADON CITY. Not beaten yet: " .. join(left) .. "."
        or "Owner of the GAME CORNER: Three trainers rent the old cellar in CELADON CITY. The way down is behind the poster on the back wall.")
    end
    if get("heardTunnel") and not get("magnet4") then
      note("tunnel", "MAGNET TUNNEL", "Chief of the MAGNET TUNNEL: Each crane carries one lodestone between two passages. The crane in the north room moves the stone south of the eastern hall.")
    end
    if get("heardHollow") and not kit.eventSet(kit.COAST_FLAGS.HOLLOW_ITEM) then
      note("hollow", "CHERRYGROVE BAY", "Fisher in CHERRYGROVE BAY: A hole in the rock of the island lies behind a small tree. Something in there sings.")
    end
    if get("heardGoggles") and not get("goggles") then
      note("goggles", "RUGGED ROAD", "Guard in the gatehouse on ROUTE 39: Nobody passes without goggles. His spare pair fell into the water beside the pier of OLIVINE PORT.")
    end
    if get("heardAmi") and not get("amiBeaten") then
      note("ami", "SNOWTOP MOUNTAIN", "AMI inside SNOWTOP MOUNTAIN dances only for somebody who has beaten all five KIMONO GIRLS in the theater of ECRUTEAK CITY.")
    end
    if get("heardSinjoh") and not get("sinjohSeen") then
      note("sinjoh", "RUINS OF ALPH", "Scientist in the RUINS OF ALPH: A fifth chamber lies behind the crack beside the KABUTO chamber. It opens when all four stone puzzles are done.")
    end
    if get("metCYNTHIA") and not get("beatCYNTHIA") then
      note("cynthia", "SINJOH RUINS", "CYNTHIA waits on the MYSTRI STAGE of the SINJOH RUINS for a CHAMPION. The panel in the fifth chamber of the RUINS OF ALPH leads there.")
    end
    if get("metSTEVEN") and not get("beatSTEVEN") then
      note("steven", "EMBEDDED TOWER", "STEVEN waits in the EMBEDDED TOWER, behind the middle cave of ROUTE 47, for a CHAMPION.")
    end
    if get("eggShown") and not get("eggTaken") then
      note("egg", "MYSTRI STAGE", "An EGG lies on the MYSTRI STAGE of the SINJOH RUINS. It needs a free place in the party.")
    end
    if get("metAldo") and not get("sailedBay") then
      note("aldo", "GOLDENROD HARBOR", "ALDO at GOLDENROD HARBOR sails to CHERRYGROVE BAY, where the berries grow, whenever somebody asks.")
    end
    if get("heardFour") and kit.campusFour() < 4 then
      local F, where = kit.CAMPUS_FLAGS, {}
      for _, one in ipairs({ { "COREY", "the CAFETERIA" }, { "RAYMOND", "CLASSROOM 4" }, { "NEESHA", "the LOUNGE" }, { "FERGUS", "the POOL" } }) do
        if not kit.eventSet(F[one[1]]) then where[#where + 1] = one[2] end
      end
      note("uniFour", "UNIVERSITY", "PRINCIPAL in CELADON: Beat my four best students and I will have something for you. Still unbeaten: in " .. join(where) .. ".")
    elseif get("heardFour") and not get("uniPrize") then
      note("uniFour", "UNIVERSITY", "All four best students of CELADON UNIVERSITY are beaten. The PRINCIPAL has something for you.")
    end
    if get("heardTest") and not get("uniKarp") then
      note("uniTest", "HYPER TEST", get("testPassed") and "You passed the HYPER TEST. WESTWOOD's MAGIKARP needs a free place in the party."
        or "WESTWOOD at CELADON UNIVERSITY: Five right answers in my HYPER TEST earn a MAGIKARP that knows DRAGON RAGE. Try as often as you like.")
    end
    for _, one in ipairs({ { "tower", "BATTLE TOWER", "PALMER, the TOWER TYCOON", "BATTLE TOWER behind ROUTE 40" },
      { "factory", "BATTLE FACTORY", "THORTON, the FACTORY HEAD", "BATTLE FACTORY in VERMILION" } }) do
      local key = one[1]
      if get(key .. "Boss") and not get(key .. "Prize") then
        note(key, one[2], "You beat " .. one[3] .. ". His prize waits with the attendant in the " .. one[4] .. ".")
      elseif (get(key .. "Told") or get(key .. "Tried")) and not get(key .. "Boss") then
        note(key, one[2], "Seven wins in a row in the " .. one[4] .. " earn 3 BP. Win three runs without a break and " .. one[3]
          .. ", comes for the last battle. Runs so far: " .. (tonumber(get(key .. "Runs")) or 0) .. ".")
      end
    end
    if not kit.johtoOn then return end
    if get("lyraHello") and not get("lyraFirst") and not kit.flag(mod.game.world, "EVENT_GOT_MYSTERY_EGG_FROM_MR_POKEMON") then
      note("elm", "PROF.ELM", "LYRA in NEW BARK TOWN: PROF.ELM wants to see us both. The lab is the big house.")
    end
    if get("lyraWarning") and not kit.flag(mod.game.world, "EVENT_CLEARED_SLOWPOKE_WELL") then
      note("slowpoke", "SLOWPOKE", "LYRA on ROUTE 32: There isn't one SLOWPOKE left in AZALEA TOWN, and somebody in black is behind it.")
    end
    if get("lyraCoin") and not get("petrelGate") then
      note("yellow", "YELLOW FOREST", "LYRA in OLIVINE: A cave in the cliffs north of CIANWOOD leads to a forest full of PIKACHU. People in black closed it.")
    end
    if get("lyraMortar") and not kit.badge("GLACIER") then
      note("mahogany", "MAHOGANY TOWN", "LYRA on ROUTE 42: The next GYM is in MAHOGANY TOWN. In the shop there everybody whispers.")
    end
    if get("lyraGoodbye") and not kit.champion() then
      note("league", "THE LEAGUE", "LYRA in NEW BARK TOWN: Beyond the water is the road to the LEAGUE. Go and become the CHAMPION!")
    end
    if get("lyraSetsOut") and not get("lyraChampion") then
      local stop = kit.tour()
      note("lyra", "LYRA", stop and "LYRA: I'm off to win all eight BADGES. Come and see me at the GYM in " .. stop .. "!"
        or "LYRA: Eight BADGES for me, too! Next stop: INDIGO PLATEAU. Will you come?")
    end
  end

  function mod.exports.notes()
    local out = {}
    if not (mod.game and mod.game.save and mod.game.world) then return out end
    local function into(group)
      return function(id, title, text) out[#out + 1] = { id = id, title = title, text = text, group = group } end
    end
    if kit.legendsOn then legends(into("LEGENDS")) end
    story(into("STORY"))
    return out
  end
end
