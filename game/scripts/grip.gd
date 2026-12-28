extends SkeletonModifier3D

# World-space palm targets. The modifier only changes the rendered pose.
var targets := {}
var contacts := {}
var rings := {}
var motion: AnimationPlayer
var grate_y := -INF
var steer := 0.
var steering := 0.
var sweep := 0.
var squat := 0.0
var crate_transfer := false
var box_depth := 0.
var bend_separately := false
var weight := 0.0

# On a grounded player, bend before the feet are planted and solve
# the hands last. Staged and preview rigs still use a single modifier.
class Crouch extends SkeletonModifier3D:
	var source: SkeletonModifier3D

	func _process_modification():
		if source.squat > 0.:
			source._bend_down(get_skeleton())

func split_crouch(rig: Skeleton3D) -> void:
	var crouch := Crouch.new()
	crouch.source = self
	bend_separately = true
	rig.add_child(crouch)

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
			if is_finite(grate_y):
				# The public rig includes a portable barbecue. At the fixed
				# station keep the tongs and food, fold only the spare bowl.
				var bowl:=sk.find_bone("Barbecue")
				if bowl>=0:
					var rest:=sk.get_bone_global_pose(bowl)
					rest.basis=Basis.IDENTITY.scaled(Vector3.ONE*.0001)
					rest.origin=tool.origin
					sk.set_bone_global_pose(bowl,rest)
				var tip:=sk.to_global(tool*Vector3(0,-.23,0))
				var lift:=maxf(0.,grate_y+.032-tip.y)
				tool.origin+=sk.global_basis.inverse()*Vector3.UP*lift
				sk.set_bone_global_pose(handle,tool)
			targets={".R":sk.to_global(tool.origin)}
			weight=smoothstep(.85,1.,tool.basis.get_scale().y)
			var wing:=sk.find_bone("Wing")
			if wing>=0 and weight>0:
				var food:=sk.get_bone_global_pose(wing)
				food.origin=food.origin.lerp(tool*Vector3(0,-.23,0),weight)
				sk.set_bone_global_pose(wing,food)
		elif sk.find_bone("WheelL")>=0:
			_push(sk)
	if not bend_separately and squat > 0.0:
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
		# Exit the opening sideways before raising the hand.
		var reach := smoothstep(0., .84, weight) if crate_transfer else weight
		var goal := palm.lerp(sk.to_local(targets[side]), reach)
		var a := shoulder.distance_to(mid)
		var outward := Vector3.RIGHT if side == ".L" else Vector3.LEFT
		# Approach the box from outside the knees. At both ends the arc
		# vanishes so we keep the authored rest pose and the exact grip.
		var wrist_basis := sk.get_bone_global_pose(wrist).basis
		if crate_transfer:
			wrist_basis = _grasp_basis(sk, side, hand, palm, wrist_basis)
			var local_palm := sk.get_bone_global_pose(wrist).basis.inverse() * (palm - hand)
			goal -= wrist_basis * local_palm
			# Keep the wrist outside the knee until it reaches the handle.
			var near := 1. - smoothstep(.50, .73, box_depth)
			var arc := lerpf(weight, pow(weight, 5.0), near * squat)
			var withdraw := sin(PI * smoothstep(.64, 1., weight))
			goal += outward * a * (.66 * sin(PI * arc) + .135 * withdraw)
		var axis := (goal - shoulder).normalized()
		var b := mid.distance_to(hand if crate_transfer else palm)
		# The shared rig parents the humerus directly to the spine. Let
		# the shoulder follow a long reach without lengthening either arm bone.
		if crate_transfer:
			var over := shoulder.distance_to(goal) - (a + b - .001)
			var follow := axis * clampf(over, 0., .035) * smoothstep(.90, .99, weight)
			if not follow.is_zero_approx():
				var joint := sk.get_bone_global_pose(upper)
				joint.origin += follow
				sk.set_bone_global_pose(upper, joint)
				shoulder += follow
				mid += follow
		var distance := clampf(shoulder.distance_to(goal), absf(a-b)+0.001, a+b-0.001)
		# Keep the elbow soft during the approach. Release the reach limit
		# before the hand needs to take the full load.
		if crate_transfer:
			var soft := smoothstep(0., .35, weight) * (1. - smoothstep(.88, .99, weight))
			distance = minf(distance, (a + b) * (1. - .074 * soft))
		var along := (a*a - b*b + distance*distance) / (2.0*distance)
		var pole := Vector3(0.65 if side == ".L" else -0.65, -1, -0.25)
		var bend := (pole - axis * pole.dot(axis)).normalized()
		# Bias the elbow away from the torso during the turn. The authored
		# position retains the swing and the offset scales with upper-arm length.
		if crate_transfer or (motion and motion.current_animation == "Grill"):
			var bias := .74 * sqrt(weight) if crate_transfer else .65
			if crate_transfer:
				# Guide the forearm around the knee during the last few
				# degrees of flexion, even after the hand is on the rail.
				bias += .16 * smoothstep(.77, 1., squat) * (1. - smoothstep(.55, .74, box_depth)) * weight
			var offset := mid - shoulder + outward * a * bias
			if crate_transfer:
				# When standing, bring the elbow below the load. Keep the
				# wider reach while squatting to clear the knees.
				var support := smoothstep(.45, .98, weight) * (1. - smoothstep(.05, .65, squat))
				var neutral := Vector3.DOWN + outward * .545 + Vector3.FORWARD * .26
				offset = offset.lerp(neutral * a, support * .81)
			var projected := offset - axis * axis.dot(offset)
			if projected.length_squared() > 0.000025:
				bend = projected.normalized()
		var new_mid := shoulder + axis * along + bend * sqrt(maxf(a*a-along*along, 0))
		_aim(sk, upper, mid-shoulder, new_mid-shoulder)
		var now := sk.get_bone_global_pose(finger).origin.lerp(sk.get_bone_global_pose(wrist).origin, 0.23)
		if crate_transfer:
			now = sk.get_bone_global_pose(wrist).origin
		_aim(sk, elbow, now-new_mid, shoulder+axis*distance-new_mid)
		if crate_transfer:
			var pose := sk.get_bone_global_pose(wrist)
			pose.basis = wrist_basis
			sk.set_bone_global_pose(wrist, pose)
			_curl_fingers(sk, side, outward)
		contacts[side] = sk.to_global(sk.get_bone_global_pose(finger).origin.lerp(sk.get_bone_global_pose(wrist).origin, 0.23))

		if rings.has(side):
			_close_hand(sk,side,rings[side])

# Match the knuckle line to the wall of the crate. Blend before
# solving the elbow so the wrist still places the palm on target.
func _grasp_basis(sk: Skeleton3D, side: String, hand: Vector3, palm: Vector3, base: Basis) -> Basis:
	var index := sk.find_bone("finger2-1" + side)
	var little := sk.find_bone("finger5-1" + side)
	if mini(index, little) < 0 or hand.is_equal_approx(palm): return base
	var line := sk.get_bone_global_pose(index).origin - sk.get_bone_global_pose(little).origin
	var direction := (palm - hand).normalized()
	if direction.cross(line).length_squared() < .000001: return base
	var current := Basis.looking_at(direction, line)
	# Leave room for the wrist over the near corner on a long set-down.
	var tilt := .19 * squat * smoothstep(.78, .98, box_depth)
	var desired := Basis.looking_at(Vector3(-tilt if side == ".L" else tilt, -.45, 1.), Vector3.UP)
	var rotation := (desired * current.inverse()).get_rotation_quaternion()
	return Basis(Quaternion.IDENTITY.slerp(rotation, weight)) * base

# The index and middle fingers descend under the grip. Ring and little
# fingers start lower on the palm. Rest the thumb on top of the rail.
const THUMB_PATH := [Vector3(.016, .084, .004), Vector3(.043, .081, .03), Vector3(.06, .074, .048)]

func _curl_fingers(sk: Skeleton3D, side: String, outward: Vector3) -> void:
	var anchor := sk.to_local(targets[side])
	var unit := 1. / sk.global_basis.x.length()
	for digit in range(1, 6):
		for part in range(1, 4):
			var bone := sk.find_bone("finger%d-%d%s" % [digit, part, side])
			if bone < 0: break
			var pose := sk.get_bone_global_pose(bone)
			var aim: Vector3
			if digit == 1:
				var offset: Vector3 = THUMB_PATH[part - 1]
				aim = anchor + (Vector3(0, offset.y, offset.z) - outward * offset.x) * unit - pose.origin
			else:
				var u := (digit - 2) / 3.
				match part:
					1: aim = Vector3(0, -.73 + 1.15 * u, .57) - outward * (.46 + .45 * u)
					2: aim = Vector3(0, -.10 + .57 * u, .17) - outward * .98
					3: aim = Vector3(0, .44 + .14 * u, -.17) - outward * .91
			if aim.length_squared() < .000001: break
			var swing := Quaternion(pose.basis.y.normalized(), aim.normalized())
			pose.basis = Basis(Quaternion.IDENTITY.slerp(swing, weight)) * pose.basis
			sk.set_bone_global_pose(bone, pose)

# Bend the three finger joints around the vertical outer wire. Do not
# change joint lengths or assume the optional pilot rig has full fingers.
func _close_hand(sk:Skeleton3D,side:String,ring:Vector3):
	var outward:=1. if side==".L" else -1.
	for digit in range(2,6):
		var joint:=sk.find_bone("finger%d-1%s"%[digit,side])
		if joint<0:continue
		var start:=sk.to_global(sk.get_bone_global_pose(joint).origin)
		var centre:=Vector3(ring.x,start.y,ring.z)
		for part in [1,2,3]:
			var bone:=sk.find_bone("finger%d-%d%s"%[digit,part,side])
			if bone<0:break
			var pose:=sk.get_bone_global_pose(bone)
			var end:=pose.basis.y.normalized()
			var arc:Vector2=[Vector2(.012,.024),Vector2(-.017,.019),Vector2(-.024,-.006)][part-1]
			var goal:=sk.to_local(centre+Vector3(outward*arc.x,0,arc.y))-pose.origin
			if goal.length()<.002:continue
			var rotation:=Quaternion.IDENTITY.slerp(Quaternion(end,goal.normalized()),weight)
			pose.basis=Basis(rotation)*pose.basis
			sk.set_bone_global_pose(bone,pose)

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
	# The authored crouch draws the chest forward. Sit back at close
	# range, then follow the box out as it reaches the drop point.
	var shift := clampf(box_depth - .82, -.43, .19) if crate_transfer else .15
	pose.origin.z += shift * squat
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
	var turning := motion.current_animation == "Idle" and absf(steer) > .01
	steering = move_toward(steering, 1. if turning else 0., get_process_delta_time() * 6.)
	if steering > 0. and motion.current_animation == "Idle":
		# Opposite strokes during a turn in place. Blend in from the armrests.
		sweep = clampf(sweep + steer * get_process_delta_time() * .42, -.74, .74)
		for side in [".L", ".R"]:
			var sign_x := 1. if side == ".L" else -1.
			var angle := sign_x * (signf(sweep) * .63 - sweep)
			targets[side] = sk.to_global(Vector3(sign_x * .342, .325 + .266*cos(angle), -.016 + .266*sin(angle)))
		weight = smoothstep(0., 1., steering)
		return
	sweep = 0.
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
