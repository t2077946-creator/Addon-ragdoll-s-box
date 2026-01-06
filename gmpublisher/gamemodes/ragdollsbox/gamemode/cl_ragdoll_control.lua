RS_RAGDOLLCONTROL = RS_RAGDOLLCONTROL or {}

include( "cl_ragdoll_weapons.lua" )

RS_RAGDOLLCONTROL_CV_AtkDirTol = CreateClientConVar("RS_attackdirtolerance", 5, true,true, "Attack dir(arrow on your screen) change tolerance" )
RS_RAGDOLLCONTROL_CV_InvertAtkDir = CreateClientConVar("RS_attackdirinvert", 0, true,true, "Invert attack direction" )

RS_RAGDOLLCONTROL_CV_ViewThirdperson = CreateClientConVar("RS_thirdperson", 0, true,false, "Thirdperson view" )

RS_RAGDOLLCONTROL_CV_AutoAttacks = CreateClientConVar("RS_autoattacks", 1, true,true, "Enable auto attack when holding attack button" )
local minFOV = 30
local maxFOV = 165

local function ConVarChanged(name, old, new)
    local clampedFOV = math.Clamp(new, minFOV, maxFOV)
    
    RunConsoleCommand(name, clampedFOV)
end

cvars.AddChangeCallback("RS_eyefov", ConVarChanged)

local RS_RAGDOLLCONTROL_CV_CameraFOV = CreateClientConVar("RS_eyefov", 110, true, true, "Change FOV of ragdoll camera.")

local minFOV2 = 35
local maxFOV2 = 160

local function ConVarChangedCam(name, old, new)
    local clampedFOV = math.Clamp(new, minFOV2, maxFOV2)
    
    RunConsoleCommand(name, clampedFOV)
end

cvars.AddChangeCallback("RS_camerafov", ConVarChangedCam)

local RS_RAGDOLLCONTROL_CV_CameraswepFOV = CreateClientConVar("RS_camerafov", 100, true, true, "Change FOV of ragdoll camera.")

local lastKeyCameraView = 0
local currentCameraView = 3
local viewcamforward = false
local viewcamback = false
local viewnormal = true
hook.Add("KeyPress", "KeyPressCamera", function(ply, key)
		if key == IN_RELOAD and CurTime() - lastKeyCameraView > 0.5 then
			lastKeyCameraView = CurTime()
			currentCameraView = (currentCameraView % 3) + 1
			if IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "gweapon_camera" then
				if currentCameraView == 1 then
					viewcamforward = true
					viewcamback = false
					viewnormal = false
				elseif currentCameraView == 2 then
					viewcamforward = false
					viewcamback = true
					viewnormal = false
				elseif currentCameraView == 3 then
					viewcamforward = false
					viewcamback = false
					viewnormal = true
				end
			else
			
		end
	end
end)
hook.Add("Think", "SimpleWeaponCheck", function(ply)
	local ply = LocalPlayer()
	if IsValid(ply:GetActiveWeapon()) and ply:GetActiveWeapon():GetClass() == "gweapon_camera" then

	else
		viewcamforward = false
		viewcamback = false
		viewnormal = true
	end 
end)

function RS_RAGDOLLCONTROL:PreAssignRagdoll(id)
	RS_PreRagdoll = id
end

local function UpdateHeadScale()
    local ragdoll = RS_RAGDOLLCONTROL:GetRagdoll()
    if not IsValid(ragdoll) then return end 
    
    local bone = ragdoll:LookupBone("ValveBiped.Bip01_Head1")
    if not bone then return end 
    
    local scale = Vector(0, 0, 0) 
    if viewcamforward or viewcamback or RS_RAGDOLLCONTROL_CV_ViewThirdperson:GetBool() then
        scale = Vector(1, 1, 1) 
    end
    
    ragdoll:ManipulateBoneScale(bone, scale)
end

timer.Create("HeadScaleUpdate", 0.1, 0, UpdateHeadScale)

function RS_RAGDOLLCONTROL:AssignRagdoll(rag)
    LocalPlayer().RS_Ragdoll = rag
    RS_RAGDOLLCONTROL:NETCL_FullUpdate()
end

local MAX_EDICT_BITS = 13
net.Receive("RS_RAGDOLLCONTROL(AssignRagdoll)",function()
	--RS_RAGDOLLCONTROL:AssignRagdoll(net.ReadEntity())
	RS_RAGDOLLCONTROL:PreAssignRagdoll(net.ReadUInt(MAX_EDICT_BITS))
	--print(net.ReadUInt(MAX_EDICT_BITS))
end)

gameevent.Listen( "OnRequestFullUpdate" )
hook.Add( "OnRequestFullUpdate", "RS_RAGDOLLCONTROL(AssignRagdoll)", function( data )
	timer.Simple(0,function()
		if(LocalPlayer():SteamID()==data.networkid)then
			if(IsValid(RS_RAGDOLLCONTROL:GetRagdoll()))then
				RS_RAGDOLLCONTROL:AssignRagdoll(RS_RAGDOLLCONTROL:GetRagdoll())
			end
		end
	end)
end )


local function UnNormalizeAngle(ang)
	if(ang<0)then
		ang = 180 +(180+ang)
	end
	return ang
end

function RS_RAGDOLLCONTROL:GetRagdoll()
	--return LocalPlayer():GetNWEntity("RS_Ragdoll")
	return LocalPlayer().RS_Ragdoll
end

hook.Add("Think","RS_RAGDOLLCONTROL_BuildBones",function()
	--if(IsChanged(RS_RAGDOLLCONTROL:GetRagdoll(),"RS_Ragdoll",LocalPlayer()))then
	if(RS_PreRagdoll and IsValid(Entity(RS_PreRagdoll)))then
		RS_RAGDOLLCONTROL:AssignRagdoll(Entity(RS_PreRagdoll))
		RS_PreRagdoll = nil
	end
end)

function RS_RAGDOLLCONTROL:CalcAttackAngle(ply,x,y,mw)
	ply._RS_AttackAngle = ply._RS_AttackAngle or 0
	ply._RS_AttackMouseWheel = mw
	ply._RS_AttackSUM = ply._RS_AttackSUM or 0
	if(ply._RS_ChangeAttackAngleEndTime and ply._RS_ChangeAttackAngleEndTime>CurTime())then
		--
	else
		ply._RS_ChangeAttackAngleEndTime = nil
		if(math.abs(x)>RS_RAGDOLLCONTROL_CV_AtkDirTol:GetInt() or math.abs(y)>RS_RAGDOLLCONTROL_CV_AtkDirTol:GetInt())then
			local sum = math.abs(x)+math.abs(y)
			x = x/sum
			y = -y/sum
			
			if(x!=0 or y!=0) and sum!=0 then
				local ax = math.acos(x)
				local ay = math.asin(y)
				local ang = 0
				if(y>0)then
					--print(math.deg(ax))
					ang = math.deg(ax)
				else
					ang = -math.deg(ax)
				end
				if(RS_RAGDOLLCONTROL_CV_InvertAtkDir:GetBool())then
					ang = ang + 180
				end
				local goodang = UnNormalizeAngle(ang)
				--ply._RS_AttackAngle = goodang
				ply._RS_AttackAngle = math.ApproachAngle(UnNormalizeAngle(ply._RS_AttackAngle),goodang,sum/ply._RS_AttackSUM*10)
				ply._RS_AttackAngle = math.NormalizeAngle(ply._RS_AttackAngle)
				--print(ply._RS_AttackAngle)
				--ply._RS_AttackAngle = ang
				ply._RS_AttackSUM = sum
			end
		end
	end
end
hook.Add("StartCommand","RS_RAGDOLLCONTROL",function(ply,cmd)
	RS_RAGDOLLCONTROL:CalcAttackAngle(LocalPlayer(),cmd:GetMouseX(),cmd:GetMouseY(),cmd:GetMouseWheel())
end)

function RS_RAGDOLLCONTROL:GetAttackAngle()
	LocalPlayer()._RS_AttackAngle = LocalPlayer()._RS_AttackAngle or 0
	return LocalPlayer()._RS_AttackAngle,LocalPlayer()._RS_AttackMouseWheel
end

function RS_RAGDOLLCONTROL:SetAttackAngle(ang,time)
	LocalPlayer()._RS_AttackAngle = ang
	LocalPlayer()._RS_ChangeAttackAngleEndTime = CurTime()+time
end
net.Receive("RS_RAGDOLLCONTROL(AttackAngle)",function()
	RS_RAGDOLLCONTROL:SetAttackAngle(net.ReadInt(9),net.ReadUInt(4))
end)

function RS_RAGDOLLCONTROL:CalcWeaponView(wep,view,newpos,newang,lerpspeed,lerpspeedpos)
	local framespeed = math.min(FrameTime()*lerpspeed,1)
	local framespeedpos
	if(lerpspeedpos)then
		framespeedpos = math.min(FrameTime()*lerpspeedpos,1)
	end
	
	LocalPlayer().RS_LastView = LocalPlayer().RS_LastView or view
	
	view.origin = LerpVector(framespeedpos or framespeed,LocalPlayer().RS_LastView.origin,newpos)
	view.angles = LerpAngle(framespeed,LocalPlayer().RS_LastView.angles,newang)
	
	return view
end

--//WVA - Weapon View Angle Offset
function RS_RAGDOLLCONTROL:GetWVAChangeFraction(wepself)
	return math.min(FrameTime()*20,1)
end

function RS_RAGDOLLCONTROL:GetWVDChangeFraction(wepself)
	return math.min(FrameTime()*20,1)
end

--[[

RS_RAGDOLLCONTROL.BuildBonesFunc = function(rag,bonesnum)
	local bone = rag:LookupBone("ValveBiped.Bip01_Head1")
	local mat = ent:GetBoneMatrix( bone )
	
	if(mat)then
		local scale = mat:GetScale()
		mat:Scale( vector_origin )
		ent:SetBoneMatrix( i, mat )
	end
end

function RS_RAGDOLLCONTROL:AddBuildBonesCallBack(rag)
	if(rag._RSBuildBonesCallBack)then
		rag:RemoveCallback("BuildBonePositions",rag._RSBuildBonesCallBack)
	end
	
	rag._RSBuildBonesCallBack = rag:AddCallback("BuildBonePositions",RS_RAGDOLLCONTROL.BuildBonesFunc)
end
]]
--physenv.SetGravity(vector_origin)

hook.Add("HUDPaint", "DrawCameraOvr", function()
    local screenWidth, screenHeight = ScrW(), ScrH()
	if viewcamforward or viewcamback then
    surface.SetDrawColor(255, 255, 255, 255)
    surface.SetMaterial(Material("materials/cameraovr.png"))
    surface.DrawTexturedRect(0, 0, screenWidth, screenHeight)
	end 
end)

function GM:CalcView( ply, pos, angles, fov )
	--print(ply.RS_Ragdoll:GetPhysicsObject())
	--local rag = nil
	local rag = RS_RAGDOLLCONTROL:GetRagdoll()
	if(IsValid(rag) and not ply:InVehicle())then
		local retview = hook.Run("RS(Pre_CalcView)",pos,angles,fov)	--Redo
		if(retview)then
			return retview
		end
		
		local fovcamera = RS_RAGDOLLCONTROL_CV_CameraFOV:GetInt()
		local bone = rag:LookupBone("ValveBiped.Bip01_Head1")
		local bonePos2, boneAng2 = rag:GetBonePosition(bone)
		if viewnormal then
			bone = rag:LookupBone("ValveBiped.Bip01_Head1")
			angles = LocalPlayer():EyeAngles() + ply:GetViewPunchAngles()
			fovcamera = RS_RAGDOLLCONTROL_CV_CameraFOV:GetInt()
		elseif viewcamforward then
			bone = rag:LookupBone("ValveBiped.Bip01_R_Hand")
			bonePos, boneAng = rag:GetBonePosition(bone)
			angles = boneAng + ply:GetViewPunchAngles()
			fovcamera = RS_RAGDOLLCONTROL_CV_CameraswepFOV:GetInt() / 2
		elseif viewcamback then
			bone = rag:LookupBone("ValveBiped.Bip01_R_Hand")
			bonePos, boneAng = rag:GetBonePosition(bone)
			angles = boneAng + ply:GetViewPunchAngles()
			fovcamera = RS_RAGDOLLCONTROL_CV_CameraswepFOV:GetInt() - 30
		end
		local bonepos = rag:GetBonePosition(bone)
		local expectedpos 
		local expectedangs 
		
		
		
		if(SWRD_Editor:IsOpened())then
			expectedpos=pos+angles:Forward()*70
			expectedangs=(-angles:Forward()):Angle()
		else
			if(!RS_RAGDOLLCONTROL_CV_ViewThirdperson:GetBool())then
				--expectedpos=bonepos + angles:Up()*3
				LocalPlayer().RS_LastWeaponViewAngles = LocalPlayer().RS_LastWeaponViewAngles or angles
				local wepoffsetangs,wepoffsetdist,framespeed = hook.Run("RS_CalcWeaponViewOffsetAngles",pos,LocalPlayer().RS_LastWeaponViewAngles,fov)
				local headoffsetangs
				
				if(wepoffsetangs)then
					headoffsetangs = LerpAngle(framespeed or FrameTime(),LocalPlayer().RS_LastWeaponViewAngles,wepoffsetangs)
					--LocalPlayer().RS_LastWeaponViewAngles = headoffsetangs
				else
					headoffsetangs = Angle(angles)
					headoffsetangs:RotateAroundAxis(headoffsetangs:Right(),90)
					headoffsetangs = LerpAngle(framespeed or RS_RAGDOLLCONTROL:GetWVAChangeFraction(nil),LocalPlayer().RS_LastWeaponViewAngles,headoffsetangs)
					--LocalPlayer().RS_LastWeaponViewAngles = headoffsetangs
				end
				
				LocalPlayer().RS_LastWeaponViewAngles = headoffsetangs
				
				--if(wepoffsetdist)then
				LocalPlayer().RS_LastWeaponViewOffsetDist = LocalPlayer().RS_LastWeaponViewOffsetDist or 3
				--print(RS_RAGDOLLCONTROL:GetWVDChangeFraction(nil))
				wepoffsetdist = Lerp(RS_RAGDOLLCONTROL:GetWVDChangeFraction(nil),LocalPlayer().RS_LastWeaponViewOffsetDist,wepoffsetdist or 3)
				--end
				
				LocalPlayer().RS_LastWeaponViewOffsetDist = wepoffsetdist or 3
				if viewnormal then
				expectedpos = bonepos + headoffsetangs:Forward()*(wepoffsetdist or 3)
				elseif viewcamforward then
				expectedpos = bonepos + headoffsetangs:Forward()*-8 + headoffsetangs:Up()*-7 + headoffsetangs:Right()*-2
				elseif viewcamback then
				expectedpos = bonepos + headoffsetangs:Forward()*-8 + headoffsetangs:Up()*-5 + headoffsetangs:Right()*-2
				
				end
				
				--[[
				if(wepoffsetangs)then
					expectedpos = bonepos + wepoffsetangs:Forward()*(wepoffsetdist or 3)
					LocalPlayer().RS_LastWeaponViewAngles = wepoffsetangs
				else
					angles:RotateAroundAxis(angles:Right(),90)
					expectedpos = bonepos + angles:Forward()*3
					LocalPlayer().RS_LastWeaponViewAngles = angles
					angles:RotateAroundAxis(angles:Right(),-90)	--Resetting
				end
				]]
			else
				expectedpos=bonepos + angles:Up()*16 + angles:Forward()*-64
			end
		if viewnormal then
		expectedangs=angles + Angle(0, 0, 0)
		elseif viewcamforward then
		expectedangs=angles + Angle(0, 0, 180)
		elseif viewcamback then
		expectedangs=angles + Angle(200, 0, 0)
		end
		
		end
		
		--expectedpos=pos
		local view = {
			origin = expectedpos,
			--origin = bonepos + angles:Up()*3,
			angles = expectedangs,
			fov = fovcamera,
			drawviewer = false
		}
		
		local retview = hook.Run("RS(CalcView)",view)
		if(retview)then
			view = retview
		end
		
		LocalPlayer().RS_LastView = view

		return view
	end
end

function GM:RenderScene(origin,angles,fov)
	--print(origin)
	local rag = RS_RAGDOLLCONTROL:GetRagdoll()
	if(IsValid(rag) and true)then
		local bone = rag:LookupBone("ValveBiped.Bip01_Head1")
		local bonepos = rag:GetBonePosition(bone)
	
		local expectedpos 
		local expectedangs
		
		if(SWRD_Editor:IsOpened())then
			expectedpos=pos+angles:Forward()*70
			expectedangs=(-angles:Forward()):Angle()
		else
			if(!RS_RAGDOLLCONTROL_CV_ViewThirdperson:GetBool() and bonepos and not LocalPlayer():InVehicle())then
				expectedpos=bonepos + angles:Up()*3
			else
				expectedpos=bonepos + angles:Up()*16 + angles:Forward()*-64
			end
			expectedangs=angles
		end
		
		angles[1] = expectedangs[1]
		angles[2] = expectedangs[2]
		angles[3] = expectedangs[3]
	
		origin[1] = expectedpos[1]
		origin[2] = expectedpos[2]
		origin[3] = expectedpos[3]
		--print(1,origin)
		--print(LocalPlayer():GetViewEntity())
	
		return false
	end
end

local function draw_Circle( x, y, radius, seg )
	local cir = {}

	table.insert( cir, { x = x, y = y, u = 0.5, v = 0.5 } )
	for i = 0, seg do
		local a = math.rad( ( i / seg ) * -360 )
		table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )
	end

	local a = math.rad( 0 ) -- This is needed for non absolute segment counts
	table.insert( cir, { x = x + math.sin( a ) * radius, y = y + math.cos( a ) * radius, u = math.sin( a ) / 2 + 0.5, v = math.cos( a ) / 2 + 0.5 } )

	surface.DrawPoly( cir )
end

surface.CreateFont( "RS_AmmoCount", {
	font = "Arial",
	extended = false,
	size = ScreenScale(15),
	weight = 500,
	blursize = 0,
	scanlines = 0,
	antialias = true,
	underline = false,
	italic = false,
	strikeout = false,
	symbol = false,
	rotary = false,
	shadow = false,
	additive = false,
	outline = false,
} )

