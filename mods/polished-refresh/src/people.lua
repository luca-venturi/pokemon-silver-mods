-- The new faces: walking pictures drawn for this mod, and battle pictures lent by the game's own classes.
return function(kit)
  local mod = kit.mod
  local art = mod.path .. "/art/"
  for id, name in pairs({ SPRITE_LYRA = "lyra", SPRITE_YELLOW = "yellow", SPRITE_MAGNET = "magnet", SPRITE_EGG = "egg" }) do
    mod.content.sprites:register(id, { id = id, image = art .. name .. ".png", frames = 6, walker = true,
      spriteType = "WALKING_SPRITE", palette = "PAL_OW_RED", paletteId = 0 })
  end
  -- Trainer classes of their own. The cartridge numbers its classes up to 66.
  local function class(id, index, like, name, pic)
    local base = assert(mod.content.trainers:get(like), like)
    mod.content.trainers:register(id, { id = id, index = index, name = name, pic = pic,
      baseMoney = base.baseMoney, encounterMusic = base.encounterMusic, items = {}, attributes = base.attributes, trainers = {} })
  end
  class("LYRA", 201, "COOLTRAINERF", "FRIEND")
  class("YELLOW", 202, "PICNICKER", "TRAINER")
  class("IVY", 203, "TEACHER", "PROF.")
  class("LEAF", 204, "COOLTRAINERF", "<PK><MN> TRAINER")
  class("WARDEN", 205, "GENTLEMAN", "WARDEN")
  class("CANDELA", 206, "COOLTRAINERF", "VALOR")
  class("SPARK", 207, "COOLTRAINERM", "INSTINCT")
  class("BLANCHE", 208, "SKIER", "MYSTIC")
  class("ENGINEER", 209, "SUPER_NERD", "ENGINEER")
  class("CYNTHIA", 210, "KAREN", "CHAMPION")
  class("STEVEN", 211, "COOLTRAINERM", "CHAMPION")
  class("IMAKUNI", 212, "JUGGLER", "DANCER")
  class("PALMER", 213, "COOLTRAINERM", "TYCOON")
  class("THORTON", 214, "SUPER_NERD", "HEAD")
  -- In battle each of them shows a picture of the game's own: another class
  -- lends it, colours included. We tried two drawings of our own for LYRA
  -- (1.1 and 1.7.2); next to the game's trainers both looked out of place.
  local LENDS = { LYRA = "LASS", YELLOW = "PICNICKER", IVY = "TEACHER", LEAF = "COOLTRAINERF", WARDEN = "GENTLEMAN",
    CANDELA = "COOLTRAINERF", SPARK = "COOLTRAINERM", BLANCHE = "SKIER", ENGINEER = "SUPER_NERD",
    CYNTHIA = "KAREN", STEVEN = "COOLTRAINERM", IMAKUNI = "JUGGLER", PALMER = "COOLTRAINERM", THORTON = "SUPER_NERD" }
  function kit.portraits(data)
    local hud = data.gen2MenuGfx and data.gen2MenuGfx.battleHud
    for id, like in pairs(LENDS) do
      local class = data.gen2Trainers.classes[id]
      if class and not class.pic and hud and hud.trainerPics then
        class.pic = hud.trainerPics[like]
        local colors = data.gen2Palettes and data.gen2Palettes.trainers
        if colors and not colors[id] then colors[id] = colors[like] end
      end
    end
  end
end
