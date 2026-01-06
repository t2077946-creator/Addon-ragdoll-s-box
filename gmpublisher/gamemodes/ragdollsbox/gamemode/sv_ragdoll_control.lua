
if(SERVER)then
	util.AddNetworkString("RS_RAGDOLLCONTROL(AssignRagdoll)")
	util.AddNetworkString("RS_RAGDOLLCONTROL(AttackAngle)")
end

RS_RAGDOLLCONTROL = RS_RAGDOLLCONTROL or {}

include("sv_phys_control.lua")
include("sv_ragdoll_animation.lua")

include("sh_ragdoll_weapons.lua")	--SHARED FILE!
include("sv_ragdoll_weapons.lua")


concommand.Add("RS_corpsesave", function(ply, cmd, args)
	if not ply:IsAdmin() then
        print("ONLY ADMINS")
        return
    end
	
    if not args[1] then
        return
    end

    local enable = tonumber(args[1])
    if enable ~= 0 and enable ~= 1 then
        return
    end

    SetGlobalInt("corpsesave_enabled", enable)
end)

function RS_RAGDOLLCONTROL:KillRagdoll(rag, nokill)
    if IsValid(rag) then
        if not nokill and IsValid(rag:GetOwner()) and rag:GetOwner():Alive() then
		
        end
        RS_RAGDOLLCONTROL_WEAPONS:StripWeapons(rag)
        if IsValid(rag:GetOwner()) then
            RS_RAGDOLLCONTROL:RemoveSpectatingPoint(rag:GetOwner())
        end
		if GetGlobalInt("corpsesave_enabled", 1) == 1 then
			local fakeRagdoll = ents.Create("prop_ragdoll")
			if IsValid(fakeRagdoll) then
				fakeRagdoll:SetModel(rag:GetModel()) 
				fakeRagdoll:SetPos(rag:GetPos())
				fakeRagdoll:SetAngles(rag:GetAngles())
				fakeRagdoll:Spawn()
				fakeRagdoll:Activate()
				
				for _, group in pairs(rag:GetBodyGroups()) do
					fakeRagdoll:SetBodygroup(group.id, rag:GetBodygroup(group.id))
				end
				
				local bones = rag:GetPhysicsObjectCount()
				for i = 0, bones - 1 do
					local bone = fakeRagdoll:GetPhysicsObjectNum(i)
					if IsValid(bone) then
						local pos, ang = rag:GetBonePosition(rag:TranslatePhysBoneToBone(i))
						bone:SetPos(pos)
						bone:SetAngles(ang)
					end
				end
			end
		end

        rag:Remove()
    end
end

function RS_RAGDOLLCONTROL:NoclipRagdoll(rag, nokill)
    if IsValid(rag) then
        if not nokill and IsValid(rag:GetOwner()) and rag:GetOwner():Alive() then
		
        end
        RS_RAGDOLLCONTROL_WEAPONS:StripWeapons(rag)
        if IsValid(rag:GetOwner()) then
            RS_RAGDOLLCONTROL:RemoveSpectatingPoint(rag:GetOwner())
        end

        rag:Remove()
    end
end

function RS_RAGDOLLCONTROL:KillPlayerRagdoll(ply, nokill)
    RS_RAGDOLLCONTROL:KillRagdoll(ply.RS_Ragdoll, nokill)
end

function RS_RAGDOLLCONTROL:NoclipPlayerRagdoll(ply, nokill)
    RS_RAGDOLLCONTROL:NoclipRagdoll(ply.RS_Ragdoll, nokill)
end

function RS_RAGDOLLCONTROL:KillPlayer(ply)
	if(ply:Alive())then
		ply:Kill()
	end
end

function RS_RAGDOLLCONTROL:FindBone(ent,name)
	local bone = ent:LookupBone(name)
	if bone then
		return ent:GetPhysicsObjectNum(ent:TranslateBoneToPhysBone(bone)),ent:TranslateBoneToPhysBone(bone)
	end
	return nil
end

_RS_RAGDOLLCONTROL_default_shadow_data = {
	--secondstoarrive = .0001,
	
	maxangular = 800,
	maxangulardamp = 10000,
	
	maxspeed = 1800,
	maxspeeddamp = 10000,

	dampfactor = .8,

	teleportdistance = 0
}
_RS_RAGDOLLCONTROL_shadow_data = table.Copy(_RS_RAGDOLLCONTROL_default_shadow_data)

//ShadowControl

function RS_RAGDOLLCONTROL:UpdateDeltaTime(phys,name)	--Optimize if needed
	local rag = phys:GetEntity()
	if(!rag._PhysToBones)then
		RS_RAGDOLLCONTROL:SetupBones(rag)
	end
	local bone = rag._PhysToBones[phys]
	if(!bone)then
		bone = "root"
	end
	rag.LastRagdollMovements = rag.LastRagdollMovements or {}
	_RS_RAGDOLLCONTROL_shadow_data.deltatime = CurTime()-(rag.LastRagdollMovements[bone] or CurTime())
	rag.LastRagdollMovements[bone] = CurTime()
end

function RS_RAGDOLLCONTROL:ControllPhysBone(phys,pos,ang)
	RS_RAGDOLLCONTROL:UpdateDeltaTime(phys)

	_RS_RAGDOLLCONTROL_shadow_data.pos = pos
	_RS_RAGDOLLCONTROL_shadow_data.angle = ang
	if(!ang)then
		_RS_RAGDOLLCONTROL_shadow_data.maxangular = 0
		_RS_RAGDOLLCONTROL_shadow_data.maxangulardamp = 0
	end
	if(!pos)then
		_RS_RAGDOLLCONTROL_shadow_data.maxspeed = 0
		_RS_RAGDOLLCONTROL_shadow_data.maxspeeddamp = 0
	end
	phys:Wake()
	phys:ComputeShadowControl(_RS_RAGDOLLCONTROL_shadow_data)
	if(!ang)then
		_RS_RAGDOLLCONTROL_shadow_data.maxangular = _RS_RAGDOLLCONTROL_default_shadow_data.maxangular
		_RS_RAGDOLLCONTROL_shadow_data.maxangulardamp = _RS_RAGDOLLCONTROL_default_shadow_data.maxangulardamp
	end
	if(!pos)then
		_RS_RAGDOLLCONTROL_shadow_data.maxspeed = _RS_RAGDOLLCONTROL_default_shadow_data.maxspeed
		_RS_RAGDOLLCONTROL_shadow_data.maxspeeddamp = _RS_RAGDOLLCONTROL_default_shadow_data.maxspeeddamp
		--_RS_RAGDOLLCONTROL_shadow_data.maxspeed = .8
	end
end


function RS_RAGDOLLCONTROL:ControllPhysBoneAngleOffset(phys,physparent,ang)
	local curang = Angle(ang)
	local defaultangs = physparent:GetAngles()
	curang:RotateAroundAxis(defaultangs:Forward(),ang.p)
	curang:RotateAroundAxis(defaultangs:Right(),ang.y)
	curang:RotateAroundAxis(defaultangs:Up(),ang.r)
	RS_RAGDOLLCONTROL:ControllPhysBone(phys,nil,curang)
end

local createdCubesLeftHand = {}
local cangrableft = {}

hook.Add("Think", "CreateCubeAroundLeftHand", function()
    for _, ply in ipairs(player.GetAll()) do
        local ragdoll = ply.RS_Ragdoll
        local steamID = ply:SteamID()
        local weapon = ply:GetActiveWeapon()
        if IsValid(ragdoll) then
            local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_L_Hand")
            if boneIndex then
                local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
                if bonePos and boneAng then
                    if not createdCubesLeftHand[ply] or not IsValid(createdCubesLeftHand[ply]) then
                        local cubeSize = Vector(10, 10, 10)
                        local cubeColor = Color(0, 0, 255, 0)

                        local offset = Vector(8, 0, 0)
                        local cubePos = bonePos + boneAng:Forward() * offset.x + boneAng:Right() * offset.y + boneAng:Up() * offset.z

                        local cube = ents.Create("prop_dynamic")
                        cube:SetModel("models/hunter/blocks/cube025x025x025.mdl")
                        cube:SetPos(cubePos)
                        cube:SetAngles(boneAng)
                        cube:SetColor(cubeColor)
                        cube:SetRenderMode(RENDERMODE_TRANSALPHA)
                        cube:Spawn()

                        cube:SetCollisionGroup(COLLISION_GROUP_NONE)

                        createdCubesLeftHand[ply] = cube

                        timer.Simple(0.01, function()
                            if IsValid(cube) then
                                cube:Remove()
                                createdCubesLeftHand[ply] = nil
                            end
                        end)

                        local entitiesInsideCube = ents.FindInBox(cube:LocalToWorld(-cubeSize / 2), cube:LocalToWorld(cubeSize / 2))
                        for _, ent in ipairs(entitiesInsideCube) do
                            if ent:GetClass() == "prop_door_rotating" and ply:KeyPressed(IN_USE) then
                                if ent:GetInternalVariable("m_eDoorState") == 0 then
                                    ent:Fire("Open")
                                else
                                    ent:Fire("Close")
                                end
                            elseif ent:GetClass() == "func_door" and ply:KeyPressed(IN_USE) then
                                local doorState = ent:GetInternalVariable("m_eDoorState")
                                if doorState == 0 then
                                    ent:Fire("Close")
                                else
                                    ent:Fire("Open")
                                end
                            elseif ent:GetClass() == "func_door_rotating" and ply:KeyPressed(IN_USE) then
                                local doorState = ent:GetInternalVariable("m_eDoorState")
                                if doorState == 0 then
                                    ent:Fire("Close")
                                else
                                    ent:Fire("Open")
                                end
                            elseif ent:GetClass() == "func_button" and ply:KeyPressed(IN_USE) then
                                ent:Fire("Press")
                            end
                        end

                        if ply:Alive() then
                            local mins = cube:OBBMins()
                            local maxs = cube:OBBMaxs()
                            local trace = util.TraceHull({
                                start = cubePos,
                                endpos = cubePos,
                                mins = mins,
                                maxs = maxs,
                                filter = function(ent)
                                    if ent:IsWorld() then
                                        return true
                                    end
                                end
                            })

                            if trace.Hit then
                                local hitEntity = trace.Entity
                                if cangrableft[steamID] == nil or not cangrableft[steamID] and weapon:GetClass() == "gweapon_fists" then
                                    cangrableft[steamID] = true
                                end
                            else
                                cangrableft[steamID] = false
                            end
                        end
                    end
                end
            end
        end
    end
end)



function GM:AllowPlayerPickup(ply, ent)
    return false
end
hook.Add("PlayerUse", "DisableFuncButtonUse", function(ply, ent)
    if IsValid(ent) and (ent:GetClass() == "func_button" or ent:GetClass() == "func_door_rotating" or ent:GetClass() == "func_door") then
        return false 
    end
end)


local cangrabright = {}
local createdCubesRightHand = {}

hook.Add("Think", "CreateCubeAroundRightHand", function()
    for _, ply in ipairs(player.GetAll()) do
        local ragdoll = ply.RS_Ragdoll
		local steamID = ply:SteamID()
		local weapon = ply:GetActiveWeapon()
        if IsValid(ragdoll) then
            local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand")
            if boneIndex then
                local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
                if bonePos and boneAng then
                    if not createdCubesRightHand[ply] or not IsValid(createdCubesRightHand[ply]) then
                        local cubeSize = Vector(10, 10, 10)
                        local cubeColor = Color(255, 0, 0, 0) 

                        local offset = Vector(8, 0, 0)
                        local cubePos = bonePos + boneAng:Forward() * offset.x + boneAng:Right() * offset.y + boneAng:Up() * offset.z

                        local cube = ents.Create("prop_dynamic")
                        cube:SetModel("models/hunter/blocks/cube025x025x025.mdl")
                        cube:SetPos(cubePos)
                        cube:SetAngles(boneAng)
                        cube:SetColor(cubeColor)
                        cube:SetRenderMode(RENDERMODE_TRANSALPHA)
                        cube:Spawn()

                        cube:SetCollisionGroup(COLLISION_GROUP_NONE)

                        createdCubesRightHand[ply] = cube

                        timer.Simple(0.01, function()
                            if IsValid(cube) then
                                cube:Remove()
                                createdCubesRightHand[ply] = nil
                            end
                        end)

                        local entitiesInsideCube = ents.FindInBox(cube:LocalToWorld(-cubeSize / 2), cube:LocalToWorld(cubeSize / 2))
                        for _, ent in ipairs(entitiesInsideCube) do
                            if ent:GetClass() == "prop_door_rotating" and ply:KeyPressed(IN_USE) then
                                if ent:GetInternalVariable("m_eDoorState") == 0 then
                                    ent:Fire("Open")
                                else
                                    ent:Fire("Close")
                                end
                            elseif ent:GetClass() == "func_door" and ply:KeyPressed(IN_USE) then
                                local doorState = ent:GetInternalVariable("m_eDoorState")
                                if doorState == 0 then
                                    ent:Fire("Close")
                                else
                                    ent:Fire("Open")
                                end
                            elseif ent:GetClass() == "func_door_rotating" and ply:KeyPressed(IN_USE) then
                                local doorState = ent:GetInternalVariable("m_eDoorState")
                                if doorState == 0 then
                                    ent:Fire("Close")
                                else
                                    ent:Fire("Open")
                                end
                            elseif ent:GetClass() == "func_button" and ply:KeyPressed(IN_USE) then
                                ent:Fire("Press")
                            end
                        end
						if ply:Alive() then
						local mins = cube:OBBMins()
                        local maxs = cube:OBBMaxs()
                        local trace = util.TraceHull({
                            start = cubePos,
                            endpos = cubePos,
                            mins = mins,
                            maxs = maxs,
                            filter = function(ent)
                                if ent:IsWorld() then 
                                    return true
                                end
                            end
                        })

                        if trace.Hit then
                            local hitEntity = trace.Entity
							if (cangrabright[steamID] == nil or not cangrabright[steamID]) and weapon:GetClass() == "gweapon_fists" then
								cangrabright[steamID] = true 
							end 
							else
							cangrabright[steamID] = false 
                        end
						end 
                    end
                end
            end
        end
    end
end)

//Foot Calculations
local _pelvis_flyadd = 10

function RS_RAGDOLLCONTROL:GetFootBase(rag)
	--[[
	local b_footl = rag.PhysBones["ValveBiped.Bip01_L_Foot"]
	local b_footr = rag.PhysBones["ValveBiped.Bip01_R_Foot"]
	
	local flpos = b_footl:GetPos()
	local frpos = b_footr:GetPos()

	local base = (flpos+frpos)/2
	base.z = math.min(flpos.z,frpos.z)
	]]
	
	local b_pelvis = rag.PhysBones["ValveBiped.Bip01_Pelvis"]
	local downtrace = {start = b_pelvis:GetPos(), endpos = b_pelvis:GetPos()+vector_up*-(40+_pelvis_flyadd), filter=rag}
	local trace = util.TraceLine(downtrace)
	local base = trace.HitPos
	base.z = math.max(base.z,b_pelvis:GetPos().z-29-_pelvis_flyadd)
	
	--print(rag)
	return base

--[[
	local base_pos = foot:GetPos() + Vector(0,0,10)
	local downtrace = {start = base_pos, endpos = base_pos+Vector(0,0,-80), filter=ragdoll}
	local trace = util.TraceLine(downtrace)
]]
end

//Bone Setup

function RS_RAGDOLLCONTROL:SetupBones(rag)
	rag.PhysBones = {}
	rag._PhysToBones = {}
	rag._PhysToBonesNum = {}
	
	rag._PhysToBonesByVolume = {}	--Fucking fun
	for i = 0, rag:GetBoneCount() - 1 do
		local bone = RS_RAGDOLLCONTROL:FindBone(rag,rag:GetBoneName( i ))
		if(bone)then
			local id = nil
			rag.PhysBones[rag:GetBoneName( i )],id = RS_RAGDOLLCONTROL:FindBone(rag,rag:GetBoneName( i ))
			rag._PhysToBones[rag.PhysBones[rag:GetBoneName( i )]] = rag:GetBoneName( i )
			rag._PhysToBonesNum[rag.PhysBones[rag:GetBoneName( i )]] = id
			rag._PhysToBonesByVolume[rag.PhysBones[rag:GetBoneName( i )]:GetVolume()] = rag:GetBoneName( i )
		end
    end
end

function RS_RAGDOLLCONTROL:GetBoneNameFromPhysObj(phys)	--FUCK
	local rag = phys:GetEntity()
	return rag._PhysToBones[phys] or rag._PhysToBonesByVolume[phys:GetVolume()]
end

function RS_RAGDOLLCONTROL:TrySetupBones(rag)
	if(!rag.PhysBones)then
		RS_RAGDOLLCONTROL:SetupBones(rag)
	end
end

//Spectate

function RS_RAGDOLLCONTROL:SpectateRagdoll(ply,rag)
	--ply:Spectate( OBS_MODE_CHASE )
	--ply:SpectateEntity( rag )
	ply:SetCollisionGroup(COLLISION_GROUP_IN_VEHICLE)
	ply:SetRenderMode(RENDERMODE_NONE)
	ply:SetMoveType(MOVETYPE_NOCLIP)
	RS_RAGDOLLCONTROL:CreateSpectatingPoint(ply)
	--ply:SetViewEntity(rag)
end

//Don't use. DEPRECATED
function RS_RAGDOLLCONTROL:CreateSpectatingPoint(ply)
	local rag = ply.RS_Ragdoll
	if(IsValid(rag._ViewEntity))then
		rag._ViewEntity:Remove()
	end
	rag._ViewEntity = ents.Create("ent_RS_viewentity")
	--rag._ViewEntity:SetParent(rag,rag:LookupAttachment("eyes"))
	ply:SetViewEntity(rag._ViewEntity)
	--print(ply:GetViewEntity())
end

function RS_RAGDOLLCONTROL:RemoveSpectatingPoint(ply)
	local rag = ply.RS_Ragdoll
	if(IsValid(rag._ViewEntity))then
		rag._ViewEntity:Remove()
		ply:SetViewEntity(ply)
	end
end

function RS_RAGDOLLCONTROL:UpdateViewEntPos(ply)
	local rag = ply.RS_Ragdoll
	if(IsValid(rag._ViewEntity))then
		local bone = rag:LookupBone("ValveBiped.Bip01_Head1")
		local bonepos = rag:GetBonePosition(bone)
		rag._ViewEntity:SetPos(bonepos)
	end
end

function RS_RAGDOLLCONTROL:SpectatePointThinkAll()	--Optimize if needed
	for _,ply in pairs(player.GetAll())do
		local rag = ply.RS_Ragdoll
		if(IsValid(rag))then
			if(IsChanged(IsValid(rag._ViewEntity),"RS_ViewEntity",rag))then
				if(!IsValid(rag._ViewEntity))then
					ply:SetViewEntity(ply)
				--else
					--
				end
			end
			
			if(IsValid(rag._ViewEntity))then
				--rag._ViewEntity:SetPos()
				RS_RAGDOLLCONTROL:UpdateViewEntPos(ply)
			end
			
			--local bone = rag:LookupBone("ValveBiped.Bip01_Pelvis")
			--local bonepos = rag:GetBonePosition(bone)
			ply:SetPos(rag:GetPos())
			local phys = ply:GetPhysicsObject()
			if(IsValid(phys))then
				phys:SetVelocity(vector_origin)
			end
		end
	end
end
hook.Add("Think","RS_SpectatingPoint",RS_RAGDOLLCONTROL.SpectatePointThinkAll)

//Ragdoll Setup

function RS_RAGDOLLCONTROL:AssignRagdoll(rag,ply)
	ply.RS_Ragdoll = rag
	--ply:SetNWEntity("RS_Ragdoll",rag)
	
	net.Start("RS_RAGDOLLCONTROL(AssignRagdoll)")
		net.WriteEntity(rag)
	net.Send(ply)
	
end

function RS_RAGDOLLCONTROL:SetupRagdollHealth(rag,ply)
	rag:SetNWFloat("RS_Health",100)
	rag:SetNWFloat("RS_MaxHealth",100)
end

function RS_RAGDOLLCONTROL:SetupRagdoll(rag,ply)
	rag.RSRAG = true
	rag.RS_CreationTime = CurTime()
	RS_RAGDOLLCONTROL:AssignRagdoll(rag,ply)
	RS_RAGDOLLCONTROL:TrySetupBones(rag)
	RS_RAGDOLLCONTROL:SetupRagdollHealth(rag,ply)
	rag._DisallowedToMove = 10

	local plyclr = ply:GetInfo( "cl_playercolor" )
    ply:SetPlayerColor( Vector( plyclr ) )
    rag.GetPlayerColor = function() return Vector( 0.854902, 0.105882, 0.105882 ) end
	//rag.GetPlayerColor = function() return Vector( GetConVarString( "cl_playercolor" ) ) end
	
	RS_PHYSCONTROL:AddPhysCollideCallBack(rag)
	hook.Add("Think",rag,RS_RAGDOLLCONTROL.RagdollThink)
end

function RS_RAGDOLLCONTROL:IsRagdollJustCreated(rag)
	return rag.RS_CreationTime == CurTime()
end

//Damage Hook

function RS_RAGDOLLCONTROL:ApplyDamage(rag,dmg,phys,wep)
	RS_RAGDOLLCONTROL:TrySetupBones(phys:GetEntity())
	if( !hook.Run("RS_RAGDOLLCONTROL(Pre_ApplyDamage)",rag,dmg,phys,wep) )then
		local hitbone = RS_RAGDOLLCONTROL:GetBoneNameFromPhysObj(phys)
		if(hitbone=="ValveBiped.Bip01_Head1" or hitbone=="ValveBiped.forward")then
			dmg:SetDamage(dmg:GetDamage()*2)
		end
		rag:TakeDamageInfo(dmg)
		hook.Run("RS_RAGDOLLCONTROL(ApplyDamage)",rag,dmg,phys,wep,hitbone)
	end
end

function RS_RAGDOLLCONTROL:ProcessRagdollDamage(rag,dmg)
	if(dmg:IsDamageType(DMG_CRUSH))then	--No bit.band here
		if(rag.RS_Flying)then
			
		else
			dmg:SetDamage(0)
		end
	end
end

hook.Add("PostEntityTakeDamage","RS_RAGDOLLCONTROL",function(rag,dmg,took)
	if(rag.RSRAG and took)then
		RS_RAGDOLLCONTROL:ProcessRagdollDamage(rag,dmg)
		--[[
		rag:SetNWFloat("RS_Health",rag:GetNWFloat("RS_Health")-dmg:GetDamage())
		if(rag:GetNWFloat("RS_Health")<=0)then
			RS_RAGDOLLCONTROL:KillPlayer(rag:GetOwner())
		end
		]]
		rag:GetOwner():TakeDamageInfo(dmg)
	end
end)

//Check Functions

function RS_RAGDOLLCONTROL:GetKeyDown(ply,key)
	if(ply:GetInfoNum("RS_autoattacks",0)==1)then
		return ply:KeyDown(key)
	else
		return ply:KeyPressed(key)
	end
end

function RS_RAGDOLLCONTROL:CanMove(rag)
	if(IsValid(rag:GetOwner()))then
		if(!rag:GetOwner():Alive())then
			return false
		end
	else
		return false
	end
	return true
end

function RS_RAGDOLLCONTROL:CanStand(rag)
	local b_footl = rag.PhysBones["ValveBiped.Bip01_L_Foot"]
	local b_footr = rag.PhysBones["ValveBiped.Bip01_R_Foot"]
	
	local downtrace = {start = b_footl:GetPos()+vector_up*2, endpos = b_footl:GetPos()+vector_up*-(8+_pelvis_flyadd), filter=rag}
	local trace = util.TraceLine(downtrace)	
	if(trace.Hit)then
		return trace.Fraction
	end
	local downtrace = {start = b_footr:GetPos()+vector_up*2, endpos = b_footr:GetPos()+vector_up*-(8+_pelvis_flyadd), filter=rag}
	local trace = util.TraceLine(downtrace)	
	if(trace.Hit)then
		return trace.Fraction
	end
	
	return false
end

//Movement think

local falldamage = {}
local fallThreshold = -500

RS_RAGDOLLCONTROL.RagdollThink = function(rag)
	hook.Run("RS(Pre_RagdollThink)",rag)
	RS_RAGDOLLCONTROL:TrySetupBones(rag)
	RS_RAGDOLLCONTROL:RagdollMovement(rag)
	hook.Run("RS(RagdollThink)",rag)
	
    local velocity = rag:GetVelocity()
    local verticalVelocity = velocity.z
	local owner = rag:GetOwner()
    if verticalVelocity < fallThreshold then
        if IsValid(owner) and owner:IsPlayer() then
            local steamID = owner:SteamID()
            if not falldamage[steamID] then
                falldamage[steamID] = true
                timer.Simple(3, function()
                    falldamage[steamID] = false
                end)
            end
        end
    end
	  
end

local function _unNormalizeAngle(ang)
	if(ang<0)then
		ang = 180 +(180+ang)
	end
	return ang
end


function RS_RAGDOLLCONTROL:CalcAttackAngle(ply,x,y,mw)
	ply._RS_AttackAngle = ply._RS_AttackAngle or 0
	ply._RS_AttackSUM = ply._RS_AttackSUM or 0
	ply._RS_AttackMouseWheel = mw
	
	--print(ply:GetInfoNum("RS_attackdirtolerance",15))
	if(math.abs(x)>ply:GetInfoNum("RS_attackdirtolerance",15) or math.abs(y)>ply:GetInfoNum("RS_attackdirtolerance",15))then
		local sum = math.abs(x)+math.abs(y)
		x = x/sum
		y = -y/sum
		
		if(x!=0 or y!=0) and sum!=0 then
			local ax = math.acos(x)
			local ay = math.asin(y)
			local ang = 0
			if(y>0)then
				ang = math.deg(ax)
			else
				ang = -math.deg(ax)
			end
			if(ply:GetInfoNum("RS_attackdirinvert",0)==1)then
				ang = ang + 180
			end
			local goodang = _unNormalizeAngle(ang)
			--ply._RS_AttackAngle = goodang
			ply._RS_AttackAngle = math.ApproachAngle(_unNormalizeAngle(ply._RS_AttackAngle),goodang,sum/ply._RS_AttackSUM*10)
			ply._RS_AttackAngle = math.NormalizeAngle(ply._RS_AttackAngle)
			ply._RS_AttackSUM = sum
		end
	end
end
hook.Add("StartCommand","RS_RAGDOLLCONTROL",function(ply,cmd)
	RS_RAGDOLLCONTROL:CalcAttackAngle(ply,cmd:GetMouseX(),cmd:GetMouseY(),cmd:GetMouseWheel())
end)

function RS_RAGDOLLCONTROL:GetAttackAngle(ply)
	ply._RS_AttackAngle = ply._RS_AttackAngle or 0
	ply._RS_AttackMouseWheel = ply._RS_AttackMouseWheel or 0
	return ply._RS_AttackAngle,ply._RS_AttackMouseWheel
end

local function _ClampAngle(ang,min,max)
	ang.p = math.Clamp(ang.p,min,max)
	ang.y = math.Clamp(ang.y,min,max)
	ang.r = math.Clamp(ang.r,min,max)
end

function RS_RAGDOLLCONTROL:GetAimAngleChange(ply)
	ply.RS_AimAngle = ply.RS_AimAngle or ply:EyeAngles()
	local change = ply:EyeAngles() - ply.RS_AimAngle
	ply.RS_AimAngle = ply:EyeAngles()
	change = change * 1
	change:Normalize()
	_ClampAngle(change,-25,25)
	
	ply.RS_LastAimAngleChangeTime = ply.RS_LastAimAngleChangeTime or 0
	if(ply.RS_LastAimAngleChangeTime==CurTime())then
		ply.RS_LastAimAngleChange = ply.RS_LastAimAngleChange or change
		local change = ply.RS_LastAimAngleChange
		ply.RS_LastAimAngleChange = change
		ply.RS_LastAimAngleChangeTime = CurTime()
		return change
	elseif(CurTime()-ply.RS_LastAimAngleChangeTime>=engine.TickInterval()*2)then
		ply.RS_LastAimAngleChange = change
		ply.RS_LastAimAngleChangeTime = CurTime()
		return angle_zero
	end
	ply.RS_LastAimAngleChange = change
	ply.RS_LastAimAngleChangeTime = CurTime()
	
	return change
end

function RS_RAGDOLLCONTROL:GetAimAngleChangeCorrected(ply,exp)
	local change = RS_RAGDOLLCONTROL:GetAimAngleChange(ply)
	--print(change.p,change.p^0.9)
	if(change.p<0)then
		change.p = -(math.abs(change.p)^exp)
	else
		change.p = change.p^exp
	end
	if(change.y<0)then
		change.y = -(math.abs(change.y)^exp)
	else
		change.y = change.y^exp
	end
	if(change.r<0)then
		change.r = -(math.abs(change.r)^exp)
	else
		change.r = change.r^exp
	end
	
	return change
end

function RS_RAGDOLLCONTROL:SendAttackAngle(ply,time)
	net.Start("RS_RAGDOLLCONTROL(AttackAngle)")
		net.WriteInt(math.Round(RS_RAGDOLLCONTROL:GetAttackAngle(ply)),9)
		net.WriteUInt(time,4)
	net.Send(ply)
end

function RS_RAGDOLLCONTROL:IsAttackAngleIn(ply,min,max)
	return (RS_RAGDOLLCONTROL:GetAttackAngle(ply)>=min and RS_RAGDOLLCONTROL:GetAttackAngle(ply)<=max)
end


local lastRHandPos = {}
local lastLHandPos = {}
function RS_RAGDOLLCONTROL:RagdollMovement(rag)
	if(rag._DisallowedToMove)then
		rag._DisallowedToMove = rag._DisallowedToMove -1
		if(rag._DisallowedToMove<1)then
			rag._DisallowedToMove=nil
		end
		return 
	end
	local ply = rag:GetOwner()
	if(!IsValid(ply))then 
		RS_RAGDOLLCONTROL:KillRagdoll(rag,true)	--true here because you can't kill NULL entity
		return
	end
	if(!RS_RAGDOLLCONTROL:CanMove(rag))then
		return
	end
	
	--local b_footl = rag.PhysBones["ValveBiped.Bip01_L_Foot"]
	--local b_footr = rag.PhysBones["ValveBiped.Bip01_R_Foot"]
	local footbase = RS_RAGDOLLCONTROL:GetFootBase(rag)
	
	local eyeangs = ply:EyeAngles()

	local standfrac = RS_RAGDOLLCONTROL:CanStand(rag)
	
	if(hook.Run("RS_RAGDOLLCONTROL(PreBodyAnimation)",rag,eyeangs,footbase))then
		return
	end
	local steamID = ply:SteamID()
	--vector_origin	
	
	if(standfrac) and (not ply:KeyDown(IN_WALK) and not falldamage[steamID]) then
		local cureyeangs = Angle(eyeangs)
		cureyeangs[1] = 0
		cureyeangs[2] = cureyeangs[2] + 90
		cureyeangs[3] = cureyeangs[3] + 90
		local b_pelvis = rag.PhysBones["ValveBiped.Bip01_Pelvis"]
		
		footbase,additiveeyeangs = RS_RAGDOLLCONTROL:RagMovementThink(rag,ply,eyeangs,footbase)
		
		--footbase+vector_up*(35+_pelvis_flyadd)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_pelvis,footbase+vector_up*(35+_pelvis_flyadd),cureyeangs+additiveeyeangs)
		else
		
	end
	lastRHandPos[steamID] = lastRHandPos[steamID] or Vector(0, 0, 0)
    lastLHandPos[steamID] = lastLHandPos[steamID] or Vector(0, 0, 0)
	local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
	local b_rhand = rag:LookupBone("ValveBiped.Bip01_R_Hand")
		
	local pos = rag:GetBonePosition(b_rhand)
	
	if ply:KeyDown(IN_WALK) and ply:KeyDown(IN_ATTACK2) and  cangrabright[steamID] then
		if not pos then return end
		b_hand:SetPos(lastRHandPos[steamID])
		else
		lastRHandPos[steamID] = pos
    end
	
	local b_lhand = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
	local b_lhand2 = rag:LookupBone("ValveBiped.Bip01_L_Hand")
		
	local pos2 = rag:GetBonePosition(b_lhand2)
	
	if ply:KeyDown(IN_SPEED) and ply:KeyDown(IN_ATTACK) and cangrableft[steamID] then
		if not pos2 then return end
		b_lhand:SetPos(lastLHandPos[steamID])
		else
		lastLHandPos[steamID] = pos2
    end
	if ply:KeyDown(IN_USE) and ((ply:KeyDown(IN_SPEED) and cangrableft[steamID]) or (ply:KeyDown(IN_WALK) and cangrabright[steamID])) then
		local cureyeangs = Angle(eyeangs)
		cureyeangs[1] = 0
		cureyeangs[2] = cureyeangs[2] + 90
		cureyeangs[3] = cureyeangs[3] + 90
		local b_pelvis = rag.PhysBones["ValveBiped.Bip01_Pelvis"]
		
		footbase,additiveeyeangs = RS_RAGDOLLCONTROL:RagMovementThink(rag,ply,eyeangs,footbase)
		
		--footbase+vector_up*(35+_pelvis_flyadd)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_pelvis,footbase+vector_up*(38+_pelvis_flyadd),cureyeangs+additiveeyeangs)
	end 
	if (not ply:KeyDown(IN_WALK) and not falldamage[steamID]) then 
	local cureyeangs = Angle(eyeangs)
	cureyeangs[1] = -90
	cureyeangs[2] = cureyeangs[2] - 90
	cureyeangs[3] = cureyeangs[3]
	local b_spine2 = rag.PhysBones["ValveBiped.Bip01_Spine2"]
	RS_RAGDOLLCONTROL:ControllPhysBone(b_spine2,nil,cureyeangs)
	end 
	if (ply:KeyDown(IN_WALK) and ply:KeyDown(IN_DUCK)) then 
	
	elseif (not falldamage[steamID] and (standfrac)) then 
	local cureyeangs = Angle(eyeangs)
	cureyeangs[1] = math.Clamp(cureyeangs[1]-10,-40,40)
	cureyeangs:RotateAroundAxis(cureyeangs:Forward(),-90)
	cureyeangs:RotateAroundAxis(cureyeangs:Up(),-90)
	local b_spine4 = rag.PhysBones["ValveBiped.Bip01_Spine4"]
	RS_RAGDOLLCONTROL:ControllPhysBone(b_spine4,nil,cureyeangs)
	end 
	if ((ply:KeyDown(IN_WALK) and ply:KeyDown(IN_DUCK)) or falldamage[steamID]) then 
	
	else
	local cureyeangs = Angle(eyeangs)
	--print(cureyeangs[1])
	cureyeangs[1] = math.Clamp(cureyeangs[1],-60,-16)
	cureyeangs[2] = cureyeangs[2]
	cureyeangs[3] = 90
	local b_head = rag.PhysBones["ValveBiped.Bip01_Head1"]
	RS_RAGDOLLCONTROL:ControllPhysBone(b_head,nil,cureyeangs)
	
	hook.Run("RS_RAGDOLLCONTROL(PostBodyAnimation)",rag,eyeangs,footbase)
	end 
end


local lastJumpTime = 0
function RS_RAGDOLLCONTROL:RagMovementThink(rag,ply,eyeangs,footbase,additiveeyeangs, b_spine2)
	local moving = false
	local additiveeyeangs = Angle(0,0,0)
	local rate = 1
	--[[
	if(ply:KeyDown(IN_ATTACK))then
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_fists(idle)",rate)
	end
	]]
	
	local weapon = ply:GetActiveWeapon()
	if ply:KeyPressed(IN_JUMP) then
		local curTime = CurTime()
		if curTime - lastJumpTime >= 1 then
			footbase.z = footbase.z + 1000
			lastJumpTime = curTime
		end
    end
	if ply:KeyDown(IN_DUCK) then
        footbase.z = footbase.z - 30
		elseif ply:KeyDown(IN_ATTACK2) then
		if IsValid(weapon) and (not weapon:GetClass() == "gweapon_fists" or not weapon:GetClass() == "gweapon_camera") then   
		footbase.z = footbase.z - 10
		rate = 0.8
		end 
		if IsValid(weapon) and (weapon:GetClass() == "gweapon_pistol" or weapon:GetClass() == "gweapon_357" or weapon:GetClass() == "gweapon_shotgun") then   
			footbase.z = footbase.z - 5
			rate = 0.8
		end 
		
		else
		footbase.z = footbase.z - 2
    end

	if(ply:KeyDown(IN_FORWARD))then
		moving = true
		local cureyeangs = Angle(eyeangs)
		cureyeangs[1] = 0
		if(ply:KeyDown(IN_MOVELEFT))then
			additiveeyeangs[2] = additiveeyeangs[2]+45
			cureyeangs[2] = cureyeangs[2] + 45
		elseif(ply:KeyDown(IN_MOVERIGHT))then
			additiveeyeangs[2] = additiveeyeangs[2]-45
			cureyeangs[2] = cureyeangs[2] - 45
		end
		
		if(ply:KeyDown(IN_SPEED) and not ply:KeyDown(IN_ATTACK2))then
			rate = 1.5
		end
		if ply:KeyDown(IN_SPEED) and IsValid(weapon) and (weapon:GetClass() == "gweapon_fists" or weapon:GetClass() == "gweapon_camera") then   
			rate = 1.5
		end 
		local forward = cureyeangs:Forward()
		forward = forward*10*rate
		forward.z = 0
		footbase = footbase + forward
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,IN_FORWARD,rate)
	end
	if(ply:KeyReleased(IN_FORWARD))then
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,IN_FORWARD)
	end

	if(ply:KeyDown(IN_BACK) and !moving)then
		moving = true
		local cureyeangs = Angle(eyeangs)
		cureyeangs[1] = 0
		if(ply:KeyDown(IN_MOVELEFT))then
			additiveeyeangs[2] = additiveeyeangs[2]-45
			cureyeangs[2] = cureyeangs[2] - 45
		elseif(ply:KeyDown(IN_MOVERIGHT))then
			additiveeyeangs[2] = additiveeyeangs[2]+45
			cureyeangs[2] = cureyeangs[2] + 45
		end
		
		if(ply:KeyDown(IN_SPEED) and not ply:KeyDown(IN_ATTACK2))then
			rate = 1.2
		end
		if ply:KeyDown(IN_SPEED) and IsValid(weapon) and (weapon:GetClass() == "gweapon_fists" or weapon:GetClass() == "gweapon_camera") then   
			rate = 1.2
		end 
		local forward = cureyeangs:Forward()
		forward = forward*-10*rate
		forward.z = 0
		footbase = footbase + forward
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,IN_BACK,rate)
	end
	if(ply:KeyReleased(IN_BACK))then
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,IN_BACK)
	end
	
	if(ply:KeyDown(IN_MOVELEFT) and !moving)then
		moving = true
		rate = 0.8
		if(ply:KeyDown(IN_SPEED))then
			rate = 1
		end
		local cureyeangs = Angle(eyeangs)
		cureyeangs[1] = 0
		cureyeangs[2] = cureyeangs[2] - 90
		local forward = cureyeangs:Forward()
		forward = forward*-10*rate
		forward.z = 0
		footbase = footbase + forward
		additiveeyeangs[2] = additiveeyeangs[2]+80
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,IN_FORWARD,rate)
	end
	if(ply:KeyReleased(IN_MOVELEFT))then
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,IN_MOVELEFT)
	end
	
	if(ply:KeyDown(IN_MOVERIGHT) and !moving)then
		moving = true
		rate = 0.8
		if(ply:KeyDown(IN_SPEED))then
			rate = 1
		end
		local cureyeangs = Angle(eyeangs)
		cureyeangs[1] = 0
		cureyeangs[2] = cureyeangs[2] + 90
		local forward = cureyeangs:Forward()
		forward = forward*-10*rate
		forward.z = 0
		footbase = footbase + forward
		additiveeyeangs[2] = additiveeyeangs[2]-80
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,IN_FORWARD,rate)
	end
	if(ply:KeyReleased(IN_MOVERIGHT))then
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,IN_BACK)
	end
	
	if(!moving)then
		RS_RAGDOLLCONTROL:LegMovement_Idle(rag)
	end
	
	return footbase,additiveeyeangs
end

function RS_RAGDOLLCONTROL:LegMovement_ResetStartStatus(rag,mode)	--DEPRECATED
	--rag._RagAnimStart_Started = rag._RagAnimStart_Started or {}
	--rag._RagAnimStart_Started[mode] = nil
end

function RS_RAGDOLLCONTROL:LegMovement_Walk(rag,mode) --DEPRECATED
	--
end

function RS_RAGDOLLCONTROL:LegMovement_Idle(rag)
	RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"idle")
end


