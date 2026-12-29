extends "res://tests/world_corridor.gd"

func run():
	var path:=OS.get_environment("DUSK_VIEWS")
	assert(not path.is_empty() and not FileAccess.file_exists("res://world/private_profiles.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	if summer.film.scene_id!="": summer.film.finish()
	w.ambience.stop()
	w.ambience.stream=null
	summer.state.step=32
	summer.state.minutes=1140
	summer.state.choices["M12-build"]="Kleine Bühne"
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
	var twilight:=OS.get_environment("DUSK_CLOCK")=="1"
	var extra:=OS.get_environment("DUSK_DETAIL")=="1"
	for quality in ([2] if RenderingServer.get_current_rendering_method()=="forward_plus" else [2,0]):
		w.detail.weather.set_quality(quality)
		if (extra or twilight) and quality==0:continue
		var shots:=[
			["pot",Vector3(-28.35,.84,-2.37),Vector3(-29.49,.55,-.94)],
			["lane",Vector3(-12.36,1.61,-17.81),Vector3(-13.91,1.76,-4.6)],
			["trees",Vector3(-19.4,1.62,-8.71),Vector3(-27.45,1.95,-5.57)],
			["late",Vector3(-28.75,1.47,-5.84),Vector3(-30.72,1.42,.65)],
			["field",Vector3(-40.8,1.75,-17),Vector3(-45,1.3,1)]
		] if extra else [
			["plaza",Vector3(-23.75,1.62,-10.78),Vector3(-29,1.72,-2.9)],
			["garden",Vector3(-17.13,1.54,-10.02),Vector3(-25,1.49,-8.66)],
			["concert",Vector3(-28.75,1.47,-5.84),Vector3(-30.72,1.42,.65)],
			["path",Vector3(-23.5,1.32,-2.19),Vector3(-30,1.,-3.95)],
			["lantern",Vector3(-22.7,1.6,-6.2),Vector3(-26,2.55,-10.2)]]
		if twilight:
			shots.clear()
			for minutes in [1140,1180,1200,1220,1260]:
				shots.append(["time"+str(minutes)+"-",Vector3(-28.75,1.47,-5.84),Vector3(-30.72,1.42,.65),minutes])
		for shot in shots:
			if twilight or shot[0] in ["late","field"]:
				summer.state.minutes=shot[3] if twilight else 1230
				w.detail.weather.last_clock=-1
				w.detail.weather.transition=0.
				w.detail.weather.update_sky(summer.state.minutes,summer.state.day)
			cam.fov=53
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
