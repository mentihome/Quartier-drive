extends "res://tests/world_corridor.gd"
# Run outside the editor with --fixed-fps 12 and a fresh test profile.
var output:=OS.get_environment("CORRIDOR_CAPTURE")
var camera:Camera3D

func run():
	if output.is_empty() or not DirAccess.dir_exists_absolute(output) or FileAccess.file_exists("res://world/private_profiles.json") or DirAccess.dir_exists_absolute("res://private"):
		push_error("Use generic fixtures and a separate output directory")
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	w.detail.weather.mode=1
	w.detail.weather.minute=-1
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	if "walk" in OS.get_cmdline_user_args():
		await collect_kit()
		await record_walk()
	else:
		camera=Camera3D.new()
		w.add_child(camera)
		camera.current=true
		camera.fov=61
		RenderingServer.render_loop_enabled=true
		if "profile" in OS.get_cmdline_user_args():
			await profile()
		elif "intro" in OS.get_cmdline_user_args():
			for i in 72:
				camera.transform=w.detail.corridor.shot("C00",float(i)/71)
				await capture("intro-%03d"%i)
		else:
			await views()
	quit()

func record_walk():
	game.sprint=true
	w.pitch=-.12
	w.heading=PI-.051
	w._update_camera(1)
	RenderingServer.render_loop_enabled=true
	for i in 240:
		var pos:=Vector2(w.player.position.x,w.player.position.z)
		var dest:=Vector2(-12.9,4) if pos.y<3.8 else Vector2(-23.7,4)
		var offset:=dest-pos
		w.heading=lerp_angle(PI-.051,PI/2,smoothstep(144.,171.,i))
		if game.held>=0 and offset.length()<.32 and dest.x<-20:
			game.drop_or_shoot()
		w.move_touch=offset.normalized().rotated(w.heading) if game.held>=0 else Vector2.ZERO
		if game.held<0:
			w.heading=lerp_angle(PI/2,PI*.94,smoothstep(188.,235.,i))
		await capture("walk-%03d"%i)
		if i%30==0: print(i," ",w.player.position," held=",game.held)
	assert(summer.state.step==6 and game.held==-1)

func views():
	# Use the live M03 interaction to unlock the goals before framing C03.
	summer.state.step=13
	summer.refresh()
	await walk_to_goals()
	for minute in [570,1150,1280]:
		summer.state.minutes=minute
		summer.refresh()
		w.detail.weather.last_clock=-1
		for view in ["entrance","tree","pitch"]:
			match view:
				"entrance": camera.transform=w.detail.corridor.shot("C00",.048)
				"tree":
					camera.position=Vector3(-16.8,2.1,3.8)
					camera.look_at(Vector3(-25,1.8,7.8))
				"pitch": camera.transform=w.detail.corridor.shot("C03",.15)
			await process_frame
			await capture("%s-%d"%[view,minute])

func walk_to_goals():
	RenderingServer.render_loop_enabled=false
	await walk(Vector2(-13,4))
	await walk(Vector2(-18,4))
	await walk(Vector2(-21,7))
	await walk(Vector2(-23.5,13))
	await walk(Vector2(-24.4,18.3))
	await walk(Vector2(-30,20.5))
	await walk(Vector2(-34,22))
	w._do_action()
	game.dialog_box.get_child(2).pressed.emit()
	assert(summer.built)
	RenderingServer.render_loop_enabled=true

func capture(title:String):
	await process_frame
	game.ui.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label): label.hide()
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var result:=image.save_png(output.path_join(title+".png"))
	if result!=OK:
		push_error("Cannot save "+title)
		quit(1)

func profile():
	camera.transform=w.detail.corridor.shot("C00",.7)
	for preset in 3:
		w.detail.weather.set_quality(preset)
		for frame in 5: await RenderingServer.frame_post_draw
		print("preset=",preset,
			" size=",root.size,
			" calls=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" static_bytes=",OS.get_static_memory_usage())
