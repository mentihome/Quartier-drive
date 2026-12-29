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
	var lane:="lane" in OS.get_cmdline_user_args()
	w.detail.weather.set_quality(0 if lane or "hill" in OS.get_cmdline_user_args() else 2)
	w.detail.weather.update_sky(1140,summer.state.day)
	var hill:="hill" in OS.get_cmdline_user_args()
	w.heading=1.18 if hill else -1.81
	w.pitch=-.14
	w.player.position=w._ground_point(19.3,22,.9) if hill else w._ground_point(-30.7,-12.15,.9)
	if lane:
		w.heading=-2.98
		w.player.position=w._ground_point(-10.54,-45,.9)
	for tick in 40:await physics_frame
	var origin:Vector3=w.player.position
	if not folder.is_empty():
		RenderingServer.frame_post_draw.connect(capture)
		RenderingServer.render_loop_enabled=true
	if lane:
		# Follow the lane past the violet porch and balcony, then turn to the oak.
		for tick in 1800:
			var p:Vector3=w.player.position
			var aim:=Vector2(-12.88-.051*(p.z+1.5),p.z+1.5)
			if p.z> -11.1:aim=Vector2(-22.4,-10)
			var delta:=aim-Vector2(p.x,p.z)
			w.heading=-2.94+.79*sin(PI*smoothstep(300.,805.,tick))+.68*sin(PI*smoothstep(900.,1260.,tick))-1.77*smoothstep(1270.,1450.,tick)
			w.move_touch=delta.normalized().rotated(w.heading)*.46 if delta.length()>.22 else Vector2.ZERO
			await physics_frame
		assert(Vector2(w.player.position.x,w.player.position.z).distance_to(Vector2(-22.4,-10))<.48)
	elif hill:
		const Bank=preload("res://world/homes/hillside.gd")
		for tick in 1800:
			var p:Vector3=w.player.position
			var dx:=Bank.trail(p.z-1.5)-p.x
			var look:=1.2-.95*smoothstep(105.,332.,tick)+.78*sin(PI*smoothstep(340.,690.,tick))
			w.heading=look+.51*sin(PI*smoothstep(850.,1320.,tick))
			w.move_touch=Vector2(dx,-1.5).normalized().rotated(w.heading)*.53 if tick<1780 else Vector2.ZERO
			assert(absf(p.x-Bank.trail(p.z))<.65)
			await physics_frame
		assert(w.player.position.z< -26.)
	else:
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
