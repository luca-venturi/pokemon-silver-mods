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
    mod.content.trainers:register(id, { id = id, index = index, name = name, pic = pic,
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
  -- LYRA's portrait has the four tones of the game's own trainers, and these
  -- are her two colours between white and black: skin, and the red of her bow.
  local OWN = { LYRA = { { 232, 168, 136 }, { 184, 64, 48 } } }
  -- The Sapphire Look mod paints the game's trainers in full colour. It cannot
  -- know ours, so beside it LYRA brings her own full colour picture.
  local BattleState = require("src.ui.gen2.BattleState")
  local GbcPalette = require("src.render.GbcPalette")
  local COLOR = { LYRA = art .. "lyra_battle_color.png" }
  local function painted()
    if GbcPalette.mode ~= "gbc" then return false end
    local look = mod.find("silver_sapphire_look")
    if not look then return false end
    local asks = type(look.exports) == "table" and look.exports.trainerColors
    if type(asks) == "function" then
      local ok, on = pcall(asks)
      if ok then return on and true or false end
    end
    return true
  end
  local trainerArt = BattleState.trainerArt
  function BattleState.trainerArt(data, classId, ...)
    if COLOR[classId] and painted() then return COLOR[classId], true end
    return trainerArt(data, classId, ...)
  end
  function kit.portraits(data)
    local hud = data.gen2MenuGfx and data.gen2MenuGfx.battleHud
    local own = data.gen2Palettes and data.gen2Palettes.trainers
    for id, two in pairs(OWN) do if own and not own[id] then own[id] = two end end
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
