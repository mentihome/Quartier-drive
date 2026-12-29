extends "res://tests/dialogue_reel.gd"
# Reproducible walk from the garage through M01 to a free 3v3 fixture.
# Capture the game's live output externally. No injected sounds or teleports.
var clock_start:int
var counts:Dictionary={}
var live_audio:=false
var frames_log:FileAccess

func report(cue:String,_point:Vector3):
	counts[cue]=counts.get(cue,0)+1
	if cue=="ball" or counts[cue]==1:stamp(cue)

func stamp(label:String):
	print("WALK ",Time.get_ticks_msec()-clock_start," ",label," ",w.player.position)

func snap():
	var ms:=Time.get_ticks_msec()-clock_start
	var image:=root.get_texture().get_image()
	if image.save_jpg(folder.path_join("%05d.jpg"%frames),.95)!=OK:
		quit(3)
		return
	frames_log.store_line(str(ms))
	frames+=1

func rest(seconds:float):
	await wait_frames(roundi(seconds*Engine.physics_ticks_per_second))

func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	folder=OS.get_environment("WALK_FOLDER")
	live_audio=DisplayServer.get_name()!="headless"
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or ResourceLoader.exists("res://audio/neighbors.ogg"):
		quit(2)
		return
	if live_audio:
		if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not DirAccess.get_files_at(folder).is_empty() or AudioServer.get_driver_name()=="Dummy":
			quit(2)
			return
		frames_log=FileAccess.open(folder.path_join("ticks"),FileAccess.WRITE)
	Engine.physics_ticks_per_second=30
	Engine.max_physics_steps_per_frame=36
	await start()
	s.film.finish()
	w.detail.weather.set_quality(0)
	assert(w.camera.current and not w.music.stream and not w.speech.recording("M01.hello.adult0"))
	print("WALK DRIVER ",AudioServer.get_driver_name())
	if live_audio:
		for i in 12:await RenderingServer.frame_post_draw
	clock_start=Time.get_ticks_msec()
	if live_audio:
		RenderingServer.frame_post_draw.connect(snap)
		FileAccess.open(folder.path_join("started"),FileAccess.WRITE).store_string("start")
	w.sound.played.connect(report)
	stamp("Garage")
	await rest(2.)
	await walk(Vector2(-12,-10))
	stamp("Festbaum")
	await walk()
	key(KEY_E)
	if g.dialog_open:
		await rest(3.8)
		click(g.dialog_box.get_child(2))
	assert(s.state.step==1)
	await rest(2.)
	await walk()
	await rest(.45)
	key(KEY_E)
	assert(g.dialog_open and g.conversation.speaker)
	stamp("M01")
	await rest(5.)
	click(g.dialog_box.get_child(2))
	assert(g.dialog_open and s.state.seen.size()==1)
	stamp("Antwort")
	await rest(5.)
	click(g.dialog_box.get_child(2))
	await rest(1.)
	await walk(Vector2(-12,-10))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-29,-7))
	await walk(Vector2(-36.9,-10))
	await rest(.6)
	key(KEY_E)
	assert(g.dialog_open)
	stamp("Fussballplatz")
	await rest(2.)
	click(g.dialog_box.get_child(3))
	var f=g.football
	assert(f.squad)
	await rest(1.2)
	for i in 9:
		for tick in 36:
			var ball:Vector3=f.CENTER+Vector3(f.ball_pos.x,0,f.ball_pos.y)
			var gap:Vector3=ball-w.player.position
			w.move_touch=Vector2(gap.x,gap.z).normalized().rotated(w.heading)
			if gap.slide(Vector3.UP).length()<1.05 and f.cooldown<=0.:break
			await physics_frame
		if i%3==0:key(KEY_Q)
		else:key(KEY_E)
		w.move_touch=Vector2.ZERO
		await rest(.73)
		if i%3==0:key(KEY_TAB)
	await rest(1.)
	stamp("Ende")
	assert(counts.has("ball") and counts.has("grass") and counts.has("asphalt") and counts.has("bird") and counts.has("leaves") and counts.has("play"))
	assert(g.Saves.restore().summer.seen.size()==1)
	print("WALK PASS ",counts)
	if live_audio:
		await rest(10.)
		RenderingServer.frame_post_draw.disconnect(snap)
		frames_log.close()
	w.queue_free()
	for i in 4:await process_frame
	quit()
