-- Starts the game, prints which mods loaded and takes one picture.
local U = require("tests.drivers.util")
return function(game)
  U.wait(60)
  local bad = 0
  for id, m in pairs(game.mods.mods) do
    -- the engine's own example mods never load in Silver
    if id:find("^silver_") or id == "modern_ui_suite" then
      print("MOD", id, m.manifest and m.manifest.version or "", m.failed and "FAILED" or "ok", m.error or "")
      if m.failed or m.error then bad = bad + 1 end
    end
  end
  game.world:setMap("NEW_BARK_TOWN", 8, 8, "down") U.wait(60)
  U.shot(game, os.getenv("POKEPORT_SHOT_DIR") .. "/start.png")
  print(bad == 0 and "OK start" or "FAILED start")
  love.event.quit(bad == 0 and 0 or 1)
end
