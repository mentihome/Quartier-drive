extends SkeletonModifier3D
## Visual two-link leg solve for the controlled biped. The player capsule,
## inventory and navigation stay with the game. Only sample space in physics.

class Leg:
	var hip: int
	var knee: int
	var ankle: int
	var offset: float
	var planted := false
	var anchor := Vector3.ZERO
	var normal := Vector3.ZERO
	var surface := Vector3.ZERO
	var probe := Vector3.ZERO
	var goal := Vector3.ZERO
	var influence := 0.

var legs: Array[Leg] = []
var avatar: Node3D
var root_bone: int
var ray := PhysicsRayQueryParameters3D.new()
var clearance := 0.
var last_clip := ""
var pelvis := 0.
var setback := 0.

func bind(owner_avatar: Node3D, rig: Skeleton3D) -> bool:
	avatar = owner_avatar
	root_bone = rig.find_bone("root")
	if root_bone < 0:
		return false
	for side in [".R", ".L"]:
		var leg := Leg.new()
		leg.hip = rig.find_bone("upperleg01" + side)
		leg.knee = rig.find_bone("lowerleg01" + side)
		leg.ankle = rig.find_bone("foot" + side)
		if mini(leg.hip, mini(leg.knee, leg.ankle)) < 0:
			return false
		leg.offset = 0.5 if side == ".L" else 0.
		legs.append(leg)
	ray.exclude = [avatar.get_parent().get_rid()]
	ray.collision_mask = 1
	return true

func _enabled_for_pose() -> bool:
	return avatar.motion.active and avatar.world.life.zone == "outside" \
			and avatar.staged_clip.is_empty() and avatar.get_parent().is_on_floor() \
			and avatar.motion.current_animation in ["Idle", "Walk", "Run", "Carry", "Pickup", "PutDown", "Grill"]

func _physics_process(_delta: float) -> void:
	if not _enabled_for_pose():
		for leg in legs:
			leg.normal = Vector3.ZERO
		return
	var space := get_world_3d().direct_space_state
	for leg in legs:
		# Project the last ankle offset from the current controller position.
		# The render pass intersects this plane at the actual animated foot.
		var centre: Vector3 = avatar.model.global_position + leg.probe
		ray.from = centre + Vector3.UP * 0.32
		ray.to = centre - Vector3.UP * 0.4
		var hit := space.intersect_ray(ray)
		leg.normal = Vector3.ZERO
		if not hit.is_empty() and hit.normal.y > 0.78:
			leg.surface = hit.position
			leg.normal = hit.normal

func _process_modification() -> void:
	var sk := get_skeleton()
	if not sk or not _enabled_for_pose():
		last_clip = ""
		pelvis = 0.
		return
	var player: AnimationPlayer = avatar.motion
	var clip := player.current_animation
	var moving := clip == "Walk" or clip == "Run"
	var phase := player.current_animation_position / maxf(.001, player.current_animation_length)
	var half_stance := .15 if clip == "Run" else .25
	var origin: Vector3 = avatar.model.global_position
	if clearance == 0.:
		# A player can already be moving when the scene finishes loading.
		var ankle := legs[0].ankle
		var reference := sk.get_bone_global_pose(ankle) if clip == "Idle" else sk.get_bone_global_rest(ankle)
		clearance = clampf(sk.to_global(reference.origin).y - origin.y, .055, .16)
	# On a close lift bend at the hips. Move only the pelvis after choosing
	# the ankle targets, so the controller and planted shoes stay in place.
	setback = 0.
	if clip in ["Pickup", "PutDown"] and avatar.grip and avatar.grip.squat > 0. and avatar.held_mesh:
		var life = avatar.world.life
		var index: int = life.held if clip == "Pickup" else avatar.dropping
		if index >= 0 and life.items[index].id == "crate":
			var offset: Vector3 = avatar.to_local(avatar.held_mesh.global_position)
			var frontal := 1. - smoothstep(.16, .34, absf(offset.x))
			setback = avatar.grip.squat * frontal * clampf((.93 + offset.z) * 1.25, 0., .36)
	var lowering := 0.
	for leg in legs:
		var ankle := sk.to_global(sk.get_bone_global_pose(leg.ankle).origin)
		leg.probe = (ankle - origin) * Vector3(1, 0, 1)
		var t := absf(wrapf(phase - leg.offset, -.5, .5))
		var weight := 1. - smoothstep(half_stance - .025, half_stance + .095, t) if moving else 1.
		if leg.normal.is_zero_approx() or leg.surface.distance_squared_to(ankle) > .65:
			weight = 0.
		if last_clip != clip or weight == 0.:
			leg.planted = false
		var target := ankle
		if weight > 0.:
			if moving and weight > .95:
				if not leg.planted:
					leg.anchor = ankle
				leg.planted = true
			if leg.planted:
				# Release excessive twist on a reversal instead of crossing the knees.
				var delta := (leg.anchor - ankle) * Vector3(1, 0, 1)
				leg.anchor = ankle + delta.limit_length(.125)
				target = ankle.lerp(leg.anchor, weight)
			var y := leg.surface.y - leg.normal.dot((target - leg.surface) * Vector3(1, 0, 1)) / leg.normal.y
			y += avatar.ground.lift(target, y)
			var correction := clampf(y + clearance - ankle.y, -.115, .115)
			target.y += correction * weight
			lowering = maxf(lowering, -correction * weight)
		leg.goal = target
		leg.influence = weight
	last_clip = clip
	pelvis = move_toward(pelvis, minf(.063, lowering), get_process_delta_time() * .65)
	if pelvis > 0. or setback > 0.:
		var root := sk.get_bone_global_pose(root_bone)
		root.origin -= sk.global_basis.inverse() * Vector3.UP * pelvis
		root.origin.z -= setback
		sk.set_bone_global_pose(root_bone, root)
	for leg in legs:
		if leg.influence > 0.:
			_solve(sk, leg, sk.to_local(leg.goal), leg.influence)

func _solve(sk: Skeleton3D, leg: Leg, target: Vector3, weight: float) -> void:
	var thigh := sk.get_bone_global_pose(leg.hip)
	var shin := sk.get_bone_global_pose(leg.knee)
	var shoe := sk.get_bone_global_pose(leg.ankle)
	var a := thigh.origin.distance_to(shin.origin)
	var b := shin.origin.distance_to(shoe.origin)
	if minf(a, b) < .001 or target.is_equal_approx(thigh.origin): return
	var axis := (target - thigh.origin).normalized()
	var d := clampf(target.distance_to(thigh.origin), absf(a - b) + .0001, a + b - .0001)
	var along := (a*a - b*b + d*d) / (2.*d)
	var pole := Vector3.BACK
	if setback > 0.:
		pole.x = signf(thigh.origin.x) * setback * 4.1
	pole = pole.slide(axis).normalized()
	var knee := thigh.origin + axis * along + pole * sqrt(maxf(0., a*a - along*along))
	var aim := Quaternion((shin.origin - thigh.origin).normalized(), (knee - thigh.origin).normalized())
	thigh.basis = Basis(aim) * thigh.basis
	sk.set_bone_global_pose(leg.hip, thigh)
	shin = sk.get_bone_global_pose(leg.knee)
	var foot := sk.get_bone_global_pose(leg.ankle)
	aim = Quaternion((foot.origin - shin.origin).normalized(), (thigh.origin + axis*d - shin.origin).normalized())
	shin.basis = Basis(aim) * shin.basis
	sk.set_bone_global_pose(leg.knee, shin)
	foot = sk.get_bone_global_pose(leg.ankle)
	var normal := (sk.global_basis.inverse() * leg.normal).normalized()
	foot.basis = Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, normal), weight)) * shoe.basis
	sk.set_bone_global_pose(leg.ankle, foot)
