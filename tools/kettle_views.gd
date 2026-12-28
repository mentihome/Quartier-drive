extends "res://tests/world_corridor.gd"

func run():
	var folder:=OS.get_environment("GRILL_VIEWS")
	if not DirAccess.dir_exists_absolute(folder) or FileAccess.file_exists("res://world/private_profiles.json") or DirAccess.dir_exists_absolute("res://private"):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	w.ambience.stop()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	summer.state.step=28
	summer.state.minutes=1140
	summer.refresh()
	w.detail.weather.last_clock=-1
	w.detail.weather.transition=0.
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label): label.hide()
	var focus:Vector3=summer.destination("grill")
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=51.
	RenderingServer.render_loop_enabled=true
	for key in ["rim","stand","oak"]:
		var offset:Vector3={"rim":Vector3(1.32,1.71,1.21),"stand":Vector3(-1.51,1.,1.68),"oak":Vector3(-2.93,1.73,-2.4)}[key]
		cam.position=focus+offset
		cam.look_at(focus+Vector3.UP*(.65 if key=="stand" else .81))
		for frame in 3:
			await process_frame
			game.ui.hide()
			await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_png(folder.path_join(key+".png"))==OK)
	w.queue_free()
	await process_frame
	quit()
