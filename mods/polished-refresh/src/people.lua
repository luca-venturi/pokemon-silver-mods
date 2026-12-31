-- The new faces: walking pictures and battle portraits, all drawn for this mod.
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
    mod.content.trainers:register(id, { id = id, index = index, name = name, pic = pic, trueColor = pic and true or nil,
      baseMoney = base.baseMoney, encounterMusic = base.encounterMusic, items = {}, attributes = base.attributes, trainers = {} })
  end
  class("LYRA", 201, "COOLTRAINERF", "FRIEND", art .. "lyra_battle.png")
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
  -- Until they have portraits of their own, another class lends one.
  local LENDS = { YELLOW = "PICNICKER", IVY = "TEACHER", LEAF = "COOLTRAINERF", WARDEN = "GENTLEMAN",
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
