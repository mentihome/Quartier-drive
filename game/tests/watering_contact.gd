extends "res://tests/world_corridor.gd"

var garden
var samples := 0
var peak := 0.
var running := false
var spraying := false

func activate(repeat := false):
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	key.echo = repeat
	w._unhandled_input(key)

func enter(role: int):
	if w.selected != role:
		w._open_menu()
		w._select(role - w.selected)
		w.menu.enter.pressed.emit()
		for tick in 4: await physics_frame
		assert(w.selected == role)
		summer.film.finish()
	garden.bloom = 0.
	w.player.position = garden.ground(garden.TOUCH[4] + Vector2(.17 * (role-2), 0.), .91)
	w.heading = PI if role % 2 == 0 else -2.95
	w.avatar.rotation.y = .65 * role
	for tick in 12: await physics_frame
	var option: Dictionary = game.nearest()
	assert(option.kind == "garden" and option.index == 4)

# Read the two solved hand positions at the same instant as the can.
func sample():
	var grip = w.avatar.grip
	if not running or grip.weight < .9999: return
	var can: MeshInstance3D = garden.can
	for side in [".L", ".R"]:
		var ring: Transform3D = grip.rings[side]
		var model := Vector3(0., .499, 0.) if side == ".L" else Vector3(-.25145, .24902, 0.)
		assert(can.to_global(model).distance_to(ring.origin) < .001)
		var palm: Vector3 = grip.contacts[side]
		peak = maxf(peak, palm.distance_to(grip.targets[side]))
		assert(palm.distance_to(ring.origin) < .036)
		samples += 1
	if garden.spray.emitting:
		spraying = true
		var axis := can.global_basis * Vector3(.218, .242, 0.).normalized()
		assert(axis.y < 0. and axis.dot(garden.spray.direction) > .999)
		var nozzle := can.to_global(Vector3(.465, .393, 0.)) + axis * .05
		assert(nozzle.distance_to(garden.spray.global_position) < .001)
		assert(not w.action_button.visible)
		# Follow the central stream until it crosses the flower height.
		var spray: CPUParticles3D = garden.spray
		var drop := nozzle
		var speed := spray.direction.normalized() * (spray.initial_velocity_min + spray.initial_velocity_max) * .5
		var flower: Vector3 = garden.sprout.global_position
		assert(drop.y > flower.y)
		for i in 34:
			drop += speed * .01
			speed += spray.gravity * .01
			if drop.y <= flower.y: break
		assert(drop.y <= flower.y and drop.distance_to(flower) < .115)
		assert(w.camera.is_position_in_frustum(nozzle))
		assert(w.camera.is_position_in_frustum(garden.sprout.global_position))

# Validate the handle axes against the imported mesh, not just the rig.
func check_model():
	var mesh: Mesh = garden.can.mesh
	var refs = [garden.pour.TOP, garden.pour.SIDE, garden.pour.ROSE]
	var gaps := [INF, INF, INF]
	for surface in mesh.get_surface_count():
		var vertices: PackedVector3Array = mesh.surface_get_arrays(surface)[Mesh.ARRAY_VERTEX]
		for v in vertices:
			for i in 3: gaps[i] = minf(gaps[i], v.distance_to(refs[i]))
	print("CAN MESH ", gaps)
	assert(absf(gaps[0] - .017) < .002 and absf(gaps[1] - .016) < .002)
	assert(gaps[2] < .052)

func released():
	assert(not game.watering() and not garden.spray.emitting)
	assert(w.avatar.grip.weight == 0. and w.avatar.grip.squat == 0.)
	assert(w.avatar.grip.rings.is_empty() and w.avatar.grip.targets.is_empty())
	assert(garden.can.basis.is_equal_approx(Basis.IDENTITY))

func run():
	await start()
	summer.film.finish()
	summer.state.step = 32
	summer.refresh()
	garden = w.detail.gardens
	check_model()
	var at_rest: Transform3D = garden.can.transform
	var wallets: Array = summer.state.wallet.duplicate()
	await enter(0)
	activate()
	activate(true)
	assert(game.watering() and not game.can_move())
	activate()
	assert(not game.watering() and game.can_move())
	activate()
	for tick in 220:
		if garden.pour.elapsed > 1.1: break
		await physics_frame
	assert(w.avatar.grip.weight == 1. and garden.bloom == 0.)
	w._open_menu()
	released()
	assert(garden.can.transform == at_rest)
	w.menu.enter.pressed.emit()
	for tick in 4: await physics_frame
	for role in 6:
		await enter(role)
		var begin := samples
		var signal_hand = w.avatar.grip.modification_processed
		signal_hand.connect(sample)
		spraying = false
		running = true
		if role % 2 == 0: activate()
		else: w.action_button.pressed.emit()
		assert(game.watering())
		for tick in 440:
			if not game.watering(): break
			await physics_frame
		running = false
		signal_hand.disconnect(sample)
		released()
		assert(spraying and garden.bloom > 0. and garden.can.transform == at_rest)
		assert(samples - begin >= 72 and peak < .005)
		assert(game.can_move() and summer.state.wallet == wallets and summer.current()[0] == "M15")
		activate()
		assert(not game.watering())
		print("CAN ROLE ", role, " samples ", samples - begin, " peak ", peak)
	w.queue_free()
	for tick in 4: await process_frame
	print("WATERING PASS ", samples, " palm targets, peak ", peak)
	quit()
