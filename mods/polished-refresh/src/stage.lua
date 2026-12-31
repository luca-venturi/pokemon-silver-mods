-- What a scene needs: words, questions, walking people, battles, and the
-- people and POKéMON that stand on a map while the story says so.
--
-- A scene is a Lua function run by the engine's own script runner, which owns
-- the text boxes, waits, battles and the input lock. One scene runs at a time.
return function(kit)
  local mod = kit.mod
  local World = require("src.world.gen2.World")
  local Movement = require("src.script.gen2.Movement")
  local S = {}
  local VERB = mod.id .. ":story"
  local PAL = { RED = 8, BLUE = 9, GREEN = 10, BROWN = 11, PINK = 12 }
  local FACE = { down = 6, up = 7, left = 8, right = 9, still = 1, alive = 22, wander = 2, around = 3 }
  local DELTA = { up = { 0, -1 }, down = { 0, 1 }, left = { -1, 0 }, right = { 1, 0 } }
  local BACK = { up = "down", down = "up", left = "right", right = "left" }
  S.back = BACK

  local function world() return mod.world:overworld() end
  S.world = world

  -- What has happened. Saves of version 1 used other names, so none of their
  -- half-finished events can confuse this story.
  function S.get(name) return kit.recall("story_" .. name) end
  function S.set(name, value) kit.remember("story_" .. name, value == nil and true or value) end

  ----------------------------------------------------------------
  -- Running a scene
  ----------------------------------------------------------------
  local pending
  mod.commands:register(VERB, function(ctx)
    local scene = pending
    pending = nil
    if scene then return scene(ctx.vm) end
  end)
  function S.play(scene)
    local w = world()
    if not w or w.queuedScript or pending then return false end
    pending = scene
    w.queuedScript = { { op = "modcommand", verb = VERB, args = {} }, { op = "end" } }
    return true
  end
  function S.idle()
    local w = world()
    return w and not w:busy() and not w.fade and not w.queuedScript and not pending and not mod.game.stack:top()
      and w.player and not w.player.moving and not w.moveState
  end

  function S.sfx(name) world():playSfxNamed(name, 1) end
  function S.say(vm, text) vm:showRaw(text) end
  function S.ask(vm, text)
    vm:showRaw(text, true)
    return coroutine.yield({ kind = "yesorno" }) == true
  end
  function S.wait(vm, frames) vm:waitFrames(frames) end
  -- A list to pick from, after the words that ask. Returns the number of the line, or 0 for B. Seven lines fit.
  function S.choose(vm, text, items)
    local width = 0
    for _, item in ipairs(items) do width = math.max(width, #item) end
    vm:showRaw(text)
    local choice = coroutine.yield({ kind = "menu", style = "vertical",
      header = { left = 0, top = 0, right = math.min(19, width + 3), bottom = #items * 2 + 2, dataFlags = 0x80, items = items, cursor = 1 } })
    return tonumber(choice) or 0
  end
  function S.shake(vm, frames) world():earthquake(0x40, frames) vm:waitFrames(frames + 2) end
  function S.flash(vm, count)
    for _ = 1, count do
      world():screenFade("outWhite") vm:waitFrames(6)
      world():screenFade("inWhite") vm:waitFrames(10)
    end
  end
  function S.dark(vm) world():screenFade("outBlack") vm:waitFrames(30) end
  function S.light(vm) world():screenFade("inBlack") vm:waitFrames(20) end
  function S.cry(species) world():playCry(mod.game.data.pokemon[species].index) end
  function S.name(species) return mod.game.data.pokemon[species].name end

  ----------------------------------------------------------------
  -- People
  ----------------------------------------------------------------
  local function object(mapId, id)
    local def = world().maps[mapId]
    for _, one in ipairs(def and def.objects or {}) do
      if one.owner == mod.id and one.name == "LAIRS_" .. id then return one end
    end
  end
  function S.remove(id, mapId)
    mapId = mapId or world().map.id
    local one = object(mapId, id)
    if one then mod.world:removeNpc(mapId .. "_obj_" .. one.index) end
  end
  function S.npc(id)
    local mapId = world().map.id
    local one = object(mapId, id)
    local handle = one and mod.world:npc(mapId, one.index)
    return handle and handle.npc
  end
  function S.put(id, sprite, palette, x, y, stance, mapId)
    mapId = mapId or world().map.id
    if not object(mapId, id) then
      mod.world:spawnNpc(mapId, { name = "LAIRS_" .. id, sprite = sprite, palette = PAL[palette] or 0,
        movement = FACE[stance or "down"], x = x, y = y, radius = { x = stance == "wander" and 2 or 0, y = stance == "wander" and 2 or 0 },
        hours = { -1, -1 }, type = 0, sight = 0 })
    end
    return S.npc(id)
  end
  function S.face(npc, dir) if npc then npc.facing = dir end end
  function S.towards(npc, x, y)
    local dx, dy = x - npc.cellX, y - npc.cellY
    if math.abs(dx) > math.abs(dy) then return dx > 0 and "right" or "left" end
    return dy > 0 and "down" or "up"
  end
  function S.meet(npc)
    local p = world().player
    if not npc then return end
    npc.facing = S.towards(npc, p.cellX, p.cellY)
    p.facing = BACK[npc.facing]
  end
  -- "up 3 left 2"
  function S.walk(vm, npc, path)
    for dir, count in path:gmatch("(%a+) ?(%d*)") do
      for _ = 1, tonumber(count) or 1 do
        if not npc then return end
        npc:stepNow(dir)
        for _ = 1, 60 do
          if not npc.moving then break end
          vm:waitFrames(1)
        end
      end
    end
  end
  function S.walkPlayer(vm, path)
    local bytes = {}
    for dir, count in path:gmatch("(%a+) ?(%d*)") do
      for _ = 1, tonumber(count) or 1 do bytes[#bytes + 1] = Movement.stepByte(dir) end
    end
    bytes[#bytes + 1] = Movement.STEP_END
    coroutine.yield({ kind = "move", object = 0, bytes = bytes })
  end
  function S.facePlayer(dir) world().player.facing = dir end
  function S.glide(vm, npc, from, to, frames, sway)
    if not npc then return end
    for i = 0, frames do
      local t = i / frames
      npc.spriteYOffset = math.floor(from + (to - from) * t * t * (3 - 2 * t) + (sway or 0) * math.sin(i / 5) + 0.5)
      vm:waitFrames(1)
    end
    npc.spriteYOffset = to
  end
  function S.hop(vm, npc, times)
    for _ = 1, times or 1 do S.glide(vm, npc, 0, -10, 8) S.glide(vm, npc, -10, 0, 8) end
  end

  local function free(x, y)
    local w = world()
    return w.map:isWalkable(x, y) and not w.map:warpAt(x, y) and not w:npcAtCell(x, y)
  end
  S.free = free
  -- A straight way up to the player from two to five steps off, or nil.
  function S.way()
    local p = world().player
    local best
    for _, dir in ipairs({ "down", "left", "right", "up" }) do
      local d, n = DELTA[dir], 0
      while n < 5 and free(p.cellX + d[1] * (n + 1), p.cellY + d[2] * (n + 1)) do n = n + 1 end
      if n >= 2 and (not best or n > best.n) then
        best = { n = n, dir = dir, x = p.cellX + d[1] * n, y = p.cellY + d[2] * n }
      end
    end
    return best
  end
  -- Somebody walks up to the player. Returns the person and the way back.
  function S.arrive(vm, id, sprite, palette)
    local way = S.way()
    local p = world().player
    if not way then
      -- No room at all: stand beside the player.
      for _, dir in ipairs({ "left", "right", "down", "up" }) do
        local d = DELTA[dir]
        if free(p.cellX + d[1], p.cellY + d[2]) then way = { n = 1, dir = dir, x = p.cellX + d[1], y = p.cellY + d[2] } break end
      end
      way = way or { n = 1, dir = "down", x = p.cellX, y = p.cellY + 1 }
    end
    local npc = S.put(id, sprite, palette, way.x, way.y, BACK[way.dir])
    if way.n > 1 then S.walk(vm, npc, BACK[way.dir] .. " " .. (way.n - 1)) end
    S.meet(npc)
    return npc, way.n > 1 and way.dir .. " " .. (way.n - 1) or nil
  end
  function S.depart(vm, id, npc, back)
    if back then S.walk(vm, npc, back) else S.dark(vm) end
    S.remove(id)
    if not back then S.light(vm) end
  end

  ----------------------------------------------------------------
  -- Battles
  ----------------------------------------------------------------
  local function settle(vm)
    for _ = 1, 240 do
      if not world().fade and not mod.game.stack:top() then break end
      vm:waitFrames(1)
    end
    vm:waitFrames(16)
  end
  -- The mark is set before the battle, so every way out of it but a catch
  -- leaves the legendary roaming. Returns "caught", "roams" or nil if you lost.
  function S.fight(vm, species, id)
    kit.startRoaming(species)
    local outcome = coroutine.yield({ kind = "battle",
      wild = { species = mod.game.data.pokemon[species].index, level = kit.legends[species].level } })
    if id then S.remove(id) end
    if outcome == nil then vm.aborted = true return nil end
    settle(vm)
    if kit.isCaught(species) then return "caught" end
    S.say(vm, S.name(species) .. " got away! It roams " .. kit.legends[species].near .. " now.")
    return "roams"
  end

  local classes = {}
  S.teams = {}
  local used = 220
  function S.team(class, name, list)
    used = used + 1
    classes[class] = classes[class] or assert(mod.content.trainers:get(class), class).index
    local party = {}
    for species, level, moves in list:gmatch("([%u%d_]+) (%d+)([^,]*)") do
      local row = { species = species, level = tonumber(level) }
      for move in moves:gmatch("[%u_%d]+") do
        row.moves = row.moves or {}
        row.moves[#row.moves + 1] = move
      end
      party[#party + 1] = row
    end
    S.teams[#S.teams + 1] = { class = class, member = used, record = { id = "LAIRS_" .. name .. used, index = used,
      name = name, party = party, trainerType = party[1].moves and "TRAINERTYPE_MOVES" or "TRAINERTYPE_NORMAL" } }
    return { classes[class], used }
  end
  function S.duel(vm, team, lost)
    vm.winLossArmed, vm.winTextOverride, vm.lossTextOverride = true, lost, nil
    local outcome = coroutine.yield({ kind = "battle", trainer = vm:lookupTrainer(team[1], team[2]) })
    vm.winLossArmed, vm.winTextOverride = nil, nil
    if outcome ~= "win" then vm.aborted = true return false end
    settle(vm)
    return true
  end
  -- A battle between friends: losing it costs nothing, and both teams are well
  -- again after it. Returns whether you won.
  local BATTLE_TYPE, CAN_LOSE = 3, 1
  function S.spar(vm, team, lost, won)
    vm.writeVarFn(BATTLE_TYPE, CAN_LOSE)
    vm.winLossArmed, vm.winTextOverride, vm.lossTextOverride = true, lost, won
    local outcome = coroutine.yield({ kind = "battle", trainer = vm:lookupTrainer(team[1], team[2]) })
    vm.winLossArmed, vm.winTextOverride, vm.lossTextOverride = nil, nil, nil
    settle(vm)
    world():healParty()
    return outcome == "win"
  end

  -- A battle by the rules of the game's own tower mode: no prize money, no
  -- experience, nothing from the bag, and losing costs nothing. `party` are the
  -- POKéMON that fight for you, which need not be your own; `foe` is
  -- { class =, name =, party = { Mon, ... }, lost = what they say beaten, won = what they say winning }.
  function S.match(vm, foe, party)
    local class = assert(mod.content.trainers:get(foe.class), foe.class)
    kit.fixedParty = foe.party
    local outcome = require("src.script.gen2.Specials").block(vm, function(done)
      local started = world():startBattle({ battleTower = true, party = party, trainer = {
        class = class.index, classId = foe.class, className = class.name, memberId = "LAIRS_MATCH",
        name = class.name .. " " .. foe.name, trainerName = foe.name, party = foe.party,
        attributes = class.attributes, baseMoney = class.baseMoney, items = {},
        winText = foe.lost and kit.wrap(foe.lost) or nil, lossText = foe.won and kit.wrap(foe.won) or nil } }, done)
      if not started then done("lose") end
    end)
    kit.fixedParty = nil
    settle(vm)
    return outcome == "win"
  end
  -- Nobody else's rules reach into a team that S.match brought along.
  mod.hooks:wrap("trainer.party", function(nextFn, class, member, party)
    if kit.fixedParty then return kit.fixedParty end
    return nextFn(class, member, party)
  end, 100000)

  -- Hands over an ordinary item. False when the bag is full.
  function S.give(vm, id, count)
    count = count or 1
    local data = mod.game.data
    if not require("src.inventory.Bag").add(mod.game.save, id, count, data) then
      S.say(vm, "Your bag is full!")
      return false
    end
    S.sfx("Sfx_Item")
    local name = data.items[id].name
    S.say(vm, "{PLAYER} received " .. (count > 1 and count .. " " .. name .. "S" or name) .. "!")
    return true
  end

  ----------------------------------------------------------------
  -- Who stands where, and what starts by itself
  ----------------------------------------------------------------
  local actors, byMap, triggers = {}, {}, {}
  -- Whether the part of the story being set up is switched on in the options.
  S.on = true
  -- { id, map, x, y, sprite, palette, stance, when = function, talk = function(vm, npc) }
  function S.actor(one)
    one.sprite, one.on = "SPRITE_" .. one.sprite, S.on
    actors[one.id] = one
    byMap[one.map] = byMap[one.map] or {}
    table.insert(byMap[one.map], one)
  end
  -- fn() is asked on `map` whenever the player stands still; it may S.play.
  function S.trigger(map, fn)
    if not S.on then return end
    triggers[map] = triggers[map] or {}
    table.insert(triggers[map], fn)
  end
  function S.visit(mapId)
    local w = world()
    if not (w and w.events and mod.game.save) then return end
    for _, one in ipairs(byMap[mapId] or {}) do
      if one.on and one.when() then
        S.put(one.id, one.sprite, one.palette, one.x, one.y, one.stance, mapId)
      else
        S.remove(one.id, mapId)
      end
    end
  end
  function S.refresh() S.visit(world().map.id) end

  local tickFrameClocks = World.tickFrameClocks
  function World:tickFrameClocks(...)
    local result = tickFrameClocks(self, ...)
    local list = self.map and triggers[self.map.id]
    if list and S.idle() then
      for _, fn in ipairs(list) do if fn(self.player.cellX, self.player.cellY) then break end end
    end
    return result
  end

  mod.hooks:wrap("world.talk", function(nextFn, w, npc)
    local def = npc and npc.def
    local one = def and def.owner == mod.id and actors[tostring(def.name):match("^LAIRS_(.+)$")]
    if one and one.talk then
      S.play(function(vm)
        if one.stance ~= "alive" and one.stance ~= "still" then S.meet(npc) end
        return one.talk(vm, npc)
      end)
      return
    end
    if def and kit.legendsOn and kit.interrupt and kit.interrupt(w, npc) then return end
    return nextFn(w, npc)
  end)
  return S
end
