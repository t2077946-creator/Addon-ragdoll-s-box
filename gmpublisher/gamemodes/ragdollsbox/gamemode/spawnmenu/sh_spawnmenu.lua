
local gmod_npcweapon = CreateConVar( "gmod_npcweapon", "", { FCVAR_ARCHIVE }, "Overrides the weapon all spawnmenu NPCs will spawn with. Set to \"\" to not override." )

if SERVER then
    util.AddNetworkString("OpenMenu")
    util.AddNetworkString("GiveWeapon")
    util.AddNetworkString("SpawnItem")
	util.AddNetworkString("SpawnTraceItem")
    util.AddNetworkString("SpawnEntity")
	util.AddNetworkString("ClearMap")
	util.AddNetworkString("ToggleMenuAccess")
    util.AddNetworkString("ToggleSM")
	util.AddNetworkString("SpawnProp")
	
	local allowMenuAccess = true
	
	net.Receive("ToggleMenuAccess", function(_, ply)
        if ply:IsAdmin() then 
            allowMenuAccess = not allowMenuAccess 
            net.Start("ToggleMenuAccess")
            net.WriteBool(allowMenuAccess)
            net.Broadcast()
        else
            ply:ChatPrint("You don't have permission to toggle menu access.")
        end
    end)
	
    hook.Add("PlayerButtonDown", "OpenMenu", function(ply, btn)
        if btn == KEY_Q and allowMenuAccess and not ply:IsAdmin() then
            net.Start("OpenMenu")
            net.Send(ply)
        end
		if btn == KEY_Q and ply:IsAdmin() then
            net.Start("OpenMenu")
            net.Send(ply)
        end
    end)
	hook.Add("PlayerSpawn", "GiveBotWeapon", function(ply)
		if ply:IsBot() then
			ply:Give("gweapon_pistol")
			ply:Give("gweapon_bottle")
		end
	end)
	


    net.Receive("GiveWeapon", function(_, ply) 
        local weaponClass = net.ReadString()
        if IsValid(ply) and ply:Alive() then
            if not ply:HasWeapon(weaponClass) then
                ply:Give(weaponClass)
            end
        end
    end)
	
	local playerProps = {}

	net.Receive("SpawnProp", function(_, ply)
		local modelName = net.ReadString()
		local trace = ply:GetEyeTrace()
		local spawnPos = trace.HitPos + trace.HitNormal * 10 - Vector(0, 0, 5)  

		local prop = ents.Create("prop_physics")
		if IsValid(prop) then
			prop:SetModel(modelName)
			prop:Spawn()
			
			local min, max = prop:OBBMins(), prop:OBBMaxs()
			local height = max.z - min.z
			
			local adjustedPos = spawnPos + Vector(0, 0, height / 2)
			prop:SetPos(adjustedPos)
			
			prop:SetOwner(ply)
			
			playerProps[ply] = playerProps[ply] or {}
			table.insert(playerProps[ply], prop)
		end
	end)

	concommand.Add("gmod_undo", function(ply, cmd, args)
		if playerProps[ply] and #playerProps[ply] > 0 then
			local lastProp = table.remove(playerProps[ply])
			
			if IsValid(lastProp) then
				lastProp:Remove()
				ply:ChatPrint("Undone Prop")
			end
		end
	end)




    net.Receive("SpawnEntity", function(_, ply) 
        local entityClass = net.ReadString()
        local isNPC = net.ReadBool()
        local entityTable = net.ReadTable()
        local npcWeapon = gmod_npcweapon:GetString()
        if IsValid(ply) and ply:Alive() and not isNPC then
            local ragdoll = ply.RS_Ragdoll
			local ragdoll2 = ply.RS_Ragdoll
			local trace = ply:GetEyeTrace()
			local spawnPos = trace.HitPos + trace.HitNormal * 10
			if IsValid(ragdoll) then
			local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand") 
			if boneIndex then
				local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
				if bonePos and boneAng then
                    local entity = ents.Create(entityClass)
                    if IsValid(entity) then
                        entity:SetPos(spawnPos)
                        entity:Spawn()
                    end
                end
            end
			end
        elseif IsValid(ply) and ply:Alive() and isNPC then
            /*
            Attempted to create unknown entity type CombineElite!
            Attempted to create unknown entity type CombinePrison!
            Attempted to create unknown entity type PrisonShotgunner!
            Attempted to create unknown entity type ShotgunSoldier!

            Attempted to create unknown entity type npc_antlionguardian!

            Attempted to create unknown entity type VortigauntSlave!
            Attempted to create unknown entity type VortigauntUriah!

            Attempted to create unknown entity type npc_odessa!
            Attempted to create unknown entity type Rebel!
            Attempted to create unknown entity type Medic!
            Attempted to create unknown entity type Refugee!
            */
            local ragdoll = ply.RS_Ragdoll
			local ragdoll2 = ply.RS_Ragdoll
			local trace = ply:GetEyeTrace()
			local spawnPos = trace.HitPos + trace.HitNormal * 10
			if IsValid(ragdoll) then
			local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand") 
			if boneIndex then
				local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
				if bonePos and boneAng then
                    local Equipment = npcWeapon
                    if ( !entityTable ) then return end

                    local isAdmin = ( IsValid( ply ) && ply:IsAdmin() ) or game.SinglePlayer()
                    if ( entityTable.AdminOnly && !isAdmin ) then return end

                    local bDropToFloor = false
                    local wasSpawnedOnCeiling = false
                    local wasSpawnedOnFloor = false

					--
                    -- This NPC has to be spawned on a ceiling (Barnacle) or a floor (Turrets)
                    --
                    if ( entityTable.OnCeiling or entityTable.OnFloor ) then
                        local isOnCeiling	= Vector( 0, 0, -1 ):Dot( trace.HitNormal ) >= 0.95
                        local isOnFloor		= Vector( 0, 0,  1 ):Dot( trace.HitNormal ) >= 0.95

                        -- Not on ceiling, and we can't be on floor
                        if ( !isOnCeiling && !entityTable.OnFloor ) then return end

                        -- Not on floor, and we can't be on ceiling
                        if ( !isOnFloor && !entityTable.OnCeiling ) then return end

                        -- We can be on either, and we are on neither
                        if ( !isOnFloor && !isOnCeiling ) then return end
                            wasSpawnedOnCeiling = isOnCeiling
                            wasSpawnedOnFloor = isOnFloor
                        else
                            bDropToFloor = true
                        end

                        if ( entityTable.NoDrop or NoDropToFloor ) then bDropToFloor = false end

                        -- Create NPC
                        local NPC = ents.Create( entityTable.Class or entityClass)
                        if ( !IsValid( NPC ) ) then return end


                        --
                        -- Offset the position
                        --
                        local Offset = entityTable.Offset or 32
                        NPC:SetPos( trace.HitPos + trace.HitNormal * trace.HitNormal )

                        -- Rotate to face player (expected behaviour)
                        local Angles = Angle( 0, 0, 0 )

                        if ( IsValid( ply ) ) then
                            Angles = ply:GetAngles()
                        end

                        Angles.pitch = 0
                        Angles.roll = 0
                        Angles.yaw = Angles.yaw + 180

                        if ( entityTable.Rotate ) then Angles = Angles + entityTable.Rotate end

                        NPC:SetAngles( Angles )

                        if ( entityTable.SnapToNormal ) then
                            NPC:SetAngles( Normal:Angle() )
                        end

                        --
                        -- Does this NPC have a specified model? If so, use it.
                        --
                        if ( entityTable.Model ) then
                            NPC:SetModel( entityTable.Model )
                        end

                        --
                        -- Does this NPC have a specified material? If so, use it.
                        --
                        if ( entityTable.Material ) then
                            NPC:SetMaterial( entityTable.Material )
                        end

                        --
                        -- Spawn Flags
                        --
                        local SpawnFlags = bit.bor( SF_NPC_FADE_CORPSE, SF_NPC_ALWAYSTHINK )
                        if ( entityTable.SpawnFlags ) then SpawnFlags = bit.bor( SpawnFlags, entityTable.SpawnFlags ) end
                        if ( entityTable.TotalSpawnFlags ) then SpawnFlags = entityTable.TotalSpawnFlags end
                        if ( SpawnFlagsSaved ) then SpawnFlags = SpawnFlagsSaved end
                        NPC:SetKeyValue( "spawnflags", SpawnFlags )
                        if (entityTable.Name == "Rebel Medic") then
                            NPC:SetKeyValue( "spawnflags", bit.bor( SF_NPC_DROP_HEALTHKIT, SF_CITIZEN_MEDIC ) )
                        end
                        NPC.SpawnFlags = SpawnFlags

                        --
                        -- Optional Key Values
                        --
                        if ( entityTable.KeyValues ) then
                            for k, v in pairs( entityTable.KeyValues ) do
                                NPC:SetKeyValue( tostring(k), tostring(v) )
                                if (entityTable.Name == "Odessa Cubbage") then -- ВНИМАНИЕ! ОБНАРУЖЕН КОСТЫЛЬ (оно не хочет находить тип)
                                    NPC:SetKeyValue("citizentype", CT_UNIQUE)
                                elseif (entityTable.Name == "Rebel") then
                                    NPC:SetKeyValue("citizentype", CT_REBEL)
                                elseif (entityTable.Name == "Rebel Medic") then
                                    NPC:SetKeyValue("citizentype", CT_REBEL)
                                elseif (entityTable.Name == "Refugee") then
                                    NPC:SetKeyValue("citizentype", CT_REFUGEE)
                                end
                            end
                        end

                        --
                        -- Does this NPC have a specified skin? If so, use it.
                        --
                        if ( entityTable.Skin ) then
                            NPC:SetSkin( entityTable.Skin )
                        end

                        --
                        -- What weapon this NPC should be carrying
                        --

                        -- Check if this is a valid weapon from the list, or the user is trying to fool us.
                        local valid = false
                        for _, v in pairs( list.Get( "NPCUsableWeapons" ) ) do
                            if ( v.class == Equipment ) then valid = true break end
                        end
                        for _, v in pairs( entityTable.Weapons or {} ) do
                            if ( v == Equipment ) then valid = true break end
                        end

                        if ( Equipment && Equipment != "none" && valid ) then
                            NPC:SetKeyValue( "additionalequipment", Equipment )
                            NPC.Equipment = Equipment
                        end

                        if ( wasSpawnedOnCeiling && isfunction( entityTable.OnCeiling ) ) then
                            entityTable.OnCeiling( NPC )
                        elseif ( wasSpawnedOnFloor && isfunction( entityTable.OnFloor ) ) then
                            entityTable.OnFloor( NPC )
                        end

                        -- Allow special case for duplicator stuff
                        if ( isfunction( entityTable.OnDuplicated ) ) then
                            NPC.OnDuplicated = entityTable.OnDuplicated
                        end

                        //DoPropSpawnedEffect( NPC )

                        NPC:Spawn()
                        NPC:Activate()

                        -- Store spawnmenu data for addons and stuff
                        NPC.NPCName = Class or entityClass
                        NPC.NPCTable = entityTable
                        NPC._wasSpawnedOnCeiling = wasSpawnedOnCeiling

                        -- For those NPCs that set their model/skin in Spawn function
                        -- We have to keep the call above for NPCs that want a model set by Spawn() time
                        -- BAD: They may adversly affect entity collision bounds
                        if ( entityTable.Model && NPC:GetModel():lower() != entityTable.Model:lower() ) then
                            NPC:SetModel( entityTable.Model )
                        end
                        if ( entityTable.Skin ) then
                            NPC:SetSkin( entityTable.Skin )
                        end

                        if ( bDropToFloor ) then
                            NPC:DropToFloor()
                        end

                        if ( entityTable.Health ) then
                            NPC:SetHealth( entityTable.Health )
                            NPC:SetMaxHealth( entityTable.Health )
                        end

                        -- Body groups
                        if ( entityTable.BodyGroups ) then
                            for k, v in pairs( entityTable.BodyGroups ) do
                                NPC:SetBodygroup( k, v )
                            end
                        end
                end
            end
			end
        end
    end)

    net.Receive("SpawnItem", function(_, ply)
        local itemIndex = net.ReadUInt(4)
        local itemList
        if itemIndex == 1 then
            itemList = gunPanel
        elseif itemIndex == 2 then
            itemList = ammoList
        elseif itemIndex == 3 then
            itemList = npcList
		elseif itemIndex == 4 then
            itemList = meleePanel
		elseif itemIndex == 5 then
            itemList = otherPanel
        end
        if itemList then
            local itemData = itemList[net.ReadUInt(4)]
            if itemData then
                if ply:Alive() then
                    if itemIndex == 1 then
                        if not ply:HasWeapon(itemData.code) then
                            ply:Give(itemData.code)
                        end
					elseif itemIndex == 4 then
						if not ply:HasWeapon(itemData.code) then
                            ply:Give(itemData.code)
                        end
					elseif itemIndex == 5 then
						if not ply:HasWeapon(itemData.code) then
                            ply:Give(itemData.code)
                        end
                    elseif itemIndex == 2 then
                        ply:GiveAmmo(30, itemData.code)
                    elseif itemIndex == 3 then
                        local trace = ply:GetEyeTrace()
                        local spawnPos = trace.HitPos + trace.HitNormal * 10
                        local npc = ents.Create(itemData.code)
                        if IsValid(npc) then
                            npc:SetPos(spawnPos)
                            npc:Spawn()
                        end
                    end
                end
            end
        end
    end)
    
	net.Receive("SpawnTraceItem", function(_, ply)
        local itemIndex = net.ReadUInt(4)
        local itemList
        if itemIndex == 1 then
            itemList = gunPanel
        elseif itemIndex == 2 then
            itemList = ammoList
        elseif itemIndex == 3 then
            itemList = npcList
		elseif itemIndex == 4 then
            itemList = meleePanel
		elseif itemIndex == 5 then
            itemList = otherPanel
        end
        if itemList then
            local itemData = itemList[net.ReadUInt(4)]
            if itemData then
                if ply:Alive() then
                    if itemIndex == 1 then
						if IsValid(ply.RS_Ragdoll) then
						local ragdoll = ply.RS_Ragdoll
						local ragdoll2 = ply.RS_Ragdoll
						local trace = ply:GetEyeTrace()
						local spawnPos = trace.HitPos + trace.HitNormal * 10
						local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand") 
						if boneIndex then
							local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
							if bonePos and boneAng then
								local weaponProp = ents.Create("prop_physics")
								if IsValid(weaponProp) then
									weaponProp:SetModel("models/Items/item_item_crate.mdl") 
									weaponProp:SetPos(spawnPos) 
									weaponProp:Spawn()
									for _, target in ipairs(player.GetAll()) do
									if IsValid(target.RS_Ragdoll) then
									weaponProp:SetCollisionGroup(COLLISION_GROUP_PLAYER)
									weaponProp:AddCallback("PhysicsCollide", function(ent, data)
										local collidedEntity = data.HitEntity
										
										if IsValid(collidedEntity) and collidedEntity == target.RS_Ragdoll then
											weaponProp:Remove()
											target:Give(itemData.code) 
										end
									end)
									end
									end
								end
							end
						end
						 
					end
					elseif itemIndex == 4 then
						if IsValid(ply.RS_Ragdoll) then
						local ragdoll = ply.RS_Ragdoll
						local ragdoll2 = ply.RS_Ragdoll
						local trace = ply:GetEyeTrace()
						local spawnPos = trace.HitPos + trace.HitNormal * 10
						local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand") 
						if boneIndex then
							local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
							if bonePos and boneAng then
								local weaponProp = ents.Create("prop_physics")
								if IsValid(weaponProp) then
									weaponProp:SetModel("models/Items/item_item_crate.mdl") 
									weaponProp:SetPos(spawnPos) 
									weaponProp:Spawn()
									for _, target in ipairs(player.GetAll()) do
									if IsValid(target.RS_Ragdoll) then
									weaponProp:SetCollisionGroup(COLLISION_GROUP_PLAYER)
									weaponProp:AddCallback("PhysicsCollide", function(ent, data)
										local collidedEntity = data.HitEntity
										
										if IsValid(collidedEntity) and collidedEntity == target.RS_Ragdoll then
											weaponProp:Remove()
											target:Give(itemData.code) 
										end
									end)
									end
									end
								end
							end
						end
					end
					elseif itemIndex == 5 then
						if IsValid(ply.RS_Ragdoll) then
						local ragdoll = ply.RS_Ragdoll
						local ragdoll2 = ply.RS_Ragdoll
						local trace = ply:GetEyeTrace()
						local spawnPos = trace.HitPos + trace.HitNormal * 10
						local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand") 
						if boneIndex then
							local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
							if bonePos and boneAng then
								local weaponProp = ents.Create("prop_physics")
								if IsValid(weaponProp) then
									weaponProp:SetModel("models/Items/item_item_crate.mdl") 
									weaponProp:SetPos(spawnPos) 
									weaponProp:Spawn()
									for _, target in ipairs(player.GetAll()) do
									if IsValid(target.RS_Ragdoll) then
									weaponProp:SetCollisionGroup(COLLISION_GROUP_PLAYER)
									weaponProp:AddCallback("PhysicsCollide", function(ent, data)
										local collidedEntity = data.HitEntity
										
										if IsValid(collidedEntity) and collidedEntity == target.RS_Ragdoll then
											weaponProp:Remove()
											target:Give(itemData.code) 
										end
									end)
									end
									end
								end
							end
						end
					end

                    elseif itemIndex == 2 then
					if IsValid(ply.RS_Ragdoll) then
							local ragdoll = ply.RS_Ragdoll
							local ragdoll2 = ply.RS_Ragdoll
							local trace = ply:GetEyeTrace()
							local spawnPos = trace.HitPos + trace.HitNormal * 10
							local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand") 
							if boneIndex then
								local bonePos, boneAng = ragdoll:GetBonePosition(boneIndex)
								if bonePos and boneAng then
									local weaponProp = ents.Create("prop_physics")
									if IsValid(weaponProp) then
										weaponProp:SetModel("models/Items/BoxMRounds.mdl") 
										weaponProp:SetPos(spawnPos) 
										weaponProp:Spawn()
										for _, target in ipairs(player.GetAll()) do
										if IsValid(target.RS_Ragdoll) then
										weaponProp:SetCollisionGroup(COLLISION_GROUP_PLAYER)
										weaponProp:AddCallback("PhysicsCollide", function(ent, data)
											local collidedEntity = data.HitEntity
											
											if IsValid(collidedEntity) and collidedEntity == target.RS_Ragdoll then
												weaponProp:Remove()
												target:GiveAmmo(30, itemData.code)
											end
										end)
										end
										end
									end
								end
							end
					 
					end 
					
                    elseif itemIndex == 3 then
                        local trace = ply:GetEyeTrace()
                        local spawnPos = trace.HitPos + trace.HitNormal * 10
                        local npc = ents.Create(itemData.code)
                        if IsValid(npc) then
                            npc:SetPos(spawnPos)
                            npc:Spawn()
                        end
                    end
                end
            end
        end
    end)
	net.Receive("ClearMap", function(_, ply)
        if ply:IsAdmin() then 
            game.CleanUpMap() 
			for _, ply in ipairs(player.GetAll()) do
				ply:Kill()
			end
        else
            ply:ChatPrint("You don't have permission to clear the map.")
        end
    end)
	hook.Add("Think", "PropToWeapon", function()
		for _, ply in ipairs(player.GetAll()) do
			if IsValid(ply.RS_Ragdoll) then 
				local ragdoll = ply.RS_Ragdoll
				local boneIndex = ragdoll:LookupBone("ValveBiped.Bip01_R_Hand")
				if boneIndex then
					local bonePos, _ = ragdoll:GetBonePosition(boneIndex)
					local nearbyEntitys = ents.FindInSphere(bonePos, 15)
					
					for _, ent in ipairs(nearbyEntitys) do
					
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/props_junk/garbage_glassbottle003a.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_bottle" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_bottle")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_bottle")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/props/cs_militia/axe.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_axe" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_axe")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_axe")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/props/cs_militia/circularsaw01.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_circularsaw" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_circularsaw")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_circularsaw")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and  ent:GetModel() == "models/weapons/w_crowbar.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_crowbar" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_crowbar")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_crowbar")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/maxofs2d/lamp_flashlight.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_flashlight" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_flashlight")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_flashlight")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/weapons/w_knife_t.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_knife" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_knife")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_knife")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/weapons/w_knife_ct.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_knife" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_knife")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_knife")
									end 
								end)
							end
						end 
						
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/weapons/w_stunbaton.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_stunstick" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_stunstick")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_stunstick")
									end 
								end)
							end
						end 
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/props_junk/CinderBlock01a.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_brick" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_brick")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_brick")
									end 
								end)
							end
						end 
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and (ent:GetModel() == "models/props_junk/wood_crate001a_chunk01.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk02.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk03.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk04.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk05.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk06.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk07.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk08.mdl" or ent:GetModel() == "models/props_junk/wood_crate001a_chunk09.mdl" ) and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_chunkcrate" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_chunkcrate")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_chunkcrate")
									end 
								end)
							end
						end 
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and (ent:GetModel() == "models/props_junk/wood_pallet001a_chunka1.mdl" or ent:GetModel() == "models/props_junk/wood_pallet001a_chunka3.mdl" or ent:GetModel() == "models/props_junk/wood_pallet001a_chunka4.mdl" or ent:GetModel() == "models/props_junk/wood_pallet001a_chunka4.mdl" or ent:GetModel() == "models/props_junk/wood_pallet001a_chunkb3.mdl") and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_chunkpallet" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_chunkpallet")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_chunkpallet")
									end 
								end)
							end
						end 
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/props_junk/meathook001a.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_hook" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_hook")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_hook")
									end 
								end)
							end
						end 
						if IsValid(ent) and (ent:GetClass() == "prop_physics" or ent:GetClass() == "prop_dynamic") and ent:GetModel() == "models/props_junk/Shovel01a.mdl" and IsValid(ply:GetActiveWeapon()) then 
							if ply:GetActiveWeapon():GetClass() == "gweapon_shovel" then
							
								else 
								ent:Remove()
								ply:Give("gweapon_shovel")

								timer.Simple(0.01, function()
									if ply:GetActiveWeapon():GetClass() == "gweapon_fists" then 
										ply:SelectWeapon("gweapon_shovel")
									end 
								end)
							end
						end 
					end 
					
				end
			end 
		end
	end)
	
end

if CLIENT then
    net.Receive("ToggleMenuAccess", function()
		allowMenuAccess = net.ReadBool()
	end)

    net.Receive("OpenMenu", function()
        vgui.Create("RS_SpawnMenu")
    end)
end


hook.Add("PlayerUse", "DisableDoorUse", function(ply, ent)
    if IsValid(ent) and ent:GetClass() == "prop_door_rotating" then
        return false
    end
end)

hook.Add("Think", "NoClipIfNotInVehicle", function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and not ply:InVehicle() then
            ply:SetMoveType(MOVETYPE_NOCLIP)
        end
    end
end)

local tWeaponsReplace = {
    --HL2
    ['weapon_crowbar'] = "gweapon_crowbar",
    ['weapon_stunstick'] = "gweapon_stunstick",
    ['weapon_357'] = "gweapon_357",
    ['weapon_pistol'] = "gweapon_pistol",
    ['weapon_shotgun'] = "gweapon_hl2_shotgun",
    ['weapon_ar2'] = "gweapon_ar2",
    ['weapon_smg1'] = "gweapon_smg",
    --CSS
    ['weapon_ak'] = "gweapon_ak",
    ['weapon_ak47'] = "gweapon_ak",

    ['weapon_css_ak'] = "gweapon_ak",
    ['weapon_css_ak47'] = "gweapon_ak",

    ['weapon_m4a1'] = "gweapon_m4a1",
    ['weapon_css_m4a1'] = "gweapon_m4a1",

    ['weapon_xm1014'] = "gweapon_shotgun",
    ['weapon_css_xm1014'] = "gweapon_shotgun",

    ['weapon_knife'] = "gweapon_knife",
    ['weapon_css_knife'] = "gweapon_knife"
}

/*
timer.Simple(0.1, function()
            if IsValid(weapon) then    
                print(ply:Name().." trying to pickup restricted weapon: "..weapon:GetClass())
                print("Replacing: "..weapon:GetClass().." to: "..v)
                ply:StripWeapon(weapon:GetClass())
                weapon:Remove()
            end

            ply:Give(v)
        end)

        return canPickup:GetBool()
*/

local canPickup = CreateConVar("RS_AllowPickup_Other", "0", FCVAR_LUA_SERVER || FCVAR_ARCHIVE || FCVAR_PROTECTED, "Allow pickup Non-GWeapons?", 0, 1)

hook.Add("PlayerCanPickupWeapon", "ReplaceWeapon", function(ply, weapon)
    if tWeaponsReplace[weapon:GetClass()] then
        timer.Simple(0.1, function()
            if IsValid(weapon) then    
                --print(ply:Name().." trying to pickup restricted weapon: "..weapon:GetClass())
                --print("Found weapon in list!")
                --print("Replacing: "..weapon:GetClass().." to: "..tWeaponsReplace[weapon:GetClass()])
                ply:StripWeapon(weapon:GetClass())
                weapon:Remove()
            end
        end)

        ply:Give(tWeaponsReplace[weapon:GetClass()])

        return true
    else
        if weapon.Base == "rs_weapon_base" then return end
		if weapon:GetClass() == "gweapon_noclip" then return true end 
        timer.Simple(0.1, function()
            if IsValid(weapon) and canPickup:GetBool() == false then    
                --print(ply:Name().." trying to pickup unlisted weapon: "..weapon:GetClass())
                ply:StripWeapon(weapon:GetClass())
                weapon:Remove()
            end
        end)

        return canPickup:GetBool()
    end
end)

hook.Add("PlayerNoClip", "PreventNoClipToggle", function(ply, desiredState)
    if not desiredState then
        return false
    end
end)