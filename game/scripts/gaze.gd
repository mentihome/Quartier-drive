extends SkeletonModifier3D

var turn := 0.0
var pivot := 0.0
var partner: Skeleton3D
var angles := Vector2.ZERO
var _eye_turns: Array[Vector2] = [Vector2.ZERO, Vector2.ZERO]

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

# Optional paired, head-parented eyes. Forward in the imported rest pose
# is +Z. Preserve authored saccades and let the eyes settle before the head.
func _direct_eyes(sk: Skeleton3D, head: int, tracking: bool, point: Vector3) -> void:
	var eyes: Array[int] = [sk.find_bone("Gaze.L"), sk.find_bone("Gaze.R")]
	for eye in eyes:
		if eye < 0 or sk.get_bone_parent(eye) != head:
			return
	var delta := get_process_delta_time()
	var head_pose := sk.get_bone_global_pose(head).basis
	var forward := (head_pose * sk.get_bone_global_rest(head).basis.inverse()).orthonormalized()
	var inverse := forward.transposed()
	for i in 2:
		var eye := eyes[i]
		var pose := sk.get_bone_global_pose(eye)
		var target := Vector2.ZERO
		var direction := inverse * (point - pose.origin)
		if tracking and direction.z > 0.12:
			var yaw := atan2(direction.x, direction.z)
			var pitch := -atan2(direction.y, Vector2(direction.x, direction.z).length())
			target = Vector2(clampf(yaw, -0.115, 0.115), clampf(pitch, -0.085, 0.085))
		_eye_turns[i] = _eye_turns[i].lerp(target, 1.0 - exp(-23.0 * delta))
		var offset := _eye_turns[i]
		if offset.length_squared() < 0.00000001:
			_eye_turns[i] = Vector2.ZERO
			continue
		var rotation := Basis(Vector3.UP, offset.x) * Basis(Vector3.RIGHT, offset.y)
		pose.basis = forward * rotation * inverse * pose.basis
		sk.set_bone_global_pose(eye, pose)


func _process_modification() -> void:
	var sk := get_skeleton()
	if not is_zero_approx(pivot):_pivot_wheels(sk)
	var head := sk.find_bone("head")
	if head < 0:return
	var pose := sk.get_bone_global_pose(head)
	var target := Vector2(turn,0)
	var tracking := false
	var point := Vector3.ZERO
	if is_instance_valid(partner):
		var other := partner.find_bone("head")
		if other>=0:
			var eye := partner.to_global(partner.get_bone_global_pose(other).origin)
			point = sk.to_local(eye)
			tracking = true
			var direction := (point-pose.origin).normalized()
			target.x = clampf(atan2(direction.x,direction.z),-0.75,0.75)
			target.y = clampf(-asin(clampf(direction.y,-1,1)),-0.48,0.58)
	var move_eyes := tracking or _eye_turns[0] != Vector2.ZERO or _eye_turns[1] != Vector2.ZERO
	if not move_eyes and target.is_zero_approx() and angles.is_zero_approx():return
	angles=angles.lerp(target,1.0-exp(-9.0*get_process_delta_time()))
	pose.basis = Basis(Vector3.UP,angles.x)*Basis(Vector3.RIGHT,angles.y)*pose.basis
	sk.set_bone_global_pose(head,pose)
	if move_eyes:
		_direct_eyes(sk, head, tracking, point)
