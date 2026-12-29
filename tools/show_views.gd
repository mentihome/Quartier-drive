extends "res://tests/world_corridor.gd"

func run():
	var path:=OS.get_environment("SHOW_VIEWS")
	assert(not path.is_empty() and not FileAccess.file_exists("res://world/private_profiles.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	if summer.film.scene_id!="": summer.film.finish()
	w.ambience.stop()
	w.ambience.stream=null
	summer.state.step=32
	summer.state.minutes=1130
	var wide:=OS.get_environment("SHOW_WINGS")=="1"
	summer.state.choices["M12-build"]="Grosse Bühne" if wide else "Kleine Bühne"
	summer.refresh()
	w.detail.weather.last_clock=-1
	w.detail.weather.transition=0.
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label):label.hide()
	w.detail.weather.mode=1
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=43
	RenderingServer.render_loop_enabled=true
	for quality in ([2] if RenderingServer.get_current_rendering_method()=="forward_plus" else [2,0]):
		w.detail.weather.set_quality(quality)
		for shot in [
			["stage",Vector3(-29,1.63,-5.7),Vector3(-31,1.62,1)],
			["kit",Vector3(-31.3,1.72,-2.35),Vector3(-31,1.58,1.6)],
			["oak",Vector3(-34,2.15,-14),Vector3(-25,3.65,-10)],
			["goal",Vector3(-41,1.52,-5),Vector3(-45,1,1)],
			["fest",Vector3(-21,1.74,-11),Vector3(-30,2.,-3)]]:
			if wide and shot[0] not in ["stage","kit"]:continue
			if wide and shot[0]=="stage":
				shot[1]=Vector3(-27,2.1,-7.5)
				cam.fov=50
			elif wide:
				shot[1]=Vector3(-31,1.93,-2.34)
				cam.fov=63
			var a:Vector3=shot[1]
			var b:Vector3=shot[2]
			cam.position=w._ground_point(a.x,a.z,a.y)
			cam.look_at(w._ground_point(b.x,b.z,b.y))
			for i in 2:await RenderingServer.frame_post_draw
			print(shot[0],quality," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," primitives")
			assert(root.get_texture().get_image().save_png(path+"/"+shot[0]+str(quality)+".png")==OK)
	w.queue_free()
	for i in 5:await process_frame
	quit()
