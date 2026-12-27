extends SkeletonModifier3D

var turn := 0.0
var partner: Skeleton3D
var angles := Vector2.ZERO

func _process_modification() -> void:
	var sk := get_skeleton()
	var head := sk.find_bone("head")
	if head < 0:return
	var pose := sk.get_bone_global_pose(head)
	var target := Vector2(turn,0)
	if is_instance_valid(partner):
		var other := partner.find_bone("head")
		if other>=0:
			var eye := partner.to_global(partner.get_bone_global_pose(other).origin)
			var direction := (sk.to_local(eye)-pose.origin).normalized()
			target.x = clampf(atan2(direction.x,direction.z),-0.75,0.75)
			target.y = clampf(-asin(clampf(direction.y,-1,1)),-0.48,0.58)
	if target.is_zero_approx() and angles.is_zero_approx():return
	angles=angles.lerp(target,1.0-exp(-9.0*get_process_delta_time()))
	pose.basis = Basis(Vector3.UP,angles.x)*Basis(Vector3.RIGHT,angles.y)*pose.basis
	sk.set_bone_global_pose(head,pose)
