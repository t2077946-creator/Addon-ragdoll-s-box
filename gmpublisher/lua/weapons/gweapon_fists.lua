AddCSLuaFile()
SWEP.Base = "rs_weapon_base"
SWEP.PrintName = "Fists"
SWEP.Instructions = "Bare fists"

SWEP.Slot = 0
SWEP.SlotPos = 2


SWEP.r_hand = {
	Holding = false,
	NeedDrop = false,
	NeedHold = false,
	Key = IN_ATTACK2,
}
SWEP.l_hand = {
	Holding = false,
	NeedDrop = false,
	NeedHold = false,
	Key = IN_ATTACK,
}

SWEP.CurrentHand = nil

SWEP.Initialize = function(self)
	self:AutoHooksCreate()

	self.Time = 0
	self.Range = 150
end


SWEP.Damage = 8
SWEP.TerminalSpeed = 200
--TerminalSpeedStab = 200,
SWEP.AttackCD = 0.1

SWEP.PostAnimDamageTime = 0.1

SWEP.Time = 0
SWEP.Range = 150


--AutoHook Table
--METHOD: Will add hooks to weapons copies and call similar function (WITH PREFIX "AutoHook_") in that copy then time comes
SWEP.AutoHooks = {
	"RS_RAGDOLLCONTROL(PostBodyAnimation)",	--Will add this hook and run self.AutoHook_RS_RAGDOLLCONTROL(PostBodyAnimation) then needed
	"RS_PHYSCONTROL(PhysicsCollide)",
}

function SWEP:AdditiveSetupDataTables()
	self:NetworkVar( "Entity", 1, "HoldingEnt" )
end

function SWEP:DrawWeaponSelection(x, y, wide, tall, alpha)
	if !IsValid(DrawModel) then
		DrawModel = ClientsideModel("models/maxofs2d/companion_doll.mdl", RENDER_GROUP_OPAQUE_ENTITY)
		DrawModel:SetNoDraw(true)
	else
		DrawModel:SetModel("models/maxofs2d/companion_doll.mdl")

		local vec = Vector(55, 55, 70)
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

local fightStatus = {}

hook.Add("KeyPress", "ToggleFight", function(ply, key)
    if IsValid(ply) and ply:IsPlayer() then
        if key == IN_RELOAD and IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "gweapon_fists" then
            local steamID = ply:SteamID()
            if fightStatus[steamID] == nil or not fightStatus[steamID] then
                fightStatus[steamID] = true
            else
                fightStatus[steamID] = false
            end
		end
    end
end)

local runStatus = {}

hook.Add("Think", "ToggleRun", function()
    for _, ply in ipairs(player.GetAll()) do
        if IsValid(ply) and ply:IsPlayer() then
            if ply:KeyDown(IN_SPEED) and (ply:KeyDown(IN_FORWARD) or ply:KeyDown(IN_BACK) or ply:KeyDown(IN_MOVELEFT) or ply:KeyDown(IN_MOVERIGHT)) and (not ply:KeyDown(IN_ATTACK) and not ply:KeyDown(IN_ATTACK2)) and IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "gweapon_fists" then
                local steamID = ply:SteamID()
                if runStatus[steamID] == nil or not runStatus[steamID] then
                    runStatus[steamID] = true
                else
                    runStatus[steamID] = false
                end
				else
				local steamID = ply:SteamID()
				runStatus[steamID] = false
            end
        end
    end
end)


local function FindClosestEntity(pos, filter, allowWorld, directionBias)
    local radius = 5

    -- TODO Adjustable radius
    local trace = {
        start = pos + directionBias * radius / 2,
        endpos = pos + directionBias * radius / 2,
        mins = Vector(-radius / 2, -radius / 2, -radius / 2),
        maxs = Vector(radius / 2, radius / 2, radius / 2),
        filter = filter,
        ignoreworld = not allowWorld
    }

    local res = util.TraceHull(trace)
    if not res or not res.Hit or not res.Entity then return end -- Couldn't find anything

    return res.Entity, res.PhysicsBone, res.Entity:GetPhysicsObjectNum(res.PhysicsBone)
end

//AutoHooks
SWEP["AutoHook_RS_RAGDOLLCONTROL(PostBodyAnimation)"] = function(self,comrag,eyeangs,footbase,additiveeyeangs)
	local ply = self.Owner
	if(!IsValid(ply) or !IsValid(ply:GetActiveWeapon()))then return nil end
	local rag = ply.RS_Ragdoll
	if(comrag == rag and ply:GetActiveWeapon():GetClass()==self:GetClass())then 
		local atkdir = nil
		if(self.Attacking1)then
			atkdir = (atkdir or 0) - 40
		end
		if(self.Attacking2)then
			atkdir = (atkdir or 0) + 40
		end
		
		if(atkdir)then
			local b_spine4 = rag.PhysBones["ValveBiped.Bip01_Spine4"]
			local b_spine4ang = b_spine4:GetAngles()

			--Spine 4
			local cureyeangs = Angle(eyeangs)
			cureyeangs[1] = math.Clamp(cureyeangs[1]-10,-40,40)
			cureyeangs:RotateAroundAxis(cureyeangs:Forward(),-90)
			cureyeangs:RotateAroundAxis(cureyeangs:Up(),-90)
			cureyeangs:RotateAroundAxis(b_spine4ang:Forward(),atkdir)
			RS_RAGDOLLCONTROL:ControllPhysBone(b_spine4,nil,cureyeangs)
		end
		
	end
end

SWEP.r_hand.Holding = false
SWEP.l_hand.Holding = false
SWEP.r_hand.NeedHold = false
SWEP.l_hand.NeedHold = false

function SWEP:DropHoldingItem(hand)
    if CLIENT then return end

    if self[hand] == nil then return end
    if not self[hand].Hold or not IsValid(self[hand].Hold.Weld) then 
        return 
    end
    self[hand].NeedHold = false
    self[hand].NeedDrop = false
    self[hand].Hold.Weld:Remove()
    self[hand].Hold = nil
    self[hand].Holding = false
end

function SWEP:StartHoldItem(hand)
    if CLIENT then return end
    local ply = self.Owner
    local rag = ply.RS_Ragdoll

    if self[hand].Holding then
        return false  
    end
    local bone = self[hand].Bone
	if IsValid(bone) then
    local pos = bone:GetPos()
    local prop, physObjId, physObj = FindClosestEntity(pos, rag, true, bone:GetVelocity():GetNormalized())

    if IsValid(prop) and not prop:IsWorld() then
        local weld = constraint.Weld(rag, prop, rag._PhysToBonesNum[bone], physObjId, 0, false, false)
        if not weld then return false end

        self[hand].Hold = {
            Weld = weld,
            Entity = prop,
            EntityPhysObjId = physObjId,
            Hand = hand,
        }

        self[hand].Holding = true
        self[hand].NeedHold = false

        return true
    end
    return false
	end 
end


function SWEP:AttachHands( hand, key )
	local ply = self.Owner
	local rag = ply.RS_Ragdoll

	self[hand].NeedHold = true
	self[hand].Key = key
	self.bInHold = true
	self.CurrentHand = hand
end

function SWEP:AttachedTick()
	local hand = self.CurrentHand
	local hand_key = self[hand].Key
	local ply = self.Owner
	if hand_key == nil then return end
	if !ply:Alive() then return end
	if not RS_RAGDOLLCONTROL:GetKeyDown(ply,hand_key) then 
		timer.Simple(0.3, function()
			self[hand].NeedDrop = true
			self.bInHold = false
		end)
	end
end

SWEP["AutoHook_RS_PHYSCONTROL(PhysicsCollide)"] = function(self,ent,data)
	local ply = self.Owner
	local rag = ply.RS_Ragdoll
	if(rag==ent)then
		if((self.AttackingDamage1 or self.AttackingDamage2) and !self.DealtDamage)then
			local b_handL = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
			local b_handR = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
			
			local speed = nil
			if(data.PhysObject == b_handL)then
				speed = data.HitSpeed:Length()
			elseif(data.PhysObject == b_handR)then
				speed = data.HitSpeed:Length()
			end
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
				print(data.HitEntity)
				
				rag:EmitSound("ambient/voices/citizen_punches2.wav",math.max(frac*80,50))
				self.DealtDamage = true
			end
		else
			local inRight = RS_RAGDOLLCONTROL:GetKeyDown(ply,IN_ATTACK2) // ПЕРЕПИСАТЬ ТАК ЧТОБЫ ЭТА ХУЙНЯ ПРОСТО ЮЗАЛА ОДНУ ФУНКЦИЮ С ОПРЕДЕЛЁННОЙ РУКОЙ В АРГУМЕНТАХ
			local inLeft = RS_RAGDOLLCONTROL:GetKeyDown(ply,IN_ATTACK)
			self.r_hand.Bone = self.Owner.RS_Ragdoll.PhysBones["ValveBiped.Bip01_R_Hand"]
			self.l_hand.Bone = self.Owner.RS_Ragdoll.PhysBones["ValveBiped.Bip01_L_Hand"]

			if inRight then
				self:AttachHands("r_hand",IN_ATTACK2)
			end
			if inLeft then
				self:AttachHands("l_hand",IN_ATTACK)
			end

			local b_handL = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
			local b_handR = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
		end
	end
end
//AutoHooks

SWEP.Deploy = function(self)
    self:DropHoldingItem("r_hand")
    self:DropHoldingItem("l_hand")
end

SWEP.Holster = function(self,swtichto)
	self:StopAttacks()
    self:DropHoldingItem("r_hand")
    self:DropHoldingItem("l_hand")
	return true
end

SWEP.OnRemove = function(self)
	self:StopAttacks()
end

SWEP.StopAttacks = function(self)
	self.Attacking1 = nil
	self.AttackingDamage1 = nil
	self.Attacking2 = nil
	self.AttackingDamage2 = nil
	self.DealtDamage = nil
end



SWEP.Think = function(self)   
    if SERVER then
        local ply = self.Owner
        local rag = ply.RS_Ragdoll

        if fightStatus[ply:SteamID()] then 
            RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag, "weapon_fists(idle)", 1)

            if self.Attacking1 then
                RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag, "weapon_fists(punch_left)", 1)
            end
            if self.Attacking1 and self.Attacking1 <= CurTime() then
                self.Attacking1 = nil
                self.NextAttack = CurTime() + self.AttackCD
            end
            if self.Attacking2 then
                RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag, "weapon_fists(punch_right)", 1)
            end
            if self.Attacking2 and self.Attacking2 <= CurTime() then
                self.Attacking2 = nil
                self.NextAttack = CurTime() + self.AttackCD
            end

            if self.NextAttack and self.NextAttack <= CurTime() then
                self.NextAttack = nil
            end

            if RS_RAGDOLLCONTROL:GetKeyDown(ply, IN_ATTACK) and not self.Attacking1 and not self.NextAttack then
                self:Attack(1)
            end
            if RS_RAGDOLLCONTROL:GetKeyDown(ply, IN_ATTACK2) and not self.Attacking2 and not self.NextAttack then
                self:Attack(2)
            end
        else
			local ply = self.Owner
			local rag = ply.RS_Ragdoll
			
			if(self.Attacking1)then
				RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_fists(hand_left)",1)
			end
			if(self.Attacking1 and self.Attacking1<=CurTime())then
				self.Attacking1 = nil
				self.NextAttack = CurTime()+self.AttackCD
			end
			if(self.AttackingDamage1 and self.AttackingDamage1<=CurTime())then
				self.AttackingDamage1 = nil
				self.DealtDamage = nil
			end
			
			if(self.Attacking2)then
				RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_fists(hand_right)",1)
			end
			if(self.Attacking2 and self.Attacking2<=CurTime())then
				self.Attacking2 = nil
				self.NextAttack = CurTime()+self.AttackCD
			end
			if(self.AttackingDamage2 and self.AttackingDamage2<=CurTime())then
				self.AttackingDamage2 = nil
				self.DealtDamage = nil
			end
			
			if(self.NextAttack and self.NextAttack<=CurTime())then
				self.NextAttack = nil
			end
			
			if(RS_RAGDOLLCONTROL:GetKeyDown(ply,IN_ATTACK) and !self.Attacking1 )then
				self:Attack(1)
			end
			if(RS_RAGDOLLCONTROL:GetKeyDown(ply,IN_ATTACK2) and !self.Attacking2 )then
				self:Attack(2)
			end
			if runStatus[ply:SteamID()] then
				RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_fists(run_hands)",1)
			end
		end

		if self.r_hand.NeedHold then 
            self:StartHoldItem("r_hand")
        end
        if self.l_hand.NeedHold then 
            self:StartHoldItem("l_hand")
        end
		if not ply:KeyDown(IN_USE) then
            self:DropHoldingItem("r_hand")
            self:DropHoldingItem("l_hand")
        end
		if self.bInHold or self.r_hand.Holding or self.l_hand.Holding then
			self:AttachedTick()
		end
	end
end

SWEP.Attack = function(self, mode)
    local ply = self.Owner
    local rag = ply.RS_Ragdoll

    local eyevec = ply:GetAimVector()

    local steamID = ply:SteamID() 

    if fightStatus[steamID] then
        if mode == 1 then
            self.Attacking1 = CurTime() + RS_RAGDOLLCONTROL_ANIMATION:GetAnimTime(rag, "weapon_fists(punch_left)")
            self.AttackingDamage1 = self.Attacking1 + self.PostAnimDamageTime
        else
            self.Attacking2 = CurTime() + RS_RAGDOLLCONTROL_ANIMATION:GetAnimTime(rag, "weapon_fists(punch_right)")
            self.AttackingDamage2 = self.Attacking2 + self.PostAnimDamageTime
        end
        self.DealtDamage = nil
		else 
		if mode == 1 then
            self.Attacking1 = CurTime() + RS_RAGDOLLCONTROL_ANIMATION:GetAnimTime(rag, "weapon_fists(hand_left)")
        else
            self.Attacking2 = CurTime() + RS_RAGDOLLCONTROL_ANIMATION:GetAnimTime(rag, "weapon_fists(hand_right)")
        end
        self.DealtDamage = nil
    end
end
--RS_RAGDOLLCONTROL_ANIMATION:AnimateRag(rag,"weapon_fists(run_hands)",1)

--}
--RS_RAGDOLLCONTROL_WEAPONS:ReloadAllWeaponScripts(self.Class)
