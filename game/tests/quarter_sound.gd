extends "res://tests/world_corridor.gd"

var events:Array[String]=[]

func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/") or FileAccess.file_exists("user://summer_options.cfg"):
		quit(2)
		return
	var prefs:=ConfigFile.new()
	prefs.set_value("volume","0",65)
	prefs.set_value("volume","1",32)
	assert(prefs.save("user://summer_options.cfg")==OK)
	await start()
	await process_frame
	await process_frame
	var mix=w.sound
	# Test the same driver policy as main.gd. Starting an Ogg stream by hand on
	# a dummy driver can leave a playback pending when fixed-step tests quit.
	var bed:bool=DisplayServer.get_name()!="headless"
	assert(w.ambience.playing==bed)
	assert(mix.levels==[65,32,100,100] and w.menu.volumes==mix.levels)
	assert(AudioServer.get_bus_effect(0,0) is AudioEffectHardLimiter)
	assert(w.music.bus==&"Musik" and game.activity.audio.player.bus==w.music.bus)
	assert(w.ambience.bus==&"Umgebung" and w.speech.bus==&"Stimmen")
	for source in mix.feet+mix.kicks+[mix.kettle]:assert(source.bus==&"Effekte")
	for bank in mix.samples.values():
		for wav in bank:assert(wav and not wav.stereo and wav.get_length()>.25)
	assert(mix.samples.sizzle[0].loop_mode==AudioStreamWAV.LOOP_FORWARD)
	w.menu.set_volume(2,0)
	w.menu.set_volume(3,83)
	assert(AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Stimmen")))
	assert(not AudioServer.is_bus_mute(AudioServer.get_bus_index(&"Effekte")))
	assert(w.menu.save_options() and prefs.load("user://summer_options.cfg")==OK)
	assert(prefs.get_value("volume","2")==0 and prefs.get_value("volume","3")==83)
	w.menu.set_volume(2,100)
	var ambient:=AudioServer.get_bus_index(&"Umgebung")
	var normal:=AudioServer.get_bus_volume_db(ambient)
	game._open_dialog("Mischung","Test",[])
	mix._process(.3)
	assert(AudioServer.get_bus_volume_db(ambient)<normal-8.)
	assert(AudioServer.get_bus_volume_db(AudioServer.get_bus_index(&"Stimmen"))==0.)
	game.close_dialog()
	mix._process(.9)
	assert(is_equal_approx(AudioServer.get_bus_volume_db(ambient),normal))
	mix.played.connect(func(cue,point):
		assert(point.is_finite())
		events.append(cue))
	if not w.detail.stage_stairs:w.detail.stage(-31,1)
	var stage:Vector3=w.detail.stage_stairs.base
	assert(mix.surface(stage)=="planks" and mix.surface(stage+Vector3(0,.3,-2.45))=="planks")
	var minutes=summer.state.minutes
	summer.state.minutes=1210
	for spot in mix.sources:spot.wait=0.
	mix._process(.1)
	assert("leaves" in events and not "bird" in events and not "play" in events)
	summer.state.minutes=minutes
	mix._process(.1)
	assert("bird" in events and not "play" in events)
	for i in 20:await physics_frame
	mix.stride(Vector3(0,0,30),.016)
	assert(not "asphalt" in events and not "grass" in events)
	w.move_touch=Vector2.DOWN.rotated(w.heading)
	for i in 68:await physics_frame
	w.move_touch=Vector2.ZERO
	assert(events.count("asphalt")>=2)
	var match_game=game.football
	match_game.start(false,0,"",true)
	for i in 34:await physics_frame
	match_game.kick()
	assert(not "ball" in events)
	w.move_touch=Vector2.UP.rotated(w.heading)
	for i in 90:
		if w.player.position.z-match_game.CENTER.z<.8:break
		await physics_frame
	w.move_touch=Vector2.ZERO
	match_game.kick()
	await wait_for_shot(match_game)
	assert("grass" in events and "ball" in events and match_game.struck)
	match_game.abandon()
	for i in summer.STEPS.size():
		if summer.STEPS[i][0]=="M11":
			summer.state.step=i
			break
	var grill=game.activity.grill
	grill.invite()
	grill.begin(false)
	assert(grill.running and not mix.kettle.playing)
	grill.press(0)
	mix._process(.02)
	mix._process(.02)
	assert(mix.sizzling and events.count("sizzle")==1 and mix.kettle.stream==mix.samples.sizzle[0])
	assert(mix.kettle.playing==mix.output)
	game.activity.cancel()
	mix._process(.02)
	assert(not mix.sizzling and not mix.kettle.playing)
	w._open_menu()
	for source in mix.get_children():assert(not source.playing)
	assert(not mix.live)
	if bed:assert(w.ambience.stream_paused)
	else:assert(not w.ambience.playing)
	w._start_play()
	await process_frame
	await process_frame
	assert(mix.live and w.ambience.playing==bed and not w.ambience.stream_paused)
	print("QUARTER SOUND PASS · buses, legacy prefs, day/night, steps, 3v3, grill, resume ",events)
	if bed:
		w.ambience.stop()
		w._open_menu()
		var until:=Time.get_ticks_msec()+250
		while Time.get_ticks_msec()<until:await process_frame
	w.queue_free()
	await process_frame
	quit()
