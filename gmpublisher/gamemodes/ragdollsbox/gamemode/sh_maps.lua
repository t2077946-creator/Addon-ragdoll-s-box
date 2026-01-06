RS_Maps = RS_Maps or {}

function RS_Maps:ReloadMap(map)
	map = map or game.GetMap() 
	local rootFolder = "ragdollbox/maps/"
	

	--local _, dirs = file.Find( rootFolder..map, "LUA" )
	--for _,dir in pairs(dirs)do
	local files, _ = file.Find( rootFolder..map..'/*', "LUA" )
	if(files)then
		RS_MAPINFO = {}
		for _,filename in pairs(files)do
			AddCSLuaFile(rootFolder..map..'/'..filename)
			include(rootFolder..map..'/'..filename)
		end
	end
	--end
end
RS_Maps:ReloadMap()