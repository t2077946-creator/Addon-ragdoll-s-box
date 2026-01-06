
GM.Name = "Ragdoll S&Box"
GM.Author = "N/A"
GM.Email = "N/A"
GM.Website = "N/A"

function RS_UTILS_SetMaxClip1(wep)
	wep:SetClip1(wep:GetMaxClip1())
end

AddCSLuaFile( "weighted_random.lua" )
include( "weighted_random.lua" )

AddCSLuaFile( "translation.lua" )
include( "translation.lua" )

AddCSLuaFile( "value.lua" )
include( "value.lua" )

AddCSLuaFile( "sh_anims.lua" )
include( "sh_anims.lua" )

AddCSLuaFile( "sh_ragdoll_weapons.lua" )	--SHARED FILE!
include( "sh_ragdoll_weapons.lua" )	--SHARED FILE!

AddCSLuaFile( "sh_gamemodes.lua" )
include( "sh_gamemodes.lua" )

AddCSLuaFile( "sh_maps.lua" )
include( "sh_maps.lua" )

AddCSLuaFile( "sh_game.lua" )
include( "sh_game.lua" )

AddCSLuaFile( "spawnmenu/sh_spawnmenu.lua" )
AddCSLuaFile( "spawnmenu/spawnmenu.lua" )
AddCSLuaFile( "spawnmenu/contenticon.lua" )
include( "spawnmenu/sh_spawnmenu.lua" )
include( "spawnmenu/contenticon.lua" )

function GM:PreRegisterSWEP(swep, class)
    if swep.Base == "rs_weapon_base" then
        list.Set( "RS_Weapons", class, {
            ClassName = class,
            PrintName = swep.PrintName or class,
            Category = swep.Category or "Other",
            WeaponModel = swep.WeaponModel or "models/maxofs2d/companion_doll.mdl",
        } )
    end
end

--Ragdoll
--[[
AddCSLuaFile( "sh_ragdoll_control.lua" )
include( "sh_ragdoll_control.lua" )

AddCSLuaFile( "sh_ragdoll_animation.lua" )
include( "sh_ragdoll_animation.lua" )

AddCSLuaFile( "sh_ragdoll_weapons.lua" )
include( "sh_ragdoll_weapons.lua" )]]

function GM:PlayerSpawn(ply)
	if(!RS_GAME:CanSpawn(ply))then
		return
	end
	if(!_RS_DontSetPlayerModel)then
		hook.Run( "PlayerSetModel", ply )
	end
	_RS_DontSetPlayerModel = nil

	if(SERVER)then
		if(!_RS_DontCreateRag)then
			ply.RS_Team = nil
			local rag = GAMEMODE:SetupRagdoll(ply)
			RS_RAGDOLLCONTROL:SpectateRagdoll(ply,rag)
			
			ply:Give("gweapon_fists")
			
		end
		_RS_DontCreateRag = nil
	end
end

function GM:PlayerSetModel( ply )

	ply:SetModel("models/player/kleiner.mdl")

end

