-- Difficulty: teams, levels, the choices trainers make, and wild levels.
--
-- A difficulty kept in each save file: NORMAL (the game as it is), HARD or
-- EXPERT. Teams are rebuilt when a battle starts, so nothing in the save or in
-- the game's own data changes and the setting can move both ways at any time.

return function(kit)
  local mod = kit.mod
  local Ai = require("src.battle.gen2.Ai")
  local Mon = require("src.battle.gen2.Mon")
  local TEAMS = kit.part("teams.lua")

  local LEVELS = {
    { id = "off", label = "NORMAL" },
    { id = "hard", label = "HARD" },
    { id = "expert", label = "EXPERT" },
  }
  local DEFAULT, KEY = "hard", "silverTougherTrainers"
  local BY_ID = {}
  for i, row in ipairs(LEVELS) do BY_ID[row.id] = i end

  local function get(save)
    local kept = type(save) == "table" and save[KEY]
    local id = type(kept) == "table" and kept.level
    return BY_ID[id] and id or DEFAULT
  end
  local function set(save, id)
    if type(save) ~= "table" or not BY_ID[id] then return false end
    save[KEY] = { level = id }
    return true
  end
  mod.exports.levels, mod.exports.get, mod.exports.set = LEVELS, get, set

  -- The earlier single mod does exactly this, so while it is on it goes first.
  local function awake()
    return mod.options:get("difficulty") ~= false and not mod.find("silver_tougher_trainers")
  end
  local game
  mod.events:on("game.ready", function(event) game = event and event.game or game end)
  local function level()
    if not game or not game.save or not awake() then return "off" end
    return get(game.save)
  end

  -- ------------------------------------------------------------ how much

  -- Points between which levels are read off in a straight line. Early Johto
  -- hardly changes. From Route 42 on, and above all in Kanto, the game's own
  -- levels fall behind the player, and there they rise most.
  local CURVES = {
    early = { { 1, 1 }, { 8, 9 }, { 16, 18 }, { 30, 32 }, { 100, 100 } },
    late = { { 1, 8 }, { 15, 24 }, { 30, 39 }, { 40, 47 }, { 50, 56 }, { 100, 100 } },
    ship = { { 1, 20 }, { 30, 46 }, { 40, 54 }, { 100, 100 } },
    kanto = { { 1, 44 }, { 25, 51 }, { 34, 57 }, { 40, 61 }, { 50, 67 }, { 60, 72 }, { 81, 90 }, { 100, 100 } },
    kantoWild = { { 1, 45 }, { 40, 59 }, { 60, 72 }, { 100, 100 } },
    silverWild = { { 1, 58 }, { 40, 72 }, { 60, 80 }, { 100, 100 } },
  }
  local function along(curve, value)
    for i = 2, #curve do
      local a, b = curve[i - 1], curve[i]
      if value <= b[1] then
        return a[2] + (b[2] - a[2]) * (math.max(value, a[1]) - a[1]) / (b[1] - a[1])
      end
    end
    return 100
  end

  -- Landmark numbers are the cartridge's (constants/landmark_constants.asm);
  -- places added by other mods come after them and lie in Kanto, except these of
  -- Polished Refresh: Goldenrod Harbor, Magnet Tunnel, Cherrygrove Bay, Rugged Road
  -- and Snowtop Mountain, and Routes 47
  -- and 48 and Yellow Forest. The last three are next to Cianwood, open
  -- early, and have stronger trainers once the League is beaten.
  local BY_CIANWOOD = { [127] = true, [128] = true, [129] = true }
  local EARLY = { [141] = true, [142] = true, [143] = true, [144] = true, [145] = true }
  -- A mod can name its own: exports.difficultyPlaces = { [landmark] = "early" }.
  local function named(at)
    local other = mod.find("polished_refresh")
    local list = other and type(other.exports) == "table" and other.exports.difficultyPlaces
    local place = type(list) == "table" and list[at]
    return CURVES[place or 0] and place or nil
  end
  local ROCKETS = { RADIO_TOWER_1F = true, RADIO_TOWER_2F = true, RADIO_TOWER_3F = true,
    RADIO_TOWER_4F = true, RADIO_TOWER_5F = true, GOLDENROD_UNDERGROUND_WAREHOUSE = true,
    GOLDENROD_UNDERGROUND_SWITCH_ROOM_ENTRANCES = true, GOLDENROD_DEPT_STORE_B1F = true }
  local function placeOf(map)
    local at = map and map.def and tonumber(map.def.landmark) or 0
    if ROCKETS[map and map.id] then return "late" end
    if at > 94 and named(at) then return named(at) end
    if EARLY[at] then return "early" end
    if BY_CIANWOOD[at] then
      local save = game and game.save
      return save and require("src.core.gen2.HallOfFame").hasEntered(save) and "late" or "early"
    end
    if at == 45 or at == 93 then return "silver" end
    if at == 94 then return "ship" end
    if at == 30 or at >= 33 and at <= 42 or at >= 87 and at <= 92 then return "late" end
    if at >= 46 then return "kanto" end
    return "early"
  end
  local function raise(value, place, wild, id)
    local curve = place == "silver" and (wild and "silverWild" or "kanto")
      or wild and place == "kanto" and "kantoWild" or place
    local out = along(CURVES[curve], value)
    if id == "expert" then out = out * 1.1 end
    return math.max(value, math.min(100, math.floor(out + 0.5)))
  end

  -- ------------------------------------------------------------ the moves

  -- Moves a trainer only wastes: two turns, luck, or its own Pokemon.
  local SKIP = {}
  for id in ([[SELFDESTRUCT EXPLOSION HYPER_BEAM SOLARBEAM DREAM_EATER SNORE FRUSTRATION RETURN
      FLY DIG RAZOR_WIND SKY_ATTACK SKULL_BASH FUTURE_SIGHT HIDDEN_POWER ZAP_CANNON
      DYNAMICPUNCH THIEF BEAT_UP PRESENT MAGNITUDE FURY_CUTTER ROLLOUT OUTRAGE THRASH
      PETAL_DANCE BIDE TAKE_DOWN DOUBLE_EDGE SUBMISSION HI_JUMP_KICK JUMP_KICK STRUGGLE
      FLAIL REVERSAL PAY_DAY RAGE FALSE_SWIPE SPIT_UP HORN_DRILL GUILLOTINE FISSURE]]):gmatch("%S+") do
    SKIP[id] = true
  end
  local HELPERS = { "SPORE", "SLEEP_POWDER", "LOVELY_KISS", "HYPNOSIS", "THUNDER_WAVE",
    "STUN_SPORE", "RECOVER", "SOFTBOILED", "MILK_DRINK", "CONFUSE_RAY" }
  local SPECIAL = { FIRE = true, WATER = true, GRASS = true, ELECTRIC = true,
    PSYCHIC = true, ICE = true, DRAGON = true, DARK = true }
  local function typeName(t) return (tostring(t):gsub("_TYPE$", "")) end
  local function asMoves(data, ids)
    local out = {}
    for _, id in ipairs(ids) do
      local def = data.moves[id]
      if def and #out < 4 then out[#out + 1] = { id = id, pp = def.pp or 0, maxPp = def.pp or 0 } end
    end
    return #out > 0 and out or nil
  end

  -- Up to three attacks of different types, then a move that helps.
  local function bestMoves(data, species, lv)
    local def = data.pokemon[species]
    local seen, list = {}, {}
    local function learn(id)
      if data.moves[id] and not seen[id] then seen[id], list[#list + 1] = true, id end
    end
    for _, row in ipairs(def.levelMoves or {}) do if row.level <= lv then learn(row.move) end end
    if lv >= 30 then for _, id in ipairs(def.tmhm or {}) do learn(id) end end
    local worth = {}
    for _, id in ipairs(list) do
      local move, value = data.moves[id], 0
      if not SKIP[id] and (move.power or 0) >= 20 then
        local kind, base = typeName(move.type), def.baseStats
        value = move.power * (move.accuracy or 100)
          * (SPECIAL[kind] and base.specialAttack or base.attack)
        for _, t in ipairs(def.types) do
          if typeName(t) == kind then value = value * 1.5 break end
        end
      end
      worth[id] = value
    end
    table.sort(list, function(a, b)
      if worth[a] ~= worth[b] then return worth[a] > worth[b] end
      return a < b
    end)
    local out, kinds, taken = {}, {}, {}
    local function take(id) out[#out + 1], taken[id] = id, true end
    for _, id in ipairs(list) do
      local kind = typeName(data.moves[id].type)
      if #out < 3 and worth[id] > 0 and not kinds[kind] then kinds[kind] = true take(id) end
    end
    for _, id in ipairs(HELPERS) do if seen[id] and #out < 4 then take(id) break end end
    for _, id in ipairs(list) do
      if #out < 4 and worth[id] > 0 and not taken[id] then take(id) end
    end
    return asMoves(data, out)
  end

  -- ------------------------------------------------------------ the teams

  -- Trained like the player's own: nothing at first, more and more
  -- up to 60. EXPERT trains to the limit.
  local function training(lv, id)
    local part = math.min(1, lv / 60) * (id == "expert" and 1 or 0.6)
    local one = math.floor((255 * part) ^ 2)
    return { hp = one, attack = one, defense = one, speed = one, special = one }
  end
  local function strong(data, species, lv, moves, item, id)
    local dv = id == "expert" and 15 or lv >= 25 and 13 or 11
    return Mon.new(data, species, lv, { moves = moves, item = item, statExp = training(lv, id),
      dvs = { attack = dv, defense = dv, speed = dv, special = dv } })
  end
  local function heldFor(lv)
    return lv >= 40 and "LEFTOVERS" or lv >= 25 and "GOLD_BERRY" or "BERRY"
  end

  local function bossTeam(data, class, id)
    local rows, party = {}, {}
    for row in TEAMS[class]:gmatch("[^,]+") do rows[#rows + 1] = row end
    for i, row in ipairs(rows) do
      local species, lv, rest = row:match("(%S+) (%d+)(.*)")
      lv = tonumber(lv)
      if id == "expert" then lv = math.min(100, math.floor(lv * 1.1 + 0.5)) end
      local moves = {}
      for move in rest:gmatch("%S+") do moves[#moves + 1] = move end
      moves = #moves > 0 and asMoves(data, moves) or bestMoves(data, species, lv)
      local item = (i == #rows or id == "expert") and heldFor(i == #rows and lv or math.min(lv, 39)) or nil
      party[i] = strong(data, species, lv, moves, item, id)
    end
    return #party == #rows and party or nil
  end

  -- Evolutions by level, whatever other mods made of the rest, and late in the
  -- game the four that need a trade.
  local TRADED = { MACHOKE = "MACHAMP", GRAVELER = "GOLEM", HAUNTER = "GENGAR", KADABRA = "ALAKAZAM" }
  local function grown(data, species, lv)
    for _ = 1, 2 do
      local into
      for _, evo in ipairs((data.pokemon[species] or {}).evolutions or {}) do
        if evo.method == "EVOLVE_LEVEL" and (tonumber(evo.level) or 101) <= lv then
          into = into or evo.into
        end
      end
      if not (into and data.pokemon[into]) then break end
      species = into
    end
    return lv >= 45 and TRADED[species] or species
  end
  local function sameMoves(a, b)
    if #(a or {}) ~= #(b or {}) then return false end
    for i, move in ipairs(a or {}) do if move.id ~= b[i].id then return false end end
    return true
  end

  local TRAINED = { RIVAL1 = true, RIVAL2 = true, EXECUTIVEM = true, EXECUTIVEF = true }
  -- Kimono Girls each show one evolution of Eevee. Cal is the player's double.
  local ALONE, UNTOUCHED = { KIMONO_GIRL = true, RIVAL1 = true, RIVAL2 = true }, { CAL = true }

  -- One more, of a kind that others of the same class carry around that level.
  local function companion(data, class, member, party)
    local entry = data.gen2Trainers.classes[class]
    local have, pool, known = {}, {}, {}
    local base = party[1].level
    for _, mon in ipairs(party) do have[mon.species], base = true, math.min(base, mon.level) end
    for _, trainer in ipairs(entry and entry.trainers or {}) do
      for _, row in ipairs(trainer.party or {}) do
        if not have[row.species] and not known[row.species] and math.abs(row.level - base) <= 6 then
          known[row.species], pool[#pool + 1] = true, row.species
        end
      end
    end
    if #pool == 0 then return nil end
    local n = 0
    for c in tostring(member):gmatch(".") do n = (n * 31 + c:byte()) % 9973 end
    return pool[n % #pool + 1], base
  end

  local function ordinaryTeam(data, class, member, party, place, id)
    local out = {}
    local function add(species, from, moves, item)
      local lv = raise(from, place, false, id)
      species = grown(data, species, lv)
      -- A list of moves written for the old level is outgrown after a while.
      if moves and lv - from >= 8 or TRAINED[class] and lv >= 16 then moves = bestMoves(data, species, lv) end
      if TRAINED[class] then
        out[#out + 1] = strong(data, species, lv, moves, item, id)
      else
        out[#out + 1] = Mon.new(data, species, lv, { moves = moves, item = item,
          dvs = { attack = 9, defense = 8, speed = 8, special = 8 } })
      end
    end
    local lowest = 100
    for _, mon in ipairs(party) do lowest = math.min(lowest, mon.level) end
    if #party <= (id == "expert" and 4 or 2) and lowest >= 9 and not ALONE[class] then
      local species, at = companion(data, class, member, party)
      if species then add(species, at) end
    end
    for _, mon in ipairs(party) do
      local own = not sameMoves(mon.moves,
        Mon.movesAtLevel(data.pokemon[mon.species], mon.level, data.moves))
      add(mon.species, mon.level, own and mon.moves or nil, mon.item)
    end
    return out
  end

  -- Below the rematches (-1000), whose teams therefore replace these.
  mod.hooks:wrap("trainer.party", function(next, class, member, party)
    party = next(class, member, party)
    local id = level()
    if id == "off" or type(party) ~= "table" or #party == 0 or UNTOUCHED[class] then return party end
    local data = game.data
    local ok, team = pcall(function()
      if TEAMS[class] then return bossTeam(data, class, id) end
      return ordinaryTeam(data, class, member, party, placeOf(game.world and game.world.map), id)
    end)
    if ok and type(team) == "table" and #team >= #party then return team end
    mod.log:warn("%s %s keeps the old team (%s)", tostring(class), tostring(member), tostring(team))
    return party
  end, -2000)

  -- ------------------------------------------------------------ the choices

  -- One more pass over the moves, switched on by a flag no class has.
  local FLAG = 0x0800
  Ai.FLAGS.CHALLENGE = FLAG
  local SLOW = { EFFECT_RAZOR_WIND = true, EFFECT_SKY_ATTACK = true, EFFECT_SKULL_BASH = true,
    EFFECT_SOLARBEAM = true, EFFECT_HYPER_BEAM = true, EFFECT_FUTURE_SIGHT = true }
  local LASTING = { sleep = true, paralyze = true, toxic = true, burn = true, confuse = true }
  mod.content.ai_classes:register("CHALLENGE", { kind = "layer", flag = "CHALLENGE",
    score = function(view, def, score)
      local hp = math.max(1, view.defender.hp or 1)
      local context = view.context
      local kill = view.best >= hp
      if view.damaging then
        local sure = math.min(100, def.accuracy or 100) / 100
        local worth = math.min(view.damage, hp) * sure
        if SLOW[def.effect] and view.damage < hp then worth = worth / 2 end
        score = score - 4 * worth / math.max(1, math.min(view.best, hp))
        -- Too slow to survive another hit: strike first.
        if view.damage >= hp and def.effect == "EFFECT_PRIORITY_HIT"
            and not (context.smart or {}).enemyFaster then score = score - 3 end
        return score
      end
      if kill then return score + 6 end
      local mine, full = context.enemyHp or 1, context.enemyMaxHp or 1
      if Ai.STAT_UP_EFFECTS[def.effect] and mine * 2 < full then return score + 4 end
      if view.status and LASTING[view.status] and not view.defender.status
          and view.best * 5 < hp * 3 and view.random(100) < 60 then return score - 3 end
      return score
    end })

  local ALL = 0x03FF - Ai.FLAGS.OFFENSIVE + FLAG
  mod.events:on("battle.started", function(event)
    local battle = event and event.battle
    local trainer = battle and battle.trainer
    if not trainer or battle.wild or level() == "off" then return end
    local bytes = {}
    for k, v in pairs(type(trainer.attributes) == "table" and trainer.attributes or {}) do bytes[k] = v end
    bytes[4], bytes[5] = ALL % 256, math.floor(ALL / 256)
    if Ai.switchFlagsOf(bytes) % 8 == 0 then
      bytes[6], bytes[7] = Ai.SWITCH_FLAGS.SOMETIMES, 0
    end
    trainer.attributes = bytes
  end)

  -- ------------------------------------------------------------ in the wild

  local LEGENDS = {}
  for id in ([[ARTICUNO ZAPDOS MOLTRES MEWTWO MEW RAIKOU ENTEI SUICUNE LUGIA HO_OH CELEBI]]):gmatch("%S+") do
    LEGENDS[id] = true
  end
  local function wilder(enc, place)
    local id = level()
    if id == "off" or mod.options:get("wild") == false or type(enc) ~= "table"
        or not tonumber(enc.level) or LEGENDS[enc.species] then return enc end
    local out = {}
    for k, v in pairs(enc) do out[k] = v end
    -- Meant to be caught and trained, so EXPERT adds nothing here.
    out.level = raise(enc.level, place, true, "hard")
    return out
  end
  local function here() return placeOf(game and game.world and game.world.map) end
  mod.hooks:wrap("encounter.species", function(next, enc, ctx)
    enc = next(enc, ctx)
    if not enc or ctx and ctx.kind == "contest" then return enc end
    return wilder(enc, here())
  end)
  mod.hooks:wrap("encounter.fishing", function(next, ...)
    return wilder(next(...), here())
  end)

  -- ------------------------------------------------------------ the setting

  mod.hooks:wrap("ui.options.rows", function(next, g, rows)
    local out = next(g, rows)
    if type(out) ~= "table" or not awake() then return out end
    local save = g and g.save
    if not (save and save.player and g.world and g.world.map) then return out end
    local row = { id = "silver_difficulty", label = "DIFFICULTY", port = true,
      text = function() return LEVELS[BY_ID[get(save)]].label end,
      cycle = function(_, delta)
        local n = (BY_ID[get(save)] - 1 + ((delta or 1) < 0 and -1 or 1)) % #LEVELS + 1
        set(save, LEVELS[n].id)
      end }
    table.insert(out, 1, row)
    return out
  end)

  -- The screen lists its groups first and a row like this one near the end.
  local OptionsMenu = require("src.ui.gen2.OptionsMenu")
  local open = OptionsMenu.new
  function OptionsMenu.new(...)
    local menu = open(...)
    for i, row in ipairs(menu and menu.view or {}) do
      if row.id == "silver_difficulty" and i > 1 then
        table.insert(menu.view, 1, table.remove(menu.view, i))
        break
      end
    end
    return menu
  end

  mod.exports.placeOf, mod.exports.raise = placeOf, raise
  kit.difficulty = { levels = LEVELS, get = get, set = set, awake = awake }
end
