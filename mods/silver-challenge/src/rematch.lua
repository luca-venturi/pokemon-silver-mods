-- Rematches once the League has been beaten. The 16 Gym Leaders phone for one
-- after another, in the order of their badges. When the last has lost, the
-- rival walks up for a battle, then Lyra if Polished Refresh has brought her, and
-- the League goes up a level. Beating it brings
-- a stronger Red back and starts the leaders again. That happens twice; after
-- that every leader accepts at any time.
return function(kit)
  local mod = kit.mod
  local FieldMoves = require("src.world.gen2.FieldMoves")
  local HallOfFame = require("src.core.gen2.HallOfFame")
  local Mon = require("src.battle.gen2.Mon")
  local World = require("src.world.gen2.World")
  local Npc = require("src.world.gen2.Npc")
  local Rematch = {}
  local game, asked

  -- Sapphire Look 1.2 to 2.1 brings these rematches itself, with the same marks
  -- in the save. While it does, these sleep: every battle counts once.
  local LOOK = "silver_sapphire_look"
  local function elsewhere()
    local look = mod.find(LOOK)
    if not look or type(look.exports) == "table" and look.exports.rematches == mod.id then return false end
    if tostring(look.version):find("^1%.[01]%.") then return false end -- these had none yet
    return kit.optionOf(LOOK, "rematches", mod.game) ~= false
  end
  function Rematch.awake() return mod.options:get("rematches") ~= false and not elsewhere() end

  local BADGES = { FALKNER = "ZEPHYR", BUGSY = "HIVE", WHITNEY = "PLAIN", MORTY = "FOG",
    CHUCK = "STORM", JASMINE = "MINERAL", PRYCE = "GLACIER", CLAIR = "RISING",
    BROCK = "BOULDER", MISTY = "CASCADE", LT_SURGE = "THUNDER", ERIKA = "RAINBOW",
    JANINE = "SOUL", SABRINA = "MARSH", BLAINE = "VOLCANO", BLUE = "EARTH" }
  local LEAGUE = { WILL = true, KOGA = true, BRUNO = true, KAREN = true, CHAMPION = true }

  -- The last one of each team is its strongest.
  local TEAMS = {
    FALKNER = "NOCTOWL FEAROW DODRIO GLIGAR SKARMORY PIDGEOT",
    BUGSY = "BUTTERFREE BEEDRILL ARIADOS PINSIR HERACROSS SCIZOR",
    WHITNEY = "CLEFABLE WIGGLYTUFF GRANBULL FURRET BLISSEY MILTANK",
    MORTY = "HAUNTER HYPNO MISDREAVUS MURKROW MISDREAVUS GENGAR",
    CHUCK = "PRIMEAPE HITMONLEE HITMONCHAN HITMONTOP MACHAMP POLIWRATH",
    JASMINE = "MAGNETON FORRETRESS SKARMORY SCIZOR AMPHAROS STEELIX",
    PRYCE = "DEWGONG CLOYSTER SNEASEL JYNX LAPRAS PILOSWINE",
    CLAIR = "DRAGONAIR GYARADOS AERODACTYL CHARIZARD DRAGONITE KINGDRA",
    BROCK = "GOLEM SUDOWOODO OMASTAR KABUTOPS RHYDON STEELIX",
    MISTY = "GOLDUCK QUAGSIRE POLITOED LANTURN LAPRAS STARMIE",
    LT_SURGE = "ELECTRODE MAGNETON AMPHAROS JOLTEON ELECTABUZZ RAICHU",
    ERIKA = "TANGELA JUMPLUFF SUNFLORA VILEPLUME VICTREEBEL BELLOSSOM",
    JANINE = "WEEZING ARIADOS MUK TENTACRUEL CROBAT VENOMOTH",
    SABRINA = "MR__MIME SLOWBRO HYPNO WOBBUFFET ESPEON ALAKAZAM",
    BLAINE = "MAGCARGO NINETALES FLAREON MAGMAR ARCANINE RAPIDASH",
    BLUE = "PIDGEOT ALAKAZAM RHYDON GYARADOS EXEGGUTOR ARCANINE",
    WILL = "JYNX EXEGGUTOR SLOWBRO GIRAFARIG ESPEON XATU",
    KOGA = "ARIADOS VENOMOTH MUK FORRETRESS TENTACRUEL CROBAT",
    BRUNO = "HITMONTOP HITMONLEE HITMONCHAN STEELIX HERACROSS MACHAMP",
    KAREN = "VILEPLUME MURKROW SNEASEL GENGAR UMBREON HOUNDOOM",
    RED = "ESPEON SNORLAX VENUSAUR CHARIZARD BLASTOISE PIKACHU",
    RIVAL2 = "SNEASEL MAGNETON ALAKAZAM GENGAR CROBAT",
    LYRA = "AZUMARILL JUMPLUFF GIRAFARIG URSARING AMPHAROS",
    CHAMPION = "GYARADOS AERODACTYL CHARIZARD KINGDRA DRAGONITE DRAGONITE",
  }

  -- Moves that need a second turn, a partner move or luck, or that a trainer
  -- only wastes.
  local SKIP = {}
  for id in ([[SELFDESTRUCT EXPLOSION HYPER_BEAM SOLARBEAM DREAM_EATER SNORE FRUSTRATION
      RETURN FLY DIG RAZOR_WIND SKY_ATTACK SKULL_BASH FUTURE_SIGHT HIDDEN_POWER ZAP_CANNON
      DYNAMICPUNCH FOCUS_PUNCH THIEF BEAT_UP PRESENT MAGNITUDE FURY_CUTTER ROLLOUT OUTRAGE
      THRASH PETAL_DANCE BIDE TAKE_DOWN DOUBLE_EDGE SUBMISSION HI_JUMP_KICK JUMP_KICK
      STRUGGLE FLAIL REVERSAL PAY_DAY RAGE UPROAR]]):gmatch("%S+") do SKIP[id] = true end
  local HELPERS = { "SPORE", "SLEEP_POWDER", "LOVELY_KISS", "HYPNOSIS", "THUNDER_WAVE",
    "STUN_SPORE", "CONFUSE_RAY", "RECOVER", "SOFTBOILED", "MILK_DRINK", "TOXIC" }
  local SPECIAL = { FIRE = true, WATER = true, GRASS = true, ELECTRIC = true,
    PSYCHIC = true, ICE = true, DRAGON = true, DARK = true }
  local function typeName(t) return (tostring(t):gsub("_TYPE$", "")) end

  -- Three attacks of different types and one move that helps.
  function Rematch.moves(data, species, level)
    local def = data.pokemon[species]
    local known, list = {}, {}
    local function learn(id)
      if id and data.moves[id] and not known[id] then
        known[id] = true
        list[#list + 1] = id
      end
    end
    for _, row in ipairs(def.levelMoves or {}) do
      if row.level <= level then learn(row.move) end
    end
    for _, id in ipairs(def.tmhm or {}) do learn(id) end
    local function worth(id)
      local move = data.moves[id]
      if SKIP[id] or (move.power or 0) < 40 then return 0 end
      local kind = typeName(move.type)
      local base = def.baseStats
      local value = move.power * (move.accuracy or 100) / 100
        * (SPECIAL[kind] and base.specialAttack or base.attack)
      for _, t in ipairs(def.types) do
        if typeName(t) == kind then value = value * 1.5 break end
      end
      return value
    end
    table.sort(list, function(a, b)
      local x, y = worth(a), worth(b)
      if x ~= y then return x > y end
      return a < b
    end)
    local out, kinds = {}, {}
    local function take(id)
      local pp = data.moves[id].pp or 0
      out[#out + 1] = { id = id, pp = pp, maxPp = pp }
      known[id] = false
    end
    for _, id in ipairs(list) do
      local kind = typeName(data.moves[id].type)
      if #out < 3 and worth(id) > 0 and not kinds[kind] then
        kinds[kind] = true
        take(id)
      end
    end
    for _, id in ipairs(HELPERS) do
      if known[id] then take(id) break end
    end
    for _, id in ipairs(list) do
      if #out < 4 and known[id] and worth(id) > 0 then take(id) end
    end
    if #out == 0 then return nil end
    return out
  end

  -- Silver's own League tops out at 50; then 70, 80, 90 and 100 by turns.
  local LEADER_LEVELS, LEAGUE_LEVELS = { 70, 90 }, { 80, 100 }
  local RIVAL_LEVELS, RED_LEVELS = { 75, 95 }, { 90, 100 }
  local NAMES = { LT_SURGE = "LT.SURGE" }
  local ORDER = { "FALKNER", "BUGSY", "WHITNEY", "MORTY", "CHUCK", "JASMINE", "PRYCE", "CLAIR",
    "BROCK", "MISTY", "LT_SURGE", "ERIKA", "JANINE", "SABRINA", "BLAINE", "BLUE" }
  local function nameOf(class) return NAMES[class] or class end

  -- When all have lost, the League goes up and has to be beaten first.
  local function settle(s)
    for _, class in ipairs(ORDER) do if not s.done[class] then return end end
    if s.waiting or s.league >= s.round then return end
    s.league, s.tell, s.rival = s.round, true, true
    if s.round < #LEADER_LEVELS then s.waiting = true end
  end
  -- round: which teams the leaders bring; done: who lost in this round;
  -- waiting: the League comes first; league: how often it went up; called: who
  -- phoned last; tell: Lance still has to phone; rival: he is on his way, after
  -- `rest` more steps; lyra: the last level she lost at; lost: who
  -- of the two won last; redDue: Red has not been beaten at this level; red: how strong Red is; seen: Oak still has to phone.
  local function state(save)
    local s = save.sapphireLeaders
    if type(s) == "table" and type(s.done) == "table" then return s end
    s = { round = 1, done = {}, league = 0 }
    -- Rematches won with Sapphire Look 1.2 to 1.4 count for the first round.
    local old = type(save.sapphireRematch) == "table" and save.sapphireRematch or {}
    for _, class in ipairs(ORDER) do
      if (tonumber(old[class]) or 0) > 0 then s.done[class] = true end
    end
    settle(s)
    save.sapphireLeaders = s
    return s
  end
  local function finished(s) return s.league >= #LEAGUE_LEVELS end
  function Rematch.level(save, class)
    local s = state(save)
    if LEAGUE[class] then return LEAGUE_LEVELS[s.league] end
    if class == "RIVAL2" or class == "LYRA" then return RIVAL_LEVELS[math.max(1, s.league)] end
    if class == "RED" then return RED_LEVELS[s.red] end
    return LEADER_LEVELS[s.round]
  end

  -- The rival's first Pokemon beats the player's; Lyra has the third one.
  local function partnerOf(who, data)
    local order = data.gen2Constants and data.gen2Constants.eventFlagOrder or {}
    local events = game and game.world and game.world.events
    local lyra = who == "LYRA"
    local it = lyra and mod.find("polished_refresh")
    it = it and type(it.exports) == "table" and it.exports.lyra
    if type(it) == "table" and type(it.starter) == "function" then
      local ok, species = pcall(it.starter, game and game.save)
      if ok and data.pokemon[species or 0] then return species end
    end
    for i, name in ipairs(order) do
      if events and events:get(i - 1) then
        if name == "EVENT_GOT_TOTODILE_FROM_ELM" then return lyra and "TYPHLOSION" or "MEGANIUM" end
        if name == "EVENT_GOT_CHIKORITA_FROM_ELM" then return lyra and "FERALIGATR" or "TYPHLOSION" end
      end
    end
    return lyra and "MEGANIUM" or "FERALIGATR"
  end
  function Rematch.party(data, class, top, last)
    local party, below = {}, { 4, 4, 3, 2, 2, 0 }
    for species in (TEAMS[class] .. (last and " " .. last or "")):gmatch("%S+") do
      local level = top >= 100 and 100 or top - below[#party + 1]
      local mon = Mon.new(data, species, level, {
        moves = Rematch.moves(data, species, level),
        dvs = { attack = 13, defense = 13, speed = 13, special = 13 },
        statExp = { hp = 25600, attack = 25600, defense = 25600, speed = 25600, special = 25600 },
      })
      if mon then party[#party + 1] = mon end
    end
    return party
  end

  mod.events:on("game.ready", function(event) game = event and event.game or game end)
  local function on(save)
    return save and Rematch.awake() and HallOfFame.hasEntered(save)
  end

  local function hasBadge(save, badge)
    if FieldMoves.hasBadge(save, badge) then return true end
    local kanto = save.player and save.player.kantoBadges or {}
    for i, name in ipairs(FieldMoves.KANTO_BADGES) do
      if name == badge then return (kanto[name] or kanto[i]) and true or false end
    end
    return false
  end

  -- The first who has not lost yet in this round.
  local function nextUp(save)
    local s = state(save)
    if s.waiting or finished(s) then return nil end
    for _, class in ipairs(ORDER) do
      if not s.done[class] then return hasBadge(save, BADGES[class]) and class or nil end
    end
  end
  function Rematch.ready(save, class) return on(save) and nextUp(save) == class or false end
  function Rematch.accepts(save, class)
    return Rematch.ready(save, class) or on(save) and finished(state(save)) or false
  end
  -- How many teams of this leader have been beaten.
  function Rematch.done(save, class)
    if not on(save) then return 0 end
    local s = state(save)
    return s.round - 1 + (s.done[class] and 1 or 0)
  end
  Rematch.leaders, Rematch.badges, Rematch.nameOf = ORDER, BADGES, nameOf

  local function page(text) return { op = "rawtext", text = text } end
  local function ring(save, class, red)
    local s = state(save)
    local rows = { { op = "reanchormap" }, { op = "pause", frames = 50 }, { op = "opentext" } }
    if red then
      rows[#rows + 1] = page("RING!…RING!…\nPROF.OAK: Hello!")
      rows[#rows + 1] = page("RED is back on\nMT.SILVER,")
      rows[#rows + 1] = page("and stronger than\never before!")
    elseif class then
      rows[#rows + 1] = page("RING!…RING!…\n" .. nameOf(class) .. ": Hello!")
      rows[#rows + 1] = page("I want a rematch!")
      rows[#rows + 1] = page("Come to my GYM!")
    else
      rows[#rows + 1] = page("RING!…RING!…\nLANCE: Hello!")
      rows[#rows + 1] = page("You beat all the\nGYM LEADERS again!")
      rows[#rows + 1] = page("The LEAGUE trained\nhard. Our best is")
      rows[#rows + 1] = page("now Lv" .. LEAGUE_LEVELS[s.league] .. ".\nCome and try!")
    end
    for _, row in ipairs({ { op = "waitbutton" }, { op = "hangup" }, { op = "closetext" }, { op = "end" } }) do
      rows[#rows + 1] = row
    end
    return rows
  end

  -- ---------------------------------------------------------- the rival

  local DELTA = { left = { -1, 0 }, right = { 1, 0 }, down = { 0, 1 }, up = { 0, -1 } }
  local BACK = { left = "right", right = "left", up = "down", down = "up" }
  local RIVAL_ENCOUNTER, RIVAL_AFTER = 0x1f, 0x20
  local rival -- whoever is walking up: the rival or Lyra

  -- Lyra belongs to Polished Refresh, which says who she is and whether she may
  -- come. Without her everything goes on. She comes once for each level of the
  -- League; a save that was past the rival before she existed meets her too.
  local function lyra()
    local other = mod.find("polished_refresh")
    local it = other and type(other.exports) == "table" and other.exports.lyra
    local class = type(it) == "table" and game and game.data.trainers.classes[it.class]
    return class and it or nil, class or nil
  end
  local function lyraDue(world, save, s)
    if s.rival or s.league <= (s.lyra or 0) then return false end
    local it = lyra()
    if not it or not (world.sprites and world.sprites[it.sprite]) then return false end
    if type(it.ready) ~= "function" then return true end
    local ok, yes = pcall(it.ready, save)
    return ok and yes and true or false
  end

  -- The longest free way, up to five steps, that ends beside the player.
  local function wayTo(world)
    local p, best, length = world.player, nil, 1
    for _, dir in ipairs({ "left", "right", "down", "up" }) do
      local d, n = DELTA[dir], 0
      for i = 1, 5 do
        local x, y = p.cellX + d[1] * i, p.cellY + d[2] * i
        local free = world.map:inBounds(x, y) and world.map:isWalkableCell(x, y)
        for _, e in ipairs(free and world.entities or {}) do
          if e ~= p and e.cellX == x and e.cellY == y then free = false end
        end
        if not free then break end
        n = i
      end
      if n > length then best, length = dir, n end
    end
    return best, length
  end
  local function put(world, npc, out)
    for _, list in ipairs({ world.npcs, world.entities }) do
      for i = #list, 1, -1 do if list[i] == npc then table.remove(list, i) end end
      if not out then list[#list + 1] = npc end
    end
  end
  local LYRA_LOST = "SilverChallengeLyraLost"
  local function lyraScript(world, save, steps)
    local it, entry = lyra()
    local winText = it.winText
    if not (winText and world.text and world.text[winText]) then
      if world.text then world.text[LYRA_LOST] = winText or "Wow!\nYou're amazing!" end
      winText = LYRA_LOST
    end
    return {
      { op = "playmusic", id = 0x0b },
      { op = "pause", frames = steps * 17 + 12 },
      { op = "opentext" },
      page("LYRA: " .. (save.player.name or "") .. "!\nI found you!"),
      page("I hear you beat all\nGYM LEADERS again!"),
      page("My team has grown,\ntoo. Let's battle!"),
      { op = "waitbutton" }, { op = "closetext" },
      { op = "winlosstext", winText = winText },
      { op = "loadtrainer", class = entry.index, member = it.member or 1 },
      { op = "startbattle" }, { op = "reloadmapafterbattle" },
      { op = "opentext" },
      page("LYRA: That was fun!\nThank you!"),
      page(finished(state(save)) and "You're the best\ntrainer I know!" or "Next time we'll be\neven stronger!"),
      { op = "waitbutton" }, { op = "closetext" }, { op = "end" },
    }
  end
  local function moves(dir, n)
    local list = {}
    for i = 1, n do list[i] = dir end
    return list
  end
  local function rivalScript(world, save, steps)
    local name = save.rival and save.rival.name or "SILVER"
    local entry = world.game.data.trainers.classes.RIVAL2
    local winText
    for _, list in pairs(world.vm.scripts) do
      if type(list) == "table" and not winText then
        local text
        for _, row in ipairs(list) do
          if row.op == "winlosstext" then text = row.winText end
          if row.op == "loadtrainer" and row.class == entry.index then winText = text break end
        end
      end
    end
    return {
      { op = "playmusic", id = RIVAL_ENCOUNTER },
      { op = "pause", frames = steps * 17 + 12 },
      { op = "opentext" },
      page(name .. ": There\nyou are!"),
      page("You beat all the\nGYM LEADERS again?"),
      page("I've trained hard\ntoo. Now face me!"),
      { op = "waitbutton" }, { op = "closetext" },
      { op = "winlosstext", winText = winText },
      { op = "loadtrainer", class = entry.index, member = 1 },
      { op = "startbattle" }, { op = "reloadmapafterbattle" },
      { op = "playmusic", id = RIVAL_AFTER },
      { op = "opentext" },
      page("...You win again."),
      page("Next time I'll be\neven stronger!"),
      { op = "waitbutton" }, { op = "closetext" }, { op = "end" },
    }
  end

  function World:challengeRival(save, s, due)
    local p = self.player
    if rival then
      if rival.world ~= self or rival.map ~= self.map.id then
        put(rival.world, rival.npc, true)
        rival = nil
        return
      end
      -- Coming back from a battle builds the people of the map anew.
      local there
      for _, e in ipairs(self.entities or {}) do if e == rival.npc then there = true end end
      if not there then put(self, rival.npc) end
      if not self:busy() and not rival.leaving then
        -- The battle is over: off he goes.
        local gone = rival
        gone.leaving = true
        gone.npc:queueApiMoves(moves(gone.dir, gone.steps), function()
          put(self, gone.npc, true)
          if rival == gone then rival = nil end
          if self.vm.playMapMusicFn then self.vm.playMapMusicFn() end
        end)
      end
      return
    end
    if not (s.rival or due) or not p or p.moving or not self.vm or self.queuedScript or self:busy() then return end
    local def = self.map and self.map.def
    if not def or def.environment ~= "TOWN" and def.environment ~= "ROUTE" then return end
    if tostring(self.playerState):lower():find("surf") then return end
    -- After a defeat he leaves the player alone for a while.
    if (s.rest or 0) > 0 then
      local cell = p.cellX * 1000 + p.cellY
      if self.challengeCell ~= cell then self.challengeCell, s.rest = cell, s.rest - 1 end
      return
    end
    local dir, steps = wayTo(self)
    local who = s.rival and "RIVAL2" or "LYRA"
    local key = s.rival and "SPRITE_RIVAL" or lyra().sprite
    local sprite = self.sprites and self.sprites[key]
    if not dir or not sprite then return end
    local d = DELTA[dir]
    local npc = Npc.new(self.map.id, { index = 249, name = s.rival and "RIVAL" or "LYRA", sprite = key,
      movement = 6, x = p.cellX + d[1] * steps, y = p.cellY + d[2] * steps }, sprite)
    npc.passable, npc.facing = true, BACK[dir]
    if p.stopForEvent then p:stopForEvent() end
    self:applySpritePalette(npc)
    put(self, npc)
    rival = { npc = npc, dir = dir, steps = steps, world = self, map = self.map.id }
    npc:queueApiMoves(moves(BACK[dir], steps - 1))
    p.facing = dir
    asked = who
    self.vm:start((s.rival and rivalScript or lyraScript)(self, save, steps))
  end

  local step = World.stepBody
  function World:stepBody(...)
    game = self.game or game
    local save = game and game.save
    if on(save) then
      local s = state(save)
      local def = self.map and self.map.def
      local class = nextUp(save)
      local due = lyraDue(self, save, s)
      self:challengeRival(save, s, due)
      local told = s.tell and not s.rival and not due
      if (told or s.seen or class and s.called ~= class) and self.vm and not self.queuedScript
          and not self:busy() and self.player and not self.player.moving
          and not (def and def.phoneService == false) then
        local red = s.seen
        if red then s.seen = nil
        elseif told then s.tell, class = nil, nil
        else s.called = class end
        self:playSfxNamed("Sfx_Call", 106)
        self.queuedScript = ring(save, class, red)
      end
    end
    return step(self, ...)
  end

  mod.hooks:wrap("trainer.party", function(next, class, member, party)
    party = next(class, member, party)
    local save = game and game.save
    if asked == "LYRA" then
      local it = lyra()
      if it and it.class == class and (it.member or 1) == (tonumber(member) or it.member or 1) then class = "LYRA" end
    end
    if not (on(save) and TEAMS[class]) then return party end
    local s = state(save)
    if LEAGUE[class] then if s.league == 0 then return party end
    elseif class == "RED" then if not s.red then return party end
    elseif asked ~= class then return party end
    local ok, team = pcall(Rematch.party, game.data, class, Rematch.level(save, class),
      (class == "RIVAL2" or class == "LYRA") and partnerOf(class, game.data) or nil)
    if ok and #team == 6 then return team end
    mod.log:warn("rematch: %s keeps the old team (%s)", tostring(class), tostring(team))
    return party
  end, -1000)

  mod.events:on("battle.ended", function(event)
    local battle = event and event.battle
    local core = battle and battle.battle or battle
    if not core or core.challengeCounted then return end
    core.challengeCounted = true
    local class = core.trainer and core.trainer.classId
    local save = game and game.save
    if on(save) then
      local s = state(save)
      if event.result == "win" and class == "CHAMPION" and s.league > (s.red or 0) then
        s.red, s.seen, s.tell, s.redDue = s.league, true, nil, true
      end
      if event.result == "win" and class == "RED" then s.redDue = nil end
      if asked == "LYRA" or asked == "RIVAL2" and class == asked then
        s.lost = event.result ~= "win" and asked or nil
      end
      if asked == "LYRA" then
        if event.result == "win" then s.lyra, s.rest = s.league, nil else s.rest = 150 end
        asked = nil
      elseif class == "RIVAL2" and asked == class then
        -- Lyra gives the player a moment.
        if event.result == "win" then s.rival, s.rest = nil, s.league > (s.lyra or 0) and lyra() and 20 or nil else s.rest = 150 end
      elseif event.result == "win" and class == "CHAMPION" and s.waiting then
        s.waiting, s.round, s.done, s.called = nil, s.round + 1, {}, nil
      elseif event.result == "win" and class and asked == class and not finished(s) then
        s.done[class] = true
        settle(s)
      end
    end
    if asked == class then asked = nil end
  end)

  -- ------------------------------------------------- asking a Gym Leader

  -- A leader is whoever's own script starts a leader's battle.
  local function leaderOf(world, npc)
    local key = npc and npc.def and npc.def.scriptKey
    local list = key and world.vm and world.vm.scripts and world.vm.scripts[key]
    if type(list) ~= "table" then return end
    local winText
    for _, row in ipairs(list) do
      if row.op == "winlosstext" then winText = row.winText end
      if row.op == "loadtrainer" then
        for class in pairs(BADGES) do
          local entry = world.game.data.trainers.classes[class]
          if entry and entry.index == row.class then
            return class, row.class, row.member, winText, key
          end
        end
      end
    end
  end

  local interactBody = World.interactBody
  function World:interactBody(...)
    game = self.game or game
    local save = game and game.save
    if not self:busy() then asked = nil end
    if not on(save) or self:busy() or not self.player or not self.vm
        or self.player.moving then
      return interactBody(self, ...)
    end
    local npc = self:facingObject()
    local class, index, member, winText, key = leaderOf(self, npc)
    if not class or npc.onTalk or npc.def.onTalk 
        or not hasBadge(save, BADGES[class]) or not Rematch.accepts(save, class) then
      return interactBody(self, ...)
    end
    if self.player.stopForEvent then self.player:stopForEvent() end
    self.vm.lastTalked = (npc.def.index or 0) + 1
    self:freezeNpc(npc)
    self.talkNpc = npc
    asked = class
    return self.vm:start({
      { op = "faceplayer" }, { op = "opentext" },
      { op = "rawtext", text = "Want a rematch?\nMy best is Lv" .. Rematch.level(save, class) .. "!" },
      { op = "yesorno" },
      { op = "iffalse", script = { { op = "closetext" }, { op = "farsjump", script = key } } },
      { op = "closetext" },
      { op = "winlosstext", winText = winText },
      { op = "loadtrainer", class = index, member = member },
      { op = "startbattle" }, { op = "reloadmapafterbattle" },
      { op = "opentext" },
      { op = "rawtext", text = Rematch.level(save, class) >= 90 and "You're the best\nthere is!"
        or "Next time I'll\nbe stronger!" },
      { op = "waitbutton" }, { op = "closetext" }, { op = "end" },
    })
  end

  -- ---------------------------------------------------------- the notepad

  local GYMS = { FALKNER = "VIOLET CITY", BUGSY = "AZALEA TOWN", WHITNEY = "GOLDENROD CITY", MORTY = "ECRUTEAK CITY",
    CHUCK = "CIANWOOD CITY", JASMINE = "OLIVINE CITY", PRYCE = "MAHOGANY TOWN", CLAIR = "BLACKTHORN CITY",
    BROCK = "PEWTER CITY", MISTY = "CERULEAN CITY", LT_SURGE = "VERMILION CITY", ERIKA = "CELADON CITY",
    JANINE = "FUCHSIA CITY", SABRINA = "SAFFRON CITY", BLAINE = "SEAFOAM ISLANDS", BLUE = "VIRIDIAN CITY" }
  -- What somebody has told the player and is still open. Only reads the save.
  function Rematch.notes(save)
    local list = {}
    local s = type(save) == "table" and save.sapphireLeaders
    if type(s) ~= "table" or type(s.done) ~= "table" or not on(save) then return list end
    local function note(id, title, text)
      list[#list + 1] = { id = "challenge_" .. id, title = title, text = text, group = "REMATCH" }
    end
    local class = nextUp(save)
    if class and s.called == class then
      note("leader", nameOf(class), ("%s phoned and wants a rematch in the GYM of %s. Strongest: Lv%d.")
        :format(nameOf(class), GYMS[class], Rematch.level(save, class)))
    end
    if s.lost == "RIVAL2" and s.rival then
      note("rival", "RIVAL", "Your rival beat you and will be back. Look out in towns and on routes.")
    elseif s.lost == "LYRA" and s.league > (s.lyra or 0) and lyra() then
      note("lyra", "LYRA", "LYRA won and will be back for another battle. Look out in towns and on routes.")
    end
    if s.league > (s.red or 0) and not s.tell then
      note("league", "LEAGUE", ("LANCE phoned: the LEAGUE is stronger now. Go to INDIGO PLATEAU. Strongest: Lv%d.")
        :format(LEAGUE_LEVELS[s.league]))
    end
    if s.redDue and s.red and not s.seen then
      note("red", "RED", ("PROF.OAK phoned: RED is back on MT.SILVER, stronger than before. Strongest: Lv%d.")
        :format(RED_LEVELS[s.red]))
    end
    return list
  end
  mod.exports.Rematch = Rematch
  return Rematch
end
