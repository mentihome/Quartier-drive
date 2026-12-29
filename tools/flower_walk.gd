extends "festival_ramp.gd"

# M15 public cast, live shoulder camera, animated walk beside the flower beds.
func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	assert(not home.is_empty() and OS.get_user_data_dir().begins_with(home+"/"))
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg") and not FileAccess.file_exists("user://atelier/bindings.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	summer.film.finish()
	w.ambience.stop()
	summer.state.step=32
	summer.state.minutes=1140
	summer.state.choices["M12-build"]="Grosse Bühne"
	summer.state.choices["M14-game"]="band"
	summer.refresh()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	w.detail.weather.update_sky(1140,summer.state.day)
	w.heading=-1.81
	w.pitch=-.14
	w.player.position=w._ground_point(-30.7,-12.15,.9)
	for tick in 40:await physics_frame
	var origin:Vector3=w.player.position
	if not folder.is_empty():
		RenderingServer.frame_post_draw.connect(capture)
		RenderingServer.render_loop_enabled=true
	for tick in 360:
		w.move_touch=Vector2.UP*.23 if tick<218 else Vector2.ZERO
		w.heading=lerpf(-1.81,-2.42,smoothstep(201.,347.,tick))
		w.pitch=lerpf(-.14,.12,smoothstep(185.,345.,tick))
		await physics_frame
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
	print("WALKED ",origin.distance_to(w.player.position)," ",w.player.position)
	assert(w.camera.current and w.playing and w.player.is_on_floor() and origin.distance_to(w.player.position)>2.)
	print("FLOWER WALK PASS ",frames)
	w.queue_free()
	for tick in 4:await process_frame
	quit()
