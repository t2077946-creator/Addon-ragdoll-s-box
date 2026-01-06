AddCSLuaFile()
SWEP.Base = "rs_weapon_base"
SWEP.PrintName = "Bottle"
SWEP.Instructions = "Empty bottle"

SWEP.Slot = 0
SWEP.SlotPos = 1

SWEP.Initialize = function(self)
	self:AutoHooksCreate()
end

SWEP.WeaponModel = "models/props_junk/garbage_glassbottle003a.mdl"

SWEP.Category = "Melee"

SWEP.Damage = 20
SWEP.DamageFist = 10
SWEP.TerminalSpeed = 60
SWEP.TerminalSpeedStab = 200
SWEP.AttackCDStab = 0.3+0.2
SWEP.AttackCD = 0.1+0.2

SWEP.PostAnimDamageTime = 0.1

--AutoHook Table
--METHOD: Will add hooks to weapons copies and call similar function (WITH PREFIX "AutoHook_") in that copy then time comes
SWEP.AutoHooks = {
	"RS_RAGDOLLCONTROL(PostBodyAnimation)",	--Will add this hook and run self.AutoHook_RS_RAGDOLLCONTROL(PostBodyAnimation) then needed
	"RS_PHYSCONTROL(PhysicsCollide)",
}

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	if !IsValid(DrawModel) then
		DrawModel = ClientsideModel(self.WeaponModel, RENDER_GROUP_OPAQUE_ENTITY)
		DrawModel:SetNoDraw(true)
	else
		DrawModel:SetModel(self.WeaponModel)

		local vec = Vector(55, 55, 60)
		local ang = Vector(-48, -48, -48):Angle()

		cam.Start3D(vec, ang, 20, x, y + 35, wide, tall, 5, 4096)
		cam.IgnoreZ(true)
		render.SuppressEngineLighting(true)

		render.SetLightingOrigin(self:GetPos())
		render.ResetModelLighting(50 / 255, 50 / 255, 50 / 255)
		render.SetColorModulation(1, 1, 1)
		render.SetBlend(255)

		render.SetModelLighting(4, 1, 1, 1)

		DrawModel:SetRenderAngles(Angle(0, RealTime() * 30 % 360, 0))
		DrawModel:DrawModel()
		DrawModel:SetRenderAngles()

		render.SetColorModulation(1, 1, 1)
		render.SetBlend(1)
		render.SuppressEngineLighting(false)
		cam.IgnoreZ(false)
		cam.End3D()
	end

	self:PrintWeaponInfo(x + wide + 20, y + tall * 0.95, alpha)
end

//AutoHooks
SWEP["AutoHook_RS_RAGDOLLCONTROL(PostBodyAnimation)"] = function(self,comrag,eyeangs,footbase,additiveeyeangs)
	local ply = self.Owner
	if(!IsValid(ply) or !IsValid(ply:GetActiveWeapon()))then return nil end
	local rag = ply.RS_Ragdoll
	if(comrag == rag and ply:GetActiveWeapon():GetClass()==self:GetClass())then --We want to animate only after our ragdoll body anim not any other
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_stunstick(idle)",1)
		self:AttackThink()	--Everything better postbodyanims
		
		local atkdir = nil
		if(self:IsAttackingAnim("weapon_stunstick(stab)"))then
			atkdir = (atkdir or 0) + 40
		end
		
		if(atkdir)then
			ARG_Tilt = atkdir	--Needed animation argument
			RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"arg-weapon_stunstick(corrective_atkdir)",1)
		end
	end
end
local bottleStatus = {}
hook.Add("PlayerDeath", "CheckDeath", function(ply)
	bottleStatus[ply:SteamID()] = nil  
end)
SWEP["AutoHook_RS_PHYSCONTROL(PhysicsCollide)"] = function(self,ent,data)
	local ply = self.Owner
	local steamID = ply:SteamID()
	local wep = self.WeaponEnt
	local rag = ply.RS_Ragdoll
	local b_handR = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
	-- or (ent == rag and data.PhysObject==b_handR)
	if(((ent==self.WeaponEnt and data.HitEntity!=rag) ))then	--Making sure we can't harm ourselves(We can't possibly actually> Why? Because Garry's)
		if((self:IsAttackingAny()) and !self.DealtDamage)then
			speed = data.HitSpeed:Length()
			if(speed)then
				local frac = math.min(speed/self.TerminalSpeed,1)
				--[[
				if(ent == rag and data.PhysObject==b_handR) then
					local frac = math.min(speed/self.TerminalSpeed,1)
					data.HitEntity:TakeDamage(math.Round(self.DamageFist*frac))
					rag:EmitSound("ambient/voices/citizen_punches2.wav",math.max(frac*80,50))
				else
				]]
					--data.HitEntity:TakeDamage(math.Round(self.Damage*frac))
					
					local dmg = DamageInfo()
					dmg:SetDamage(math.Round(self.Damage*frac))
					dmg:SetDamageType(DMG_CLUB)
					dmg:SetDamagePosition(data.HitPos)
					dmg:SetInflictor(ent)
					dmg:SetAttacker(self.Owner)
					---data.HitEntity:TakeDamageInfo(dmg)
					RS_RAGDOLLCONTROL:ApplyDamage(data.HitEntity,dmg,data.HitObject)
					if bottleStatus[steamID] == nil or not bottleStatus[steamID] then
						timer.Simple(0.01, function()
							bottleStatus[steamID] = true
						end)
						wep:SetModel("models/props_junk/garbage_glassbottle003a_chunk01.mdl")
					end
					if bottleStatus[steamID] then
					
						else
						rag:EmitSound("physics/glass/glass_bottle_break1.wav",math.max(frac*80,50))
					end
					if RS_RAGDOLLCONTROL_WEAPONS:IsTargetSoft(data.HitEntity) and bottleStatus[steamID] then
						rag:EmitSound("weapons/knife/knife_hit1.wav",math.max(frac*80,50))
						local effectdata = EffectData()
						effectdata:SetOrigin( data.HitPos )
						util.Effect( "BloodImpact", effectdata )
					end 
					if bottleStatus[steamID] then
					
					else 
						
						local shard1 = ents.Create("prop_physics")
						shard1:SetModel("models/props_junk/garbage_glassbottle003a_chunk02.mdl")
						shard1:SetPos(data.HitPos)
						shard1:Spawn()
						
						local shard2 = ents.Create("prop_physics")
						shard2:SetModel("models/props_junk/garbage_glassbottle003a_chunk03.mdl")
						shard2:SetPos(data.HitPos)
						shard2:Spawn()
					end 
				--end
				self.DealtDamage = true
			end
			--weapons/knife/knife_hit1.wav
			-- -
			--weapons/knife/knife_hit4.wav
			self.DealtDamage = true
		end
	end
end
//AutoHooks

SWEP.StopAttacks = function(self)
	self.AttackingTable = {}
end

SWEP.Deploy = function(self)
	self:CreateWeaponEnt()
end

SWEP.Holster = function(self,swtichto)
	self:StopAttacks()
	self:RemoveWeaponEnt()
	return true
end

SWEP.OnRemove = function(self)
	self:StopAttacks()
	self:RemoveWeaponEnt()
end
local function WapEntTackDamage(ent, dmginfo)
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:IsPlayer() then
			if IsValid(ply:GetActiveWeapon()) and ent == ply:GetActiveWeapon().WeaponEnt and ply:GetActiveWeapon():GetClass() == "gweapon_bottle" then
				dmginfo:SetDamage(0)
			end
		end
	end
end
hook.Add("EntityTakeDamage", "WapEntTackDamage", WapEntTackDamage)
table.Merge(SWEP,{
	RemoveWeaponEnt = function(self)
		if(CLIENT)then return end
		local wep = self.WeaponEnt
		if(IsValid(wep))then
			wep:Remove()
		end
	end,
	
	CreateWeaponEnt = function(self)
		if(CLIENT)then return end
		if(IsValid(self.WeaponEnt))then return end
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		if(!IsValid(rag))then return end
		
		local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
		local handangs = b_hand:GetAngles()
		handangs:RotateAroundAxis(handangs:Forward(),0)
		handangs:RotateAroundAxis(handangs:Right(),0)
		
		self.WeaponEnt = ents.Create("prop_physics_multiplayer")
		local wep = self.WeaponEnt
		if bottleStatus[ply:SteamID()] then 
			wep:SetModel("models/props_junk/garbage_glassbottle003a_chunk01.mdl")
		else
			wep:SetModel(self.WeaponModel)
		end
		wep:SetPos(b_hand:GetPos()+b_hand:GetAngles():Forward()*4.5+b_hand:GetAngles():Right()*1.5+b_hand:GetAngles():Up()*-6)
		wep:SetAngles(handangs)
		RS_PHYSCONTROL:AddPhysCollideCallBack(wep)
		wep:Spawn()
		wep:Activate()
		
		wep:GetPhysicsObject():SetMass(1)
		wep:GetPhysicsObject():SetDragCoefficient(0)
		
		--constraint.NoCollide(wep,rag,0,rag._PhysToBonesNum[b_hand])
		constraint.Weld(wep,rag,0,rag._PhysToBonesNum[b_hand],0,true,false)
	end,
	
	Think = function(self)
		if(SERVER)then	--Only execute on server
			local ply = self.Owner
			local rag = ply.RS_Ragdoll
			
			if(self.NextAttack and self.NextAttack<=CurTime())then
				self.NextAttack = nil
			end
			
			local atkang,mw = RS_RAGDOLLCONTROL:GetAttackAngle(ply)
			if(mw>0)then
				if(!self.NextAttack)then
					self:Attack("weapon_stunstick(stab)")
				end
			end
			
			if(RS_RAGDOLLCONTROL:GetKeyDown(ply,IN_ATTACK))then
				if(!self.NextAttack)then
					local endtime = nil
					if(RS_RAGDOLLCONTROL:IsAttackAngleIn(ply,-90,90))then
						endtime = self:Attack("weapon_stunstick(slash-right)")
					else
						endtime = self:Attack("weapon_stunstick(slash-left)")
						--self:Attack("weapon_knife(stab)")
					end
					endtime = endtime + 1
					RS_RAGDOLLCONTROL:SendAttackAngle(ply,endtime-CurTime())
				end
			end
		end
	end,
	
	AttackThink = function(self)
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		
		self.AttackingTable = self.AttackingTable or {}
		
		for id,info in pairs(self.AttackingTable)do
			self:AttackThink_Item(info)
			if(info.EndTime<=CurTime())then
				self.AttackingTable[id] = nil
				self.DealtDamage = nil
			elseif(info.AnimEndTime>CurTime())then
				RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,info.Anim,info.Rate)
				if(info.DamageStartTime and info.DamageStartTime<=CurTime())then
					info.DamageStartTime = nil
				end
			end
		end
	end,

	AttackThink_Item = function(self,atk)

	end,

	IsAttacking = function(self,atkid)
		self.AttackingTable = self.AttackingTable or {}
		if(self.AttackingTable[atkid])then
			return !self.AttackingTable[atkid].DamageStartTime
		end
	end,

	IsAttackingAnim = function(self,atkid)
		self.AttackingTable = self.AttackingTable or {}
		return (self.AttackingTable[atkid] and self.AttackingTable[atkid].AnimEndTime>CurTime())
	end,

	IsAttackingAny = function(self)
		self.AttackingTable = self.AttackingTable or {}
		for mode,atk in pairs(self.AttackingTable)do
			return !atk.DamageStartTime
		end
	end,

	AttackDamageStarts = {
		["weapon_stunstick(slash-right)"]=0.15,
		["weapon_stunstick(slash-left)"]=0.15,
	},

	Attack = function(self,mode)
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		
		self.AttackingTable = self.AttackingTable or {}
		self.AttackingTable[mode] = {}
		local atk = self.AttackingTable[mode]
		atk.Anim = mode
		atk.Rate = 1
		atk.AnimEndTime = CurTime()+RS_RAGDOLLCONTROL_ANIMATION:GetAnimTime(rag,mode)
		atk.EndTime = CurTime()+RS_RAGDOLLCONTROL_ANIMATION:GetAnimTime(rag,mode)+self.PostAnimDamageTime
		
		if(self.AttackDamageStarts[mode])then
			atk.DamageStartTime = CurTime()+self.AttackDamageStarts[mode]
		end
		
		if(mode=="weapon_stunstick(stab)")then
			self.NextAttack = atk.EndTime+self.AttackCDStab
		else
			self.NextAttack = atk.EndTime+self.AttackCD
		end
		
		self.DealtDamage = nil
		
		return atk.AnimEndTime
	end,
})