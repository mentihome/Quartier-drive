extends "res://tests/world_corridor.gd"

# Only set starting positions between attempts. From E to lift, use the
# normal action and player controller, including on the blocked approach.
var box: Dictionary
var mesh: MeshInstance3D

func prepare(distance: float, yaw: float):
	box.node.position = box.home
	box.node.rotation.y = 0.
	box.angle = 0.
	w.player.position = w._ground_point(box.home.x, box.home.z + distance, .91)
	w.avatar.rotation.y = deg_to_rad(yaw)
	for i in 12: await physics_frame
	assert(game.held == -1 and game.nearest().get("kind") == "item" and game.nearest().get("index") == 0)

func approach():
	w._do_action()
	assert(game.held < 0 and game.crate_approach.index == 0)
	var rate := Engine.physics_ticks_per_second
	for i in rate * 3:
		var last: Vector3 = w.player.position
		var yaw: float = w.avatar.rotation.y
		await physics_frame
		var moved: Vector3 = w.player.position - last
		assert(Vector2(moved.x, moved.z).length() <= 2. / rate)
		assert(absf(angle_difference(yaw, w.avatar.rotation.y)) <= 6.01 / rate)
		if game.crate_approach.index < 0: return
	assert(false, "Approach did not stop")

func obstacle(z: float) -> StaticBody3D:
	var wall := StaticBody3D.new()
	var collider := CollisionShape3D.new()
	var size := BoxShape3D.new()
	size.size = Vector3(2., 2., .05)
	collider.shape = size
	wall.add_child(collider)
	w.add_child(wall)
	wall.position = box.home + Vector3(0., .6, z)
	return wall

func run():
	await start()
	w.ambience.stop()
	summer.film.finish()
	box = game.items[0]
	mesh = box.node.get_child(0)
	var step: int = summer.state.step
	await prepare(2.4, 140.)
	w._do_action()
	for i in 8: await physics_frame
	assert(game.held < 0 and game.crate_approach.index == 0)
	w._do_action()
	assert(not game.crate_approach.busy() and game.held < 0)
	w._do_action()
	w._open_menu()
	assert(not game.crate_approach.busy() and game.Saves.restore().held == -1)
	w.menu.enter.pressed.emit()
	for i in 6: await physics_frame
	summer.film.finish()

	for block in [[.79, .32], [2.4, 1.4]]:
		await prepare(block[0], 0.)
		var wall := obstacle(block[1])
		for i in 4: await physics_frame
		await approach()
		assert(game.held == -1 and not game.crate_approach.busy())
		assert(box.node.position.is_equal_approx(box.home))
		wall.queue_free()
		await physics_frame

	for entry in [[.50, 140.], [.79, 60.], [1.45, 140.], [2.4, -90.]]:
		await prepare(entry[0], entry[1])
		await approach()
		assert(game.held == 0 and absf(angle_difference(w.avatar.rotation.y, 0.)) < .006)
		var peak := 0.
		var samples := 0
		for j in 42:
			await process_frame
			var grip = w.avatar.grip
			if grip.weight < .999: continue
			for side in [".L", ".R"]:
				peak = maxf(peak, grip.targets[side].distance_to(grip.contacts[side]))
				samples += 1
		print("CRATE APPROACH ", entry, " hands ", samples, " peak ", peak)
		assert(samples > 30 and peak < .005)
		# The journal's quarter turn must turn the geometry and the grips.
		game.journal()
		var button: Button
		for choice in game.dialog_box.get_children():
			if choice is Button and choice.text == "Gegenstand drehen": button = choice
		assert(button)
		button.pressed.emit()
		for j in 4: await process_frame
		assert(absf(mesh.global_basis.x.z) > .99)
		for side in [".L", ".R"]:
			var palm := mesh.to_local(w.avatar.grip.contacts[side])
			assert(absf(absf(palm.z) - .215) < .04 and absf(palm.x) < .13)
		game.drop_or_shoot()
		for j in 35: await process_frame
		assert(game.held < 0 and mesh.transform.is_equal_approx(Transform3D.IDENTITY))
	assert(summer.state.step == step)
	w.queue_free()
	await process_frame
	print("CRATE APPROACH PASS")
	quit()
