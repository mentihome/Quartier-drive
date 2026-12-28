extends SkeletonModifier3D

var turn := 0.0
var pivot := 0.0

# Local X is the hub axis. In-place rotation advances the two handrims
# in opposite directions, on top of the existing forward animation.
func _pivot_wheels(sk:Skeleton3D) -> void:
	for hub in ["WheelL","WheelR"]:
		var index:=sk.find_bone(hub)
		if index<0:continue
		var pose:=sk.get_bone_global_pose(index)
		var angle:=pivot*(.296/.325)*(-1. if hub=="WheelL" else 1.)
		pose.basis=Basis(Vector3.RIGHT,angle)*pose.basis
		sk.set_bone_global_pose(index,pose)
var partner: Skeleton3D
var angles := Vector2.ZERO

func _process_modification() -> void:
	var sk := get_skeleton()
	if not is_zero_approx(pivot):_pivot_wheels(sk)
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
