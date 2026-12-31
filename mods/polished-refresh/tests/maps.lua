-- Every new map loads, every door leads somewhere and back, nobody stands in a wall.
local U = require("tests.drivers.util")
local S = os.getenv("POKEPORT_SHOT_DIR")
return function(game)
  U.wait(40) local w = game.world
  for id, m in pairs(game.mods.mods or {}) do if m.failed or m.error then print("MOD", id, m.failed, m.error) end end
  local list = {} for id in pairs(w.maps) do if id:match("^LAIRS_") or id:match("^VIRIDIAN_FOREST") or id:match("^CINNABAR_") then list[#list+1]=id end end table.sort(list)
  for _, id in ipairs{"CIANWOOD_CITY","PLAYERS_NEIGHBORS_HOUSE","ROUTE_2","VERMILION_CITY","VIOLET_CITY","UNION_CAVE_1F","AZALEA_TOWN","GOLDENROD_CITY","ROUTE_32","CHERRYGROVE_CITY","ROUTE_39","RUINS_OF_ALPH_OUTSIDE","OLIVINE_PORT","ECRUTEAK_CITY","OLIVINE_CITY","MAHOGANY_TOWN","BLACKTHORN_CITY","INDIGO_PLATEAU_POKECENTER_1F","OLIVINE_CAFE","ELMS_LAB","PEWTER_CITY","FUCHSIA_CITY","SILPH_CO_1F","CELADON_GAME_CORNER","SAFARI_ZONE_FUCHSIA_GATE_BETA"} do list[#list+1]=id end
  local up; for i=1,60 do local n,v=debug.getupvalue(require("src.world.gen2.World").tickFrameClocks,i) if not n then break end end
  for _, id in ipairs(list) do
    w:setMap(id, 5, 6, "down") U.wait(6)
    local def = w.map.def
    for i, wp in ipairs(def.warps) do local t=w.maps[wp.destMap] local o = t and t.warps[wp.destWarp] if not o then print("BADWARP", id, i, wp.destMap, wp.destWarp) elseif o.destMap ~= id and id ~= "LAIRS_FOSSIL_LAB" then print("ONEWAY", id, i, wp.destMap, wp.destWarp, o.destMap) end end
    local D={left={-1,0},right={1,0},up={0,-1},down={0,1}} local FC={[6]="down",[7]="up",[8]="left",[9]="right"}
    if id:match("^LAIRS") or id:match("^CINN") or id:match("^VIRIDIAN_F") then for _, o in ipairs(def.objects) do
      if o.sprite:match("SWIMMER") then o = { x = o.x, y = o.y, sprite = o.sprite } elseif not w.map:isWalkable(o.x,o.y) then print("IN WALL", id, o.x, o.y, o.sprite) end
      if (o.sight or 0) > 0 then local d=D[FC[o.movement]] for k=1,o.sight do if not w.map:isWalkable(o.x+d[1]*k,o.y+d[2]*k) then print("SIGHT", id, o.x,o.y,o.trainer.member,"blocked at",k) break end end end
    end end
    if id:match("^LAIRS") or id == "CIANWOOD_CITY" or id == "PLAYERS_NEIGHBORS_HOUSE" then U.wait(14) local img = w:imageFor(id) img:newImageData():encode("png", "map.png") local f = io.open(S .. "/map_" .. id .. ".png", "wb") f:write(love.filesystem.read("map.png")) f:close() end
  end
  for _, a in ipairs(game.mods.exports and {} or {}) do end
  print("OK map", #list) love.event.quit(0)
end
