extends "camera.gd"

func run():
	world = load("res://world/main.tscn").instantiate()
	root.add_child(world)
	for sound in [world.music, world.ambience]:
		sound.stop()
		sound.stream = null
	for i in 3: await process_frame
	world._start_play()
	world.set_physics_process(false)
	world.player.position = world._ground_point(-8,-63.8,.85)
	world.avatar.rotation.y = 0.
	for i in 10: await process_frame
	for node in world.find_children("*","Label3D",true,false): node.hide()
	for node in world.status.get_parent().get_children():
		if not (node is Label and node.text.begins_with("©")): node.hide()
	world.action_label.get_parent().hide()
	world.life.ui.hide()
	world.life.activity.start("grill")
	world.life.activity.panel.hide()
	var centre: Vector3 = world.player.position + Vector3(0,.27,-.34)
	world.camera.position = centre + Vector3(1.65,.83,-1.7)
	world.camera.look_at(centre)
	world.camera.fov = 43.
	await frames(74)
	assert(world.avatar.motion.current_animation == "Grill" and world.avatar.kitchen.visible)
	world.queue_free()
	for i in 6: await process_frame
	print("GRILL PASS")
	quit()
