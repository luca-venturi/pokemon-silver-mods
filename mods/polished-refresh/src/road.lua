-- What a map of our own needs: people, trainers who see you, items on the
-- ground, signs, and the little scripts behind them. They are the same records
-- the game's own maps use.
return function(kit)
  local mod = kit.mod
  local R = { acts = {} }
  local PAL = { RED = 8, BLUE = 9, GREEN = 10, BROWN = 11, PINK = 12 }
  local FACE = { down = 6, up = 7, left = 8, right = 9 }
  local LOOK_AROUND = 3
  R.PAL = PAL

  ----------------------------------------------------------------
  -- Words and scripts
  ----------------------------------------------------------------
  local count = 0
  function R.words(text)
    count = count + 1
    local key = "SILVER_ROAD_TEXT_" .. count
    mod.content.text:register(key, kit.wrap(text))
    return key
  end
  local words = R.words
  function R.script(rows)
    count = count + 1
    local key = "SILVER_ROAD_SCRIPT_" .. count
    rows[#rows + 1] = { op = "end" }
    mod.content.map_scripts:register(key, rows)
    return key
  end
  function R.add(rows, more) for _, row in ipairs(more) do rows[#rows + 1] = row end return rows end
  function R.says(text)
    return { { op = "opentext" }, { op = "writetext", text = words(text) }, { op = "waitbutton" },
      { op = "closetext" } }
  end
  local script, add, says = R.script, R.add, R.says
  function R.talk(text) return script(add({ { op = "faceplayer" } }, says(text))) end
  function R.read(text) return script(says(text)) end
  -- One text before an event has happened, another one after it.
  function R.turn(event, before, after)
    return script(add({ { op = "faceplayer" }, { op = "checkevent", event = event },
      { op = "iftrue", script = says(after) } }, says(before)))
  end

  -- Rows this mod runs itself.
  mod.commands:register(mod.id .. ":road", function(ctx, name) return R.acts[name](ctx.vm) end)
  function R.act(name) return { op = "modcommand", verb = mod.id .. ":road", args = { name } } end
  function R.acts.dark(vm) mod.game.world:screenFade("outBlack") vm:waitFrames(30) end
  function R.acts.light(vm) mod.game.world:screenFade("inBlack") vm:waitFrames(20) end
  function R.acts.flash(vm)
    for _ = 1, 3 do
      mod.game.world:screenFade("outWhite") vm:waitFrames(4)
      mod.game.world:screenFade("inWhite") vm:waitFrames(10)
    end
  end
  -- After something has changed: who is on this map now?
  function R.recast()
    kit.sync()
    mod.game.world:loadObjectMasks()
    mod.game.world:rebuildPeople({ seamless = true })
  end

  ----------------------------------------------------------------
  -- Trainers. Their number in the class starts high, clear of other mods.
  ----------------------------------------------------------------
  local CLASS, TEAMS, used = {}, {}, {}
  local TINT = { GRUNTF = "RED", BUG_CATCHER = "BROWN", SCIENTIST = "BLUE", HIKER = "BROWN", CAMPER = "GREEN",
    PICNICKER = "GREEN", BURGLAR = "RED", LASS = "RED", TEACHER = "RED", FIREBREATHER = "RED", BIRD_KEEPER = "BLUE" }
  function R.class(class)
    CLASS[class] = CLASS[class] or assert(mod.content.trainers:get(class), class).index
    return CLASS[class]
  end
  -- `later` levels are added once you are the CHAMPION, where a place can be
  -- reached long before that.
  function R.team(class, name, list, later)
    R.class(class)
    used[class] = (used[class] or 200) + 1
    local party, levels = {}, {}
    for species, level, moves in list:gmatch("([%u%d_]+) (%d+)([^,]*)") do
      local row = { species = species, level = tonumber(level) }
      for move in moves:gmatch("[%u_%d]+") do
        row.moves = row.moves or {}
        row.moves[#row.moves + 1] = move
      end
      party[#party + 1], levels[#levels + 1] = row, row.level
    end
    TEAMS[#TEAMS + 1] = { class = class, member = used[class], levels = levels, later = later or 0,
      record = { id = "SILVER_ROAD_" .. class .. used[class], index = used[class], name = name, party = party,
        trainerType = party[1].moves and "TRAINERTYPE_MOVES" or "TRAINERTYPE_NORMAL" } }
    return used[class]
  end
  function R.build(data)
    for _, one in ipairs(TEAMS) do data.gen2Trainers.classes[one.class].trainers[one.member] = one.record end
    kit.portraits(data)
  end
  function R.sync()
    local more = kit.champion()
    for _, one in ipairs(TEAMS) do
      for i, level in ipairs(one.levels) do one.record.party[i].level = level + (more and one.later or 0) end
    end
  end

  ----------------------------------------------------------------
  -- Things on a map
  ----------------------------------------------------------------
  function R.person(x, y, sprite, face, palette, scriptKey, flag)
    return { x = x, y = y, sprite = sprite, movement = FACE[face] or LOOK_AROUND, palette = PAL[palette] or 0,
      radius = { x = 0, y = 0 }, hours = { -1, -1 }, type = 0, sight = 0, script = 0, scriptKey = scriptKey,
      eventFlag = flag or 65535 }
  end
  -- t = { x, y, sprite, face, sight, class, name, team, event, seen, lost, after, hide = flag, later = levels }
  function R.trainer(t)
    local x, y, sprite, face, sight, class, name, list, event, seen, lost, after = unpack(t)
    local key = script(add({ { op = "endifjustbattled" } }, says(after)))
    local who = R.person(x, y, sprite, face, t.palette or TINT[class], key, t.hide)
    who.type, who.sight = 2, sight
    who.trainer = { class = R.class(class), member = R.team(class, name, list, t.later), event = event, scriptKey = key,
      seenText = words(seen), winText = words(lost) }
    return who
  end
  function R.ball(x, y, item, event)
    local record = assert(mod.content.items:get(item), item)
    local who = R.person(x, y, "SPRITE_POKE_BALL", "down", nil, nil, event)
    who.movement, who.type = 1, 1
    who.itemball = { item = record.index, quantity = 1 }
    return who
  end
  function R.sign(x, y, text) return { x = x, y = y, kind = 0, script = 0, scriptKey = R.read(text) } end
  function R.warp(x, y, map, number) return { x = x, y = y, destMap = map, destWarp = number } end
  -- Puts people and items on a map that exists already.
  function R.place(def, objects)
    for _, who in ipairs(objects) do
      local known, top = false, 0
      for _, other in ipairs(def.objects) do
        known = known or other == who
        top = math.max(top, other.index or 0)
      end
      if not known then
        who.index = top + 1
        def.objects[#def.objects + 1] = who
      end
    end
  end
  return R
end
