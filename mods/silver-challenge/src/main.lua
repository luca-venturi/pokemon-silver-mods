-- Silver Challenge, for Pokemon Silver in Gen1Recomp.
--
--   difficulty.lua  NORMAL, HARD, EXPERT: levels, trainer AI and wild levels
--   teams.lua       the teams of Gym Leaders, the League, Blue and Red on HARD
--   rematch.lua     Gym Leaders, the rival, the League and Red come back stronger
--   screen.lua      NEW GAME PLUS on the title menu, and its choices
--   carry.lua       what a new run takes from the old save (tables in, tables out)
--   files.lua       the new run gets a save file of its own
--   again.lua       what happens later in that run
--
-- It continues saves made with Tougher Trainers, New Game Plus and the rematches
-- of Sapphire Look: the marks in the save have kept their names.
return function(mod)
  local kit = { mod = mod }
  function kit.part(name)
    return assert(load(assert(mod:read(name), name .. " is missing"), "@" .. mod.path .. "/" .. name))()
  end
  -- What a player chose for another mod, or nil.
  function kit.optionOf(id, key, game)
    local options = game and game.options
    if not options then
      local ok, stored = pcall(function() return require("src.core.SaveData").loadOptions() end)
      options = ok and stored
    end
    local all = type(options) == "table" and options.modOptions
    local own = type(all) == "table" and all[id]
    if type(own) == "table" then return own[key] end
  end
  -- Whoever switched something off in an earlier mod finds it off here.
  local function was(id, key) return kit.optionOf(id, key) ~= false end
  mod.options:define({
    { key = "difficulty", type = "toggle", label = "DIFFICULTY", default = was("silver_tougher_trainers", "enabled") },
    { key = "wild", type = "toggle", label = "WILD LEVELS TOO", default = was("silver_tougher_trainers", "wild") },
    { key = "rematches", type = "toggle", label = "REMATCHES", default = was("silver_sapphire_look", "rematches") },
    { key = "new_game_plus", type = "toggle", label = "NEW GAME PLUS", default = true },
  })
  kit.part("difficulty.lua")(kit)
  kit.Rematch = kit.part("rematch.lua")(kit)
  kit.Carry = kit.part("carry.lua")
  kit.Files = kit.part("files.lua")(kit)
  kit.part("screen.lua")(kit)
  kit.part("again.lua")(kit)
end
