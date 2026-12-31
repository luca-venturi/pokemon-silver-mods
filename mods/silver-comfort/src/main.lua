-- Silver Comfort, for Pokemon Silver in Gen1Recomp.
--
-- One part per file. Each part has a switch under Options, and stands back when
-- the separate mod it replaces is still on.
return function(mod)
  local function part(name)
    local source = assert(mod:read(name))
    return assert(load(source, "@" .. mod.path .. "/" .. name))()
  end
  local kit = { mod = mod, log = mod.log, part = part }

  function kit.on(key) return mod.options:get(key) ~= false end
  function kit.get(key) return mod.options:get(key) end
  -- The separate mods named in the manifest have all been loaded by now.
  function kit.has(id) return mod.find(id) ~= nil end

  part("switches.lua")(kit)

  local function use(name, old)
    if old and kit.has(old) then
      mod.log:info("%s: left to %s", name, old)
      return
    end
    local ok, err = pcall(function() part(name)(kit) end)
    if not ok then mod.log:error("%s: %s", name, tostring(err)) end
  end
  use("run.lua", "running_shoes")
  use("fly.lua", "silver_fly_regions")
  use("wait.lua", "silver_wait")
  use("tms.lua", "silver_tm_moves")
  use("tmnames.lua", "tm_hm_names")
  use("shop.lua", "free_evolution_shop_gen2")
  use("stock.lua")
  use("share.lua")
  use("notes.lua")
  -- Sapphire Look up to 2.0 has these three as well; see saves.lua and dex.lua.
  use("bag.lua")
  use("saves.lua")
  use("dex.lua")
  mod.log:info("Silver Comfort: ready")
end
