RS_PHYSCONTROL = RS_PHYSCONTROL or {}

--Phys Collide Callback
RS_PHYSCONTROL._CollideFunc = function(ent,data)
	hook.Run("RS_PHYSCONTROL(PhysicsCollide)",ent,data)
end

function RS_PHYSCONTROL:AddPhysCollideCallBack(ent)
	if(ent._RSPhysCollideCallback)then
		ent:RemoveCallback("PhysicsCollide",ent._RSPhysCollideCallback)
	end
	
	ent._RSPhysCollideCallback = ent:AddCallback("PhysicsCollide",RS_PHYSCONTROL._CollideFunc)
end