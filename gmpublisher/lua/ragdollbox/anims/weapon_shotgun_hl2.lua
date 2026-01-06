RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"] = RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"] or {}
RS_RAGDOLLCONTROL_ANIMATION.AnimationSetsReportedTime["default"] = RS_RAGDOLLCONTROL_ANIMATION.AnimationSetsReportedTime["default"] or {}

local weapondist = 19
local weaponright = 4

--Aim
local mode = "arg_weapon_shotgun(aim)"
RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"][mode] = function(rag)
	
	local b_spine4 = rag.PhysBones["ValveBiped.Bip01_Head1"]
	local spinepos = b_spine4:GetPos()
	
	local ply = rag:GetOwner()

	local aimchange = RS_RAGDOLLCONTROL:GetAimAngleChange(ply)
	
	local ang = ply:EyeAngles()+aimchange*3
	
	local aim = spinepos+ang:Forward()*weapondist+ang:Up()*-7.0+ang:Right()*(1.0+weaponright)
	aim = aim + b_spine4:GetVelocity()*engine.TickInterval()*4.5
	
	ang = ang+aimchange*3
	
	local b_claviclel = rag.PhysBones["ValveBiped.Bip01_L_Clavicle"]
	local claviclelang = b_claviclel:GetAngles()
	
	local b_upperarml = rag.PhysBones["ValveBiped.Bip01_L_UpperArm"]
	local b_forearml = rag.PhysBones["ValveBiped.Bip01_L_Forearm"]
	local b_handl = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
	
	
	local b_clavicle = rag.PhysBones["ValveBiped.Bip01_R_Clavicle"]
	local clavicleang = b_clavicle:GetAngles()
	
	local b_upperarm = rag.PhysBones["ValveBiped.Bip01_R_UpperArm"]
	local b_forearm = rag.PhysBones["ValveBiped.Bip01_R_Forearm"]
	local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
	--_RS_RAGDOLLCONTROL_shadow_data.maxangular = 100100

	if(ARG_Ent)then
		local curangs = Angle(ang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),5)
		curangs:RotateAroundAxis(curangs:Right(),10)
		curangs:RotateAroundAxis(curangs:Up(),180)
		RS_RAGDOLLCONTROL:ControllPhysBone(ARG_Ent,aim,curangs)
	end
	--_RS_RAGDOLLCONTROL_shadow_data.maxangular = _RS_RAGDOLLCONTROL_default_shadow_data.maxangular
	
	ARG_Ent = nil
end

--Aim
local mode = "arg_weapon_shotgun(aim-hands)"
RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"][mode] = function(rag)
	local time = rag._RagAnimStart[mode]
	
	local b_spine4 = rag.PhysBones["ValveBiped.Bip01_Head1"]
	local spinepos = b_spine4:GetPos()
	
	local ply = rag:GetOwner()

	local aimchange = RS_RAGDOLLCONTROL:GetAimAngleChange(ply)
	
	local ang = ply:EyeAngles()+aimchange*3
	
	local aim = spinepos+ang:Forward()*(weapondist-13)+ang:Up()*-7.0+ang:Right()*(2.0+weaponright)
	aim = aim + b_spine4:GetVelocity()*engine.TickInterval()*4.5
	local aim2 = spinepos+ang:Forward()*(weapondist-2)+ang:Up()*-7.0+ang:Right()*(-1.0+weaponright)
	aim2 = aim2 + b_spine4:GetVelocity()*engine.TickInterval()*4.5
	
	ang = ang+aimchange*3
	
	local b_claviclel = rag.PhysBones["ValveBiped.Bip01_L_Clavicle"]
	local claviclelang = b_claviclel:GetAngles()
	
	local b_upperarml = rag.PhysBones["ValveBiped.Bip01_L_UpperArm"]
	local b_forearml = rag.PhysBones["ValveBiped.Bip01_L_Forearm"]
	local b_handl = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
	
	
	local b_clavicle = rag.PhysBones["ValveBiped.Bip01_R_Clavicle"]
	local clavicleang = b_clavicle:GetAngles()
	
	local b_upperarm = rag.PhysBones["ValveBiped.Bip01_R_UpperArm"]
	local b_forearm = rag.PhysBones["ValveBiped.Bip01_R_Forearm"]
	local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]

	if(time<0.5)then
		local passedtime = 0.0
		local waittime = 0.1
	
		--Right Hand
		local curangs = Angle(ang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(ply:EyeAngles():Forward(),180)
		curangs:RotateAroundAxis(ply:EyeAngles():Up(),0)
		curangs:RotateAroundAxis(ply:EyeAngles():Right(),0)
		--curangs = RS_RAGDOLLCONTROL_ANIMATION:Anim_ApproachAngle(b_hand:GetAngles(),curangs,80)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,aim,curangs)	--Using positioning here
		--b_hand:SetPos(aim)
		--b_hand:SetAngles(curangs)
		--b_hand:Sleep()
		
		--Left Hand
		local curangs = Angle(ang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(ply:EyeAngles():Forward(),0)
		curangs:RotateAroundAxis(ply:EyeAngles():Up(),0)
		curangs:RotateAroundAxis(ply:EyeAngles():Right(),0)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,aim2,curangs)	--Using positioning here
	else
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,mode)
	end
end

local mode = "arg_weapon_xm1014(aim-hands)"
RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"][mode] = function(rag)
	local time = rag._RagAnimStart[mode]
	
	local b_spine4 = rag.PhysBones["ValveBiped.Bip01_Head1"]
	local spinepos = b_spine4:GetPos()
	
	local ply = rag:GetOwner()

	local aimchange = RS_RAGDOLLCONTROL:GetAimAngleChange(ply)
	
	local ang = ply:EyeAngles()+aimchange*3
	
	local aim = spinepos+ang:Forward()*(weapondist-13)+ang:Up()*-7.0+ang:Right()*(2.0+weaponright)
	aim = aim + b_spine4:GetVelocity()*engine.TickInterval()*4.5
	local aim2 = spinepos+ang:Forward()*(weapondist-2)+ang:Up()*-3.0+ang:Right()*(-1.0+weaponright)
	aim2 = aim2 + b_spine4:GetVelocity()*engine.TickInterval()*4.5
	
	ang = ang+aimchange*3
	
	local b_claviclel = rag.PhysBones["ValveBiped.Bip01_L_Clavicle"]
	local claviclelang = b_claviclel:GetAngles()
	
	local b_upperarml = rag.PhysBones["ValveBiped.Bip01_L_UpperArm"]
	local b_forearml = rag.PhysBones["ValveBiped.Bip01_L_Forearm"]
	local b_handl = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
	
	
	local b_clavicle = rag.PhysBones["ValveBiped.Bip01_R_Clavicle"]
	local clavicleang = b_clavicle:GetAngles()
	
	local b_upperarm = rag.PhysBones["ValveBiped.Bip01_R_UpperArm"]
	local b_forearm = rag.PhysBones["ValveBiped.Bip01_R_Forearm"]
	local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]

	if(time<0.5)then
		local passedtime = 0.0
		local waittime = 0.1
	
		--Right Hand
		local curangs = Angle(ang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(ply:EyeAngles():Forward(),180)
		curangs:RotateAroundAxis(ply:EyeAngles():Up(),0)
		curangs:RotateAroundAxis(ply:EyeAngles():Right(),0)
		--curangs = RS_RAGDOLLCONTROL_ANIMATION:Anim_ApproachAngle(b_hand:GetAngles(),curangs,80)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,aim,curangs)	--Using positioning here
		--b_hand:SetPos(aim)
		--b_hand:SetAngles(curangs)
		--b_hand:Sleep()
		
		--Left Hand
		local curangs = Angle(ang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(ply:EyeAngles():Forward(),0)
		curangs:RotateAroundAxis(ply:EyeAngles():Up(),0)
		curangs:RotateAroundAxis(ply:EyeAngles():Right(),0)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,aim2,curangs)	--Using positioning here
	else
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,mode)
	end
end

local mode = "arg_weapon_shotgun(reload)"
RS_RAGDOLLCONTROL_ANIMATION.AnimationSetsReportedTime["default"][mode] = 2.0	 -- Optional, but very useful for attack anims
RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"][mode] = function(rag)
	local time = rag._RagAnimStart[mode]
	
	local b_claviclel = rag.PhysBones["ValveBiped.Bip01_L_Clavicle"]
	local claviclelang = b_claviclel:GetAngles()
	
	local b_upperarml = rag.PhysBones["ValveBiped.Bip01_L_UpperArm"]
	local b_forearml = rag.PhysBones["ValveBiped.Bip01_L_Forearm"]
	local b_handl = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
	
	local b_clavicle = rag.PhysBones["ValveBiped.Bip01_R_Clavicle"]
	local clavicleang = b_clavicle:GetAngles()
	
	local b_upperarm = rag.PhysBones["ValveBiped.Bip01_R_UpperArm"]
	local b_forearm = rag.PhysBones["ValveBiped.Bip01_R_Forearm"]
	local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]

	if(time<0.5)then
		local passedtime = 0.0
		local waittime = 0.1
		
		--Left Hand
		local curangs = Angle(claviclelang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),104)
		curangs:RotateAroundAxis(curangs:Right(),6)
		curangs:RotateAroundAxis(curangs:Forward(),50)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-80)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_handl:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,nil,curangs)
		
		--Right Hand
		local curangs = Angle(clavicleang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),170)
		curangs:RotateAroundAxis(curangs:Right(),-5)
		curangs:RotateAroundAxis(curangs:Forward(),-10)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-145)
		curangs:RotateAroundAxis(curangs:Right(),35)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),-65)
		curangs:RotateAroundAxis(curangs:Up(),40)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,nil,curangs)
	elseif(time<1.0)then
		local passedtime = 0.5
		local waittime = 0.1
		
		--Left Hand
		local curangs = Angle(claviclelang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),104)
		curangs:RotateAroundAxis(curangs:Right(),6)
		curangs:RotateAroundAxis(curangs:Forward(),50)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-70)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_handl:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,nil,curangs)
		
		--Right Hand
		local curangs = Angle(clavicleang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),170)
		curangs:RotateAroundAxis(curangs:Right(),-5)
		curangs:RotateAroundAxis(curangs:Forward(),-10)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-145)
		curangs:RotateAroundAxis(curangs:Right(),35)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),-65)
		curangs:RotateAroundAxis(curangs:Up(),40)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,nil,curangs)
	elseif(time<1.5)then
		local passedtime = 1.0
		local waittime = 0.1
		
		--Left Hand
		local curangs = Angle(claviclelang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),104)
		curangs:RotateAroundAxis(curangs:Right(),6)
		curangs:RotateAroundAxis(curangs:Forward(),50)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-80)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_handl:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,nil,curangs)
		
		--Right Hand
		local curangs = Angle(clavicleang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),170)
		curangs:RotateAroundAxis(curangs:Right(),-5)
		curangs:RotateAroundAxis(curangs:Forward(),-10)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-145)
		curangs:RotateAroundAxis(curangs:Right(),35)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),-65)
		curangs:RotateAroundAxis(curangs:Up(),40)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,nil,curangs)
	elseif(time<1.7)then
		local passedtime = 1.5
		local waittime = 0.1
		
		--Left Hand
		local curangs = Angle(claviclelang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),104+40)
		curangs:RotateAroundAxis(curangs:Right(),-26)
		curangs:RotateAroundAxis(curangs:Forward(),70)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-70)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_handl:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,nil,curangs)
		
		--Right Hand
		local curangs = Angle(clavicleang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),170)
		curangs:RotateAroundAxis(curangs:Right(),-5)
		curangs:RotateAroundAxis(curangs:Forward(),-10)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-145)
		curangs:RotateAroundAxis(curangs:Right(),35)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),-65)
		curangs:RotateAroundAxis(curangs:Up(),40)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,nil,curangs)
	elseif(time<2.0)then
		local passedtime = 1.7
		local waittime = 0.1
		
		--Left Hand
		local curangs = Angle(claviclelang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),104+40)
		curangs:RotateAroundAxis(curangs:Right(),-36)
		curangs:RotateAroundAxis(curangs:Forward(),40)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-80)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_handl:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,nil,curangs)
		
		--Right Hand
		local curangs = Angle(clavicleang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),170)
		curangs:RotateAroundAxis(curangs:Right(),-5)
		curangs:RotateAroundAxis(curangs:Forward(),-10)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-145)
		curangs:RotateAroundAxis(curangs:Right(),35)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),-65)
		curangs:RotateAroundAxis(curangs:Up(),40)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,nil,curangs)
	else
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,mode)
	end
end

local mode = "arg_weapon_shotgun(idle)"
RS_RAGDOLLCONTROL_ANIMATION.AnimationSets["default"][mode] = function(rag)
	local time = rag._RagAnimStart[mode]
	
	local b_spine4 = rag.PhysBones["ValveBiped.Bip01_Head1"]
	local spinepos = b_spine4:GetPos()
	
	local ply = rag:GetOwner()
	local aim = spinepos+ply:GetAimVector()*22+ply:EyeAngles():Up()*-3.0
	
	--aim = aim + rag:GetVelocity()
	
	local b_claviclel = rag.PhysBones["ValveBiped.Bip01_L_Clavicle"]
	local claviclelang = b_claviclel:GetAngles()
	
	local b_upperarml = rag.PhysBones["ValveBiped.Bip01_L_UpperArm"]
	local b_forearml = rag.PhysBones["ValveBiped.Bip01_L_Forearm"]
	local b_handl = rag.PhysBones["ValveBiped.Bip01_L_Hand"]
	
	
	local b_clavicle = rag.PhysBones["ValveBiped.Bip01_R_Clavicle"]
	local clavicleang = b_clavicle:GetAngles()
	
	local b_upperarm = rag.PhysBones["ValveBiped.Bip01_R_UpperArm"]
	local b_forearm = rag.PhysBones["ValveBiped.Bip01_R_Forearm"]
	local b_hand = rag.PhysBones["ValveBiped.Bip01_R_Hand"]
	--_RS_RAGDOLLCONTROL_shadow_data.maxangular = 100100
	if(time<0.5)then
		local passedtime = 0.0
		local waittime = 0.1

		--Left Hand
		local curangs = Angle(claviclelang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(claviclelang:Up(),160)
		curangs:RotateAroundAxis(claviclelang:Forward(),20)
		curangs:RotateAroundAxis(claviclelang:Right(),-20)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarml,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-115)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearml:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearml,nil,curangs)
		
		local curangs = Angle(curangs)
		local _curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(_curangs:Right(),5)
		curangs:RotateAroundAxis(_curangs:Forward(),-15)
		curangs:RotateAroundAxis(_curangs:Up(),10)
		--curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_handl,nil,curangs)
		
		--Right Hand
		local curangs = Angle(clavicleang)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(clavicleang:Up(),165)
		curangs:RotateAroundAxis(clavicleang:Forward(),30)
		curangs:RotateAroundAxis(clavicleang:Right(),45)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_upperarm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_upperarm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Up(),-125)
		curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_forearm:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_forearm,nil,curangs)
		
		local curangs = Angle(curangs)
		curangs[1] = curangs[1]
		curangs[2] = curangs[2]
		curangs[3] = curangs[3]
		curangs:RotateAroundAxis(curangs:Forward(),-55)
		curangs:RotateAroundAxis(curangs:Up(),10)
		--curangs = LerpAngle(RS_RAGDOLLCONTROL_ANIMATION:Anim_GetTimeLerp(time,passedtime,waittime,false),b_hand:GetAngles(),curangs)
		RS_RAGDOLLCONTROL:ControllPhysBone(b_hand,nil,curangs)
		
	else
		RS_RAGDOLLCONTROL_ANIMATION:AnimateRag_Reset(rag,mode)
	end
	
end