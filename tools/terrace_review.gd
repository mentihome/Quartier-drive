extends "res://tests/world_corridor.gd"
# Use the same script against both revisions in a disposable synthetic profile.
var folder:=OS.get_environment("CORRIDOR_CAPTURE")
var frame:=0
var previous_usec:=0
var intervals:Array[float]=[]

func run():
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or FileAccess.file_exists("res://world/private_profiles.json") or DirAccess.dir_exists_absolute("res://private"):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	Engine.physics_ticks_per_second=15
	await start()
	await process_frame
	await process_frame
	if "cast" in OS.get_cmdline_user_args():
		for npc in w.npcs: assert(npc.node.model!=null)
		assert(w.avatar.model!=null)
	w.detail.weather.set_quality(2)
	w.detail.weather.mode=1
	summer.state.step=20
	summer.state.minutes=1140
	summer.refresh()
	game.sprint=true
	await walk(Vector2(-13,4))
	if "match" in OS.get_cmdline_user_args():
		await match_run()
	else:
		summer.state.choices["M12-build"]="Kleine Bühne"
		summer.refresh()
		await compare()
	w.queue_free()
	await process_frame
	await process_frame
	quit()

func compare():
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=61
	var spots={
		"entrance":w.detail.corridor.shot("C00",.048),
		"lane":Transform3D(Basis.IDENTITY,Vector3(-12.8,1.87,.5)).looking_at(Vector3(-13,1.38,6)),
		"table":Transform3D(Basis.IDENTITY,Vector3(-21,1.28,1)).looking_at(Vector3(-28,1.27,9)),
		"stage":Transform3D(Basis.IDENTITY,Vector3(-25.7,1.32,7.3)).looking_at(Vector3(-31,-.36,15)),
		"rim":Transform3D(Basis.IDENTITY,w._ground_point(-27,24,1.65)).looking_at(w._ground_point(-35,26,1.1)),
		"field":w.detail.corridor.shot("C03",.15),
		"homes":Transform3D(Basis.IDENTITY,Vector3(-14,1.9,-10)).looking_at(Vector3(-4,3.2,1))
	}
	if "panorama" in OS.get_cmdline_user_args():
		cam.fov=49.
		spots={
			"gate":Transform3D(Basis.IDENTITY,Vector3(-12,14,-104)).looking_at(Vector3(-11,-1,-50)),
			"slope":Transform3D(Basis.IDENTITY,Vector3(-15,18,-106)).looking_at(Vector3(-11,-1,-46)),
			"ridge":Transform3D(Basis.IDENTITY,Vector3(-14,14,-75)).looking_at(Vector3(-14,1,-17)),
			"garden":Transform3D(Basis.IDENTITY,Vector3(-13,2.1,-66)).looking_at(Vector3(-6,2.55,-48)),
			"picnic":Transform3D(Basis.IDENTITY,Vector3(-15,3,-12)).looking_at(Vector3(-24,1,6)),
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
			cam.transform=spots[key]
			await process_frame
			game.ui.hide()
			await RenderingServer.frame_post_draw
			var file:=folder.path_join("%s-%d.png"%[key,minute])
			assert(root.get_texture().get_image().save_png(file)==OK)
			print(file," ",cam.position," calls=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)," static=",OS.get_static_memory_usage())

func match_run():
	game.sprint=false
	w.pitch=-.12
	w.heading=PI*.69
	w._update_camera(1.)
	var f=game.football
	if DisplayServer.get_name()!="headless":
		RenderingServer.frame_post_draw.connect(save_frame)
		RenderingServer.render_loop_enabled=true
	await wait_ticks(25)
	for target in [Vector2(-18,4),Vector2(-21,7),Vector2(-23.5,13),Vector2(-24.4,18.3),Vector2(-30,20.5),Vector2(-34,22)]:
		await walk(target)
	await wait_ticks(7)
	w._do_action()
	assert(game.dialog_open)
	await wait_ticks(15)
	game.dialog_box.get_child(2).pressed.emit()
	assert(f.active and f.squad)
	for goal in 3:
		w.move_touch=Vector2.UP
		await wait_ticks(12)
		w.move_touch=Vector2.ZERO
		if goal==0:
			for i in 2:
				game.pass_button.pressed.emit()
				assert(f.squad.receiver>=0)
				await wait_ticks(7)
				print("pass ",i," actor=",w.selected," ball=",f.ball_pos," player=",w.player.position-f.CENTER)
				assert(f.squad.receiver==-1)
		w._do_action()
		print("shot ",f.ball_velocity)
		for i in 50:
			await physics_frame
			if f.goals==goal+1: break
		assert(f.goals==goal+1)
	assert(not f.active and game.dialog_open and game.zone=="outside")
	await wait_ticks(17)
	game.close_dialog()
	w.heading=PI*.55
	await wait_ticks(32)
	RenderingServer.render_loop_enabled=false
	if not intervals.is_empty():
		intervals.sort()
		print("Capture ms including readback/JPEG, median ",intervals[intervals.size()/2]," p95 ",intervals[floori(intervals.size()*.95)]," static bytes ",OS.get_static_memory_usage())
	print("Returned ",w.player.position," goals=",f.goals," frames=",frame)

func wait_ticks(n:int):
	for i in n: await physics_frame

func save_frame():
	var now:=Time.get_ticks_usec()
	if previous_usec: intervals.append((now-previous_usec)*.001)
	previous_usec=now
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg"%frame),.95)==OK)
	frame+=1
