extends "res://tests/world_corridor.gd"
func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/"):
		quit(2)
		return
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	var folder:=OS.get_environment("DUSK_VIEWS")
	assert(not folder.is_empty() and not OS.get_environment("XDG_DATA_HOME").is_empty())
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
	var weather=w.detail.weather
	weather.mode=1
	for quality in [0,2]:
		weather.set_quality(quality)
		for shot in [["buehne",-29.0,-5.35,-31.,1.,-.123],["tor",-42.1,-5.9,-45.,1.,-.126],["platz",-22.7,-10.,-28.,-3.,-.115],["eiche",-30.7,-12.15,-24.,-10.,.035]]:
			RenderingServer.render_loop_enabled=false
			summer.state.minutes=1140
			summer.seconds=0
			weather.last_clock=-1
			weather.transition=0.
			weather.update_sky(1140,summer.state.day)
			w.player.position=w._ground_point(shot[1],shot[2],.9)
			w.player.velocity=Vector3.ZERO
			w.heading=atan2(shot[1]-shot[3],shot[2]-shot[4])
			w.pitch=shot[5]
			w.move_touch=Vector2.UP
			for tick in 15:await physics_frame
			w.move_touch=Vector2.ZERO
			for tick in 29:await physics_frame
			RenderingServer.render_loop_enabled=true
			for i in 3:await RenderingServer.frame_post_draw
			assert(w.camera.current and w.playing and w.is_physics_processing() and summer.state.minutes==1140)
			print("CAP ",shot[0],quality," ",w.player.position," ",w.camera.global_position," ",summer.current()[0]," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," primitives")
			assert(root.get_texture().get_image().save_jpg(folder.path_join(shot[0]+str(quality)+".jpg"),.96)==OK)
	w.queue_free()
	for i in 4:await process_frame
	print("VIEWS PASS")
	quit()
