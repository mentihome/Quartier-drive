extends "res://tests/world_corridor.gd"
# Public C04 at regular speed. Use identical camera cuts and a clean profile
# in both checkouts. The independent match tests drive M06 through to M07.

func run():
	var profile := OS.get_environment("XDG_DATA_HOME")
	var output := OS.get_environment("NEIGHBORS_FRAMES")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile + "/") or output.is_empty():
		quit(2)
		return
	assert(DisplayServer.get_name() != "headless" and Engine.physics_ticks_per_second == 60)
	assert(not FileAccess.file_exists("user://atelier/bindings.json"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg"))
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	for role in ["adult0", "adult1", "adult2", "adult3", "adult4", "adult5"]:
		assert(not FileAccess.file_exists("res://world/private_actor_" + role + ".json"))
	await start()
	w.ambience.stop()
	w.ambience.stream = null
	var film = summer.film
	film.finish()
	summer.state.step = 21
	summer.state.minutes = 1090
	summer.state.choices["derby_result"] = "Sieg"
	summer.refresh()
	w.detail.weather.mode = 1
	w.detail.weather.set_quality(0)
	w.detail.weather.update_sky(summer.state.minutes, 1)
	assert(w.selected == 0)
	film.play("C04")
	var count := 0
	while film.elapsed < 6.7:
		await process_frame
		if film.elapsed > 2.3 and film.elapsed < 6.4:
			await RenderingServer.frame_post_draw
			var path := output.path_join("%04d.jpg" % count)
			assert(root.get_texture().get_image().save_jpg(path, .96) == OK)
			count += 1
	assert(film.actors.captain.staged_clip == "Talk")
	film.finish()
	assert(w.camera.current)
	w.queue_free()
	for tick in 4: await process_frame
	print("HANDSHAKE REEL PASS ", count)
	quit()
