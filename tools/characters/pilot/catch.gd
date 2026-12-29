extends "../pilot/camera.gd"

# In this disposable home only, slot 41 takes the receiving part in C00.
func run():
	world = load("res://world/main.tscn").instantiate()
	root.add_child(world)
	for sound in [world.music, world.ambience]:
		sound.stop()
		sound.stream = null
	for i in 3: await process_frame
	world._start_play()
	var film = world.life.summer.film
	film.play("C00")
	film.elapsed = 14.35
	var actor = film.actors.adult4
	assert(actor.model.get_meta("slot") == "41")
	await frames(46)
	assert(actor.visible and film.scene_id == "C00")
	for side in [".L", ".R"]:
		var gap: float = actor.grip.contacts[side].distance_to(actor.grip.targets[side])
		print("RECEIVE ", side, " ", gap)
		assert(gap < .04)
	film.finish()
	world.queue_free()
	for i in 6: await process_frame
	print("CATCH PASS")
	quit()
