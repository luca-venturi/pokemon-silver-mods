-- Fly between Johto and Kanto. Silver's Fly map only lists the region the player stands in. Here LEFT and
-- RIGHT turn it over to the other region. Which towns are on each list is still
-- the engine's own answer, so a town that was never visited stays off it, and
-- so does all of Kanto until Indigo Plateau has been reached.

return function(kit)
  local FieldMoves = require("src.world.gen2.FieldMoves")
  local Pokegear = require("src.ui.gen2.Pokegear")

  local OTHER = { johto = "kanto", kanto = "johto" }

  local newGear = Pokegear.new
  function Pokegear.new(game, opts)
    local self = newGear(game, opts)
    if not kit.on("fly") then return self end
    if not (self.fly and #self.fly > 0 and self.flyRegion) then return self end
    local other = OTHER[self.flyRegion]
    local rows, shown = FieldMoves.flyPoints(self.save, self.landmarks, other)
    -- Asked for Kanto too early, the engine answers with Johto again.
    if shown == other and #rows > 0 then
      -- Each map opens where Silver opens it: New Bark Town, Indigo Plateau.
      self.otherFly = { region = other, rows = rows,
        index = other == "kanto" and #rows or 1 }
    end
    return self
  end

  local updateFlyMap = Pokegear.updateFlyMap
  function Pokegear:updateFlyMap(input)
    local other = self.otherFly
    if other and (input:wasPressed("left") or input:wasPressed("right")) then
      self.otherFly = { region = self.flyRegion, rows = self.fly,
        index = self.flyIndex }
      self.flyRegion, self.fly, self.flyIndex =
        other.region, other.rows, other.index
      return
    end
    return updateFlyMap(self, input)
  end

  -- The plate's third line is empty, so the region's name goes there. The
  -- game's font has no left arrow here, so the right one is drawn mirrored.
  local LABEL_X, LABEL_Y = 11, 2
  local drawFlyBubble = Pokegear.drawFlyBubble
  function Pokegear:drawFlyBubble()
    drawFlyBubble(self)
    if not self.otherFly then return end
    self:text(self.flyRegion:upper() .. "▶", LABEL_X + 1, LABEL_Y)
    local G = love.graphics
    G.push()
    G.translate((LABEL_X * 2 + 1) * 8, 0)
    G.scale(-1, 1)
    self:text("▶", LABEL_X, LABEL_Y)
    G.pop()
  end
end
