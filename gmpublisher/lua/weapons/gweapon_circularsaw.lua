AddCSLuaFile()
SWEP.Base = "rs_weapon_base"
SWEP.PrintName = "CircularSaw"
SWEP.Instructions = "circularsaw"

SWEP.Slot = 0
SWEP.SlotPos = 2

SWEP.Initialize = function(self)
	self:AutoHooksCreate()
end

SWEP.WeaponModel = "models/props/cs_militia/circularsaw01.mdl"

SWEP.Category = "Melee"

SWEP.Damage = 15

SWEP.ShootDamage = 5
SWEP.ShootForce = 4

SWEP.TerminalSpeed = 110
SWEP.AttackCD = 0.3
SWEP.AttackCDStab = 0.4

SWEP.ShootCD = 60/730--0.10

SWEP.PostAnimDamageTime = 0.1

SWEP.Primary.ClipSize		= 0		-- Size of a clip
SWEP.Primary.DefaultClip	= 0			-- Default number of bullets in a clip
SWEP.Primary.Automatic		= true		-- Automatic/Semi Auto
SWEP.Primary.Ammo			= "none"

--AutoHook Table
--METHOD: Will add hooks to weapons copies and call similar function (WITH PREFIX "AutoHook_") in that copy then time comes
SWEP.AutoHooks = {
	"RS_RAGDOLLCONTROL(PostBodyAnimation)",	--Will add this hook and run self.AutoHook_RS_RAGDOLLCONTROL(PostBodyAnimation) then needed
	"RS_PHYSCONTROL(PhysicsCollide)",
	"RS_CalcWeaponViewOffsetAngles",
}



SWEP["AutoHook_RS_CalcWeaponViewOffsetAngles"] = function(self,pos,angles,fov)
	if(!IsValid(self))then return nil end
	
	local ply = self.Owner
	--print(self.Reloading)
	if(IsValid(ply) and IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass()==self:GetClass())then
		if(ply:KeyDown(IN_ATTACK2) and !self.Reloading and ply:KeyDown(IN_SPEED))then
			
		end
	end
end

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
		
		if(ply:KeyDown(IN_ATTACK2) and !RS_RAGDOLLCONTROL_ANIMATION:IsAnimating(rag,"weapon_m4a1(reload)") and !self.Reloading)then
			ARG_Ent = self.WeaponEnt
			local sawSound = CreateSound(ARG_Ent, "sawattack.mp3")
			local sawholdSound = CreateSound(ARG_Ent, "sawhold.mp3")
			ARG_Ent = ARG_Ent:GetPhysicsObject()
			RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"arg_weapon_m4a1(aim)",1)
			RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_m4a1(aim-hands)",1)
			--ARG_Tilt = 50
			--RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"arg-weapon_knife(corrective_atkdir)",1)
			--self:Animate(1)
			--print(CurTime())
		
			
			if ply:KeyDown(IN_ATTACK) then
                sawSound:Play()
                timer.Simple(SoundDuration("sawattack.mp3"), function()
                    if IsValid(sawSound) then
                        sawSound:Stop()
                    end
                end)
				else
				sawholdSound:Play()
				timer.Simple(SoundDuration("sawhold.mp3"), function()
					if IsValid(sawholdSound) then
						sawholdSound:Stop()
					end
				end)
            end
		else
			if(!RS_RAGDOLLCONTROL_ANIMATION:IsAnimating(rag,"weapon_m4a1(reload)"))then
				RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_ak(idle)",1)
			end
		end
		if(IsChanged(ply:KeyDown(IN_ATTACK2),"KeyDown_IN_ATTACK2",self) and !ply:KeyDown(IN_ATTACK2))then
			if(!self.Reloading)then
				self:SetConstraintState("normal")
			end
		end
		
		if(self.NextShoot and self.NextShoot<=CurTime())then
			self.NextShoot = nil
		end
		
		if(!self.Reloading)then
			if(ply:KeyDown(IN_ATTACK))then
				if(ply:KeyDown(IN_ATTACK2) and !self.NextShoot)then
					self.NextShoot = CurTime() + self.ShootCD
					self:TryShoot()
				elseif(!ply:KeyDown(IN_ATTACK2) and !self.NextAttack and RS_RAGDOLLCONTROL:GetKeyDown(ply,IN_ATTACK))then
					self:Animate("weapon_ak(stab)")
				end
			end
		end

		self:AnimThink()	--Everything better postbodyanims
	end
end

SWEP["AutoHook_RS_PHYSCONTROL(PhysicsCollide)"] = function(self,ent,data)
	local ply = self.Owner
	local rag = ply.RS_Ragdoll
	local b_handR = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
	-- or (ent == rag and data.PhysObject==b_handR)
	if( ((ent==self.WeaponEnt and data.HitEntity!=rag) or (ent == rag and data.PhysObject==b_handR) ) and RS_RAGDOLLCONTROL_WEAPONS:IsTargetSoft(data.HitEntity))then	--Making sure we can't harm ourselves(We can't possibly actually> Why? Because Garry's)
		if((self:IsAttackingAny()) and !self.DealtDamage)then
			speed = data.HitSpeed:Length()
			if(speed)then
				local frac = math.min(speed/self.TerminalSpeed,1)
				--data.HitEntity:TakeDamage(math.Round(self.Damage*frac))
				
				local dmg = DamageInfo()
				dmg:SetDamage(math.Round(self.Damage*frac))
				dmg:SetDamageType(DMG_CLUB)
				dmg:SetDamagePosition(data.HitPos)
				dmg:SetInflictor(ent)
				dmg:SetAttacker(self.Owner)
				---data.HitEntity:TakeDamageInfo(dmg)
				RS_RAGDOLLCONTROL:ApplyDamage(data.HitEntity,dmg,data.HitObject)
				
				rag:EmitSound("physics/body/body_medium_impact_hard1.wav",math.max(frac*80,50))
				self.DealtDamage = true
			end
			self.DealtDamage = true
		end
	end
end
//AutoHooks

SWEP.WeaponConstraintStates = {
	["normal"] = function(self)
		self:CreateWeaponEnt()
		
		self:UnWeldWeaponEnt()
		self:PositionWeaponEnt()
		self:WeldWeaponEnt()
		
		self:UnWeldWeaponLHandEnt()
		self:PositionHand()
		self:WeldWeaponLHandEnt()
	end,
	["reload"] = function(self)
		self:CreateWeaponEnt()
	
		self:UnWeldWeaponEnt()
		self:PositionWeaponEnt()
		self:WeldWeaponEnt()
	end,
	["aim"] = function(self)
		self:UnWeldWeaponEnt()
		self:UnWeldWeaponLHandEnt()
	end,
}

table.Merge(SWEP,{
	GetLeftHandPos = function(self)
		return self.WeaponEnt:GetPos()+self.WeaponEnt:GetAngles():Right()*-8+self.WeaponEnt:GetAngles():Up()*-2.5+self.WeaponEnt:GetAngles():Forward()*-3
	end,

	GetLeftHandAng = function(self)
		local angs = self.WeaponEnt:GetAngles()
		angs:RotateAroundAxis(angs:Forward(),-90)
		--angs:RotateAroundAxis(angs:Up(),-90)
		return angs
	end,
	
	PositionHand = function(self,up)
		if(CLIENT)then return end
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		up = up or 0
		local b_handL = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
		b_handL:SetPos(self:GetLeftHandPos()+self.WeaponEnt:GetAngles():Right()*up)
		b_handL:SetAngles(self:GetLeftHandAng())
	end,
	
	RemoveWeaponEnt = function(self)
		if(CLIENT)then return end
		local wep = self.WeaponEnt
		if(IsValid(wep))then
			wep:Remove()
		end
	end,
	
	PositionWeaponEnt = function(self)
		if(CLIENT)then return end
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		local wep = self.WeaponEnt
		local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
		local handangs = b_hand:GetAngles()
		local handangs = b_hand:GetAngles()
		handangs:RotateAroundAxis(handangs:Forward(),180)
		handangs:RotateAroundAxis(handangs:Right(),90)
		--handangs:RotateAroundAxis(handangs:Up(),180)
		wep:SetPos(b_hand:GetPos()+b_hand:GetAngles():Forward()*15+b_hand:GetAngles():Right()*1.5+b_hand:GetAngles():Up()*-7)
		wep:SetAngles(handangs)
	end,
	
	WeldWeaponLHandEnt = function(self)
		if(CLIENT)then return end
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		local wep = self.WeaponEnt
		local b_handL = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
		local locvec = self:GetLeftHandPos()
		locvec = locvec + b_handL:GetAngles():Forward()*4 + b_handL:GetAngles():Up()*-1 + b_handL:GetAngles():Right()*1
		--locvec = b_handL:WorldToLocal(locvec)
		self.WeaponLHANDWeld = constraint.Ballsocket(wep,rag,0,rag._PhysToBonesNum[b_handL],b_handL:WorldToLocal(locvec),0,0)--constraint.Weld(wep,rag,0,rag._PhysToBonesNum[b_handL],0,false,false)
	end,

	UnWeldWeaponLHandEnt = function(self)
		if(CLIENT)then return end
		local wep = self.WeaponEnt
		if(IsValid(self.WeaponLHANDWeld))then
			self.WeaponLHANDWeld:Remove()
		end
	end,

	UnWeldWeaponEnt = function(self)
		if(CLIENT)then return end
		local wep = self.WeaponEnt
		constraint.RemoveConstraints(wep,"Weld")
		--constraint.RemoveConstraints(wep,"Weld")
	end,
	
	WeldWeaponEnt = function(self)
		if(CLIENT)then return end
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		local wep = self.WeaponEnt
		local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
		constraint.Weld(wep,rag,0,rag._PhysToBonesNum[b_hand],0,false,false)
	end,
	
	CreateWeaponEnt = function(self)
		--if(1)then return end
		if(CLIENT)then return end
		if(IsValid(self.WeaponEnt))then self.WeaponEnt:Remove() end
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		if(!IsValid(rag))then return end
		
		local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
		local b_handL = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
		
		self.WeaponEnt = ents.Create("prop_physics_multiplayer")
		local wep = self.WeaponEnt
		wep.RS_PreventUse = true
		self:SetWeaponEnt(wep)
		
		--wep:SetModel("models/weapons/w_rif_famas.mdl")
		wep:SetModel(self.WeaponModel)
		--self:PositionWeaponEnt(wep)
		RS_PHYSCONTROL:AddPhysCollideCallBack(wep)
		wep:Spawn()
		wep:Activate()
		
		wep:GetPhysicsObject():SetMass(1)
		wep:GetPhysicsObject():SetDragCoefficient(0)
		constraint.NoCollide(wep,rag,0,rag._PhysToBonesNum[b_hand])
		constraint.NoCollide(wep,rag,0,rag._PhysToBonesNum[b_handL])
		--[[
		self:WeldWeaponEnt()
		
		self:PositionHand(0)
		self:WeldWeaponLHandEnt()
		]]
	end,
	
	StopAttacks = function(self)
		self.AttackingTable = {}
	end,
	StopOneTimeAnims = function(self)
		local ply = self:GetOwner()
		if(SERVER and IsValid(ply) and IsValid(ply.RS_Ragdoll))then
			RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(ply.RS_Ragdoll,"weapon_m4a1(reload)")
		end
	end,
	
	Deploy = function(self)
		self:CreateWeaponEnt()
		self:UnWeldWeaponEnt()
		self:PositionWeaponEnt()
		self:WeldWeaponEnt()
		
		self:UnWeldWeaponLHandEnt()
		self:PositionHand()
		self:WeldWeaponLHandEnt()
	end,
	
	Holster = function(self,swtichto)
		self:StopAttacks()
		self:RemoveWeaponEnt()
		self:StopReload()
		self:StopOneTimeAnims()
		return true
	end,
	
	OnRemove = function(self)
		self:StopAttacks()
		self:RemoveWeaponEnt()
		self:StopReload()
		self:StopOneTimeAnims()
	end,
	
	Think = function(self)
		if(SERVER)then	--Only execute on server
			local ply = self.Owner
			local rag = ply.RS_Ragdoll
			
			if(self.NextAttack and self.NextAttack<=CurTime())then
				self.NextAttack = nil
			end
			
			self:AddRecoilMul(engine.TickInterval()*self.RecoilAddPerSecond)
			--print(self:GetRecoilMul())
			--Nothing to see here, everything proccessed post body animation
			
		end
		self:ReloadThink()
	end,
	
	RecoilAddPerSecond = 2,
	MaxRecoil = 1.3,
	AddRecoilMul = function(self,amt)
		self.RecoilMul = math.Clamp((self.RecoilMul or 1)+amt,1,self.MaxRecoil)
	end,
	GetRecoilMul = function(self)
		self.RecoilMul = self.RecoilMul or 1
		return self.RecoilMul
	end,
	
	ShootEffects = function(self)
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		local angs = self.WeaponEnt:GetAngles()
		local phys = self.WeaponEnt:GetPhysicsObject()
		local recoilmul = 1.3*self:GetRecoilMul()
		phys:ApplyForceCenter(angs:Up()*1-angs:Forward()*40)
		phys:ApplyTorqueCenter(angs:Up()*math.Rand(-0.3,0.3)*4*recoilmul)
		phys:ApplyTorqueCenter(-angs:Right()*math.Rand(-0.5,-0.3)*7*recoilmul)
		
		self:Recoil(Angle(-recoilmul*math.Rand(0.3,0.5)/1.8,-recoilmul/1.5*math.Rand(-0.3,0.4),0),Angle(-recoilmul/1.8*math.Rand(0.3,0.5),-recoilmul/1.5*math.Rand(-0.1,0.2),0))
		
		self.WeaponEnt:EmitSound("weapons/m4a1/m4a1_unsil-1.wav",75,100,1,CHAN_WEAPON)
		
		--self:AddRecoilMul(-0.1)
		self:AddRecoilMul(-2*self.ShootCD)
	end,
	
	PostReload = function(self)
		self:SetConstraintState("normal")
	end,
	
	ReloadTime = 2.3,
	Reload = function(self)
		--if(SERVER)then
		local ply = self.Owner
		local rag = ply.RS_Ragdoll
		if(self:Clip1()<self:GetMaxClip1() and ply:GetAmmoCount( self:GetPrimaryAmmoType() )>0 and !self.Reloading)then
			self.Reloading = CurTime()+self.ReloadTime
			--self:Animate("weapon_ak(reload)",true,true)
			if(SERVER)then
				RS_RAGDOLLCONTROL_ANIMATION:ResetAnimation(rag,"weapon_m4a1(reload)")
				self:SetConstraintState("reload")
				self.WeaponEnt:EmitSound("weapons/ar2/ar2_reload.wav",55,100,1,CHAN_AUTO)
			end
		end
		--end
	end,
	
	ReloadThink = function(self)
		if(self.Reloading and self.Reloading<=CurTime())then
			self:EndReload()
			self:StopReload()
		end
	end,
	
	EndReload = function(self)
		local ply = self.Owner
		local delta = math.min(ply:GetAmmoCount( self:GetPrimaryAmmoType() ),math.max(self:GetMaxClip1()-self:Clip1(),0))
		self:SetClip1(self:Clip1()+delta)
		ply:RemoveAmmo(delta,self:GetPrimaryAmmoType())
		self:PostReload()
	end,

	StopReload = function(self)
		self.Reloading = nil
	end,

	TryShoot = function(self)
	
		self:SetClip1(self:Clip1()-1)
		
		self:Shoot()
	end,
	
	Shoot = function(self)
		local damage = self.ShootDamage or 0
		local entities = ents.FindInSphere(self.WeaponEnt:GetPos(), 10)
		for _, ent in pairs(entities) do
			
			
			if IsValid(ent) and ent != self.WeaponEnt and (ent:IsNPC() or ent:GetClass() == "prop_ragdoll" or ent:GetClass() == "prop_physics") then
				if not (IsValid(self.Owner) and IsValid(self.Owner.RS_Ragdoll) and self.Owner.RS_Ragdoll == ent) then
					local dmgInfo = DamageInfo()
					dmgInfo:SetDamage(damage)
					dmgInfo:SetAttacker(self.Owner)
					dmgInfo:SetInflictor(self.WeaponEnt)
					dmgInfo:SetDamageType(DMG_BULLET)
					ent:TakeDamageInfo(dmgInfo)
					if ent:GetClass() == "prop_ragdoll" then
					local effectData = EffectData()
					effectData:SetStart(self.WeaponEnt:GetPos())
					effectData:SetOrigin(self.WeaponEnt:GetPos())
					effectData:SetScale(1)
					util.Effect("BloodImpact", effectData)
					end 
				end
			end
		end
		
	end,






})
--}
--RS_RAGDOLLCONTROL_WEAPONS:ReloadAllWeaponScripts(self.Class)
