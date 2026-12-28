extends "res://tests/world_corridor.gd"
# Synthetic rig for optional caster support. No cast assets needed.
const Wheels = preload("res://scripts/chair_wheels.gd")

func add_hub(sk: Skeleton3D, label: String, point: Vector3):
	var bone := sk.add_bone(label)
	sk.set_bone_rest(bone, Transform3D(Basis(Vector3.RIGHT, -PI / 2.), point))

func synthetic():
	var sk := Skeleton3D.new()
	root.add_child(sk)
	var wheels := Wheels.new()
	for side in ["L","R"]:
		var sign_x := 1. if side == "L" else -1.
		add_hub(sk, "Wheel"+side, Vector3(.3 * sign_x, .32, 0.))
	assert(wheels.bind(sk))
	for side in ["L","R"]:
		var sign_x := 1. if side == "L" else -1.
		add_hub(sk, "Fork"+side, Vector3(.27 * sign_x, .16, .4))
		if side == "L": add_hub(sk, "CasterL", Vector3(.27, .08, .38))
	assert(not wheels.bind(sk))
	add_hub(sk, "CasterR", Vector3(-.27, .08, .38))
	sk.reset_bone_poses()
	assert(wheels.bind(sk))
	sk.add_child(wheels)
	sk.scale = Vector3.ONE * .8
	sk.position = Vector3(8, .02, 6)
	wheels._process_modification()
	var left = wheels._sides[0]
	var right = wheels._sides[1]
	assert(is_zero_approx(left.drive) and is_zero_approx(right.roll))
	# A complete rear revolution should drive four front revolutions.
	var travelled := 0.
	var turned := 0.
	for frame in 90:
		var start: float = left.drive
		var angle: float = left.roll
		sk.position.z += .8 * .32 * TAU / 90.
		wheels._process_modification()
		travelled += angle_difference(start, left.drive)
		turned += angle_difference(angle, left.roll)
		assert(is_zero_approx(left.swivel))
	assert(absf(travelled - TAU) < .001 and absf(turned - 4. * TAU) < .002)
	var before_l: float = left.drive
	var before_r: float = right.drive
	for step in 30:
		sk.rotate_y(.02)
		wheels._process_modification()
	assert(absf(angle_difference(before_l, left.drive) + .6 * .3 / .32) < .0002)
	assert(absf(angle_difference(before_r, right.drive) - .6 * .3 / .32) < .0002)
	assert(left.swivel > PI / 2. and right.swivel > .7 and right.swivel < PI / 2.)
	var stopped := sk.get_bone_global_pose(left.caster)
	var hub := sk.get_bone_global_pose(left.rear)
	# Neither a stop nor a teleport through a scene transition spins the wheels.
	for shift in [Vector3.ZERO, Vector3.UP * .02, Vector3(5, 0, 8)]:
		sk.position += shift
		wheels._process_modification()
		assert(stopped.is_equal_approx(sk.get_bone_global_pose(left.caster)))
		assert(hub.is_equal_approx(sk.get_bone_global_pose(left.rear)))
	print("Revolutions rear ", travelled/TAU, " caster ", turned/TAU, " fork angles ", left.swivel, " ",right.swivel)
	sk.free()

# Measure the actual pose after all modifiers. A synthetic test alone would
# also pass if an avatar stopped installing the modifier on a model swap.
class Meter extends SkeletonModifier3D:
	var previous: Quaternion
	var start_point: Vector3
	var end_point: Vector3
	var samples := 0
	var arc := 0.

	func _process_modification():
		var sk := get_skeleton()
		var hub := sk.find_bone("WheelL")
		var q := sk.get_bone_global_pose(hub).basis.get_rotation_quaternion()
		if samples > 0:
			var step := Basis(q * previous.inverse()) * Vector3.UP
			arc += atan2(step.z, step.y) * sk.get_bone_global_rest(hub).origin.y * sk.global_basis.get_scale().x
		else:
			start_point = sk.global_position
		end_point = sk.global_position
		previous = q
		samples += 1

func run():
	synthetic()
	await start()
	summer.film.finish()
	summer.state.minutes = 915
	for i in 12: await process_frame
	var meter := Meter.new()
	w.npcs[6].node.skeleton.add_child(meter)
	for i in 28: await process_frame
	var delta := meter.end_point - meter.start_point
	var distance := Vector2(delta.x, delta.z).length()
	print("Track ", distance, " tyre ", meter.arc, " samples ", meter.samples)
	assert(distance > .65 and absf(distance - meter.arc) < .005)
	w.queue_free()
	for i in 2: await process_frame
	print("WHEELS PASS")
	quit()
