extends SkeletonModifier3D

# World-space palm targets. The modifier only changes the rendered pose.
var targets := {}
var contacts := {}
var motion: AnimationPlayer
var squat := 0.0
var weight := 0.0

func _process_modification() -> void:
	var sk := get_skeleton()
	if not sk:
		return
	if motion:
		weight = 0
		if motion.current_animation=="Grill":
			var handle:=sk.find_bone("Tongs")
			if handle<0:return
			# Wait for the tool to unfold before acquiring it during a cross-fade.
			var tool:=sk.get_bone_global_pose(handle)
			targets={".R":sk.to_global(tool.origin)}
			weight=smoothstep(.85,1.,tool.basis.get_scale().y)
			var wing:=sk.find_bone("Wing")
			if wing>=0 and weight>0:
				var food:=sk.get_bone_global_pose(wing)
				food.origin=food.origin.lerp(tool*Vector3(0,-.23,0),weight)
				sk.set_bone_global_pose(wing,food)
		elif sk.find_bone("WheelL")>=0:
			_push(sk)
	if squat > 0.0:
		_bend_down(sk)
	if weight <= 0.0:
		return
	for side in targets:
		var upper := sk.find_bone("upperarm01" + side)
		var elbow := sk.find_bone("lowerarm01" + side)
		var wrist := sk.find_bone("wrist" + side)
		var finger := sk.find_bone("finger3-1" + side)
		if mini(mini(upper, elbow), mini(wrist, finger)) < 0:
			continue
		var shoulder := sk.get_bone_global_pose(upper).origin
		var mid := sk.get_bone_global_pose(elbow).origin
		var hand := sk.get_bone_global_pose(wrist).origin
		var palm := sk.get_bone_global_pose(finger).origin.lerp(hand, 0.23)
		var goal := palm.lerp(sk.to_local(targets[side]), weight)
		var axis := (goal - shoulder).normalized()
		var a := shoulder.distance_to(mid)
		var b := mid.distance_to(palm)
		var distance := clampf(shoulder.distance_to(goal), absf(a-b)+0.001, a+b-0.001)
		var along := (a*a - b*b + distance*distance) / (2.0*distance)
		var pole := Vector3(0.65 if side == ".L" else -0.65, -1, -0.25)
		var bend := (pole - axis * pole.dot(axis)).normalized()
		var new_mid := shoulder + axis * along + bend * sqrt(maxf(a*a-along*along, 0))
		_aim(sk, upper, mid-shoulder, new_mid-shoulder)
		var now := sk.get_bone_global_pose(finger).origin.lerp(sk.get_bone_global_pose(wrist).origin, 0.23)
		_aim(sk, elbow, now-new_mid, shoulder+axis*distance-new_mid)
		contacts[side] = sk.to_global(sk.get_bone_global_pose(finger).origin.lerp(sk.get_bone_global_pose(wrist).origin, 0.23))

func _aim(sk: Skeleton3D, bone: int, initial: Vector3, desired: Vector3) -> void:
	var pose := sk.get_bone_global_pose(bone)
	pose.basis = Basis(Quaternion(initial.normalized(), desired.normalized())) * pose.basis
	sk.set_bone_global_pose(bone, pose)

func _bend_down(sk: Skeleton3D) -> void:
	var root := sk.find_bone("root")
	if root < 0:
		return
	var pose := sk.get_bone_global_pose(root)
	# Add flexion to the 43 degree knee bend authored into Pickup/PutDown.
	var angle := deg_to_rad(23.0)*squat
	pose.origin.y -= 0.87*(cos(deg_to_rad(43.)*squat)-cos(deg_to_rad(43.)*squat+angle))
	pose.origin.z += 0.15*squat
	sk.set_bone_global_pose(root, pose)
	_rotate(sk,"spine05",angle*1.6)
	_rotate(sk,"head",-angle*0.6)
	for side in [".L",".R"]:
		_rotate(sk,"upperleg01"+side,-angle)
		_rotate(sk,"lowerleg01"+side,2.0*angle)
		_rotate(sk,"foot"+side,-angle)

func _rotate(sk: Skeleton3D, bone: String, angle: float) -> void:
	var index := sk.find_bone(bone)
	if index >= 0:
		var pose := sk.get_bone_global_pose(index)
		pose.basis = Basis(Vector3.RIGHT,angle)*pose.basis
		sk.set_bone_global_pose(index, pose)

# Local handrim coordinates use the same rest space as the wheel bones.
func _push(sk: Skeleton3D) -> void:
	if motion.current_animation not in ["Walk","Run"]:
		return
	var phase := motion.current_animation_position / motion.current_animation_length
	var angle := -0.8*cos(phase*TAU)
	var recovery := maxf(0.0,-sin(phase*TAU))
	for side in [".L",".R"]:
		var local := Vector3(0.342 + recovery*0.04,0.325+0.266*cos(angle)+0.065*recovery,-0.016+0.266*sin(angle))
		if side == ".R":
			local.x = -local.x
		targets[side] = sk.to_global(local)
	weight = smoothstep(0,0.08,phase)*smoothstep(0,0.08,1.0-phase)
