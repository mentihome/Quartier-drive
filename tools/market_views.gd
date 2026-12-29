extends "res://tests/world_corridor.gd"

func run():
	var path:=OS.get_environment("MARKET_VIEWS")
	assert(not path.is_empty() and not FileAccess.file_exists("res://world/private_profiles.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	var before:bool=not "market" in w.detail
	if not before:
		w.detail.market.dock_cart(true)
		w.detail.market.fill("01a",18)
	w.ambience.stop()
	w.ambience.stream=null
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	summer.state.minutes=1090
	w.detail.weather.mode=1
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=55
	RenderingServer.render_loop_enabled=true
	for quality in ([2] if RenderingServer.get_current_rendering_method()=="forward_plus" else [2,0]):
		w.detail.weather.set_quality(quality)
		for shot in [
			["market",Vector3(-1,5,-66),Vector3(-15,1,-74)],
			["tree",Vector3(-6.45,1.38,-56.3),Vector3(-4.6,1.35,-52)],
			["stand",Vector3(-10,1.7,-69),Vector3(-15,1.3,-71)],
			["basket",Vector3(-4.62,.91,-54.62),Vector3(-4.13,.18,-53.62)],
			["fruit",Vector3(-5.76,1.3,-54.34),Vector3(-4.6,1.38,-53.)],
			["wash",Vector3(-8.4,1.3,-78.8),Vector3(-4.9,.89,-81.6)],
			["parking",Vector3(-19,10,-60),Vector3(-7,.5,-76)]]:
			var a:Vector3=shot[1]
			var b:Vector3=shot[2]
			cam.position=w._ground_point(a.x,a.z,a.y)
			cam.look_at(w._ground_point(b.x,b.z,b.y))
			for i in 3: await RenderingServer.frame_post_draw
			print(shot[0],quality," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," calls ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," primitives")
			root.get_texture().get_image().save_png(path+"/"+shot[0]+str(quality)+".png")
	w.queue_free()
	for i in 5: await process_frame
	quit()
