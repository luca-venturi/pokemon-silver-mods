-- What a run leaves behind. The path is kept as points four pixels apart; each
-- style draws them from the oldest to the newest, small at the end of the tail.
-- Everything is made of rectangles here, so there are no pictures to load.
return function(kit)
  local on, get = kit.on, kit.get
  local Trail = {}
  local GAP = 4
  local LENGTH = { dust = 14, fire = 14, bolt = 14, rainbow = 48, water = 16 }
  local points, count, clock, style, where = {}, 0, 0, nil, nil

  local function clear() points = {} end

  local function styleFor(kind)
    if kind == "water" and get("run_water") ~= false then return "water" end
    local fx = get("run_trail")
    return LENGTH[fx] and fx or nil
  end

  function Trail.step(world, running)
    clock = clock + 1
    local p = world.player
    if not p or world.map ~= where or not on("running") then
      clear()
      where = world.map
      if not p then return end
    end
    if running then
      local want = styleFor(running)
      if want ~= style then clear() style = want end
      if not style then return end
      local x, y = p.px, p.py
      local last = points[#points]
      if last and math.abs(x - last.x) + math.abs(y - last.y) > 40 then clear() last = nil end
      if not last then
        count = count + 1
        points[1] = { x = x, y = y, id = count, across = p.facing == "left" or p.facing == "right" }
      else
        local dx, dy = x - last.x, y - last.y
        local far = math.max(math.abs(dx), math.abs(dy))
        for i = 1, math.floor(far / GAP) do
          count = count + 1
          points[#points + 1] = { x = last.x + dx / far * GAP * i, y = last.y + dy / far * GAP * i,
            id = count, across = dx ~= 0 }
        end
      end
      while #points > LENGTH[style] do table.remove(points, 1) end
    elseif #points > 0 and clock % 2 == 0 then
      for _ = 1, style == "rainbow" and 2 or 1 do table.remove(points, 1) end
    end
  end

  -- ------------------------------------------------------------- drawing
  local function rgb(hex)
    return { tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255,
      tonumber(hex:sub(5, 6), 16) / 255 }
  end
  local LIGHT = { NITE = 0.62, DARK = 0.4 }
  local RAINBOW = { rgb("e85040"), rgb("f0a038"), rgb("f0e050"), rgb("58c060"), rgb("4890e0"),
    rgb("9060d0") }
  local DUST = { rgb("a08c68"), rgb("d8c8a0"), rgb("f4ecd0") }
  local FIRE = { rgb("d83820"), rgb("f08830"), rgb("f8e070") }
  local BOLT = { rgb("d8a818"), rgb("f8f070") }
  local WATER = { rgb("78b0e8"), rgb("e8f8ff") }

  -- A number from 0 to n-1 that stays the same for one point and use.
  local function pick(id, use, n)
    return math.floor(((id * 31 + use) * 1103515245 + 12345) % 2147483648 / 65536) % n
  end

  function Trail.draw(world, s)
    if #points == 0 or world.map ~= where or not style then return end
    local G, cam, floor = love.graphics, world.camera, math.floor
    local light = LIGHT[world.daytime] or 1
    local function dot(color, x, y, w, h)
      G.setColor(color[1] * light, color[2] * light, color[3] * light, 1)
      local x1, y1 = floor((floor(x) - cam.x) * s), floor((floor(y) - cam.y) * s)
      G.rectangle("fill", x1, y1, floor((floor(x) + w - cam.x) * s) - x1,
        floor((floor(y) + h - cam.y) * s) - y1)
    end
    -- A round blob: a square without its corners.
    local function blob(color, x, y, r)
      if r < 1 then return dot(color, x, y, 1, 1) end
      dot(color, x - r, y - r + 1, r * 2, r * 2 - 2)
      dot(color, x - r + 1, y - r, r * 2 - 2, r * 2)
    end
    local total = #points
    for i, point in ipairs(points) do
      local id, near = point.id, i / total
      -- The feet, in the middle of the cell's lower half.
      local x, y = point.x + 8, point.y + 11
      if style == "rainbow" then
        for band = 1, 6 do
          if point.across then dot(RAINBOW[band], x - 2, y - 13 + band * 3, 5, 3)
          else dot(RAINBOW[band], x - 12 + band * 3, y - 6, 3, 5) end
        end
      elseif style == "dust" then
        if id % 2 == 0 then
          local r = 1 + floor(near * 3.6)
          local px, py = x + pick(id, 1, 7) - 3, y + pick(id, 2, 5) - 2 - floor((1 - near) * 4)
          blob(DUST[1], px, py + 1, r) blob(DUST[2], px, py, r)
          if r > 1 then blob(DUST[3], px - 1, py - 1, r - 1) end
        end
      elseif style == "fire" then
        local h = 2 + floor(near * 8) + (pick(id, floor(clock / 5) % 3, 3) - 1)
        local px = x + pick(id, 3, 9) - 4
        dot(FIRE[1], px - 2, y - floor(h * 0.6), 4, floor(h * 0.6) + 1)
        dot(FIRE[1], px - 1, y - h, 2, h)
        if near > 0.25 then dot(FIRE[2], px - 1, y - floor(h * 0.6), 2, floor(h * 0.6) + 1) end
        if near > 0.55 then dot(FIRE[3], px - 1, y - floor(h * 0.3), 2, floor(h * 0.3) + 1) end
      elseif style == "bolt" then
        if id % 2 == 0 then
          local turn = floor(clock / 4)
          local px, reach = x + pick(id, 1, 7) - 3, 1 + floor(near * 3)
          for k = 0, reach do
            local side = pick(id + turn, k, 5) - 2
            dot(BOLT[1], px + side - 1, y - k * 3, 4, 3)
            dot(BOLT[2], px + side, y - k * 3, 2, 3)
          end
        end
      elseif style == "water" then
        if id % 2 == 0 then
          -- Thrown up on both sides, then rings where the drops came down.
          for side = -1, 1, 2 do
            local out = 6 + floor((1 - near) * 6)
            local px = point.across and x or x + side * out
            local py = point.across and y - 2 + side * floor(out * 0.7) or y
            if near > 0.45 then
              local up = floor((near - 0.45) * 12) + pick(id, side + 2, 3)
              blob(WATER[1], px, py - up, 2) dot(WATER[2], px - 1, py - up - 1, 2, 2)
            else
              dot(WATER[2], px - 2, py - 1, 4, 1) dot(WATER[2], px - 2, py + 1, 4, 1)
              dot(WATER[2], px - 3, py, 1, 1) dot(WATER[2], px + 2, py, 1, 1)
            end
          end
        end
      end
    end
  end
  return Trail
end
