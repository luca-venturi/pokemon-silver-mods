-- Old stones and two old friends. Under UNION CAVE lie three kinds of fossils,
-- and DR.CORA in the RESEARCH CENTER of the RUINS OF ALPH wakes them up, where
-- Polished Crystal does it: OMANYTE, KABUTO and AERODACTYL.
-- In CIANWOOD CITY two students of the GYM trade away a HITMONLEE and a HITMONCHAN.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, wait, get, set = S.say, S.ask, S.wait, S.get, S.set
  local trainer, ball, person = R.trainer, R.ball, R.person
  local world = S.world

  -- Event flags 2024 to 2030 and trades 40 and 41. Never renumber these.
  local F = { DIG1 = 2024, DIG2 = 2025, DIG3 = 2026, BALL1 = 2027, BALL2 = 2028 }
  local LATER = 45
  local LEVEL = 15
  local FOSSILS = {
    { key = "HELIX", name = "HELIX FOSSIL", species = "OMANYTE", x = 5, y = 20, look = "A spiral as big as your hand shows in the rock." },
    { key = "DOME", name = "DOME FOSSIL", species = "KABUTO", x = 38, y = 20, look = "Something round and smooth sticks out of the rock, like a shield." },
    { key = "AMBER", name = "OLD AMBER", species = "AERODACTYL", x = 38, y = 3, look = "A golden stone glows in the wall. There's a shadow inside it." },
  }
  kit.FOSSILS = FOSSILS
  local function held(one) return get("fossil" .. one.key) end

  -- For Silver 251: what a fossil gives, so it need not live in the wild.
  function mod.exports.fossils()
    local out = {}
    for _, one in ipairs(FOSSILS) do out[one.species] = true end
    return out
  end

  ----------------------------------------------------------------
  -- The dig under UNION CAVE
  ----------------------------------------------------------------
  local dig = {
    trainer { 12, 15, "SPRITE_POKEFAN_M", "down", 3, "HIKER", "BORIS", "GEODUDE 10,ONIX 12", F.DIG1,
      "Mind the ropes! Every stone down here has a number!", "You knocked over number forty!",
      "DR.CORA at the RUINS OF ALPH pays us by the fossil. The spiral ones turn up right in this chamber.", later = LATER },
    trainer { 28, 19, "SPRITE_SUPER_NERD", "right", 4, "SUPER_NERD", "EDWIN", "SANDSHREW 11,CUBONE 11,GEODUDE 12", F.DIG2,
      "I read every book about the ancient sea. Ask me anything! Or battle me!", "That wasn't in the books!",
      "This cave was the bottom of a sea once. The round shells in the east wall prove it.", later = LATER },
    trainer { 32, 8, "SPRITE_POKEFAN_M", "down", 3, "HIKER", "ANSELM", "GEODUDE 12,GEODUDE 12,GRAVELER 14", F.DIG3,
      "The golden stones are in here. Mine! I saw them first!", "All right. There's enough for both of us.",
      "Hold the amber up to the lamp. See the wing in there? Something flew over that old sea.", later = LATER },
    ball(14, 3, "GREAT_BALL", F.BALL1), ball(27, 3, "NUGGET", F.BALL2),
  }
  for i, object in ipairs(dig) do object.index = i end
  mod.content.maps:patch("LAIRS_FOSSIL_DIG", { objects = dig })

  local function received(vm, text)
    S.sfx("Sfx_KeyItem")
    say(vm, text)
  end
  for _, one in ipairs(FOSSILS) do
    S.actor { id = "FOSSIL_" .. one.key, map = "LAIRS_FOSSIL_DIG", x = one.x, y = one.y, sprite = "ROCK", palette = "BROWN",
      stance = "still", when = function() return not held(one) end,
      talk = function(vm)
        if not ask(vm, one.look .. "\fPull it out?") then return end
        set("fossil" .. one.key)
        S.sfx("Sfx_RockSmash")
        wait(vm, 20)
        S.remove("FOSSIL_" .. one.key)
        received(vm, "{PLAYER} found " .. (one.key == "AMBER" and "an " or "a ") .. one.name .. "!")
        say(vm, get("fossilLab") and "DR.CORA at the RUINS OF ALPH will want to see this."
          or "Somebody who knows old stones should have a look at it.")
      end }
  end

  ----------------------------------------------------------------
  -- DR.CORA's corner of the RESEARCH CENTER at the RUINS OF ALPH. In 1.2 she had
  -- a lab of her own in VIOLET CITY; its map stays, so that a save made in it loads.
  ----------------------------------------------------------------
  local function revive(vm, one, who)
    local save = mod.game.save
    if #(save.party or {}) >= 6 then
      say(vm, who .. ": Oh, but your party is full. It will want to walk beside you when it wakes up! Make room and come back.")
      return false
    end
    say(vm, who .. ": Stand back, please. And don't touch the big lever!")
    S.dark(vm)
    S.sfx("Sfx_Boot_Pc")
    wait(vm, 60)
    S.sfx("Sfx_Shine")
    wait(vm, 40)
    S.light(vm)
    set("fossil" .. one.key, false)
    world():givePoke(mod.game.data.pokemon[one.species].index, LEVEL, 0)
    S.cry(one.species)
    wait(vm, 30)
    S.sfx("Sfx_CaughtMon")
    say(vm, "The " .. one.name .. " is breathing!\f{PLAYER} received " .. S.name(one.species) .. "!")
    say(vm, who .. ": Look at it! The last time one of these opened its eyes, there were no people to see it.\fBe good to it. The world is new to it.")
    return true
  end
  -- Offers the machine for every fossil you carry. True if you had one, nil if the party was full.
  function kit.wakeFossils(vm, who)
    local any = false
    for _, one in ipairs(FOSSILS) do
      if held(one) then
        any = true
        if ask(vm, who .. ": Is that... " .. (one.key == "AMBER" and "OLD AMBER" or "a " .. one.name) .. "! May I put it in the machine?") then
          if not revive(vm, one, who) then return nil end
        else
          say(vm, who .. ": I understand. It is pretty. But it would be prettier alive!")
        end
      end
    end
    return any
  end
  local CENTER = "RUINS_OF_ALPH_RESEARCH_CENTER"
  S.actor { id = "DR_CORA", map = CENTER, x = 0, y = 2, sprite = "TEACHER", palette = "RED", stance = "right",
    when = function() return true end,
    talk = function(vm)
      if not get("fossilLab") then
        set("fossilLab")
        say(vm, "Oh! A visitor for my corner! I'm DR.CORA.\fEverybody in this house studies the walls of the RUINS. I study what lies under the floor."
          .. "\fLong ago all of this was sea. What swam in it turned to stone, and my machine can turn stone back into POKéMON!"
          .. "\fMy diggers found three kinds in the dig under UNION CAVE, south of here on ROUTE 32. The ladder is on the first floor, on the way to the south exit."
          .. "\fI can't leave the machine alone. If you bring me a fossil, what wakes up is yours!")
      end
      local any = kit.wakeFossils(vm, "DR.CORA")
      if any == nil then return end
      if not any then
        say(vm, "DR.CORA: Spirals, round shells and golden stones. They all lie in the dig under UNION CAVE, on ROUTE 32."
          .. "\fThe rock gives up a new one every time, so come back as often as you like!")
      end
    end }
  -- Whoever saved in the old lab wakes up in the same spot of the real one.
  S.trigger("LAIRS_FOSSIL_LAB", function(x, y)
    return S.play(function(vm)
      local w = world()
      local def = mod.game.data.gen2Maps[CENTER]
      local free = not (x == 0 and y == 2)
      for _, object in ipairs(def.objects) do if object.x == x and object.y == y then free = false end end
      S.dark(vm)
      kit.warp(CENTER, free and x or 3, free and y or 6, w.player.facing or "up")
      wait(vm, 20)
      S.light(vm)
      say(vm, "DR.CORA has moved her machine into the RESEARCH CENTER of the RUINS OF ALPH.")
    end)
  end)

  ----------------------------------------------------------------
  -- Two students of CHUCK
  ----------------------------------------------------------------
  local TRADES = {
    { id = 40, dialog = "TRADE_DIALOGSET_COLLECTOR", give = "MACHOP", get = "HITMONLEE", nickname = "STRIDE", dvs = { 0x96, 0x66 },
      item = "GOLD_BERRY", otId = 40417, otName = "TORU", gender = "TRADE_GENDER_EITHER" },
    { id = 41, dialog = "TRADE_DIALOGSET_HAPPY", give = "MANKEY", get = "HITMONCHAN", nickname = "KNUCKLE", dvs = { 0x69, 0x66 },
      item = "GOLD_BERRY", otId = 41833, otName = "GENJI", gender = "TRADE_GENDER_EITHER" },
  }
  local function trader(x, y, face, number)
    return person(x, y, "SPRITE_BLACK_BELT", face, "BROWN", R.script {
      R.act("students"), { op = "faceplayer" }, { op = "opentext" }, { op = "trade", trade = number }, { op = "waitbutton" }, { op = "closetext" } })
  end
  -- For the notepad: you know what they are looking for.
  function R.acts.students() set("heardStudents") end
  function kit.tradesLeft()
    local done, out = mod.game.save.tradeFlags or {}, {}
    for _, one in ipairs(TRADES) do
      if not done[one.id] then out[#out + 1] = "a " .. S.name(one.get) .. " for a " .. S.name(one.give) end
    end
    return out
  end
  local students = { trader(19, 45, "down", 40), trader(21, 45, "down", 41) }

  local function build(data)
    R.place(data.gen2Maps.CIANWOOD_CITY, students)
  end
  local function sync()
    local w = world() or mod.game.world
    local rows = w and w.eventTables and w.eventTables.trades
    if not rows then return end
    for _, one in ipairs(TRADES) do
      one.giveIndex, one.getIndex = mod.game.data.pokemon[one.give].index, mod.game.data.pokemon[one.get].index
      rows[one.id + 1] = one
    end
  end
  return { build = build, sync = sync }
end
