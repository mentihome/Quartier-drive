extends "res://tests/world_corridor.gd"

# Never run on the user's profile. Only an empty temporary CI profile is supported.
var folder:=OS.get_environment("WALK_DIR")
var frame:=0
var last:=0
var times:Array[float]=[]
var peak_bytes:=0

func run():
	if folder.is_empty() or OS.get_environment("XDG_DATA_HOME").is_empty() or DisplayServer.get_name()=="headless":
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	# Silent capture with the dummy audio driver. Release the loop while the mixer is active.
	w.ambience.stop()
	w.ambience.stream=null
	summer.state.minutes=1090
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	await collect_kit()
	w.heading=PI
	w.pitch=-.28
	game.sprint=true
	for i in 45: await physics_frame
	var still:=OS.get_environment("STILL_ONLY")=="1"
	RenderingServer.render_loop_enabled=true
	for i in 5: await RenderingServer.frame_post_draw
	print("Backend ",RenderingServer.get_current_rendering_method()," on ",RenderingServer.get_video_adapter_name())
	if still:
		var samples:Array[float]=[]
		for i in 12:
			var start_us:=Time.get_ticks_usec()
			await RenderingServer.frame_post_draw
			samples.append((Time.get_ticks_usec()-start_us)/1000.)
		samples.sort()
		print("Mesa offscreen median ms=",samples[6]," max ms=",samples[-1]," static bytes=",Performance.get_monitor(Performance.MEMORY_STATIC)," draws=",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
		assert(root.get_texture().get_image().save_jpg(folder.path_join("renderer.jpg"),.96)==OK)
		await teardown()
		quit()
		return
	RenderingServer.frame_post_draw.connect(record)
	var cross:float=summer.letter.position.z
	await walk(Vector2(-12.9,cross))
	game.sprint=false
	for i in 45:
		w.heading=lerp_angle(PI,PI*.5,smoothstep(0.,44.,i))
		await physics_frame
	await walk(Vector2(-23.7,cross))
	game.drop_or_shoot()
	assert(game.held==-1 and summer.state.step==6)
	for i in 135:
		w.heading=lerp_angle(PI*.5,PI*.97,smoothstep(0.,134.,i))
		await physics_frame
	w.move_touch=Vector2.ZERO
	while frame<345: await process_frame
	RenderingServer.frame_post_draw.disconnect(record)
	times.sort()
	print("WALK PASS frames=",frame," p95 wall ms incl readback/JPEG=",times[int(times.size()*.95)]," peak static bytes=",peak_bytes)
	await teardown()
	quit()

func teardown():
	# Release the level outside frame_post_draw and flush deferred render resources.
	await physics_frame
	w.queue_free()
	w=null
	game=null
	summer=null
	for i in 4: await process_frame

func record():
	var now:=Time.get_ticks_usec()
	if last>0: times.append((now-last)/1000.)
	last=now
	peak_bytes=maxi(peak_bytes,int(Performance.get_monitor(Performance.MEMORY_STATIC)))
	if frame in [30,170,300]: print("Frame ",frame," position ",w.player.position," camera ",w.camera.position," draws ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," primitives ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
	assert(root.get_texture().get_image().save_jpg(folder.path_join("frames/%04d.jpg"%frame),.95)==OK)
	frame+=1
