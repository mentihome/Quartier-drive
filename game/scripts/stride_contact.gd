extends SkeletonModifier3D
## Visual two-link leg solve for the controlled biped. The player capsule,
## inventory and navigation stay with the game. Only sample space in physics.

const Steps = preload("res://scripts/stage_steps.gd")

const MAX_DROP := .063

class Leg:
	var hip: int
	var knee: int
	var ankle: int
	var offset: float
	var sole_axis: Vector3
	var shoe_rest: Basis
	var planted := false
	var anchor := Vector3.ZERO
	var normal := Vector3.ZERO
	var surface := Vector3.ZERO
	var probe := Vector3.ZERO
	var goal := Vector3.ZERO
	var influence := 0.
	var twist := 0.
	var rise := 0.

var legs: Array[Leg] = []
var avatar: Node3D
var root_bone: int
var ray := PhysicsRayQueryParameters3D.new()
var clearance := 0.
var last_clip := ""
var pelvis := 0.
var knee_out := 0.
var sweep := 0.
var previous_yaw := NAN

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
		leg.shoe_rest = rig.get_bone_global_rest(leg.ankle).basis.inverse()
		leg.sole_axis = leg.shoe_rest.z
		leg.offset = 0.5 if side == ".L" else 0.
		legs.append(leg)
	ray.exclude = [avatar.get_parent().get_rid()]
	ray.collision_mask = 1
	return true

func _enabled_for_pose() -> bool:
	return avatar.controlled and avatar.motion.active and avatar.world.life.zone == "outside" \
			and avatar.staged_clip.is_empty() and avatar.get_parent().is_on_floor() \
			and avatar.motion.current_animation in ["Idle", "Walk", "Run", "Carry", "Pickup", "PutDown", "Grill"]

func _physics_process(_delta: float) -> void:
	if not _enabled_for_pose():
		for leg in legs:
			leg.normal = Vector3.ZERO
		return
	var space := get_world_3d().direct_space_state
	for leg in legs:
		# The ankle can cross a ledge while the planted foot is still on
		# the ramp. Sample the support under the anchor until toe-off.
		var centre: Vector3 = avatar.model.global_position + leg.probe
		if leg.planted and leg.influence > .95 and last_clip == avatar.motion.current_animation:
			var delta := (leg.anchor - centre) * Vector3(1, 0, 1)
			if delta.length_squared() < .36 * .36:
				centre += delta
		ray.from = centre + Vector3.UP * 0.32
		ray.to = centre - Vector3.UP * 0.4
		var hit := space.intersect_ray(ray)
		leg.normal = Vector3.ZERO
		if not hit.is_empty() and hit.normal.y > 0.78:
			leg.surface = hit.position
			leg.normal = hit.normal
			if hit.collider is Steps:
				leg.surface.y = hit.collider.tread(centre)
				leg.normal = Vector3.UP

# Follow the actual physics turn, including partial first / last frames.
# Each foot keeps its last heading until its next swing. The final pair
# have to land facing the pickup before Grip starts lowering the hips.
func _turn_steps(idle: bool) -> float:
	var yaw := avatar.rotation.y
	var start := yaw if is_nan(previous_yaw) else previous_yaw
	previous_yaw = yaw
	var life = avatar.world.life
	var item: int = life.crate_approach.index if idle else -1
	for leg in legs:
		leg.twist = 0.
		leg.rise = 0.
	if item < 0:
		sweep = 0.
		return 0.
	var offset: Vector3 = life.items[item].node.global_position - avatar.global_position
	var goal := atan2(-offset.x, -offset.z)
	var left := angle_difference(yaw, goal)
	if absf(left) < .005 or Vector2(offset.x, offset.z).length_squared() < .0001:
		sweep = 0.
		return 0.
	if sweep == 0.:
		sweep = angle_difference(start, goal)
	if absf(sweep) < .32: return 0.
	var steps := maxi(2, ceili(absf(sweep) / .8))
	var progress := clampf(1. - left / sweep, 0., 1.) * steps
	var side := 0 if sweep < 0. else 1
	for leg in legs:
		leg.twist = left - sweep
	for i in steps:
		var leg := legs[side]
		var t := smoothstep(0., 1., progress - i)
		var landing := 1. if i >= steps - 2 else (i + 1.5) / steps
		leg.twist = lerpf(leg.twist, left + (landing - 1.) * sweep, t)
		leg.rise += .055 * 4. * t * (1. - t) * minf(1., absf(sweep))
		side = 1 - side
	return (legs[0].rise - legs[1].rise) * .34

# A hard return can reach the swing foot before the blend from Run
# to Football is complete. Keep the capsule, match and clip clock intact.
# Approximate the trainer from heel to toe in its rest axes. The sole
# must not be pushed through the pitch when the ball passes above it.
func _clear_return(sk: Skeleton3D) -> void:
	var match_game = avatar.world.life.football
	if not match_game or not match_game.active or not match_game.squad: return
	if not is_instance_valid(match_game.ball) or not match_game.ball.mesh is SphereMesh: return
	if not match_game.squad.cushioning:
		var velocity: Vector2 = match_game.ball_velocity
		if velocity.length_squared() <= match_game.squad.CONTROL_SPEED ** 2: return
		var relative: Vector3 = match_game.ball.global_position - avatar.global_position
		if velocity.dot(Vector2(relative.x, relative.z)) >= 0.: return
	var ball: Vector3 = match_game.ball.global_position
	var radius: float = match_game.ball.mesh.radius
	if ball.distance_squared_to(avatar.global_position) > 1.6: return
	for leg in legs:
		var shoe := sk.get_bone_global_pose(leg.ankle)
		var ankle := sk.to_global(shoe.origin)
		var frame := sk.global_basis * shoe.basis * leg.shoe_rest
		var heel := ankle + frame * Vector3(0, -.032, -.046)
		var toe := ankle + frame * Vector3(0, -.046, .143)
		var gap := Geometry3D.get_closest_point_to_segment(ball, heel, toe) - ball
		var reach := radius + frame.x.length() * .065
		if gap.length_squared() >= reach * reach: continue
		if gap.y < 0.:
			reach = sqrt(maxf(0., reach * reach - gap.y * gap.y))
			gap.y = 0.
		if gap.is_zero_approx(): continue
		var shift := gap.normalized() * minf(.13, reach - gap.length())
		_solve(sk, leg, sk.to_local(ankle + shift), 1., false)

func _process_modification() -> void:
	var sk := get_skeleton()
	if not sk or not _enabled_for_pose():
		last_clip = ""
		pelvis = 0.
		sweep = 0.
		previous_yaw = NAN
		if sk and avatar.controlled and avatar.motion.active and avatar.world.life.zone == "football":
			_clear_return(sk)
		return
	var player: AnimationPlayer = avatar.motion
	var clip := player.current_animation
	var moving := clip == "Walk" or clip == "Run"
	var lifting: bool = clip in ["Pickup", "PutDown"] and avatar.grip.crate_transfer
	var phase := player.current_animation_position / maxf(.001, player.current_animation_length)
	var half_stance := .15 if clip == "Run" else .25
	var origin: Vector3 = avatar.model.global_position
	if clearance == 0.:
		# A player can already be moving when the scene finishes loading.
		var ankle := legs[0].ankle
		var reference := sk.get_bone_global_pose(ankle) if clip == "Idle" else sk.get_bone_global_rest(ankle)
		clearance = clampf(sk.to_global(reference.origin).y - origin.y, .055, .16)
	var course = avatar.world.life.course
	if course.riding and course.rig.visible:
		last_clip = ""
		pelvis = 0.
		knee_out = 0.
		previous_yaw = NAN
		for leg in legs:
			leg.planted = false
			leg.goal = course.ankle(leg.offset > 0., clearance)
			leg.normal = course.rig.global_basis.y
			_solve(sk, leg, sk.to_local(leg.goal), 1.)
		return
	# Grip already moved the pelvis before the leg solve. Leave space for
	# the box by guiding the knees out, without shifting the pelvis twice.
	knee_out = 0.
	if lifting:
		# Excessive splay puts the outer thigh in the path of the forearm.
		knee_out = avatar.grip.squat * clampf(.97 - avatar.grip.box_depth, 0., .20)
	var shift := _turn_steps(clip == "Idle")
	var lowering := absf(shift)
	var stairs: Steps = avatar.world.detail.stage_stairs
	for leg in legs:
		var foot := sk.get_bone_global_pose(leg.ankle)
		var ankle := sk.to_global(foot.origin)
		leg.probe = (ankle - origin) * Vector3(1, 0, 1)
		var t := absf(wrapf(phase - leg.offset, -.5, .5))
		var weight := 1. - smoothstep(half_stance - .025, half_stance + .095, t) if moving else 1.
		if leg.normal.is_zero_approx() or leg.surface.distance_squared_to(ankle) > .65:
			weight = 0.
		if last_clip != clip or weight == 0.:
			leg.planted = false
		var target := ankle
		if weight > 0.:
			if leg.twist != 0. or leg.rise > 0.:
				leg.probe = leg.probe.rotated(Vector3.UP, leg.twist)
				target = origin + leg.probe
				target.y = ankle.y + leg.rise
			if (moving or lifting) and weight > .95:
				if not leg.planted:
					leg.anchor = ankle
				leg.planted = true
			if leg.planted:
				# Release excessive twist on a reversal instead of crossing the knees.
				var delta := (leg.anchor - ankle) * Vector3(1, 0, 1)
				leg.anchor = ankle + delta.limit_length(.36 if lifting else .125)
				target = ankle.lerp(leg.anchor, weight)
			var y := leg.surface.y - leg.normal.dot((target - leg.surface) * Vector3(1, 0, 1)) / leg.normal.y
			y += avatar.ground.lift(target, y)
			# During a gait blend the shoe can still point down at heel strike.
			# Use the lower end of the sole, with a longer lever toward the toes.
			# _solve adds the slope alignment afterwards.
			var pitch := (foot.basis * leg.sole_axis).y
			var lift := minf(.044, maxf(-pitch * .144, pitch * .046))
			var correction := clampf(y + clearance + lift - ankle.y, -.22, .115)
			target.y += correction * weight
			lowering = maxf(lowering, -correction * weight)
		# The pelvis can drop after this pass. Solve the swing foot too
		# if that drop would put it below the front of a wooden tread.
		if (is_instance_valid(stairs)
				and absf(target.z - stairs.base.z - Steps.FIRST) < 1.4
				and absf(target.x - stairs.base.x) < Steps.WIDTH * .5 + .5):
			var basis := _shoe_basis(sk, leg, foot.basis, 1.)
			var sole := (sk.global_basis * basis * leg.shoe_rest).orthonormalized()
			var offset := stairs.sole_lift(target, sole, clearance)
			if offset > -MAX_DROP - .002:
				target.y += maxf(0., offset)
				weight = 1.
		leg.goal = target
		leg.influence = weight
	last_clip = clip
	pelvis = move_toward(pelvis, minf(MAX_DROP, lowering), get_process_delta_time() * .65)
	if pelvis > 0. or shift != 0.:
		var root := sk.get_bone_global_pose(root_bone)
		root.origin += Vector3.RIGHT * shift - sk.global_basis.inverse() * Vector3.UP * pelvis
		sk.set_bone_global_pose(root_bone, root)
	for leg in legs:
		if leg.influence > 0.:
			_solve(sk, leg, sk.to_local(leg.goal), leg.influence)

func _solve(sk: Skeleton3D, leg: Leg, target: Vector3, weight: float, grounded := true) -> void:
	var thigh := sk.get_bone_global_pose(leg.hip)
	var shin := sk.get_bone_global_pose(leg.knee)
	var shoe := sk.get_bone_global_pose(leg.ankle)
	var a := thigh.origin.distance_to(shin.origin)
	var b := shin.origin.distance_to(shoe.origin)
	if minf(a, b) < .001 or target.is_equal_approx(thigh.origin): return
	var axis := (target - thigh.origin).normalized()
	var d := clampf(target.distance_to(thigh.origin), absf(a - b) + .0001, a + b - .0001)
	var along := (a*a - b*b + d*d) / (2.*d)
	var pole := Vector3.BACK.rotated(Vector3.UP, leg.twist * .65)
	if not grounded:
		pole = shin.origin - thigh.origin
	elif knee_out > 0.:
		pole.x = signf(thigh.origin.x) * knee_out
	pole = pole.slide(axis).normalized()
	if pole.is_zero_approx(): return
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
	foot.basis = _shoe_basis(sk, leg, shoe.basis, weight) if grounded else shoe.basis
	sk.set_bone_global_pose(leg.ankle, foot)

func _shoe_basis(sk: Skeleton3D, leg: Leg, basis: Basis, weight: float) -> Basis:
	var turn := Basis(Vector3.UP, leg.twist) * basis
	if leg.normal.is_zero_approx(): return turn
	var normal := (sk.global_basis.inverse() * leg.normal).normalized()
	return Basis(Quaternion.IDENTITY.slerp(Quaternion(Vector3.UP, normal), weight)) * turn
