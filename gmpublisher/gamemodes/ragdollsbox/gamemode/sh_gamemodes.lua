RS_GAMEMODES = RS_GAMEMODES or {}


//Plantation
RS_GAMEMODES["Deathmatch"] = {}
local m_Plantation = RS_GAMEMODES["Deathmatch"]
function m_Plantation:Initialize()
	if(!RS_MAPINFO)then return false end	--If no info about this map then bail
	
	game.CleanUpMap()
	
	RS_GAME.State = RSENUMS_GAME_IN
	local teams = {
		["t"] = 50,
		["ct"] = 50,
	}
	local teamplayers = RS_GAME:SortPlayersByTeams(teams)
	RS_GAME:SetTeams(teamplayers)
	
	local spawnes = RS_MAPINFO["spawns_Deathmatch"]

	for tname,players in pairs(teamplayers)do
		for _,ply in pairs(players)do
			if(tname=="ct")then
				ply:SetModel("models/player/riot.mdl")
			else
				ply:SetModel("models/player/leet.mdl")
			end
			_RS_DontCreateRag = true	--Set this to avoid ragdoll creation on spawn, do it your way instead
			_RS_DontSetPlayerModel = true
			--ply:Kill()
			ply:Spawn()
			ply:StripWeapons()
			ply:StripAmmo()
			
			local rag = GAMEMODE:SetupRagdoll(ply)
			RS_RAGDOLLCONTROL:SpectateRagdoll(ply,rag)
			
			ply:ChatPrint("You are "..tname)
			ply:SetRSPos(table.Random(spawnes[tname])["Pos"])
			if(tname=="ct")then
				--RS_UTILS_SetMaxClip1(ply:Give("gweapon_ar2"))
				RS_UTILS_SetMaxClip1(ply:Give("gweapon_m4a1"))
				ply:GiveAmmo(90,"ar2")
				RS_UTILS_SetMaxClip1(ply:Give("gweapon_pistol"))
				ply:GiveAmmo(12,"pistol")
				ply:Give("gweapon_stunstick")
				ply:Give("gweapon_fists")
				--RS_RAGDOLLCONTROL_WEAPONS:GiveWeapon(rag,'gweapon_stunstick')
				--RS_RAGDOLLCONTROL_WEAPONS:GiveWeapon(rag,'gweapon_fists')
			else
				RS_UTILS_SetMaxClip1(ply:Give("gweapon_ak"))
				ply:GiveAmmo(90,"ar2")
				RS_UTILS_SetMaxClip1(ply:Give("gweapon_pistol"))
				ply:GiveAmmo(12,"pistol")
				ply:Give("gweapon_knife")
				ply:Give("gweapon_fists")
				--RS_RAGDOLLCONTROL_WEAPONS:GiveWeapon(rag,'gweapon_knife')
				--RS_RAGDOLLCONTROL_WEAPONS:GiveWeapon(rag,'gweapon_fists')
			end
		end
	end
	
end

function m_Plantation:CheckRoundState()
	if(RS_GAME:GetState()==RSENUMS_GAME_END)then return end
	local teams = table.Copy(RS_GAME.ActiveTeamsCompare)
	for _,ply in pairs(player.GetAll())do
		if(ply.RS_Team)then
			if(ply:Alive())then
				teams[ply.RS_Team] = (teams[ply.RS_Team] or 0) + 1
			else
				teams[ply.RS_Team] = teams[ply.RS_Team] or 0
			end
		end
	end
	
	for tname,count in pairs(teams)do
		--print(tname,count)
		if(count<1)then
			PrintMessage(HUD_PRINTTALK, tname.." Lost.")
			RS_GAME.State = RSENUMS_GAME_END
			RS_GAME:Start("Deathmatch")
		end
	end
end

m_Plantation.Hook_PlayerDisconnected = function(self,ply)
	self:CheckRoundState()
end

m_Plantation.Hook_PlayerDeath = function(self,ply,infl,attacker)
	self:CheckRoundState()
end

m_Plantation.Hook_PlayerDeathThink = function(ply)
	if(RS_GAME:GetState()==RSENUMS_GAME_IN)then
		return false
	end
	return nil
end