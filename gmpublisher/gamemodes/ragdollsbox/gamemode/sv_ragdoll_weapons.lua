util.AddNetworkString("RS_RAGDOLLCONTROL_WEAPONS(GiveWeapon)")
util.AddNetworkString("RS_RAGDOLLCONTROL_WEAPONS(StripWeapon)")
util.AddNetworkString("RS_RAGDOLLCONTROL_WEAPONS(StripWeapons)")

util.AddNetworkString("RS_RAGDOLLCONTROL_WEAPONS(SelectWeapon)")	--There is an option to force select weapon
util.AddNetworkString("RS_RAGDOLLCONTROL_WEAPONS(GMODSelectWeapon)")

util.AddNetworkString("RS_RAGDOLLCONTROL_WEAPONS(FullUpdate)")

net.Receive("RS_RAGDOLLCONTROL_WEAPONS(SelectWeapon)",function( len, ply )
	if(IsValid(ply.RS_Ragdoll))then
		local wepclass = net.ReadString()
		if(wepclass == "_NULL")then
			wepclass = nil
		end
		
		RS_RAGDOLLCONTROL_WEAPONS:SelectWeapon(ply.RS_Ragdoll,wepclass)
	end
end)

net.Receive("RS_RAGDOLLCONTROL_WEAPONS(GMODSelectWeapon)",function( len, ply )
	ply:SelectWeapon(net.ReadString())
	--ply:SetActiveWeapon(net.ReadString())
end)

net.Receive("RS_RAGDOLLCONTROL_WEAPONS(FullUpdate)",function( len, ply )
	local rag = ply.RS_Ragdoll
	if(IsValid(rag))then
		for wepclass,wep in pairs(rag.RS_Weapons)do
			RS_RAGDOLLCONTROL_WEAPONS:NET_GiveWeapon(rag,wepclass)
			if(RS_RAGDOLLCONTROL_WEAPONS:IsWeaponActive(rag,wepclass))then
				RS_RAGDOLLCONTROL_WEAPONS:NET_SelectWeapon(rag,wepclass)
			end
		end
	end
end)