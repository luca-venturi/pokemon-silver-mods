-- Running: hold B and a step takes less time. Optionally a trail, grass that is
-- cut by running over it, and fewer or no wild Pokemon in grass while running.
return function(kit)
  local mod, on, get = kit.mod, kit.on, kit.get
  local FieldMoves = require("src.world.gen2.FieldMoves")
  local Map = require("src.world.gen2.Map")
  local Permissions = require("src.world.gen2.Permissions")
  local World = require("src.world.gen2.World")
  local floor = math.floor

  local RAMP_STEPS = 4
  local BUILDING = { INDOOR = true, GATE = true }

  -- What the last step was: `fast` for a run, `kind` "land" or "water".
  local run = { fast = false, kind = nil, streak = 0, still = 0 }
  kit.run = run

  local function environment(world)
    return world and world.map and world.map.def and world.map.def.environment
  end

  local function wants(ctx)
    if not on("running") then return false end
    if ctx.onBike then if not get("run_bike") then return false end
    elseif ctx.surfing then if not get("run_surf") then return false end
    elseif get("run_indoors") and BUILDING[environment(kit.world)] then return false end
    local held = ctx.input and ctx.input:isDown("b") and true or false
    return held ~= (get("run_auto") and true or false)
  end

  mod.hooks:wrap("movement.speed", function(next, frames, ctx)
    local result = tonumber(next(frames, ctx)) or frames
    if type(ctx) ~= "table" or not wants(ctx) then
      run.fast, run.streak = false, 0
      return result
    end
    run.fast, run.kind = true, ctx.surfing and "water" or "land"
    run.streak = run.streak + 1
    local times = tonumber(get("run_speed")) or 2
    if get("run_ramp") then
      times = 1 + (times - 1) * math.min(run.streak, RAMP_STEPS) / RAMP_STEPS
    end
    -- Somebody else's running shoes are not multiplied with these.
    if result < frames then
      return math.min(result, math.max(1, floor(frames / times + 0.5)))
    end
    return math.max(1, floor(result / times + 0.5))
  end)

  -- ------------------------------------------------------------- cut grass
  -- Cells of the map on screen that were run over. They count as plain ground
  -- until the map is loaded again, the way CUT's grass does.
  local cut = setmetatable({}, { __mode = "k" })

  local cellCollision = Map.cellCollision
  function Map:cellCollision(cx, cy)
    local cells = cut[self]
    local own = cells and cells[cy * 1024 + cx]
    if own then return own.collision end
    return cellCollision(self, cx, cy)
  end

  local function isGrass(collision)
    return collision and (Permissions.isGrass(collision) or Permissions.isSuperTallGrass(collision))
  end

  -- The block CUT would leave here, or for a block that CUT does not know, the
  -- bare ground of the same set. Only the quarter under the player is used.
  local function groundFor(map, cx, cy)
    local rows = FieldMoves.CUT_BLOCKS[map.def.tileset]
    if not rows then return nil end
    local quarter = cy % 2 * 2 + cx % 2 + 1
    local function bare(id)
      local cells = map.collision and map.collision[id + 1]
      local own = cells and cells[quarter]
      return own and not isGrass(own) and Permissions.isWalkable(own) and own
    end
    local id = map:blockId(floor(cx / 2), floor(cy / 2))
    for _ = 1, 3 do
      local row = rows[id]
      if not row then break end
      id = row[1]
      if bare(id) then return id, bare(id) end
    end
    local ids = {}
    for from, row in pairs(rows) do
      local cells = map.collision and map.collision[from + 1]
      if cells and isGrass(cells[1]) then ids[#ids + 1] = row[1] end
    end
    table.sort(ids)
    for _, to in ipairs(ids) do
      if bare(to) then return to, bare(to) end
    end
  end

  local function cutHere(world)
    local map, p = world.map, world.player
    local block, collision = groundFor(map, p.cellX, p.cellY)
    if not block then return end
    local cells = cut[map] or {}
    cut[map] = cells
    cells[p.cellY * 1024 + p.cellX] = { x = p.cellX, y = p.cellY, block = block,
      collision = collision }
    p.inGrass = false
  end

  -- One block at a time, drawn the way the map itself is, also by a mod that
  -- draws maps its own way.
  local pictures, quads = {}, {}
  local function picture(world, map, block)
    local key = table.concat({ world:mapCacheKey(map.id), block }, "|")
    if pictures[key] == nil then
      local flicker = world.daytime == "DARK" and world.flickerPhase or 1
      local small = Map.new({ id = map.id, width = 1, height = 1, blocks = { block },
        borderBlock = block, tileset = map.def.tileset, environment = map.def.environment,
        group = map.def.group, palette = map.def.palette }, map.tileset)
      setmetatable(small.def, { __index = map.def })
      local ok, image = pcall(world.bakeMapImage, world, small, world.daytime, flicker)
      if not ok then mod.log:warn("cut grass: %s", tostring(image)) end
      pictures[key] = ok and image or false
    end
    return pictures[key]
  end
  local function drawCut(world, s)
    local map = world.map
    local cells = map and cut[map]
    if not cells then return end
    local G, cam = love.graphics, world.camera
    G.setColor(1, 1, 1, 1)
    for _, cell in pairs(cells) do
      local image = picture(world, map, cell.block)
      if image then
        local quarter = cell.y % 2 * 2 + cell.x % 2
        local w, h = image:getDimensions()
        local quad = quads[quarter]
          or G.newQuad(cell.x % 2 * 16, cell.y % 2 * 16, 16, 16, w, h)
        quads[quarter] = quad
        G.draw(image, quad, floor((cell.x * 16 - cam.x) * s), floor((cell.y * 16 - cam.y) * s),
          0, s, s)
      end
    end
  end

  -- ----------------------------------------------------------- wild Pokemon
  local TRAIL_HURTS = { fire = "burn", bolt = "paralyze", rainbow = "confuse", dust = "dust" }
  local hurt

  local tryWildEncounter = World.tryWildEncounter
  function World:tryWildEncounter(...)
    hurt = nil
    local p = self.player
    if not (run.fast and on("running") and p and self.map) then return tryWildEncounter(self, ...) end
    if self:grassAt(p.cellX, p.cellY) then
      if get("run_cut") then cutHere(self) end
      local safe = get("run_safe")
      if safe == "on" or safe == "half" and love.math.random(2) == 1 then
        self:wildCooldownStep()
        return false
      end
    end
    if get("run_status") then hurt = TRAIL_HURTS[get("run_trail")] end
    local met = tryWildEncounter(self, ...)
    if not met then hurt = nil end
    return met
  end

  mod.events:on("battle.started", function(event)
    local battle, how = event and event.battle, hurt
    hurt = nil
    if not how or event.kind ~= "wild" or type(battle) ~= "table"
        or type(battle.applyStatus) ~= "function" or not battle.enemy then return end
    if how == "dust" then return battle:changeStage(battle.enemy, "accuracy", -1) end
    local types = battle:battlerTypes(battle.enemy) or {}
    for _, t in ipairs(types) do
      if how == "burn" and t == "FIRE" or how == "paralyze" and t == "GROUND" then return end
    end
    battle:applyStatus(battle.enemy, how)
  end)

  -- ------------------------------------------------------ once every frame
  local source = assert(mod:read("trail.lua"))
  local Trail = assert(load(source, "@" .. mod.path .. "/trail.lua"))()(kit)

  local step = World.step
  function World:step(...)
    kit.world = self
    local a, b = step(self, ...)
    local p = self.player
    local moving = p and p.moving
    run.still = moving and 0 or run.still + 1
    -- One frame of standing lies between any two steps.
    if run.still > 2 then run.fast, run.streak = false, 0 end
    Trail.step(self, moving and run.fast and run.kind)
    return a, b
  end

  -- Over the ground and under everybody on it.
  local drawGround = World.drawGround
  function World:drawGround(s, ...)
    drawGround(self, s, ...)
    drawCut(self, s)
    Trail.draw(self, s)
    love.graphics.setColor(1, 1, 1, 1)
  end
end
