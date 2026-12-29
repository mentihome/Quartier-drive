extends "res://tests/world_corridor.gd"

var n:=0
var folder:=OS.get_environment("WATER_FRAMES")

func render():
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg"%n),.96)==OK)
	n+=1

func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	assert(not home.is_empty() and OS.get_user_data_dir().begins_with(home+"/"))
	if not folder.is_empty():
		assert(folder.is_absolute_path() and DirAccess.dir_exists_absolute(folder))
		assert(DirAccess.get_files_at(folder).is_empty())
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg") and not FileAccess.file_exists("user://atelier/bindings.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	summer.film.finish()
	w.music.stop()
	summer.state.step=32
	summer.state.minutes=1080
	summer.refresh()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	var g=w.detail.gardens
	w.heading=2.0
	w.pitch=-.34
	w.player.position=g.ground(g.TOUCH[4],.91)
	w.avatar.rotation.y=2.71
	for i in 24:await physics_frame
	print("WATER ",w.player.position," CAN ",g.can.global_transform," cam ",w.camera.global_transform," who ",w.selected)
	assert(game.nearest().get("index")==4)
	if not folder.is_empty():
		RenderingServer.frame_post_draw.connect(render)
		RenderingServer.render_loop_enabled=true
	for tick in 396:
		if tick==34:w._do_action()
		if tick>354:w.move_touch=Vector2(-1.,0.).rotated(w.heading)
		await physics_frame
	assert(g.bloom>0. and not g.spray.emitting and g.pouring<=0.)
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(render)
	print("WATER REEL PASS ",n," ",w.player.position)
	w.queue_free()
	for i in 4:await process_frame
	quit()
