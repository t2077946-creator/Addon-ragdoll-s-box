RS_GAME = RS_GAME or {}


RS_GAME.ActiveGamemode = RS_GAME.ActiveGamemode
function RS_GAME:Start(mode)
	RS_GAME.ActiveGamemode = mode
	
	local storedmode = RS_GAMEMODES[mode]
	if(storedmode)then
		if(storedmode.Initialize)then
			if(storedmode:Initialize() == false)then
				RS_GAME.ActiveGamemode = "_"
			end
		end
	end
end

function RS_GAME:CanSpawn(ply)
	return true
end

hook.Add("PlayerDeath","RS_GAME",function(...)
	RS_GAME.ActiveGamemode = RS_GAME.ActiveGamemode or "_"
	if(RS_GAMEMODES[RS_GAME.ActiveGamemode] and RS_GAMEMODES[RS_GAME.ActiveGamemode].Hook_PlayerDeath)then
		RS_GAMEMODES[RS_GAME.ActiveGamemode]:Hook_PlayerDeath(...)
	end
end)

hook.Add("PlayerDeathThink","RS_GAME",function(...)
	RS_GAME.ActiveGamemode = RS_GAME.ActiveGamemode or "_"
	if(RS_GAMEMODES[RS_GAME.ActiveGamemode] and RS_GAMEMODES[RS_GAME.ActiveGamemode].Hook_PlayerDeathThink)then
		return RS_GAMEMODES[RS_GAME.ActiveGamemode]:Hook_PlayerDeathThink(...)
	end
end)

hook.Add("PlayerDisconnected","RS_GAME",function(...)
	RS_GAME.ActiveGamemode = RS_GAME.ActiveGamemode or "_"
	if(RS_GAMEMODES[RS_GAME.ActiveGamemode] and RS_GAMEMODES[RS_GAME.ActiveGamemode].Hook_PlayerDisconnected)then
		RS_GAMEMODES[RS_GAME.ActiveGamemode]:Hook_PlayerDisconnected(...)
	end
end)