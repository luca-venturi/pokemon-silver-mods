-- The switches. What was picked in Running Shoes is taken over the first time.
return function(kit)
  local mod = kit.mod
  local SaveData = require("src.core.SaveData")

  local function toggle(key, label, default, visible)
    return { key = key, type = "toggle", label = label, default = default, visible_if = visible }
  end
  local function choice(key, label, default, choices, visible)
    return { key = key, type = "choice", label = label, default = default, choices = choices,
      visible_if = visible }
  end
  local RUN = { key = "running", equals = true }
  local rows = {
    toggle("running", "RUNNING", true),
    choice("run_speed", "RUN SPEED", "2",
      { { "x1.5", "1.5" }, { "x2", "2" }, { "x3", "3" }, { "x4", "4" } }, RUN),
    toggle("run_auto", "RUN WITHOUT B", false, RUN),
    toggle("run_ramp", "SPEED UP SLOWLY", false, RUN),
    toggle("run_indoors", "WALK INDOORS", false, RUN),
    toggle("run_bike", "FASTER BIKE", false, RUN),
    toggle("run_surf", "FASTER SURF", false, RUN),
    choice("run_trail", "RUN TRAIL", "dust", { { "OFF", "off" }, { "DUST", "dust" },
      { "FLAMES", "fire" }, { "BOLTS", "bolt" }, { "RAINBOW", "rainbow" } }, RUN),
    toggle("run_water", "WATER TRAIL", true, { key = "run_surf", equals = true }),
    toggle("run_cut", "RUN CUTS GRASS", false, RUN),
    choice("run_safe", "SAFE GRASS", "off",
      { { "OFF", "off" }, { "HALF", "half" }, { "ON", "on" } }, RUN),
    toggle("run_status", "TRAIL STATUS", false, RUN),
    toggle("fly", "FLY BOTH REGIONS", true),
    toggle("wait", "WAIT", true),
    toggle("tms", "REUSABLE TMS", true),
    toggle("moves", "MOVES MENU", true),
    toggle("tm_sale", "ALL TMS ON SALE", true),
    toggle("tm_names", "TM NAMES", true),
    toggle("shop", "EVOLUTION SHOP", true),
    toggle("better_stock", "BETTER STOCK", true),
    toggle("master_ball", "SELL MASTER BALL", true),
    toggle("rare_candy", "SELL RARE CANDY", true),
    toggle("exp_share", "SHARED EXP", true),
    toggle("bag", "UNLIMITED BAG", true),
    toggle("notes", "NOTEPAD", true),
    toggle("save_files", "SAVE FILES", true),
    toggle("dex_memory", "DEX MEMORY", true),
  }
  mod.options:define(rows)

  -- Running Shoes' own answers, by our names.
  local FROM = { run_speed = "speed", run_auto = "auto_run", run_ramp = "ramp",
    run_indoors = "walk_indoors", run_bike = "bike", run_surf = "surf", run_trail = "fx",
    run_water = "water", run_cut = "burn", run_safe = "safe", run_status = "trail_status" }
  local SAFE = { [true] = "on", [false] = "off", half = "half" }
  local function valid(row, value)
    if row.type == "toggle" then return type(value) == "boolean" end
    for _, c in ipairs(row.choices) do if c[2] == value then return true end end
    return false
  end
  local ok, err = pcall(function()
    local options = SaveData.loadOptions()
    local all = options.modOptions
    local old = type(all) == "table" and all.running_shoes
    if type(old) ~= "table" then return end
    local mine, changed = all[mod.id] or {}, false
    if mine.runningShoesRead then return end
    for _, row in ipairs(rows) do
      local value = FROM[row.key] and old[FROM[row.key]]
      if row.key == "run_safe" then value = SAFE[value] end
      if value ~= nil and mine[row.key] == nil and valid(row, value) then
        mine[row.key] = value
        -- Also for this start, which has read the options already.
        row.default, changed = value, true
      end
    end
    if changed then
      mine.runningShoesRead = true
      all[mod.id] = mine
      SaveData.saveOptions(options)
    end
  end)
  if not ok then mod.log:warn("running options: %s", tostring(err)) end
end
