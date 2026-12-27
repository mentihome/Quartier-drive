extends SkeletonModifier3D

var partner: Skeleton3D

func _process_modification() -> void:
	if not is_instance_valid(partner):
		return
	var sk := get_skeleton()
	var head := sk.find_bone("head")
	var other := partner.find_bone("head")
	if head < 0 or other < 0:
		return
	var pose := sk.get_bone_global_pose(head)
	var eye := partner.to_global(partner.get_bone_global_pose(other).origin)
	var direction := (sk.to_local(eye)-pose.origin).normalized()
	var yaw := clampf(atan2(direction.x,direction.z),-0.75,0.75)
	var pitch := clampf(-asin(clampf(direction.y,-1,1)),-0.48,0.58)
	pose.basis = Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)*pose.basis
	sk.set_bone_global_pose(head,pose)
