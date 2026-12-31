-- Every new map loads, every door leads somewhere and back.
local U = require("tests.drivers.util")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(40) local w = game.world
  for id, m in pairs(game.mods.mods or {}) do if m.failed or m.error then print("MOD", id, m.failed, m.error) end end
  local list = {} for id in pairs(w.maps) do if id:match("^LAIRS_") then list[#list+1]=id end end table.sort(list)
  for _, id in ipairs{"ROCK_TUNNEL_1F","ROUTE_20","CINNABAR_ISLAND","CERULEAN_CITY","VERMILION_CITY","TIN_TOWER_1F"} do list[#list+1]=id end
  for _, id in ipairs(list) do
    w:setMap(id, 5, 6, "down") U.wait(20)
    for i, wp in ipairs(w.map.def.warps) do local t=w.maps[wp.destMap] local o = t and t.warps[wp.destWarp] if not o then print("BADWARP", id, i, wp.destMap, wp.destWarp) elseif o.destMap ~= id then print("ONEWAY", id, i, wp.destMap, wp.destWarp, o.destMap) end end
    local img = w:imageFor(id) img:newImageData():encode("png", "map.png") local f = io.open(S .. "/map_" .. id .. ".png", "wb") f:write(love.filesystem.read("map.png")) f:close()
  end
  print("OK map", #list) love.event.quit(0)
end
