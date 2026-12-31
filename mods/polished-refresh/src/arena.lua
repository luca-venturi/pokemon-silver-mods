-- The BATTLE TOWER behind a gatehouse on ROUTE 40 and the BATTLE FACTORY in
-- the north of VERMILION CITY. Polished Crystal has both; Silver has neither.
-- What they are for follows Polished Crystal: seven battles in a row with
-- three POKéMON, your own in the tower and borrowed ones in the factory, for
-- BATTLE POINTS. The rooms, the trainers, their teams and every word are ours.
return function(kit)
  local mod, S, R = kit.mod, kit.Stage, kit.Road
  local say, ask, get, set, sfx = S.say, S.ask, S.get, S.set, S.sfx
  local person, talk = R.person, R.talk
  local world = S.world
  local Mon = require("src.battle.gen2.Mon")
  local function act(name) return R.script({ { op = "faceplayer" }, R.act(name) }) end

  ----------------------------------------------------------------
  -- Who can stand on the other side: { species, held item, moves }
  ----------------------------------------------------------------
  local POOL = {
    { "VENUSAUR", "MIRACLE_SEED", "RAZOR_LEAF SLUDGE_BOMB SLEEP_POWDER SYNTHESIS" },
    { "CHARIZARD", "CHARCOAL", "FLAMETHROWER WING_ATTACK EARTHQUAKE SLASH" },
    { "BLASTOISE", "MYSTIC_WATER", "SURF BLIZZARD EARTHQUAKE RAPID_SPIN" },
    { "PIDGEOT", "SHARP_BEAK", "WING_ATTACK RETURN STEEL_WING MUD_SLAP" },
    { "FEAROW", "SHARP_BEAK", "DRILL_PECK RETURN STEEL_WING MUD_SLAP" },
    { "RAICHU", "MAGNET", "THUNDERBOLT QUICK_ATTACK THUNDER_WAVE DOUBLE_TEAM" },
    { "SANDSLASH", "SOFT_SAND", "EARTHQUAKE SLASH SWIFT SANDSTORM" },
    { "NIDOQUEEN", "POISON_BARB", "EARTHQUAKE ICE_PUNCH BODY_SLAM SLUDGE_BOMB" },
    { "NIDOKING", "SOFT_SAND", "EARTHQUAKE ICE_PUNCH THUNDER HORN_ATTACK" },
    { "NINETALES", "CHARCOAL", "FLAMETHROWER CONFUSE_RAY IRON_TAIL RETURN" },
    { "GOLDUCK", "MYSTIC_WATER", "SURF PSYCHIC_M ICE_PUNCH DISABLE" },
    { "ARCANINE", "CHARCOAL", "FLAMETHROWER EXTREMESPEED BITE IRON_TAIL" },
    { "POLIWRATH", "BLACKBELT_I", "SURF ICE_PUNCH EARTHQUAKE SUBMISSION" },
    { "ALAKAZAM", "TWISTEDSPOON", "PSYCHIC_M THUNDERPUNCH FIRE_PUNCH RECOVER" },
    { "MACHAMP", "BLACKBELT_I", "CROSS_CHOP EARTHQUAKE THUNDERPUNCH SCARY_FACE" },
    { "VICTREEBEL", "MIRACLE_SEED", "RAZOR_LEAF SLUDGE_BOMB SLEEP_POWDER GIGA_DRAIN" },
    { "TENTACRUEL", "POISON_BARB", "SURF SLUDGE_BOMB ICY_WIND SCREECH" },
    { "GOLEM", "HARD_STONE", "EARTHQUAKE ROCK_SLIDE EXPLOSION FIRE_PUNCH" },
    { "RAPIDASH", "CHARCOAL", "FIRE_BLAST STOMP IRON_TAIL AGILITY" },
    { "SLOWBRO", "QUICK_CLAW", "SURF PSYCHIC_M AMNESIA REST" },
    { "MAGNETON", "MAGNET", "THUNDERBOLT THUNDER_WAVE SWIFT ZAP_CANNON" },
    { "DODRIO", "SHARP_BEAK", "DRILL_PECK TRI_ATTACK STEEL_WING MUD_SLAP" },
    { "DEWGONG", "NEVERMELTICE", "SURF ICE_BEAM HEADBUTT REST" },
    { "MUK", "POISON_BARB", "SLUDGE_BOMB FIRE_PUNCH THUNDERPUNCH SCREECH" },
    { "CLOYSTER", "NEVERMELTICE", "SURF AURORA_BEAM SPIKE_CANNON SELFDESTRUCT" },
    { "GENGAR", "SPELL_TAG", "SHADOW_BALL THUNDERPUNCH ICE_PUNCH HYPNOSIS" },
    { "HYPNO", "TWISTEDSPOON", "PSYCHIC_M HYPNOSIS DREAM_EATER THUNDERPUNCH" },
    { "EXEGGUTOR", "MIRACLE_SEED", "PSYCHIC_M GIGA_DRAIN SLEEP_POWDER EXPLOSION" },
    { "MAROWAK", "THICK_CLUB", "BONEMERANG RETURN FIRE_PUNCH ICY_WIND" },
    { "HITMONLEE", "BLACKBELT_I", "HI_JUMP_KICK MEGA_KICK DIG MEDITATE" },
    { "HITMONCHAN", "BLACKBELT_I", "MACH_PUNCH THUNDERPUNCH ICE_PUNCH FIRE_PUNCH" },
    { "WEEZING", "POISON_BARB", "SLUDGE_BOMB FIRE_BLAST THUNDER EXPLOSION" },
    { "RHYDON", "SOFT_SAND", "EARTHQUAKE ROCK_SLIDE SURF ZAP_CANNON" },
    { "KANGASKHAN", "PINK_BOW", "RETURN EARTHQUAKE ICE_PUNCH THUNDERPUNCH" },
    { "STARMIE", "MYSTIC_WATER", "SURF PSYCHIC_M THUNDER RECOVER" },
    { "SCIZOR", "METAL_COAT", "STEEL_WING SLASH PURSUIT SWORDS_DANCE" },
    { "JYNX", "NEVERMELTICE", "ICE_PUNCH PSYCHIC_M LOVELY_KISS DREAM_EATER" },
    { "ELECTABUZZ", "MAGNET", "THUNDERBOLT ICE_PUNCH PSYCHIC_M LIGHT_SCREEN" },
    { "MAGMAR", "CHARCOAL", "FLAMETHROWER THUNDERPUNCH PSYCHIC_M CONFUSE_RAY" },
    { "PINSIR", "SILVERPOWDER", "SUBMISSION RETURN SWORDS_DANCE ROCK_SMASH" },
    { "TAUROS", "PINK_BOW", "RETURN EARTHQUAKE IRON_TAIL REST" },
    { "GYARADOS", "MYSTIC_WATER", "SURF RETURN THUNDER ICY_WIND" },
    { "LAPRAS", "NEVERMELTICE", "SURF ICE_BEAM CONFUSE_RAY BODY_SLAM" },
    { "VAPOREON", "MYSTIC_WATER", "SURF AURORA_BEAM ACID_ARMOR REST" },
    { "JOLTEON", "MAGNET", "THUNDER DOUBLE_KICK THUNDER_WAVE RAIN_DANCE" },
    { "FLAREON", "CHARCOAL", "FLAMETHROWER RETURN SHADOW_BALL IRON_TAIL" },
    { "AERODACTYL", "HARD_STONE", "WING_ATTACK ANCIENTPOWER EARTHQUAKE FIRE_BLAST" },
    { "SNORLAX", "LEFTOVERS", "BODY_SLAM EARTHQUAKE REST SNORE" },
    { "DRAGONITE", "DRAGON_FANG", "OUTRAGE WING_ATTACK FIRE_BLAST THUNDER_WAVE" },
    { "MEGANIUM", "MIRACLE_SEED", "RAZOR_LEAF BODY_SLAM EARTHQUAKE SYNTHESIS" },
    { "TYPHLOSION", "CHARCOAL", "FLAMETHROWER THUNDERPUNCH EARTHQUAKE SWIFT" },
    { "FERALIGATR", "MYSTIC_WATER", "SURF ICE_PUNCH EARTHQUAKE SLASH" },
    { "CROBAT", "POISON_BARB", "WING_ATTACK SLUDGE_BOMB CONFUSE_RAY BITE" },
    { "LANTURN", "MAGNET", "SURF THUNDER RAIN_DANCE CONFUSE_RAY" },
    { "XATU", "TWISTEDSPOON", "PSYCHIC_M GIGA_DRAIN CONFUSE_RAY NIGHT_SHADE" },
    { "AMPHAROS", "MAGNET", "THUNDERPUNCH FIRE_PUNCH THUNDER_WAVE LIGHT_SCREEN" },
    { "SUDOWOODO", "HARD_STONE", "ROCK_SLIDE EARTHQUAKE FIRE_PUNCH THUNDERPUNCH" },
    { "QUAGSIRE", "SOFT_SAND", "SURF EARTHQUAKE ICE_PUNCH AMNESIA" },
    { "ESPEON", "TWISTEDSPOON", "PSYCHIC_M SHADOW_BALL MORNING_SUN SWIFT" },
    { "UMBREON", "BLACKGLASSES", "FAINT_ATTACK CONFUSE_RAY MOONLIGHT TOXIC" },
    { "SLOWKING", "KINGS_ROCK", "SURF PSYCHIC_M FIRE_BLAST REST" },
    { "MISDREAVUS", "SPELL_TAG", "SHADOW_BALL PSYCHIC_M CONFUSE_RAY PAIN_SPLIT" },
    { "GIRAFARIG", "PINK_BOW", "PSYCHIC_M RETURN EARTHQUAKE CRUNCH" },
    { "STEELIX", "METAL_COAT", "EARTHQUAKE IRON_TAIL CRUNCH SANDSTORM" },
    { "GRANBULL", "PINK_BOW", "RETURN FIRE_PUNCH THUNDERPUNCH ROAR" },
    { "HERACROSS", "SILVERPOWDER", "MEGAHORN EARTHQUAKE RETURN COUNTER" },
    { "SNEASEL", "BLACKGLASSES", "FAINT_ATTACK SLASH ICE_PUNCH SCREECH" },
    { "URSARING", "PINK_BOW", "SLASH EARTHQUAKE FIRE_PUNCH THUNDERPUNCH" },
    { "PILOSWINE", "NEVERMELTICE", "EARTHQUAKE BLIZZARD AMNESIA REST" },
    { "MANTINE", "MYSTIC_WATER", "SURF WING_ATTACK CONFUSE_RAY ICY_WIND" },
    { "SKARMORY", "SHARP_BEAK", "STEEL_WING FLY SAND_ATTACK TOXIC" },
    { "HOUNDOOM", "BLACKGLASSES", "FLAMETHROWER CRUNCH FAINT_ATTACK ROAR" },
    { "KINGDRA", "DRAGON_FANG", "SURF DRAGONBREATH BLIZZARD SMOKESCREEN" },
    { "DONPHAN", "SOFT_SAND", "EARTHQUAKE RETURN ROLLOUT DEFENSE_CURL" },
    { "PORYGON2", "PINK_BOW", "TRI_ATTACK ZAP_CANNON RECOVER THUNDER_WAVE" },
    { "HITMONTOP", "BLACKBELT_I", "TRIPLE_KICK RETURN DIG COUNTER" },
    { "MILTANK", "PINK_BOW", "BODY_SLAM EARTHQUAKE MILK_DRINK ROLLOUT" },
    { "TYRANITAR", "HARD_STONE", "CRUNCH ROCK_SLIDE EARTHQUAKE FIRE_BLAST" },
  }
  -- The two who run the houses bring these.
  local PALMER = {
    { "DRAGONITE", "MIRACLEBERRY", "OUTRAGE WING_ATTACK FIRE_BLAST THUNDER_WAVE" },
    { "SNORLAX", "LEFTOVERS", "BODY_SLAM EARTHQUAKE REST SNORE" },
    { "TYRANITAR", "GOLD_BERRY", "CRUNCH ROCK_SLIDE EARTHQUAKE FIRE_BLAST" },
  }
  local THORTON = {
    { "SCIZOR", "METAL_COAT", "STEEL_WING SLASH PURSUIT SWORDS_DANCE" },
    { "PORYGON2", "LEFTOVERS", "TRI_ATTACK ZAP_CANNON RECOVER THUNDER_WAVE" },
    { "STARMIE", "MIRACLEBERRY", "SURF PSYCHIC_M THUNDER RECOVER" },
  }
  kit.ARENA = { pool = POOL, palmer = PALMER, thorton = THORTON }

  -- The trainers of both houses: { class, name, sprite, colour }.
  local WHO = {
    { "COOLTRAINERM", "DORIAN", "COOLTRAINER_M", "RED" }, { "COOLTRAINERF", "ODETTE", "COOLTRAINER_F", "RED" },
    { "GENTLEMAN", "ALBRECHT", "GENTLEMAN", "BROWN" }, { "BEAUTY", "SELMA", "BEAUTY", "BLUE" },
    { "SUPER_NERD", "OTIS", "SUPER_NERD", "BLUE" }, { "POKEFANM", "HUGO", "POKEFAN_M", "BROWN" },
    { "POKEFANF", "GRETA", "POKEFAN_F", "RED" }, { "BLACKBELT_T", "TAKEO", "BLACK_BELT", "BROWN" },
    { "SAILOR", "NILS", "SAILOR", "BLUE" }, { "FISHER", "ARVID", "FISHER", "BLUE" }, { "LASS", "TILDA", "LASS", "RED" },
    { "SCIENTIST", "EMIL", "SCIENTIST", "BLUE" }, { "TEACHER", "INGRID", "TEACHER", "GREEN" },
    { "GUITARIST", "JONAH", "ROCKER", "RED" }, { "COOLTRAINERM", "FELIX", "COOLTRAINER_M", "BLUE" },
    { "COOLTRAINERF", "MIRA", "COOLTRAINER_F", "GREEN" }, { "KIMONO_GIRL", "SUZU", "KIMONO_GIRL", "RED" },
    { "SAGE", "ENKO", "SAGE", "BROWN" }, { "YOUNGSTER", "PIP", "YOUNGSTER", "BLUE" }, { "BIKER", "RAGNAR", "BIKER", "BROWN" },
  }
  local LOST = { "A clean win. Well fought!", "I had a plan. It was a good plan.", "Was that all three? Oh.",
    "You read me like a signpost.", "Hats off. I mean it.", "Next time I bring the other three.", "That's the way to do it!" }
  local WON = { "Seven is a long way.", "Come back when they've rested.", "That one goes on my wall.",
    "Don't take it hard. I practised.", "The table turned, as tables do." }
  kit.ARENA.who = WHO
  -- For other mods and the tests: who can be met and borrowed in both houses.
  function mod.exports.arena() return kit.ARENA end

  ----------------------------------------------------------------
  -- Building teams
  ----------------------------------------------------------------
  -- grade 0 to 7: how well the POKéMON was raised.
  local function build(row, level, grade)
    local data, moves = mod.game.data, {}
    for id in row[3]:gmatch("[%u%d_]+") do
      local def = data.moves[id]
      moves[#moves + 1] = { id = id, pp = def and def.pp or 5, maxPp = def and def.pp or 5 }
    end
    local dv, exp = math.min(15, 8 + grade), math.min(65535, grade * 9000)
    return Mon.new(data, row[1], level, { moves = moves, item = row[2],
      dvs = { attack = dv, defense = dv, speed = dv, special = dv },
      statExp = { hp = exp, attack = exp, defense = exp, speed = exp, special = exp } })
  end
  local function draw(n, taken)
    local out = {}
    while #out < n do
      local row = POOL[math.random(#POOL)]
      if not taken[row[1]] then
        taken[row[1]] = true
        out[#out + 1] = row
      end
    end
    return out
  end
  local function team(rows, level, grade)
    local out = {}
    for i, row in ipairs(rows) do out[i] = build(row, level, grade) end
    return out
  end
  local function title(class, name) return mod.content.trainers:get(class).name .. " " .. name end
  local last
  local function somebody(level, grade, taken)
    local one
    repeat one = WHO[math.random(#WHO)] until one ~= last
    last = one
    return { class = one[1], name = one[2], sprite = one[3], palette = one[4], title = title(one[1], one[2]),
      party = team(draw(3, taken), level, grade), lost = LOST[math.random(#LOST)], won = WON[math.random(#WON)] }
  end
  -- The same POKéMON as it would be at another level: what it knows and holds stays.
  local function clone(value)
    if type(value) ~= "table" then return value end
    local out = {}
    for k, v in pairs(value) do out[k] = clone(v) end
    return out
  end
  local function atLevel(mon, level)
    local copy = clone(mon)
    copy.level, copy.status, copy.statusTurns, copy.volatile = level, nil, nil, nil
    Mon.refreshStats(copy, mod.game.data)
    copy.hp = copy.maxHp
    Mon.restoreAllPp(copy, mod.game.data)
    return copy
  end
  local function mend(list)
    for _, mon in ipairs(list) do
      mon.hp, mon.status, mon.statusTurns = mon.maxHp or mon.hp, nil, nil
      Mon.restoreAllPp(mon, mod.game.data)
    end
  end
  local function label(mon)
    return (mon.nickname or mod.game.data.pokemon[mon.species].name) .. " L" .. mon.level
  end
  -- What a borrowed POKéMON holds and knows.
  local function card(mon)
    local data, moves = mod.game.data, {}
    for i, move in ipairs(mon.moves) do moves[i] = data.moves[move.id].name end
    return S.name(mon.species) .. " holds " .. (mon.item and data.items[mon.item].name or "nothing") .. ".\fIt knows "
      .. table.concat(moves, ", ", 1, #moves - 1) .. " and " .. moves[#moves] .. "."
  end
  -- Lets you take `n` out of `list`, one at a time. Nil if you step back.
  -- With `shown`, you see what each one holds and knows before you say yes.
  local function pick(vm, list, n, words, shown)
    local left, out = {}, {}
    for i, mon in ipairs(list) do left[i] = mon end
    if #left == n and not shown then return left end
    while #out < n do
      local lines = {}
      for i, mon in ipairs(left) do lines[i] = label(mon) end
      local line = S.choose(vm, words[#out + 1], lines)
      if line < 1 or not left[line] then return nil end
      if not shown or ask(vm, card(left[line]) .. "\fTake it?") then out[#out + 1] = table.remove(left, line) end
    end
    return out
  end
  kit.ARENA.build, kit.ARENA.pick = build, pick

  -- BATTLE POINTS, and what they buy.
  local function points() return tonumber(get("bp")) or 0 end
  local function earn(n) set("bp", points() + n) end
  local function shop(vm, hello, goods)
    say(vm, hello)
    while true do
      local have, lines = points(), {}
      for i, one in ipairs(goods) do
        local name = mod.game.data.items[one[1]].name
        lines[i] = name .. string.rep(" ", 13 - #name:gsub("é", "e")) .. one[2]
      end
      lines[#lines + 1] = "CANCEL"
      local line = S.choose(vm, "You have " .. have .. " BP. What would you like?", lines)
      local one = goods[line]
      if not one then return say(vm, "Win seven in a row and come back.") end
      if have < one[2] then
        say(vm, "That takes " .. one[2] .. " BP. You have " .. have .. ".")
      elseif S.give(vm, one[1]) then
        set("bp", have - one[2])
      end
    end
  end
  local TONICS = { { "HP_UP", 1 }, { "PROTEIN", 1 }, { "IRON", 1 }, { "CARBOS", 1 }, { "CALCIUM", 1 }, { "RARE_CANDY", 3 } }
  local HELD = { { "PP_UP", 2 }, { "QUICK_CLAW", 3 }, { "FOCUS_BAND", 3 }, { "SCOPE_LENS", 4 }, { "KINGS_ROCK", 4 }, { "LEFTOVERS", 6 } }
  kit.ARENA.goods = { TONICS, HELD }
  R.acts.arenaTonics = function(vm) shop(vm, "BATTLE POINTS for tonics! One BP is one bottle.", TONICS) end
  R.acts.arenaHeld = function(vm) shop(vm, "Things for a POKéMON to hold, for BATTLE POINTS. The TOWER and the FACTORY pay into the same purse.", HELD) end

  -- Seven battles. house = { key, map, x, y, foeX, foeY, level, mine, boss, grade(i, runs) }.
  -- Returns how many were won.
  local function run(vm, house, three, runs)
    local taken, won = {}, 0
    S.dark(vm)
    kit.warp(house.map, house.x, house.y, "right")
    S.wait(vm, 20)
    S.light(vm)
    for i = 1, 7 do
      for _, mon in ipairs(three) do taken[mon.species] = true end
      local level = house.level(three)
      local foe = i == 7 and runs % 3 == 2 and house.boss(level) or somebody(level, house.grade(i, runs), taken)
      S.put("ARENA_FOE", "SPRITE_" .. foe.sprite, foe.palette, house.foeX, house.foeY, "left")
      sfx("Sfx_EnterDoor")
      S.wait(vm, 20)
      say(vm, foe.hello or ("Battle " .. i .. " of 7.\f" .. foe.title .. " steps up."))
      local items = {}
      for n, mon in ipairs(three) do items[n] = mon.item end
      local ok = S.match(vm, foe, three)
      for n, mon in ipairs(three) do mon.item = items[n] end
      mend(three)
      S.remove("ARENA_FOE")
      if not ok then break end
      won = i
      if i < 7 then
        if house.swap then house.swap(vm, three, foe.party) end
        if not ask(vm, "That makes " .. i .. ". Your three are fit again.\fBring in the next trainer?") then break end
      end
      taken = {}
    end
    return won
  end
  -- What a finished run pays, and what the head of the house brings the first time.
  local function settle(vm, house, won, runs)
    if won < 7 then
      set(house.key .. "Runs", 0)
      return say(vm, won == 0 and "No wins this time. The streak starts again at nothing. So does everybody's, sooner or later."
        or won .. " in a row, and there it ends. Only seven in a row count here. Come back whenever you like.")
    end
    local boss = runs % 3 == 2
    set(house.key .. "Runs", runs + 1)
    set(house.key .. "Best", math.max(tonumber(get(house.key .. "Best")) or 0, runs + 1))
    earn(boss and 6 or 3)
    sfx("Sfx_Item")
    say(vm, "Seven in a row! That is " .. (boss and 6 or 3) .. " BATTLE POINTS. You have " .. points() .. " BP now."
      .. "\fRuns won without a break: " .. (runs + 1) .. ".")
    if boss then set(house.key .. "Boss") end
    if get(house.key .. "Boss") and not get(house.key .. "Prize") then
      say(vm, house.prizeWords)
      if S.give(vm, house.prize) then set(house.key .. "Prize") end
    elseif runs % 3 == 1 then
      say(vm, house.warning)
    end
  end
  local function start(vm, house, three)
    local runs = tonumber(get(house.key .. "Runs")) or 0
    set(house.key .. "Tried")
    local won = run(vm, house, three, runs)
    settle(vm, house, won, runs)
  end
  -- A prize that did not fit in the bag waits with the attendant.
  local function owed(vm, house)
    if get(house.key .. "Boss") and not get(house.key .. "Prize") then
      say(vm, house.prizeWords)
      if S.give(vm, house.prize) then set(house.key .. "Prize") end
      return true
    end
  end

  ----------------------------------------------------------------
  -- The BATTLE TOWER
  ----------------------------------------------------------------
  local TOWER = { key = "tower", map = "LAIRS_TOWER_ROOM", x = 3, y = 4, foeX = 6, foeY = 4,
    level = function() return 50 end,
    grade = function(i, runs) return math.min(7, math.floor((i - 1) / 2) + runs) end,
    boss = function(level)
      return { class = "PALMER", name = "PALMER", sprite = "GENTLEMAN", palette = "BLUE", title = title("PALMER", "PALMER"),
        party = team(PALMER, level, 7),
        hello = "The door opens once more, slowly.\fPALMER: Twenty wins without a break! They rang me on the top floor. I ran down all the stairs. I own a lift and I ran.",
        lost = "Ha! Splendid! I have not lost on my own carpet in a year.", won = "The tower stands. So do I, just about." }
    end,
    prize = "LUCKY_EGG", prizeWords = "PALMER left this for whoever beat him. He said: give it to a POKéMON and let it learn twice as fast.",
    warning = "A word in your ear. Win the next seven as well and the TOWER TYCOON himself comes down for the last battle." }
  kit.ARENA.tower = TOWER
  R.acts.towerRoom = function(vm)
    if owed(vm, TOWER) then return end
    local able = {}
    for _, mon in ipairs(mod.game.save.party) do if not mon.isEgg then able[#able + 1] = mon end end
    if #able < 3 then return say(vm, "This is a BATTLE ROOM. You need three POKéMON to battle here, and I count " .. #able .. ".") end
    if not ask(vm, "This is a BATTLE ROOM. Seven trainers come in, one after another. Three of your POKéMON meet them, and in this room everybody is at level 50."
      .. "\fNothing from the BAG, no prize money, no experience. Between battles I make your three fit again.\fShall we begin?") then
      return say(vm, "The door stays open.")
    end
    local three = pick(vm, able, 3, { "Who goes in first?", "Who is second?", "And the third?" })
    if not three then return say(vm, "Take your time. Three is a hard number.") end
    for i, mon in ipairs(three) do three[i] = atLevel(mon, 50) end
    start(vm, TOWER, three)
  end
  R.acts.towerLift = function(vm)
    if not ask(vm, "Going up? The BATTLE ROOMS are on the floor above.") then return say(vm, "Then mind the doors.") end
    sfx("Sfx_Elevator")
    S.dark(vm)
    kit.warp("LAIRS_TOWER_HALLWAY", 11, 1, "down")
    S.wait(vm, 30)
    S.light(vm)
  end
  R.acts.towerDesk = function(vm)
    if not get("towerTold") then
      set("towerTold")
      say(vm, "Welcome to the BATTLE TOWER!\fYou bring three POKéMON. Seven trainers meet you, one after another. In the BATTLE ROOMS every POKéMON is at level 50, yours and theirs, whatever it is outside."
        .. "\fWin all seven and you earn 3 BATTLE POINTS. The clerks on my left trade them for things no shop sells.")
    end
    local runs, best = tonumber(get("towerRuns")) or 0, tonumber(get("towerBest")) or 0
    say(vm, "The lift behind me goes up to the BATTLE ROOMS. Walk round the desk."
      .. "\fYour runs without a break: " .. runs .. ". Your best: " .. best .. ". You hold " .. points() .. " BP.")
  end

  local PLACES = {}
  PLACES.TOWER_GATE = {
    person(0, 4, "SPRITE_OFFICER", "right", "BLUE", talk("The BATTLE TOWER is straight ahead. Nobody gets hurt in there and nobody gets rich. People queue up anyway.")),
  }
  PLACES.TOWER_OUTSIDE = {
    person(5, 12, "SPRITE_YOUNGSTER", "right", "BLUE", talk("I counted the windows. Then I lost count. Then a man came out and said there is only one floor of rooms and the rest is PALMER's flat.")),
    person(14, 14, "SPRITE_LASS", "left", "RED", talk("Six in a row, and then a SNORLAX sat on my last one. Six counts for nothing here!")),
    person(7, 18, "SPRITE_SAILOR", "up", "BLUE", talk("I sailed past this tower for years and thought it was a lighthouse. No lamp, though. I should have noticed.")),
    person(12, 21, "SPRITE_GRAMPS", "down", "BROWN", talk("They heal your POKéMON between the battles, for nothing. At my age that is the main attraction.")),
  }
  PLACES.TOWER_1F = {
    person(10, 5, "SPRITE_RECEPTIONIST", "down", "RED", act("towerDesk")),
    person(17, 5, "SPRITE_CLERK", "down", "BLUE", act("arenaTonics")),
    person(18, 5, "SPRITE_CLERK", "down", "GREEN", act("arenaHeld")),
    person(4, 12, "SPRITE_COOLTRAINER_M", "right", "RED", talk("Your three should not all fear the same thing. I brought three birds. A man with one PIKACHU sent me home.")),
    person(16, 12, "SPRITE_POKEFAN_F", "left", "BROWN", talk("Upstairs you can sit down. Up the lift you cannot.")),
    person(3, 3, "SPRITE_BEAUTY", "down", "BLUE", talk("Up there everybody is at level 50. My level 12 PIDGEY was thrilled. My level 80 PIDGEOT has not spoken to me since.")),
  }
  PLACES.TOWER_2F = {
    person(8, 2, "SPRITE_GENTLEMAN", "down", "BROWN", talk("I have watched this tower since it opened. Two runs won in a row is common. The third is where PALMER comes down, and that is where it ends for most.")),
    person(14, 6, "SPRITE_TEACHER", "left", "GREEN", talk("What your POKéMON hold comes back after every battle here, berries too. Give all three something.")),
    person(3, 6, "SPRITE_SUPER_NERD", "right", "BLUE", talk("There is a house like this in VERMILION, only there they lend you the POKéMON. I am better with my own. I am not good with my own.")),
    person(18, 2, "SPRITE_TWIN", "down", "RED", talk("Dad is upstairs losing. I am allowed one lemonade.")),
  }
  PLACES.TOWER_ELEVATOR = { person(3, 1, "SPRITE_RECEPTIONIST", "down", "BLUE", act("towerLift")) }
  PLACES.TOWER_HALLWAY = {
    person(3, 2, "SPRITE_RECEPTIONIST", "right", "GREEN", talk("Any door you like. Behind every one waits the same thing: an attendant and seven trainers.")),
    person(18, 2, "SPRITE_YOUNGSTER", "left", "RED", talk("I am choosing a door. I have been choosing since lunch.")),
  }
  PLACES.TOWER_ROOM = { person(1, 2, "SPRITE_RECEPTIONIST", "right", "RED", act("towerRoom")) }

  ----------------------------------------------------------------
  -- The BATTLE FACTORY
  ----------------------------------------------------------------
  local FACTORY
  -- After a win you may take one of theirs for one of yours.
  local function swap(vm, three, theirs)
    if not ask(vm, "You may take one of the POKéMON you just beat in place of one of yours. Swap?") then return end
    local lines = {}
    for i, mon in ipairs(theirs) do lines[i] = label(mon) end
    lines[#lines + 1] = "NONE"
    local take = theirs[S.choose(vm, "Which of theirs?", lines)]
    if not take or not ask(vm, card(take) .. "\fTake it?") then return end
    lines = {}
    for i, mon in ipairs(three) do lines[i] = label(mon) end
    lines[#lines + 1] = "NONE"
    local give = S.choose(vm, "For which of yours?", lines)
    if not three[give] then return end
    mend({ take })
    local old = three[give]
    three[give] = take
    sfx("Sfx_GetTrademon")
    say(vm, S.name(old.species) .. " goes back to the machine. " .. S.name(take.species) .. " is yours for now.")
  end
  FACTORY = { key = "factory", map = "LAIRS_FACTORY_ROOM", x = 2, y = 10, foeX = 6, foeY = 10, swap = swap,
    level = function() return 50 end,
    grade = function(i, runs) return math.min(7, math.floor(i / 2) + runs) end,
    boss = function(level)
      return { class = "THORTON", name = "THORTON", sprite = "SUPER_NERD", palette = "BLUE", title = title("THORTON", "THORTON"),
        party = team(THORTON, level, 7),
        hello = "A man walks in reading a clipboard.\fTHORTON: Twenty wins with machines' POKéMON. The machines are mine. I would like to know what you did to them.",
        lost = "Noted. I will write it down as a fault in the machines.", won = "As calculated. Nearly." }
    end,
    prize = "MASTER_BALL", prizeWords = "THORTON left this. He said he built it to see if he could and has no use for a ball that cannot miss.",
    warning = "One thing. Win the next seven too and the FACTORY HEAD comes out of his workshop for the last battle. He does not like to." }
  kit.ARENA.factory = FACTORY
  R.acts.factoryRoom = function(vm)
    if owed(vm, FACTORY) then return end
    if not ask(vm, "This is the battle floor of the FACTORY. You fight with our POKéMON, all at level 50. Yours wait here with me."
      .. "\fSix are ready. You take three, and after every win you may swap one for one of the loser's. Seven battles.\fShall I open the machines?") then
      return say(vm, "They keep. That is what the machines are for.")
    end
    local runs = tonumber(get("factoryRuns")) or 0
    local six = team(draw(6, {}), 50, math.min(7, 2 + runs))
    local three = pick(vm, six, 3, { "Your first POKéMON?", "Your second?", "Your third?" }, true)
    if not three then return say(vm, "Back they go. Come again and there will be six others.") end
    start(vm, FACTORY, three)
  end
  R.acts.factoryDesk = function(vm)
    if not get("factoryTold") then
      set("factoryTold")
      say(vm, "Welcome to the BATTLE FACTORY!\fHere nobody brings a team. We lend you three POKéMON at level 50, and the trainers you meet have borrowed theirs too."
        .. "\fSeven wins in a row earn 3 BATTLE POINTS, the same points as in the BATTLE TOWER near OLIVINE. My colleagues on the left take them.")
    end
    local runs, best = tonumber(get("factoryRuns")) or 0, tonumber(get("factoryBest")) or 0
    say(vm, "The stairs behind me lead past the machines to the battle floor."
      .. "\fYour runs without a break: " .. runs .. ". Your best: " .. best .. ". You hold " .. points() .. " BP.")
  end
  PLACES.FACTORY_1F = {
    person(12, 3, "SPRITE_RECEPTIONIST", "down", "BLUE", act("factoryDesk")),
    person(19, 3, "SPRITE_CLERK", "down", "BLUE", act("arenaTonics")),
    person(20, 3, "SPRITE_CLERK", "down", "GREEN", act("arenaHeld")),
    person(4, 8, "SPRITE_SUPER_NERD", "right", "BROWN", talk("You learn more from one battle with a stranger's POKéMON than from ten with your own. I read that. Then I lost with a stranger's POKéMON.")),
    person(21, 8, "SPRITE_LASS", "left", "RED", talk("Look at what the other side sends out. If one of theirs gave you trouble, take it from them after the battle!")),
    person(8, 1, "SPRITE_SCIENTIST", "down", "BLUE", talk("Staff only behind the desk. And you. Everybody, in fact. It is where the stairs are.")),
  }
  PLACES.FACTORY_HALLWAY = {
    person(4, 5, "SPRITE_SCIENTIST", "right", "BLUE", talk("Every POKéMON in these machines was raised here, fed here and has never met its trainer. They do not mind. We asked.")),
    person(6, 9, "SPRITE_SCIENTIST", "left", "RED", talk("THORTON built the machines. He comes out when somebody wins too often, to see what is wrong with them.")),
  }
  PLACES.FACTORY_ROOM = { person(6, 5, "SPRITE_SCIENTIST", "left", "GREEN", act("factoryRoom")) }

  for id, objects in pairs(PLACES) do
    for i, object in ipairs(objects) do object.index = i end
    mod.content.maps:patch("LAIRS_" .. id, { objects = objects })
  end
  return { build = function() end }
end
