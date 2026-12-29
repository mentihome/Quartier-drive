extends "res://tests/world_corridor.gd"

func run():
	var path:=OS.get_environment("CAR_VIEWS")
	assert(not path.is_empty() and not FileAccess.file_exists("res://world/private_profiles.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	if summer.film.scene_id!="": summer.film.finish()
	w.ambience.stop()
	w.ambience.stream=null
	summer.state.minutes=1080
	w.detail.weather.mode=1
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=43
	RenderingServer.render_loop_enabled=true
	for quality in ([2] if RenderingServer.get_current_rendering_method()=="forward_plus" else [2,0]):
		w.detail.weather.set_quality(quality)
		for shot in [
			["bay",Vector3(-8.3,1.41,-78.32),Vector3(-4.05,.94,-82.38)],
			["tail",Vector3(-8.3,1.14,-84.52),Vector3(-5.4,.96,-82.37)],
			["blue",Vector3(-7.64,1.18,-70.56),Vector3(-3.81,.94,-75.4)],
			["lane",Vector3(-10.2,2.84,-69),Vector3(-4.47,.9,-78.66)]]:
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
