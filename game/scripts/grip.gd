extends SkeletonModifier3D

# World-space palm targets. The modifier only changes the rendered pose.
var targets := {}
var contacts := {}
var rings := {}
var mic_post := Vector3.INF
var motion: AnimationPlayer
var grate_y := -INF
## Fitted palm clearance in the tong frame, metres along X and Z.
var tong_adjust:=Vector2.ZERO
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
	var tong := Basis.IDENTITY
	var grilling := false
	if not sk:
		return
	if motion:
		weight = 0
		if motion.current_animation=="Grill":
			var handle:=sk.find_bone("Tongs")
			if handle<0:return
			# Wait for the tool to unfold before acquiring it during a cross-fade.
			var tool:=sk.get_bone_global_pose(handle)
			var surface := grate_y
			var bowl := sk.find_bone("Barbecue")
			if is_finite(grate_y):
				# The public rig includes a portable barbecue. At the fixed
				# station keep the tongs and food, fold only the spare bowl.
				if bowl>=0:
					var rest:=sk.get_bone_global_pose(bowl)
					rest.basis=Basis.IDENTITY.scaled(Vector3.ONE*.0001)
					rest.origin=tool.origin
					sk.set_bone_global_pose(bowl,rest)
			elif bowl >= 0:
				# The portable rack sits 855 mm above its local origin.
				var rack := sk.get_bone_global_pose(bowl)
				surface = sk.to_global(rack * Vector3(0, 0, .855)).y
			if is_finite(surface):
				# Include the lower end of the wing as the tongs turn
				# upright. Project its length through the actor scale.
				var tip := sk.to_global(tool * Vector3(0, -.23, 0))
				var vertical := absf((sk.global_basis * tool.basis.y).y)
				var clearance := maxf(.032, .059 * vertical + .003)
				var lift := maxf(0., surface + clearance - tip.y)
				tool.origin+=sk.global_basis.inverse()*Vector3.UP*lift
				sk.set_bone_global_pose(handle,tool)
			grilling = tool.basis.y.length() > .01 and sk.find_bone("finger5-1.R") >= 0 and sk.find_bone("finger2-1.R") >= 0
			var anchor := tool.origin
			if grilling:
				tong = _handle_frame(tool.basis.y)
				# The palm sits outside both rails. Follow the narrower
				# cross section by 3 mm as the tool turns.
				var turn := tool.basis.x.normalized().x
				anchor += tong * Vector3(.023+tong_adjust.x, .009, .047 + tong_adjust.y + .003 * turn * turn)
			targets={".R":sk.to_global(anchor)}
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
		var mic: bool = mic_post.is_finite() and side == ".R"
		var orient_wrist := crate_transfer or grilling or mic
		if orient_wrist:
			var desired: Basis
			if mic:
				desired = Basis.looking_at(sk.global_basis.inverse() * Vector3(-.1, .08, -1.), Vector3.UP)
			elif grilling:
				# Diagonal power grip keeps the wrist in line with the arm.
				var lean := tong * Basis(Vector3.BACK, -.60)
				desired = Basis.looking_at(lean.x, lean.y)
			else:
				# Leave room for the wrist over the near corner on a long set-down.
				var tilt := .19 * squat * smoothstep(.78, .98, box_depth)
				desired = Basis.looking_at(Vector3(-tilt if side == ".L" else tilt, -.45, 1.), Vector3.UP)
			var local_palm := wrist_basis.inverse() * (palm - hand)
			wrist_basis = _grasp_basis(sk, side, hand, palm, wrist_basis, desired)
			goal -= wrist_basis * local_palm
		if crate_transfer:
			# Keep the wrist outside the knee until it reaches the handle.
			var near := 1. - smoothstep(.50, .73, box_depth)
			var arc := lerpf(weight, weight * weight * weight, near * squat)
			var withdraw := sin(PI * smoothstep(.64, 1., weight))
			goal += outward * a * (.66 * sin(PI * arc) + .135 * withdraw)
		var axis := (goal - shoulder).normalized()
		var b := mid.distance_to(hand if orient_wrist else palm)
		if grilling:
			# At full extension pull the two props back together, without
			# stretching either arm bone or moving the player.
			var vec := goal - shoulder
			var correction := (vec.limit_length(a + b - .01) - vec) * weight
			if not correction.is_zero_approx():
				goal += correction
				targets[side] += sk.global_basis * correction
				for item in ["Tongs", "Wing"]:
					var id := sk.find_bone(item)
					if id < 0: continue
					var obj := sk.get_bone_global_pose(id)
					obj.origin += correction
					sk.set_bone_global_pose(id, obj)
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
			var bias := .74 * sqrt(weight) if crate_transfer else .41
			var offset := mid - shoulder + outward * a * bias
			if crate_transfer:
				# Steer the elbow out of the knee's path while the wrist
				# closes on the rail. The palm target stays fixed.
				var low := smoothstep(.53, .97, squat) * (1. - smoothstep(.50, .73, box_depth))
				offset += (outward * .81 + Vector3.UP * .42) * a * low * smoothstep(.65, .94, weight)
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
		if orient_wrist:
			now = sk.get_bone_global_pose(wrist).origin
		_aim(sk, elbow, now-new_mid, shoulder+axis*distance-new_mid)
		if orient_wrist:
			var pose := sk.get_bone_global_pose(wrist)
			pose.basis = wrist_basis
			sk.set_bone_global_pose(wrist, pose)
			if mic:
				_wrap_mic(sk)
			elif grilling:
				_wrap_tongs(sk, tong, sk.get_bone_global_pose(sk.find_bone("Tongs")).origin)
			else:
				_curl_fingers(sk, side, outward)
		contacts[side] = sk.to_global(sk.get_bone_global_pose(finger).origin.lerp(sk.get_bone_global_pose(wrist).origin, 0.23))

		if rings.has(side):
			var handle = rings[side]
			if handle is Transform3D:
				_close_hand(sk,side,handle.origin,handle.basis)
			else:
				_close_hand(sk,side,handle)

# World-space joint guides in metres for the 16 mm radius stage post
# (tools/model_show.py). Fingers close on the audience side, thumb behind.
const MIC_THUMB := [Vector3(.012, .04, .049), Vector3(-.019, .048, .028), Vector3(-.034, .043, .005)]
const MIC_ARC := [Vector2(.019, -.031), Vector2(-.022, -.028), Vector2(-.038, -.012)]

func _wrap_mic(sk: Skeleton3D) -> void:
	var local := sk.global_basis.inverse()
	for digit in range(1, 6):
		for part in range(1, 4):
			var bone := sk.find_bone("finger%d-%d.R" % [digit, part])
			if bone < 0: break
			var pose := sk.get_bone_global_pose(bone)
			var point := sk.to_global(pose.origin) - mic_post
			var aim: Vector3 = MIC_THUMB[part-1]
			if digit > 1:
				var arc: Vector2 = MIC_ARC[part-1]
				if digit == 5: arc.y -= .008
				aim = Vector3(arc.x, point.y, arc.y)
			var target := local * (aim - point)
			if target.length_squared() > .000001:
				_aim(sk, bone, pose.basis.y, target)

# Frame fixed to the long axis of the tongs. The two rails exchange
# sides when the food turns. Do not flip the wrist with them.
func _handle_frame(axis: Vector3) -> Basis:
	var along := axis.normalized()
	var reference := Vector3.UP if absf(along.x) > .99 else Vector3.RIGHT
	var across := reference.slide(along).normalized()
	var level := Basis(across, along, across.cross(along))
	return level * Basis(Vector3.UP, -.85)

# Local joint guides in metres. The thumb opposes the fingertips.
# Fan the shorter fingers outward to clear the flared end of the grip.
func _wrap_tongs(sk: Skeleton3D, frame: Basis, centre: Vector3) -> void:
	for digit in range(1, 6):
		var u := (digit - 2.) / 3.
		for part in range(1, 4):
			var bone := sk.find_bone("finger%d-%d.R" % [digit, part])
			if bone < 0: break
			var pose := sk.get_bone_global_pose(bone)
			var point := frame.transposed() * (pose.origin - centre)
			var aim: Vector3
			if digit == 1:
				match part:
					1: aim = Vector3(-.056, .070, .028)
					2: aim = Vector3(-.046, .051, -.024)
					3: aim = Vector3(-.018, .036, -.029)
			else:
				var y := .027 - .061*u
				match part:
					1: aim = Vector3(.042 + .044*u*u*u, y, .009)
					2: aim = Vector3(.030 + .031*u*u, y, -.024)
					3: aim = Vector3(.024*u, y, -.030)
			if aim.is_equal_approx(point): break
			var delta := Quaternion(pose.basis.y.normalized(), frame * (aim - point).normalized())
			pose.basis = Basis(Quaternion.IDENTITY.slerp(delta, weight)) * pose.basis
			sk.set_bone_global_pose(bone, pose)

# Match the knuckle line to the grip. Blend before
# solving the elbow so the wrist still places the palm on target.
func _grasp_basis(sk: Skeleton3D, side: String, hand: Vector3, palm: Vector3, base: Basis, desired: Basis) -> Basis:
	var index := sk.find_bone("finger2-1" + side)
	var little := sk.find_bone("finger5-1" + side)
	if mini(index, little) < 0 or hand.is_equal_approx(palm): return base
	var line := sk.get_bone_global_pose(index).origin - sk.get_bone_global_pose(little).origin
	var direction := (palm - hand).normalized()
	if direction.cross(line).length_squared() < .000001: return base
	var current := Basis.looking_at(direction, line)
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

# Bend the fingers around the wire's local Y axis. Existing vertical
# handles keep the identity frame. Pilot rigs may lack individual joints.
func _close_hand(sk:Skeleton3D,side:String,ring:Vector3,frame:=Basis.IDENTITY):
	var outward:=1. if side==".L" else -1.
	for digit in range(2,6):
		var joint:=sk.find_bone("finger%d-1%s"%[digit,side])
		if joint<0:continue
		var start:=sk.to_global(sk.get_bone_global_pose(joint).origin)
		var centre:=ring+frame.y*(start-ring).dot(frame.y)
		for part in [1,2,3]:
			var bone:=sk.find_bone("finger%d-%d%s"%[digit,part,side])
			if bone<0:break
			var pose:=sk.get_bone_global_pose(bone)
			var end:=pose.basis.y.normalized()
			var arc:Vector2=[Vector2(.012,.024),Vector2(-.017,.019),Vector2(-.024,-.006)][part-1]
			var goal:=sk.to_local(centre+frame*Vector3(outward*arc.x,0,arc.y))-pose.origin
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
	# A deeper squat at the long side needs slightly more forward lean
	# to reach both rails without locking the elbows.
	var lean := 1.6
	if crate_transfer:
		lean += .10 * (1. - smoothstep(.405, .50, box_depth))
		# Follow the last centimetres of the set-down with the chest.
		lean += .20 * smoothstep(.84, .99, box_depth)
	_rotate(sk,"spine05",angle*lean)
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
