include("sv_ragdoll_control.lua")

local PlayerMeta = FindMetaTable("Player")


function PlayerMeta:CreateRagdoll()

end

function GM:SetupRagdoll(ply)
    local pos = ply:GetPos()
    local angs = ply:GetAngles()

    local rag = ents.Create("prop_ragdoll")
    local ragdollModel = ply:GetNWString("RagdollModel", "")
    if ragdollModel != "" then
        rag:SetModel(ragdollModel)
    else
        rag:SetModel("models/player/kleiner.mdl")
    end
    rag:SetAngles(angs)
    rag:SetPos(pos + vector_up * 10)
    rag:Spawn()
    rag:Activate()

    rag:SetOwner(ply)

    local plyclr = ply:GetInfo( "cl_playercolor" )
    ply:SetPlayerColor( Vector( plyclr ) )
    rag.GetPlayerColor = function() return Vector( 0.854902, 0.105882, 0.105882 ) end
    //rag.GetPlayerColor = function() return Vector( GetConVarString( "cl_playercolor" ) ) end

    RS_RAGDOLLCONTROL_WEAPONS:StripWeapons(rag)
    RS_RAGDOLLCONTROL:KillPlayerRagdoll(ply, true)
    RS_RAGDOLLCONTROL:SetupRagdoll(rag, ply)
    return rag
end

hook.Add("PlayerDeath", "RS", function(ply)
    --RS_RAGDOLLCONTROL:KillPlayerRagdoll(ply)
end)

concommand.Add("change_ragdoll_model", function(ply, cmd, args)
    local model = args[1] or ""
    if file.Exists(model, "GAME") then
        ply:SetNWString("RagdollModel", model)
    end
end, nil, "Change Model of Ragdoll", FCVAR_ARCHIVE || FCVAR_USERINFO)

local noclipRagdollEnabled = {}

local function ToggleRagdoll(ply, cmd, args)
	local steamID = ply:SteamID()
    noclipRagdollEnabled[steamID] = not noclipRagdollEnabled[steamID]
    ply:SetNWInt("RagdollEnabled", enabled)
    if not noclipRagdollEnabled[steamID] then
        local pos = ply:GetPos()
		local angs = ply:GetAngles()

		local rag = ents.Create("prop_ragdoll")
		local ragdollModel = ply:GetNWString("RagdollModel", "")
		if ragdollModel != "" then
			rag:SetModel(ragdollModel)
		else
			rag:SetModel("models/player/kleiner.mdl")
		end
		rag:SetAngles(angs)
		rag:SetPos(pos + vector_up * 10)
		rag:Spawn()
		rag:Activate()

        local plyclr = ply:GetInfo( "cl_playercolor" )
        ply:SetPlayerColor( Vector( plyclr ) )
        rag.GetPlayerColor = function() return Vector( 0.854902, 0.105882, 0.105882 ) end
        //rag.GetPlayerColor = function() return Vector( GetConVarString( "cl_playercolor" ) ) end

		rag:SetOwner(ply)

		RS_RAGDOLLCONTROL_WEAPONS:StripWeapons(rag)
		RS_RAGDOLLCONTROL:KillPlayerRagdoll(ply, true)
		RS_RAGDOLLCONTROL:SetupRagdoll(rag, ply)
    else
        RS_RAGDOLLCONTROL:NoclipPlayerRagdoll(ply)
    end
end

local function ToggleVehRagdoll(ply, bool)
    ply:SetNWInt("RagdollEnabled", enabled)
    if not bool then
        local pos = ply:GetPos()
		local angs = ply:GetAngles()

		local rag = ents.Create("prop_ragdoll")
		local ragdollModel = ply:GetNWString("RagdollModel", "")
		if ragdollModel != "" then
			rag:SetModel(ragdollModel)
		else
			rag:SetModel("models/player/kleiner.mdl")
		end
		rag:SetAngles(angs)
		rag:SetPos(pos + vector_up * 10)
		rag:Spawn()
		rag:Activate()

        local plyclr = ply:GetInfo( "cl_playercolor" )
        ply:SetPlayerColor( Vector( plyclr ) )
        rag.GetPlayerColor = function() return Vector( 0.854902, 0.105882, 0.105882 ) end
        //rag.GetPlayerColor = function() return Vector( GetConVarString( "cl_playercolor" ) ) end

		rag:SetOwner(ply)

		RS_RAGDOLLCONTROL_WEAPONS:StripWeapons(rag)
		RS_RAGDOLLCONTROL:KillPlayerRagdoll(ply, true)
		RS_RAGDOLLCONTROL:SetupRagdoll(rag, ply)
    else
        RS_RAGDOLLCONTROL:NoclipPlayerRagdoll(ply)
    end
end

hook.Add("PlayerEnteredVehicle", "RS_Vehicles_Enter", function(ply, veh, role)
    ToggleVehRagdoll(ply, true)
end)

hook.Add("PlayerLeaveVehicle", "RS_Vehicles_Leave", function(ply, veh, role)
    ToggleVehRagdoll(ply, false)
end)

hook.Add("Think", "NoclipRagdollThink", function()
    for _, ply in ipairs(player.GetAll()) do
		local steamID = ply:SteamID()
        if noclipRagdollEnabled[steamID] then
            ply:Give("gweapon_noclip")
			ply:SelectWeapon("gweapon_noclip")
        else
            ply:StripWeapon("gweapon_noclip")
        end
    end
end)

concommand.Add("noclip_ragdoll", ToggleRagdoll)


