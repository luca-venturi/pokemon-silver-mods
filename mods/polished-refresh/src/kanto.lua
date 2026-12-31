-- VIRIDIAN FOREST is back, and under CINNABAR the cellar of the old lab lies
-- open. Up to version 1.0 a story about TEAM ROCKET ran through both places.
-- That story is gone. What was beaten, found and given is kept in the same event
-- flags as before, so every old save carries on from where it is.
return function(kit)
  local mod, Land, R = kit.mod, kit.Land, kit.Road
  local says, script, add, talk, sign, warp, ball, person, trainer = R.says, R.script, R.add, R.talk, R.sign, R.warp,
    R.ball, R.person, R.trainer

  -- Event flags 1932 to 2047 are free on the cartridge. Never renumber these.
  -- 1964 to 1966, 1985, 1986 and 1995, 1996, 1998 belonged to the old story: leave them alone.
  local F = { BUG1 = 1960, BUG2 = 1961, BUG3 = 1962, BUG4 = 1963, LEAF = 1968, ELIXER = 1969, POWDER = 1970,
    V1 = 1972, V2 = 1973, V3 = 1974, V4 = 1975, HIKER = 1976, S1 = 1977, S2 = 1978, S3 = 1979, FIRE = 1980,
    CHARCOAL = 1981, REVIVE = 1982, CANDY = 1983, FOREST_WON = 1984, DONE = 1987, REWARD = 1988, RANGER = 1989,
    QUAKE = 1990, NUGGET = 1991, HIDE_BLAINE = 1997 }
  local FOREST_MARK, VOLCANO_MARK = 120, 121

  ----------------------------------------------------------------
  -- VIRIDIAN FOREST
  ----------------------------------------------------------------
  local forest = {
    trainer { 22, 43, "SPRITE_BUG_CATCHER", "left", 4, "BUG_CATCHER", "MILO", "BUTTERFREE 48,BEEDRILL 48,PINSIR 50",
      F.BUG1, "You came in through the south gate? Then you're in my part of the forest!",
      "My net has a hole in it!", "They say this forest was cut down once. Look how fast it grew back!" },
    trainer { 25, 30, "SPRITE_BUG_CATCHER", "right", 4, "BUG_CATCHER", "TED", "VENOMOTH 49,PARASECT 49",
      F.BUG2, "Shh! There's a PIKACHU in that tree!", "You scared it off!",
      "PIKACHU live here. Walk slowly and be patient." },
    trainer { 6, 25, "SPRITE_BUG_CATCHER", "right", 4, "BUG_CATCHER", "OTIS", "ARIADOS 48,LEDIAN 48,YANMA 49,SCIZOR 50",
      F.BUG3, "I've been lost since Tuesday. Battle me anyway!", "And I'm still lost!",
      "The gate to PEWTER is in the northwest. I think. Maybe." },
    trainer { 32, 12, "SPRITE_BUG_CATCHER", "up", 5, "BUG_CATCHER", "HUGO", "HERACROSS 52,FORRETRESS 51",
      F.BUG4, "My HERACROSS moves whole trees!", "But it couldn't move you!",
      "Bug POKéMON get strong so early. People just stop raising them." },
    ball(2, 13, "LEAF_STONE", F.LEAF), ball(28, 27, "MAX_ELIXER", F.ELIXER), ball(19, 33, "SILVERPOWDER", F.POWDER),
    person(13, 43, "SPRITE_GRAMPS", "right", "GREEN", script {
      { op = "faceplayer" }, { op = "checkevent", event = F.RANGER },
      { op = "iftrue", script = says("Listen to that. Only leaves and wings. Come back whenever you like, young one.") },
      { op = "opentext" }, { op = "writetext", text = R.words("I look after VIRIDIAN FOREST. It needs forty years to grow, and it did it in three."
        .. "\fTake the north path to PEWTER, or stay a while. Here, for the long way through.") }, { op = "waitbutton" },
      { op = "verbosegiveitem", item = mod.content.items:get("MAX_REVIVE").index, quantity = 1 },
      { op = "iffalse", script = { { op = "closetext" } } },
      { op = "setevent", event = F.RANGER }, { op = "closetext" } }),
  }

  ----------------------------------------------------------------
  -- CINNABAR: the crack in the cliff, the volcano and the cellar
  ----------------------------------------------------------------
  local blaine = person(13, 13, "SPRITE_BLAINE", "down", "BROWN", script {
    { op = "faceplayer" }, { op = "checkevent", event = F.DONE },
    { op = "iftrue", script = add(says("Hah! The ground has gone quiet! That was you!"
      .. "\fI knew the people of that lab. They wanted to make life, and it frightened them. Some doors are better left buried."
      .. "\fThey left one more thing behind. I kept it from the fire. It belongs with somebody who knows when to use it."),
      { { op = "opentext" }, { op = "verbosegiveitem", item = mod.content.items:get("MASTER_BALL").index, quantity = 1 },
        { op = "iffalse", script = { { op = "closetext" } } }, { op = "setevent", event = F.REWARD },
        { op = "writetext", text = R.words("Come and see me at the GYM. I'm always hot for a battle!") },
        { op = "waitbutton" }, { op = "closetext" }, R.act("dark"), R.act("recast"), R.act("light") }) },
    R.act("blaine"), { op = "opentext" }, { op = "writetext", text = R.words("Feel that? The island is shaking again! I came over from SEAFOAM to see."
      .. "\fMy old GYM stood right here. Next to it was a lab, and under the lab a cellar, deeper than the lava ever ran."
      .. "\fThe last quake split the cliff, up by the sign. You can walk right in now. Something down there still hums. A pump, or worse."
      .. "\fI'm too old for ladders. You've got my BADGE, so you can stand the heat. Go and see what is keeping the mountain awake!") },
    { op = "waitbutton" }, { op = "closetext" } }, F.HIDE_BLAINE)

  local ending = add({ { op = "opentext" }, { op = "writetext", text = R.words("TANK B. Something soft presses against the glass from inside.\fThe glass is cracking!") },
    { op = "waitbutton" }, { op = "closetext" }, { op = "earthquake", param = 60 }, R.act("flash"),
    { op = "cry", id = 132 } }, says("It pours out onto the floor, looks at {PLAYER}, and starts to change shape..."))
  add(ending, { { op = "loadwildmon", species = 132, level = 65 }, { op = "startbattle" }, { op = "reloadmapafterbattle" } })
  add(ending, says("A DITTO. So that's what became of the copy in TANK B."
    .. "\fYou switch off the pumps. The hum in the rock dies away, and the ground is still."))
  add(ending, { { op = "setevent", event = F.DONE }, R.act("recast") })
  local tank = script(add({ { op = "checkevent", event = F.DONE },
    { op = "iftrue", script = says("TANK B is empty. The glass is cracked from top to bottom.") } }, ending))
  local signs = {}
  for x = 10, 13 do signs[#signs + 1] = { x = x, y = 3, kind = 0, script = 0, scriptKey = tank } end
  local function notes(x, y, text) signs[#signs + 1] = sign(x, y, text) signs[#signs + 1] = sign(x + 1, y, text) end
  notes(2, 3, "The screen still glows.\fPUMP 1: ON PUMP 2: ON TANK A: EMPTY TANK B: 36 degrees")
  notes(20, 3, "A burnt page:\f\"The copy in TANK B has no shape of its own. It becomes whoever looks at it. I don't dare to look anymore.\"")
  notes(16, 9, "The last page of a diary:\f\"September 1st. The other one broke out and took the roof with it. We are leaving."
    .. "\f\"Nobody wants to go down and switch off TANK B.\"")

  local PLACES = {
    VIRIDIAN_FOREST_NORTH_GATE = { gate = true, map = 201, landmark = 49, warps = {
        warp(4, 0, "ROUTE_2", 6), warp(5, 0, "ROUTE_2", 6), warp(4, 7, "VIRIDIAN_FOREST", 1),
        warp(5, 7, "VIRIDIAN_FOREST", 1) },
      objects = { person(3, 4, "SPRITE_OFFICER", "right", "BLUE", talk(
        "This is the gate to VIRIDIAN FOREST. It's a maze in there. VIRIDIAN CITY is at the south end.")) } },
    VIRIDIAN_FOREST_SOUTH_GATE = { gate = true, map = 202, landmark = 49, warps = {
        warp(4, 0, "VIRIDIAN_FOREST", 2), warp(5, 0, "VIRIDIAN_FOREST", 3), warp(4, 7, "ROUTE_2", 7),
        warp(5, 7, "ROUTE_2", 7) },
      objects = { person(3, 4, "SPRITE_OFFICER", "right", "BLUE", talk(
        "This is the gate to VIRIDIAN FOREST. It's a maze in there. PEWTER CITY is at the north end.")) } },
    VIRIDIAN_FOREST = { tileset = "TILESET_FOREST", tilesetId = 0, border = 5, map = 203, like = "ILEX_FOREST",
      landmark = FOREST_MARK, objects = forest, warps = { warp(5, 5, "VIRIDIAN_FOREST_NORTH_GATE", 3),
        warp(14, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 1), warp(15, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 2),
        warp(16, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 1), warp(17, 47, "VIRIDIAN_FOREST_SOUTH_GATE", 2) },
      bgEvents = { sign(17, 45, "VIRIDIAN FOREST\fNorth: PEWTER CITY South: VIRIDIAN CITY"),
        sign(11, 7, "TRAINER TIPS\fPIKACHU like tall old trees. So do BUG POKéMON, so go easy on the HEADBUTT!") } },
    CINNABAR_VOLCANO_1F = { tileset = "TILESET_CAVE", border = 9, map = 204, like = "BURNED_TOWER_B1F",
      landmark = VOLCANO_MARK, warps = { warp(11, 27, "CINNABAR_ISLAND", 2), warp(21, 5, "CINNABAR_VOLCANO_B1F", 1) },
      objects = {
        trainer { 14, 19, "SPRITE_FISHER", "left", 4, "FIREBREATHER", "ASH", "GROWLITHE 56,MAGMAR 58",
          F.V1, "The best air on the island! Take a deep breath!", "Hot! Hot! Hot!",
          "It gets hotter the deeper you go. For me that's a good sign." },
        trainer { 19, 9, "SPRITE_FISHER", "down", 4, "FIREBREATHER", "COLE", "FLAREON 57,NINETALES 58",
          F.V2, "I was here before the lava, and I'll be here after it!", "You put me out!",
          "Down the ladder something hums. It hummed all night." },
        trainer { 7, 9, "SPRITE_POKEFAN_M", "down", 5, "HIKER", "BRUCE", "MAGCARGO 57,GOLEM 57,STEELIX 59",
          F.HIKER, "A mountain that opens by itself! I've waited for this all my life!", "Solid as rock, you are!",
          "I found a red stone back there. It's all yours. I collect grey ones." },
        ball(5, 3, "FIRE_STONE", F.FIRE), ball(9, 5, "NUGGET", F.NUGGET) } },
    CINNABAR_VOLCANO_B1F = { tileset = "TILESET_CAVE", border = 9, map = 205, like = "BURNED_TOWER_B1F",
      landmark = VOLCANO_MARK, warps = { warp(7, 5, "CINNABAR_VOLCANO_1F", 2), warp(15, 25, "CINNABAR_OLD_LAB", 1) },
      objects = {
        trainer { 11, 15, "SPRITE_SCIENTIST", "left", 4, "SCIENTIST", "ALDO", "MAGNETON 58,ELECTRODE 58,PORYGON2 59",
          F.S1, "Don't step there! That's my pressure gauge!", "The pressure is rising!",
          "I measure volcanoes. This one should be asleep. Old pumps are pushing the lava up, and I can't find the switch!" },
        trainer { 18, 12, "SPRITE_POKEFAN_M", "down", 4, "HIKER", "GRANT", "GRAVELER 58,RHYDON 59",
          F.V3, "I'm guarding my find! There's nothing here! Go away!", "Okay, there's something here!",
          "It's a CHARCOAL. In a volcano. Can you believe it?" },
        trainer { 13, 20, "SPRITE_PHARMACIST", "up", 3, "BURGLAR", "DUSTY", "HOUNDOOM 59,WEEZING 59,MAGMAR 60",
          F.V4, "A whole lab nobody has cleared out yet! And I saw it first!", "All right, we share!",
          "On second thought, you go in first. Something in there followed me with its eyes." },
        ball(17, 9, "CHARCOAL", F.CHARCOAL), ball(26, 5, "MAX_REVIVE", F.REVIVE) } },
    CINNABAR_OLD_LAB = { tileset = "TILESET_FACILITY", border = 0, map = 206, like = "TEAM_ROCKET_BASE_B2F",
      landmark = VOLCANO_MARK, warps = { warp(3, 14, "CINNABAR_VOLCANO_B1F", 2) }, bgEvents = signs,
      objects = {
        trainer { 9, 14, "SPRITE_SCIENTIST", "left", 5, "SCIENTIST", "VITO", "MUK 60,WEEZING 60,ELECTRODE 60",
          F.S2, "A visitor! After all these years, a visitor to the CINNABAR LAB!", "The data doesn't lie. You're strong.",
          "I worked here as a student. I came back for my notes, and the machines were still running!" },
        trainer { 13, 10, "SPRITE_SCIENTIST", "left", 4, "SCIENTIST", "ENZO", "PORYGON2 61,ALAKAZAM 61",
          F.S3, "Quiet! It's listening!", "It moved! Did you see? It moved!",
          "Whatever is in that tank, it looks different every morning. Somebody ought to let it out." },
        ball(19, 5, "RARE_CANDY", F.CANDY) } },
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
    -- The crack in the cliff.
    local island = maps.CINNABAR_ISLAND
    if #island.warps == 1 then
      island.warps[2] = { x = 8, y = 5, destMap = "CINNABAR_VOLCANO_1F", destWarp = 1 }
      R.place(island, { blaine })
    end
  end

  -- Whether BLAINE is there and the cliff is open follows from what has happened.
  local function sync()
    local events = mod.game.world.events
    local open = kit.badge("VOLCANO") or events:get(F.FOREST_WON) or events:get(F.DONE)
    kit.setFlag(F.HIDE_BLAINE, not open or events:get(F.REWARD))
    local island = mod.game.data.gen2Maps.CINNABAR_ISLAND
    local at = blockAt(island, HOLE.x, HOLE.y)
    if island.blocks[at] == CLIFF or island.blocks[at] == CAVE then island.blocks[at] = open and CAVE or CLIFF end
  end
  function R.acts.recast() R.recast() end
  -- For the notepad: he has told you about the cellar.
  function R.acts.blaine() kit.Stage.set("heardBlaine") end
  kit.LAB_DONE, kit.LAB_REWARD = F.DONE, F.REWARD

  -- The first steps into the depths.
  local quake = script(add({ { op = "earthquake", param = 60 } },
    says("The ground is shaking! There's a hum in the rock, like a big machine.")))
  mod.events:on("map.entered", function(ev)
    local world = mod.game and mod.game.world
    if ev.mapId ~= "CINNABAR_VOLCANO_B1F" or not world or world.queuedScript then return end
    if world.events:get(F.QUAKE) or world.events:get(F.DONE) then return end
    world.events:set(F.QUAKE, true)
    world.queuedScript = mod.game.data.gen2Scripts[quake]
  end)

  return { build = rebuild, sync = sync }
end
