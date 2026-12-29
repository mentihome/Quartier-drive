extends "res://tests/world_corridor.gd"
var folder:=OS.get_environment("WALK_SHOTS")
var frames:=0
func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/"):
		quit(2)
		return
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	assert(not OS.get_environment("XDG_DATA_HOME").is_empty())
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
	w.detail.weather.set_quality(0)
	w.detail.weather.last_clock=-1
	w.detail.weather.transition=0.
	w.detail.weather.update_sky(1140,summer.state.day)
	w.heading=PI
	w.pitch=-.14
	w.player.position=w._ground_point(-32.69,-6.9,.9)
	for tick in 44:await physics_frame
	if not folder.is_empty():
		RenderingServer.frame_post_draw.connect(capture)
		RenderingServer.render_loop_enabled=true
	var goal:=Vector2(-32.69,.38)
	for tick in 320:
		var distance:=goal-Vector2(w.player.position.x,w.player.position.z)
		if distance.length()<.13:break
		w.move_touch=distance.normalized().rotated(w.heading)*.5
		await physics_frame
	w.move_touch=Vector2.ZERO
	for tick in 105:
		var t:=smoothstep(0.,94.,float(tick))
		w.heading=lerp_angle(PI,-1.97,t)
		w.pitch=lerpf(-.14,-.19,t)
		await physics_frame
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
	print("END ",w.player.position," ",w.camera.global_position," ",w.detail.stage_stairs.base)
	assert(w.camera.current and w.playing and w.is_physics_processing() and summer.current()[0]=="M15")
	assert(w.player.is_on_floor() and absf(w.player.position.y-.85-w.detail.stage_stairs.base.y-.6)<.05)
	assert(goal.distance_to(Vector2(w.player.position.x,w.player.position.z))<.18)
	print("RAMP PASS ",frames)
	w.queue_free()
	for tick in 4:await process_frame
	quit()
func capture():
	print("RAMP FRAME ",frames," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
		" ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," ",w.player.position," ",w.camera.global_transform)
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg"%frames),.95)==OK)
	frames+=1
