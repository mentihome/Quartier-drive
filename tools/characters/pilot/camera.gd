extends SceneTree
# Secondary comparison: no scripted orbit during regular third-person movement.
var folder: String
var world
var index := 0

func _initialize():
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	folder = args[0]
	run.call_deferred()

func frames(count: int):
	for i in count:
		await process_frame
		await RenderingServer.frame_post_draw
		var file := folder.path_join("frames/%04d.png" % index)
		var status := root.get_texture().get_image().save_png(file)
		assert(status == OK)
		index += 1

func run():
	world = load("res://world/main.tscn").instantiate()
	root.add_child(world)
	for sound in [world.music, world.ambience]:
		sound.stop()
		sound.stream = null
	for i in 3: await process_frame
	var life = world.life
	world._start_play()
	world.heading = PI
	world.pitch = -.28
	world.detail.weather.set_quality(2)
	life.summer.state.minutes = 1090
	for i in 12: await process_frame
	assert(world.avatar.model.get_meta("slot") == "41" and world.camera.current)
	world.move_touch = Vector2(0, -0.42)
	await frames(24)
	world.move_touch = Vector2(0, -1)
	life.sprint = true
	await frames(36)
	world.move_touch = Vector2.ZERO
	life.sprint = false
	var film = life.summer.film
	film.play("C00")
	film.elapsed = 15.5
	await frames(40)
	film.finish()
	for i in 6: await process_frame
	# Separate close-up of team fabric and grill equipment after C00.
	world.set_physics_process(false)
	world.player.position = world._ground_point(-8,-63.8,.85)
	world.player.rotation.y = 0.
	for i in 8: await process_frame
	life.ui.hide()
	var centre: Vector3 = world.player.position + Vector3(0,.27,-.34)
	world.camera.position = centre + Vector3(1.65,.83,-1.7)
	world.camera.look_at(centre)
	world.camera.fov = 43.
	var actor = world.avatar
	assert(actor.model.has_meta("jersey"))
	var jersey = actor.model.get_meta("jersey")
	jersey.set_shader_parameter("team_tint", Color("#267bd3"))
	await frames(12)
	jersey.set_shader_parameter("team_tint", Color.TRANSPARENT)
	life.activity.start("grill")
	life.activity.panel.hide()
	await frames(72)
	assert(actor.motion.current_animation == "Grill" and actor.kitchen.visible)
	world.queue_free()
	for i in 6: await process_frame
	print("PILOT CAMERA PASS ", index)
	quit()
