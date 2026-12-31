-- The road past the League: Viridian Forest is back, and the last of TEAM
-- ROCKET dig under Cinnabar. Places and people are map records like the game's
-- own; progress is kept in event flags the cartridge never used, the same ones
-- the earlier mod "New Places & Rocket Story" used, so its saves carry on.
return function(kit)
  local mod = kit.mod
  local Land = kit.Land
  local World = require("src.world.gen2.World")
  local FieldMoves = require("src.world.gen2.FieldMoves")

  -- Event flags 1932 to 2047 are free on the cartridge. Never renumber these.
  local F = { BUG1 = 1960, BUG2 = 1961, BUG3 = 1962, BUG4 = 1963, G1 = 1964, G2 = 1965, G3 = 1966,
    LEAF = 1968, ELIXER = 1969, POWDER = 1970, V1 = 1972, V2 = 1973, V3 = 1974, V4 = 1975, HIKER = 1976,
    S1 = 1977, S2 = 1978, S3 = 1979, FIRE = 1980, CHARCOAL = 1981, REVIVE = 1982, CANDY = 1983,
    FOREST_WON = 1984, GUARD_WON = 1985, BOSS_WON = 1986, DONE = 1987, REWARD = 1988, RANGER = 1989,
    QUAKE = 1990, NUGGET = 1991,
    -- set while the people that carry them are away
    HIDE_FOREST = 1995, HIDE_GUARD = 1996, HIDE_BLAINE = 1997, HIDE_LAB = 1998 }
  local PAL = { RED = 8, BLUE = 9, GREEN = 10, BROWN = 11 }
  local FACE = { down = 6, up = 7, left = 8, right = 9 }
  local LOOK_AROUND = 3
  local FOREST_MARK, VOLCANO_MARK = 120, 121

  ----------------------------------------------------------------
  -- Words and scripts
  ----------------------------------------------------------------
  local count = 0
  local function words(text)
    count = count + 1
    local key = "SILVER_ROAD_TEXT_" .. count
    mod.content.text:register(key, kit.wrap(text))
    return key
  end
  local function script(rows)
    count = count + 1
    local key = "SILVER_ROAD_SCRIPT_" .. count
    rows[#rows + 1] = { op = "end" }
    mod.content.map_scripts:register(key, rows)
    return key
  end
  local function add(rows, more) for _, row in ipairs(more) do rows[#rows + 1] = row end return rows end
  local function says(text)
    return { { op = "opentext" }, { op = "writetext", text = words(text) }, { op = "waitbutton" },
      { op = "closetext" } }
  end
  local function talk(text) return script(add({ { op = "faceplayer" } }, says(text))) end
  local function read(text) return script(says(text)) end

  -- Rows this mod runs itself.
  local acts = {}
  mod.commands:register(mod.id .. ":road", function(ctx, name) return acts[name](ctx.vm) end)
  local function act(name) return { op = "modcommand", verb = mod.id .. ":road", args = { name } } end

  ----------------------------------------------------------------
  -- Trainers. Their number in the class starts high, clear of other mods.
  ----------------------------------------------------------------
  local CLASS = { BUG_CATCHER = 36, GRUNTM = 31, GRUNTF = 66, SCIENTIST = 20, HIKER = 0, EXECUTIVEM = 51,
    EXECUTIVEF = 55 }
  for class in pairs(CLASS) do
    local record = mod.content.trainers:get(class)
    CLASS[class] = assert(record and record.index, class)
  end
  local TEAMS, used = {}, {}
  local function team(class, name, list)
    used[class] = (used[class] or 200) + 1
    local party = {}
    for species, level, moves in list:gmatch("([%u%d_]+) (%d+)([^,]*)") do
      local row = { species = species, level = tonumber(level) }
      for move in moves:gmatch("[%u_%d]+") do
        row.moves = row.moves or {}
        row.moves[#row.moves + 1] = move
      end
      party[#party + 1] = row
    end
    TEAMS[#TEAMS + 1] = { class = class, member = used[class], record = { id = "SILVER_ROAD_" .. class .. used[class],
      index = used[class], name = name, party = party,
      trainerType = party[1].moves and "TRAINERTYPE_MOVES" or "TRAINERTYPE_NORMAL" } }
    return used[class]
  end

  local function person(x, y, sprite, face, palette, scriptKey, flag)
    return { x = x, y = y, sprite = sprite, movement = FACE[face] or LOOK_AROUND, palette = PAL[palette] or 0,
      radius = { x = 0, y = 0 }, hours = { -1, -1 }, type = 0, sight = 0, script = 0, scriptKey = scriptKey,
      eventFlag = flag or 65535 }
  end
  local function trainer(x, y, sprite, face, sight, class, name, list, event, seen, lost, after, flag)
    local palette = class == "GRUNTF" and "RED" or class == "BUG_CATCHER" and "BROWN"
      or class == "SCIENTIST" and "BLUE" or class == "HIKER" and "BROWN" or nil
    local key = script(add({ { op = "endifjustbattled" } }, says(after)))
    local who = person(x, y, sprite, face, palette, key, flag)
    who.type, who.sight = 2, sight
    who.trainer = { class = CLASS[class], member = team(class, name, list), event = event, scriptKey = key,
      seenText = words(seen), winText = words(lost) }
    return who
  end
  local function ball(x, y, item, event)
    local record = assert(mod.content.items:get(item), item)
    local who = person(x, y, "SPRITE_POKE_BALL", "down", nil, nil, event)
    who.movement, who.type = 1, 1
    who.itemball = { item = record.index, quantity = 1 }
    return who
  end
  local function sign(x, y, text) return { x = x, y = y, kind = 0, script = 0, scriptKey = read(text) } end
  local function warp(x, y, map, number) return { x = x, y = y, destMap = map, destWarp = number } end

  -- A battle somebody talks you into; `won` is what follows it.
  local function duel(before, class, name, list, lost, won, done)
    local rows = { { op = "faceplayer" } }
    if done then add(rows, { { op = "checkevent", event = done }, { op = "iftrue", script = won } }) end
    add(rows, says(before))
    add(rows, { { op = "winlosstext", winText = words(lost) },
      { op = "loadtrainer", class = CLASS[class], member = team(class, name, list) },
      { op = "startbattle" }, { op = "reloadmapafterbattle" } })
    return script(add(rows, won))
  end

  ----------------------------------------------------------------
  -- Viridian Forest
  ----------------------------------------------------------------
  local forest = {
    trainer(22, 43, "SPRITE_BUG_CATCHER", "left", 4, "BUG_CATCHER", "MILO", "BUTTERFREE 48,BEEDRILL 48,PINSIR 50",
      F.BUG1, "You came in through the south gate? Then you're in my part of the forest!",
      "My net has a hole in it!", "They say this forest was cut down once. Look how fast it grew back!"),
    trainer(25, 30, "SPRITE_BUG_CATCHER", "right", 4, "BUG_CATCHER", "TED", "VENOMOTH 49,PARASECT 49",
      F.BUG2, "Shh! There's a PIKACHU in that tree!", "You scared it off!",
      "PIKACHU live here. Walk slowly and be patient."),
    trainer(6, 25, "SPRITE_BUG_CATCHER", "right", 4, "BUG_CATCHER", "OTIS", "ARIADOS 48,LEDIAN 48,YANMA 49,SCIZOR 50",
      F.BUG3, "I've been lost since Tuesday. Battle me anyway!", "And I'm still lost!",
      "The gate to PEWTER is in the northwest. I think. Maybe."),
    trainer(32, 12, "SPRITE_BUG_CATCHER", "up", 5, "BUG_CATCHER", "HUGO", "HERACROSS 52,FORRETRESS 51",
      F.BUG4, "My HERACROSS moves whole trees!", "But it couldn't move you!",
      "Bug POKéMON get strong so early. People just stop raising them."),
    trainer(18, 13, "SPRITE_ROCKET", "right", 3, "GRUNTM", "GRUNT", "RATICATE 53,GOLBAT 53,WEEZING 54",
      F.G1, "Hey! This path is closed! TEAM ROCKET business!", "Closed... for repairs...",
      "TEAM ROCKET broke up? Sure. That's what we want you to think.", F.HIDE_FOREST),
    trainer(14, 6, "SPRITE_ROCKET", "left", 4, "GRUNTM", "GRUNT", "MUK 54,ARBOK 54",
      F.G2, "You didn't see a thing! No boxes, no museum, no us!", "Did I say museum?",
      "The boss lady is in the clearing. She'll eat you alive.", F.HIDE_FOREST),
    trainer(27, 7, "SPRITE_ROCKET_GIRL", "down", 4, "GRUNTF", "GRUNT", "PERSIAN 54,VILEPLUME 54,CROBAT 55",
      F.G3, "Trees everywhere and you still found us?", "I hate forests!",
      "It took us two nights to get that box out of PEWTER.", F.HIDE_FOREST),
    person(20, 3, "SPRITE_ROCKET_GIRL", "down", "RED", duel(
      "So it's you. The brat who shut down the RADIO TOWER. "
      .. "\fEverybody went home that day. I didn't."
      .. "\fThis box comes from PEWTER's museum. Nobody there knew what they had: papers from the old lab on CINNABAR."
      .. "\fYou won't get the chance to read them!",
      "EXECUTIVEF", "EXECUTIVE",
      "ARBOK 60 GLARE CRUNCH SLUDGE_BOMB EARTHQUAKE,VILEPLUME 60 SLEEP_POWDER PETAL_DANCE SLUDGE_BOMB MOONLIGHT,"
      .. "MURKROW 60 DRILL_PECK FAINT_ATTACK SHADOW_BALL HAZE,HOUNDOOM 62 FLAMETHROWER CRUNCH SHADOW_BALL ROAR",
      "Again?! By a kid?!",
      add(says("Keep the box. I've read it all, and so has he."
        .. "\fThe volcano burned the island. But the cellar of the old lab lies deeper than the lava ever ran."
        .. "\fWe're digging already. You're too late!"),
        { act("dark"), act("forestWon"),
          act("light") })), F.HIDE_FOREST),
    ball(2, 13, "LEAF_STONE", F.LEAF), ball(28, 27, "MAX_ELIXER", F.ELIXER), ball(19, 33, "SILVERPOWDER", F.POWDER),
  }
  -- The ranger knows how far you are.
  forest[#forest + 1] = person(13, 43, "SPRITE_GRAMPS", "right", "GREEN", script {
    { op = "faceplayer" }, { op = "checkevent", event = F.RANGER },
    { op = "iftrue", script = says("Listen to that. Only leaves and wings. Thank you, young one.") },
    { op = "checkevent", event = F.FOREST_WON },
    { op = "iftrue", script = add(says("They ran past me as if the trees were after them!"
      .. "\fCINNABAR, you say? I saw that mountain burn from here. Whoever digs there digs for trouble."
      .. "\fTake this with you."), { { op = "opentext" },
        { op = "verbosegiveitem", item = mod.content.items:get("MAX_REVIVE").index, quantity = 1 },
        { op = "iffalse", script = { { op = "closetext" } } },
        { op = "setevent", event = F.RANGER }, { op = "closetext" } }) },
    { op = "checkevent", event = F.HIDE_FOREST },
    { op = "iftrue", script = says("I look after VIRIDIAN FOREST. It needs forty years to grow, and it did it in three."
      .. "\fTake the north path to PEWTER, or stay a while.") },
    { op = "opentext" }, { op = "writetext", text = words("People in black came through at night, with a box between them."
      .. "\fThey're in the clearing up north, east of the PEWTER gate. My old legs are no use. Will you go?") },
    { op = "waitbutton" }, { op = "closetext" } })

  local function officer(calm, alarm, over)
    return script { { op = "faceplayer" }, { op = "checkevent", event = F.FOREST_WON },
      { op = "iftrue", script = says(over) }, { op = "checkevent", event = F.HIDE_FOREST },
      { op = "iftrue", script = says(calm) }, { op = "opentext" }, { op = "writetext", text = words(alarm) },
      { op = "waitbutton" }, { op = "closetext" } }
  end

  ----------------------------------------------------------------
  -- Cinnabar: the dig, the volcano and the cellar
  ----------------------------------------------------------------
  local guard = person(8, 6, "SPRITE_ROCKET", "down", nil, duel(
    "Beat it, kid! This is a, uh, a building site!\fWhere's your helmet? No helmet, no entry!",
    "GRUNTM", "GRUNT", "RATICATE 57,WEEZING 57,GOLBAT 58,MUK 58", "My helmet!",
    add(says("Fine! Go in! See if I care when the lava gets you!"), {
      { op = "setevent", event = F.GUARD_WON }, act("dark"), act("sync"),
      act("light") })), F.HIDE_GUARD)

  local blaine = person(13, 13, "SPRITE_BLAINE", "down", "BROWN", script {
    { op = "faceplayer" }, { op = "checkevent", event = F.DONE },
    { op = "iftrue", script = add(says("Hah! The ground has gone quiet! That was you!"
      .. "\fI knew the people of that lab. They wanted to make life, and it frightened them. Some doors are better left buried."
      .. "\fThey left one more thing behind. I kept it from the fire. It belongs with somebody who knows when to use it."),
      { { op = "opentext" }, { op = "verbosegiveitem", item = mod.content.items:get("MASTER_BALL").index, quantity = 1 },
        { op = "iffalse", script = { { op = "closetext" } } }, { op = "setevent", event = F.REWARD },
        { op = "writetext", text = words("Come and see me at the GYM. I'm always hot for a battle!") },
        { op = "waitbutton" }, { op = "closetext" }, act("dark"),
        act("sync"), act("light") }) },
    { op = "opentext" }, { op = "writetext", text = words("Feel that? The island is shaking again! I came over from SEAFOAM to see."
      .. "\fMy old GYM stood right here. Next to it was a lab, and under the lab a cellar."
      .. "\fSomebody has blasted a hole into the cliff, up by the sign. If they wake the volcano, there won't be an island left!") },
    { op = "waitbutton" }, { op = "closetext" } }, F.HIDE_BLAINE)

  local ending = add({ { op = "opentext" }, { op = "writetext", text = words("The glass tank is cracking!") },
    { op = "waitbutton" }, { op = "closetext" }, { op = "earthquake", param = 60 }, act("flash"),
    { op = "cry", id = 132 } }, says("Something soft pours out of the tank. It looks at {PLAYER}, and starts to change shape..."))
  add(ending, { { op = "loadwildmon", species = 132, level = 65 }, { op = "startbattle" },
    { op = "reloadmapafterbattle" } })
  add(ending, says("It copied everything and became nothing.\fA DITTO. That's all they ever made down here."
    .. "\fAnd for this we broke the mountain open..."
    .. "\fI'm switching the pumps off. The lava will settle. TEAM ROCKET is finished. This time I mean it."))
  add(ending, { act("dark"), act("finish"),
    act("light") })

  local PLACES = {
    VIRIDIAN_FOREST_NORTH_GATE = { gate = true, map = 201, landmark = 49, warps = {
        warp(4, 0, "ROUTE_2", 6), warp(5, 0, "ROUTE_2", 6), warp(4, 7, "VIRIDIAN_FOREST", 1),
        warp(5, 7, "VIRIDIAN_FOREST", 1) },
      objects = { person(3, 4, "SPRITE_OFFICER", "right", "BLUE", officer(
        "This is the gate to VIRIDIAN FOREST. It's a maze in there. VIRIDIAN CITY is at the south end.",
        "PEWTER's museum was robbed! The thieves wore black and ran into the forest. Watch yourself!",
        "The museum has its box back. Most of the papers, too. Good work!")) } },
    VIRIDIAN_FOREST_SOUTH_GATE = { gate = true, map = 202, landmark = 49, warps = {
        warp(4, 0, "VIRIDIAN_FOREST", 2), warp(5, 0, "VIRIDIAN_FOREST", 3), warp(4, 7, "ROUTE_2", 7),
        warp(5, 7, "ROUTE_2", 7) },
      objects = { person(3, 4, "SPRITE_OFFICER", "right", "BLUE", officer(
        "This is the gate to VIRIDIAN FOREST. It's a maze in there. PEWTER CITY is at the north end.",
        "Careful! Somebody robbed PEWTER's museum, and nobody has come out on this side.",
        "All quiet in the forest again. The bug catchers are happy.")) } },
    VIRIDIAN_FOREST = { tileset = "TILESET_FOREST", tilesetId = 0, border = 5, map = 203, like = "ILEX_FOREST",
      landmark = FOREST_MARK, objects = forest, warps = { warp(5, 5, "VIRIDIAN_FOREST_NORTH_GATE", 3),
        warp(14, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 1), warp(15, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 2),
        warp(16, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 1), warp(17, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 2) },
      bgEvents = { sign(17, 45, "VIRIDIAN FOREST\fNorth: PEWTER CITY South: VIRIDIAN CITY"),
        sign(11, 7, "TRAINER TIPS\fPIKACHU like tall old trees. So do BUG POKéMON, so go easy on the HEADBUTT!") } },
    CINNABAR_VOLCANO_1F = { tileset = "TILESET_CAVE", border = 9, map = 204, like = "BURNED_TOWER_B1F",
      landmark = VOLCANO_MARK, warps = { warp(11, 27, "CINNABAR_ISLAND", 2), warp(21, 5, "CINNABAR_VOLCANO_B1F", 1) },
      objects = {
        trainer(14, 19, "SPRITE_ROCKET", "left", 4, "GRUNTM", "GRUNT", "GOLBAT 57,MAGMAR 58",
          F.V1, "How did you get past the guard?!", "Hot! Hot! Hot!",
          "It gets hotter the deeper we dig. The boss says that's a good sign.", F.HIDE_LAB),
        trainer(19, 9, "SPRITE_ROCKET", "down", 4, "GRUNTM", "GRUNT", "RATICATE 57,HOUNDOOM 58,WEEZING 58",
          F.V2, "The ladder is staff only!", "Then take the ladder!",
          "Honestly, I only joined for the uniform.", F.HIDE_LAB),
        trainer(7, 9, "SPRITE_POKEFAN_M", "down", 5, "HIKER", "BRUCE", "MAGCARGO 57,GOLEM 57,STEELIX 59",
          F.HIKER, "I heard digging, so I came to dig! What do you mean, criminals?", "Solid as rock, you are!",
          "I found a red stone back there. It's all yours. I collect grey ones."),
        ball(5, 3, "FIRE_STONE", F.FIRE), ball(9, 5, "NUGGET", F.NUGGET) } },
    CINNABAR_VOLCANO_B1F = { tileset = "TILESET_CAVE", border = 9, map = 205, like = "BURNED_TOWER_B1F",
      landmark = VOLCANO_MARK, warps = { warp(7, 5, "CINNABAR_VOLCANO_1F", 2), warp(15, 25, "CINNABAR_OLD_LAB", 1) },
      objects = {
        trainer(11, 15, "SPRITE_SCIENTIST", "left", 4, "SCIENTIST", "ALDO", "MAGNETON 58,ELECTRODE 58,PORYGON2 59",
          F.S1, "Don't step there! That's my pressure gauge!", "The pressure is rising!",
          "Those pumps push the lava down. If they stop, it settles. If they run too long, well...", F.HIDE_LAB),
        trainer(18, 12, "SPRITE_ROCKET", "down", 4, "GRUNTM", "GRUNT", "CROBAT 59,MUK 59",
          F.V3, "I'm guarding this room! There's nothing in it! Go away!", "Okay, there's something in it!",
          "It's a CHARCOAL. In a volcano. Can you believe it?", F.HIDE_LAB),
        trainer(13, 20, "SPRITE_ROCKET_GIRL", "up", 3, "GRUNTF", "GRUNT", "ARBOK 59,VICTREEBEL 59,GENGAR 60",
          F.V4, "The cellar is right behind me. You're not getting in!", "You're getting in!",
          "He hasn't slept for days. He just talks to that tank.", F.HIDE_LAB),
        ball(17, 9, "CHARCOAL", F.CHARCOAL), ball(26, 5, "MAX_REVIVE", F.REVIVE) } },
    CINNABAR_OLD_LAB = { tileset = "TILESET_FACILITY", border = 0, map = 206, like = "TEAM_ROCKET_BASE_B2F",
      landmark = VOLCANO_MARK, warps = { warp(3, 14, "CINNABAR_VOLCANO_B1F", 2) },
      objects = {
        trainer(9, 14, "SPRITE_SCIENTIST", "left", 5, "SCIENTIST", "VITO", "MUK 60,WEEZING 60,ELECTRODE 60",
          F.S2, "A visitor! After all these years, a visitor to the CINNABAR LAB!", "The data doesn't lie. You're strong.",
          "The old diaries stop on September 1st. We picked up on the next page.", F.HIDE_LAB),
        trainer(13, 10, "SPRITE_SCIENTIST", "left", 4, "SCIENTIST", "ENZO", "PORYGON2 61,ALAKAZAM 61",
          F.S3, "Quiet! It's listening!", "It moved! Did you see? It moved!",
          "Whatever is in that tank, it looks different every morning.", F.HIDE_LAB),
        person(11, 4, "SPRITE_ROCKET", "down", nil, duel(
          "{PLAYER}. I was in the RADIO TOWER, too. I called GIOVANNI that night, and nobody answered."
          .. "\fSo I stopped waiting. In this cellar they once tried to copy the rarest POKéMON of all. One got away and tore the island apart."
          .. "\fBut there was a second tank. We only had to warm it up again, and a volcano is very warm."
          .. "\fWith what sleeps in here, TEAM ROCKET won't need a boss!",
          "EXECUTIVEM", "EXECUTIVE",
          "HOUNDOOM 65 FLAMETHROWER CRUNCH SUNNY_DAY SLUDGE_BOMB,CROBAT 65 WING_ATTACK SLUDGE_BOMB CONFUSE_RAY CRUNCH,"
          .. "MUK 65 SLUDGE_BOMB FIRE_BLAST THUNDERBOLT MINIMIZE,WEEZING 65 SLUDGE_BOMB THUNDER FIRE_BLAST SMOKESCREEN,"
          .. "GYARADOS 67 SURF CRUNCH HYDRO_PUMP RAIN_DANCE,NIDOKING 68 EARTHQUAKE SLUDGE_BOMB ICE_BEAM THUNDERBOLT",
          "It doesn't matter. It's awake.",
          add({ { op = "setevent", event = F.BOSS_WON } }, ending), F.BOSS_WON), F.HIDE_LAB),
        ball(19, 5, "RARE_CANDY", F.CANDY) },
      bgEvents = {
        sign(2, 3, "The screen still glows.\fPUMP 1: ON PUMP 2: ON TANK A: EMPTY TANK B: 36 degrees"),
        sign(3, 3, "The screen still glows.\fPUMP 1: ON PUMP 2: ON TANK A: EMPTY TANK B: 36 degrees"),
        sign(20, 3, "A burnt page:\f\"The copy in TANK B has no shape of its own. It becomes whoever looks at it. I don't dare to look anymore.\""),
        sign(21, 3, "A burnt page:\f\"The copy in TANK B has no shape of its own. It becomes whoever looks at it. I don't dare to look anymore.\""),
        sign(16, 9, "A museum label from PEWTER:\f\"Papers, CINNABAR ISLAND. Unreadable.\""),
        sign(17, 9, "A museum label from PEWTER:\f\"Papers, CINNABAR ISLAND. Unreadable.\"") } },
  }

  kit.marks[FOREST_MARK], kit.marks[VOLCANO_MARK] = "ROUTE_2", "CINNABAR_ISLAND"
  for id, name in pairs({ VIRIDIAN_FOREST = { FOREST_MARK, "VIRIDIAN\nFOREST", 52, 56 },
      CINNABAR_VOLCANO = { VOLCANO_MARK, "CINNABAR\nVOLCANO", 52, 132 } }) do
    mod.content.landmarks:register("LANDMARK_" .. id, { id = "LANDMARK_" .. id, index = name[1], name = name[2],
      x = name[3], y = name[4] })
  end

  for id, place in pairs(PLACES) do
    local base = mod.content.maps:get(place.gate and "ROUTE_2_GATE" or place.like)
    local ground = place.gate and base or Land[id]
    for i, object in ipairs(place.objects) do object.index = i end
    mod.content.maps:register(id, { id = id, index = 1000 + place.map, generation = 2, group = base.group, map = place.map,
      width = ground.width, height = ground.height, blocks = ground.blocks,
      tileset = base.tileset, tilesetId = base.tilesetId, borderBlock = place.border or 0,
      environment = base.environment, environmentId = base.environmentId, landmark = place.landmark,
      music = base.music, palette = "PALETTE_DAY", phoneService = place.gate == true, fishGroup = "FISHGROUP_POND",
      warps = place.warps, objects = place.objects, bgEvents = place.bgEvents or {}, coordEvents = {},
      callbacks = {}, sceneScripts = {}, connections = {} })
  end

  ----------------------------------------------------------------
  -- Wild Pokemon
  ----------------------------------------------------------------
  local function slots(list)
    local out = {}
    for species, level in list:gmatch("([%u%d_]+) (%d+)") do out[#out + 1] = { species = species, level = tonumber(level) } end
    return out
  end
  local function grass(map, rate, day, night)
    return { map = map, rates = { MORN = rate, DAY = rate, NITE = rate },
      slots = { MORN = slots(day), DAY = slots(day), NITE = slots(night or day) } }
  end
  mod.content.encounters:patch("grass", {
    VIRIDIAN_FOREST = grass("VIRIDIAN_FOREST", 10,
      "PIDGEOTTO 28 BUTTERFREE 28 BEEDRILL 28 PIKACHU 26 METAPOD 24 KAKUNA 24 KAKUNA 25",
      "NOCTOWL 28 VENONAT 27 ODDISH 26 PIKACHU 26 METAPOD 24 KAKUNA 24 KAKUNA 25"),
    CINNABAR_VOLCANO_1F = grass("CINNABAR_VOLCANO_1F", 10,
      "SLUGMA 40 GOLBAT 40 KOFFING 41 GRAVELER 41 MAGMAR 42 PONYTA 42 PONYTA 43"),
    CINNABAR_VOLCANO_B1F = grass("CINNABAR_VOLCANO_B1F", 10,
      "MAGCARGO 44 GOLBAT 44 WEEZING 45 GRAVELER 44 MAGMAR 46 RAPIDASH 46 RAPIDASH 47"),
  })
  mod.content.encounters:patch("water", {
    VIRIDIAN_FOREST = { map = "VIRIDIAN_FOREST", rate = 10, slots = slots("POLIWAG 25 POLIWHIRL 27 GOLDUCK 30") },
  })

  ----------------------------------------------------------------
  -- Changes to the game's own maps, once every mod is loaded
  ----------------------------------------------------------------
  local CLIFF, CAVE = 0x57, 0x06
  local HOLE = { x = 4, y = 2 }
  local function blockAt(def, x, y) return y * def.width + x + 1 end

  local function rebuild(data)
    local maps = data.gen2Maps
    -- Two gatehouses on Route 2.
    local route = maps.ROUTE_2
    if #route.warps == 5 then
      for _, house in ipairs({ { 0, 1 }, { 0, 17 } }) do
        local x, y = house[1], house[2]
        route.blocks[blockAt(route, x, y)], route.blocks[blockAt(route, x + 1, y)] = 0x20, 0x21
        route.blocks[blockAt(route, x, y + 1)], route.blocks[blockAt(route, x + 1, y + 1)] = 0x7c, 0x7e
      end
      route.warps[6] = { x = 1, y = 5, destMap = "VIRIDIAN_FOREST_NORTH_GATE", destWarp = 1 }
      route.warps[7] = { x = 1, y = 37, destMap = "VIRIDIAN_FOREST_SOUTH_GATE", destWarp = 3 }
    else
      mod.log:warn("ROUTE 2 was changed by another mod; the forest gates are closed")
    end
    -- The dig on Cinnabar.
    local island = maps.CINNABAR_ISLAND
    if #island.warps == 1 then
      island.warps[2] = { x = 8, y = 5, destMap = "CINNABAR_VOLCANO_1F", destWarp = 1 }
      for _, who in ipairs({ guard, blaine }) do
        local top = 0
        for _, other in ipairs(island.objects) do top = math.max(top, other.index or 0) end
        who.index = top + 1
        island.objects[#island.objects + 1] = who
      end
    end
    for _, one in ipairs(TEAMS) do
      data.gen2Trainers.classes[one.class].trainers[one.member] = one.record
    end
  end

  local function beatBlue(save)
    local badges = save.player and save.player.kantoBadges or {}
    for index, name in ipairs(FieldMoves.KANTO_BADGES) do
      if name == "EARTH" then return badges[name] or badges[index] or false end
    end
  end

  -- Who is away and whether the cliff is open follows from what has happened.
  local function sync()
    local game = mod.game
    local world = game and game.world
    local events = world and world.events
    if not (events and game.save) then return end
    local function set(id, on) if events:get(id) ~= on then events:set(id, on) end end
    local forestWon, done = events:get(F.FOREST_WON), events:get(F.DONE)
    -- With the switch off nobody of TEAM ROCKET is there; what was done stays done.
    local on = mod.options:get("rocket") ~= false
    set(F.HIDE_FOREST, not on or forestWon or not beatBlue(game.save))
    set(F.HIDE_GUARD, not on or not forestWon or events:get(F.GUARD_WON))
    set(F.HIDE_BLAINE, not on or not forestWon or events:get(F.REWARD))
    set(F.HIDE_LAB, not on or done)
    local island = game.data.gen2Maps.CINNABAR_ISLAND
    local at = blockAt(island, HOLE.x, HOLE.y)
    if island.blocks[at] == CLIFF or island.blocks[at] == CAVE then
      island.blocks[at] = forestWon and CAVE or CLIFF
    end
  end
  local function clear()
    sync()
    mod.game.world:loadObjectMasks()
    mod.game.world:rebuildPeople({ seamless = true })
  end
  function acts.sync() clear() end
  function acts.dark(vm) mod.game.world:screenFade("outBlack") vm:waitFrames(30) end
  function acts.light(vm) mod.game.world:screenFade("inBlack") vm:waitFrames(20) end
  function acts.forestWon() mod.game.world.events:set(F.FOREST_WON, true) clear() end
  function acts.finish() mod.game.world.events:set(F.DONE, true) clear() end
  function acts.flash(vm)
    local world = mod.game.world
    for _ = 1, 3 do
      world:screenFade("outWhite") vm:waitFrames(4)
      world:screenFade("inWhite") vm:waitFrames(10)
    end
  end

    mod.events:on("save.loaded", sync)

  -- Before the next map is built, so that it is built right.
  local setMap = World.setMap
  function World:setMap(...)
    if self.events then sync() end
    return setMap(self, ...)
  end

  -- The first steps into the depths.
  local quake = script(add({ { op = "earthquake", param = 60 } },
    says("The ground is shaking! There's a hum in the rock, like a big machine.")))
  mod.events:on("map.entered", function(ev)
    local world = mod.game and mod.game.world
    if ev.mapId ~= "CINNABAR_VOLCANO_B1F" or not world or world.queuedScript then return end
    if world.events:get(F.QUAKE) or world.events:get(F.DONE) or mod.options:get("rocket") == false then return end
    world.events:set(F.QUAKE, true)
    world.queuedScript = mod.game.data.gen2Scripts[quake]
  end)

  return { build = rebuild, sync = sync }
end
