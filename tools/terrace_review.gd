extends "res://tests/derby_reel.gd"
# Use the same script against both revisions in a disposable synthetic profile.
func run():
	folder=OS.get_environment("CORRIDOR_CAPTURE")
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or FileAccess.file_exists("res://world/private_profiles.json") or DirAccess.dir_exists_absolute("res://private"):
		quit(2)
		return
	if "match" in OS.get_cmdline_user_args():
		await super.run()
		return
	RenderingServer.render_loop_enabled=false
	Engine.physics_ticks_per_second=15
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	await process_frame
	await process_frame
	if "cast" in OS.get_cmdline_user_args():
		for npc in w.npcs: assert(npc.node.model!=null)
		assert(w.avatar.model!=null)
	w.detail.weather.set_quality(0 if "portable" in OS.get_cmdline_user_args() else 2)
	w.detail.weather.mode=1
	summer.state.step=20
	summer.state.minutes=1140
	summer.refresh()
	game.sprint=true
	if not "quick" in OS.get_cmdline_user_args() and not "stationary" in OS.get_cmdline_user_args(): await walk(Vector2(-13,-10))
	summer.state.choices["M12-build"]="Kleine Bühne"
	summer.refresh()
	await compare()
	w.queue_free()
	await process_frame
	await process_frame
	quit()

func compare():
	print("Capture ",RenderingServer.get_current_rendering_method()," ",RenderingServer.get_video_adapter_name())
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=61
	var spots={
		"entrance":w.detail.corridor.shot("C00",.048),
		"lane":Transform3D(Basis.IDENTITY,Vector3(-12.8,1.87,.5)).looking_at(Vector3(-13,1.38,6)),
		"table":Transform3D(Basis.IDENTITY,Vector3(-21,1.28,-13)).looking_at(Vector3(-28,1.27,-5)),
		"stage":Transform3D(Basis.IDENTITY,Vector3(-25.7,1.32,-6.7)).looking_at(Vector3(-31,.15,1)),
		"rim":Transform3D(Basis.IDENTITY,w._ground_point(-36,-12,1.65)).looking_at(w._ground_point(-45,-10,1.1)),
		"field":w.detail.corridor.shot("C03",.15),
		"homes":Transform3D(Basis.IDENTITY,Vector3(-14,1.9,-10)).looking_at(Vector3(-4,3.2,1))
	}
	if "panorama" in OS.get_cmdline_user_args():
		cam.fov=49.
		spots={
			"gate":Transform3D(Basis.IDENTITY,Vector3(-12,14,-104)).looking_at(Vector3(-11,-1,-50)),
			"overview":Transform3D(Basis.IDENTITY,Vector3(-17,13,-100)).looking_at(Vector3(-13,1,-48)),
			"court":Transform3D(Basis.IDENTITY,Vector3(-15,8,-33)).looking_at(Vector3(-32,0,-10)),
			"pitch":w.detail.corridor.shot("C03",.18),
			"slope":Transform3D(Basis.IDENTITY,Vector3(-15,18,-106)).looking_at(Vector3(-11,-1,-46)),
			"ridge":Transform3D(Basis.IDENTITY,Vector3(-14,14,-75)).looking_at(Vector3(-14,1,-17)),
			"garden":Transform3D(Basis.IDENTITY,Vector3(-13,2.1,-66)).looking_at(Vector3(-6,2.55,-48)),
			"picnic":Transform3D(Basis.IDENTITY,Vector3(-17,1.8,-10)).looking_at(Vector3(-26,1,-8)),
		}
	if "oak" in OS.get_cmdline_user_args() and spots.has("gate"):
		spots={"gate":spots.gate,"court":spots.court,"picnic":spots.picnic,"pitch":spots.pitch,"home":Transform3D(Basis.IDENTITY,Vector3(-14.,2.,-17.)).looking_at(Vector3(-3.,3.,-4.))}
	elif "homes" in OS.get_cmdline_user_args() and spots.has("gate"):
		spots={
			"gate":spots.gate, "street":spots.garden, "tree":spots.picnic,
			"home":Transform3D(Basis.IDENTITY,Vector3(-14.,2.,-17.)).looking_at(Vector3(-3.,3.,-4.)),
			"porch":Transform3D(Basis.IDENTITY,Vector3(-9.8,1.9,-11.)).looking_at(Vector3(-4.,2.2,-4.)),
			"eaves":Transform3D(Basis.IDENTITY,Vector3(-19,6,-4)).looking_at(Vector3(-5,4,0))
		}
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label): label.hide()
	RenderingServer.render_loop_enabled=true
	for minute in [570,1140,1280]:
		if minute!=1140 and "preview" in OS.get_cmdline_user_args(): continue
		summer.state.minutes=minute
		w.detail.weather.last_clock=-1
		w.detail.weather.transition=0
		for key in spots:
			if "quick" in OS.get_cmdline_user_args() and key not in ["gate","overview","court"]: continue
			cam.transform=spots[key]
			await process_frame
			game.ui.hide()
			await RenderingServer.frame_post_draw
			var file:=folder.path_join("%s-%d.png"%[key,minute])
			assert(root.get_texture().get_image().save_png(file)==OK)
			print(file," ",cam.position," calls=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," static=",OS.get_static_memory_usage())
