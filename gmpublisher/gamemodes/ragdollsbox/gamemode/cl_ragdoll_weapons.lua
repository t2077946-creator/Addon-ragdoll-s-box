net.Receive("RS_RAGDOLLCONTROL_WEAPONS(GiveWeapon)",function()
	if(IsValid(RS_RAGDOLLCONTROL:GetRagdoll()))then
		RS_RAGDOLLCONTROL_WEAPONS:GiveWeapon(RS_RAGDOLLCONTROL:GetRagdoll(),net.ReadString())
	end
end)

net.Receive("RS_RAGDOLLCONTROL_WEAPONS(StripWeapon)",function()
	if(IsValid(RS_RAGDOLLCONTROL:GetRagdoll()))then
		RS_RAGDOLLCONTROL_WEAPONS:StripWeapon(RS_RAGDOLLCONTROL:GetRagdoll(),net.ReadString())
	end
end)

net.Receive("RS_RAGDOLLCONTROL_WEAPONS(StripWeapons)",function()
	if(IsValid(RS_RAGDOLLCONTROL:GetRagdoll()))then
		RS_RAGDOLLCONTROL_WEAPONS:StripWeapons(RS_RAGDOLLCONTROL:GetRagdoll())
	end
end)

net.Receive("RS_RAGDOLLCONTROL_WEAPONS(SelectWeapon)",function()
	if(IsValid(RS_RAGDOLLCONTROL:GetRagdoll()))then
		local wepclass = net.ReadString()
		if(wepclass == "_NULL")then
			wepclass = nil
		end
		RS_RAGDOLLCONTROL_WEAPONS:SelectWeapon(RS_RAGDOLLCONTROL:GetRagdoll(),wepclass,true)
	end
end)

function RS_RAGDOLLCONTROL_WEAPONS:NETCL_SelectWeapon(wepclass)
	if(CLIENT)then
		net.Start("RS_RAGDOLLCONTROL_WEAPONS(SelectWeapon)")
			net.WriteString(wepclass)
		net.SendToServer()
	end
end

function RS_RAGDOLLCONTROL_WEAPONS:NETCL_GMODSelectWeapon(wepclass)
	if(CLIENT)then
		net.Start("RS_RAGDOLLCONTROL_WEAPONS(GMODSelectWeapon)")
			net.WriteString(wepclass)
		net.SendToServer()
	end
end

function RS_RAGDOLLCONTROL:NETCL_FullUpdate()
	if(CLIENT)then
		net.Start("RS_RAGDOLLCONTROL_WEAPONS(FullUpdate)")
		net.SendToServer()
	end
end

local function _getKeyNum()
	for i=1,10 do
		if(input.WasKeyPressed(i))then
			return i-1
		end
	end
end

hook.Add("StartCommand","RS_RAGDOLLCONTROL_WEAPONS",function(ply,cmd)

end)

RS_HiddenHudElems = {
}
hook.Add( "HUDShouldDraw", "RS_RAGDOLLCONTROL_WEAPONS", function( name )
	if (  RS_HiddenHudElems[name] ) then
		return false
	end
	return true
end )

hook.Add( "HUDPaint", "RS_RAGDOLLCONTROL_WEAPONS", function()
	
end )