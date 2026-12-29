extends SceneTree

# Rehearse the final event with public profiles only. Campaign tests reach
# this point through the complete M01–M26 route without the setup below.
var w
var g
var s
var folder:String

func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	folder=OS.get_environment("FINAL_VIEWS")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not DirAccess.get_files_at(folder).is_empty():
		quit(2)
		return
	if FileAccess.file_exists("user://neighbors.ogg") or FileAccess.file_exists("user://neighbors.mp3") or DirAccess.dir_exists_absolute("user://speech") or FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json") or DirAccess.dir_exists_absolute("user://frescoflow") or ResourceLoader.exists("res://audio/neighbors.ogg") or preload("res://scripts/save_service.gd").occupied(0):
		quit(2)
		return
	run.call_deferred()

func ticks(count:int):
	for i in count:await physics_frame

func view(label:String):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		var error:=root.get_texture().get_image().save_jpg(folder.path_join(label+".jpg"),.95)
		assert(error==OK)

# For like-for-like frame comparisons, start just before the first stage
# shot. The same camera, dialogue and pose updates then run uninterrupted.
func record_duet():
	assert(DisplayServer.get_name() != "headless")
	assert(s.film.scene_id == "C16" and s.finale.lead == 0 and s.finale.partner == 2)
	assert(not w.music.playing)
	s.film.elapsed = 11.28
	await ticks(4)
	RenderingServer.render_loop_enabled = true
	var frame := 0
	while s.film.elapsed < 21.25:
		await RenderingServer.frame_post_draw
		if s.film.elapsed < 11.69: continue
		var image := root.get_texture().get_image()
		var error := image.save_jpg(folder.path_join("%04d.jpg" % frame), .96)
		assert(error == OK)
		frame += 1
	RenderingServer.render_loop_enabled = false
	s.film.finish()
	print("DUET PASS ", frame)

func run():
	var before:="--before" in OS.get_cmdline_user_args()
	var won:="--medal" not in OS.get_cmdline_user_args()
	var duet:="--duet" in OS.get_cmdline_user_args()
	var stills:="--stills" in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled=false
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g=w.life
	s=g.summer
	await ticks(12)
	w.menu.enter.pressed.emit()
	s.film.finish()
	w.music.stop()
	s.state.step=46
	s.state.minutes=1090
	s.state.champion=won
	s.state.help=won and not before
	s.state.team=[1,2,4]
	s.state.friends={"1":1,"2":2,"4":1}
	s.state.choices={"M12-build":"Grosse Bühne" if won else "Kleine Bühne",
		"M14-game":"band","M15-game":"dance","M20-cash":won,"M18-lights":"Violett",
		"M20-council":"Benefizfest" if won else "Arbeitseinsatz"}
	w.detail.weather.set_quality(int(OS.get_environment("LEVEL")) if OS.has_environment("LEVEL") else 2)
	w.detail.weather.mode=1
	s.refresh()
	w.player.position=w._ground_point(-28,-2.75,.91)
	w.heading=PI*.82
	w.avatar.rotation.y=w.heading
	w.pitch=-.16
	await ticks(24)
	var saved:bool=g.save_progress()
	assert(saved)
	if not duet:
		RenderingServer.render_loop_enabled=true
		await ticks(6 if stills else 65)
		await view("fest")
	w._do_action()
	assert(g.dialog_open)
	if not duet:
		await ticks(6 if stills else 72)
		await view("wahl")
	var start_pos:Vector3=w.player.position
	g.dialog_box.get_child(2).pressed.emit()
	if duet:
		await record_duet()
	elif before:
		assert(g.activity.active)
		await ticks(30)
		await view("anfang")
		for i in 540:
			await physics_frame
			if not g.activity.active:break
			if g.activity.phase>=.6:w._do_action()
		assert(not g.activity.active)
	else:
		assert(s.film.scene_id=="C16")
		for marker in [[.9,"anfang"],[3.2,"preis"],[5.9,"grill"],[9.2,"kasse"],[12.7,"duett"],
				[16.5,"denkpause"],[19.4,"antwort"],[21.4,"publikum"],[22.66,"tanzstart"],[23.4,"tanz"],[24.1,"tanzende"],[24.6,"baum"],[26.3,"titel"]]:
			if stills and marker[1] not in ["anfang","preis","publikum","tanzstart","tanz","tanzende","titel"]:continue
			if stills:
				RenderingServer.render_loop_enabled=false
				s.film.elapsed=marker[0]-.3
				await ticks(12)
				RenderingServer.render_loop_enabled=true
				await RenderingServer.frame_post_draw
			while s.film.elapsed<marker[0] and s.film.scene_id=="C16":await physics_frame
			assert(s.film.scene_id=="C16")
			await view(marker[1])
			print("FRAME ",marker[1]," ",s.film.elapsed," ",s.film.caption.text)
		if stills:s.film.elapsed=28.8
		while s.film.scene_id!="":await physics_frame
	assert(w.camera.current and w.is_physics_processing() and w.is_processing_unhandled_input())
	assert(s.current()[1]=="free" and s.state.rewarded.has("M27"))
	assert(g.Saves.restore().summer.ledger.size()==1 and s.state.club==255)
	assert(w.player.position.distance_to(start_pos)<.08)
	await ticks(4 if stills else 24)
	if not duet:await view("heim")
	if stills:RenderingServer.render_loop_enabled=false
	var origin:Vector3=w.player.position
	w.move_touch=Vector2(.65,0)
	await ticks(32)
	w.move_touch=Vector2.ZERO
	assert(w.player.position.distance_to(origin)>.38)
	print("FINAL REEL PASS ",before," ",won," ",w.player.position.distance_to(origin))
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	await process_frame
	quit()
