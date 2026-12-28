extends Node
# Desktop-only, opt-in performance route through the actual main scene.
# Use engine physics ticks for inputs and monotonic wall time for frame intervals.
var world
var phase:=""
var last_us:=0
var samples:Dictionary={}
var failed:=false

func _fail(reason:String):
	failed=true
	push_error("ROUTE FAILED · "+reason)
	get_tree().quit(2)

func _walk(point:Vector2):
	for tick in 1800:
		var p:Vector3=world.player.position
		var delta:=point-Vector2(p.x,p.z)
		if delta.length()<.23:
			world.move_touch=Vector2.ZERO
			return
		world.move_touch=delta.normalized().rotated(world.heading)
		await get_tree().physics_frame
	_fail("Blocked at %s on the way to %s"%[world.player.position,point])

func _mark(section:String):
	phase=section
	samples[phase]=[]

func _frame():
	var now:=Time.get_ticks_usec()
	if last_us and not phase.is_empty():
		samples[phase].append(float(now-last_us)/1000.)
	last_us=now

static func stats(values:Array)->Dictionary:
	if values.is_empty():return {}
	var ordered:=values.duplicate()
	ordered.sort()
	var result:={"frames":ordered.size(),"max_ms":ordered.back(),"over_50ms":0,"over_100ms":0}
	for p in [50,95,99]:
		result["p%d_ms"%p]=ordered[ceili(p*ordered.size()/100.)-1]
	for value in ordered:
		if value>50.:result.over_50ms+=1
		if value>100.:result.over_100ms+=1
	return result

func _settings()->Dictionary:
	var root:=get_tree().root
	var args:=OS.get_cmdline_user_args()
	var ix:=args.find("--expect")
	var requested:=args[ix+1] if ix>=0 and ix+1<args.size() else "default"
	var actual:=RenderingServer.get_current_rendering_method()
	# In canvas_items mode ViewportTexture.get_size() applies the stretch
	# twice. Use the logical canvas transformed once into its pixel extent.
	var logical:=root.get_visible_rect().size
	var size:=(logical*root.get_stretch_transform().get_scale()).round()
	var adapter:=RenderingServer.get_video_adapter_name()
	var cpu:=adapter.to_lower()
	var software:="llvmpipe" in cpu or "lavapipe" in cpu or "swiftshader" in cpu or "basic render" in cpu
	return {
		"adapter":adapter,"software":software,"api":RenderingServer.get_video_adapter_api_version(),
		"driver":RenderingServer.get_current_rendering_driver_name(),
		"driver_info":OS.get_video_adapter_driver_info() if OS.get_name()=="Windows" else [],
		"requested":requested,"actual":actual,"fallback":requested!="default" and requested!=actual,
		"window":str(root.size),"canvas":str(Vector2i(logical)),"viewport":str(Vector2i(size)),"scale_3d":root.scaling_3d_scale,
		"internal_3d":str(Vector2i(size*root.scaling_3d_scale)),"msaa":root.msaa_3d,
		"quality":world.detail.weather.preset,"vsync":DisplayServer.window_get_vsync_mode(),
		"physics_hz":Engine.physics_ticks_per_second,"start_minutes":1080,"weather":world.detail.weather.mode,
		"warmup_ticks":300,"engine":Engine.get_version_info().string,"platform":OS.get_name()
	}

func run(w):
	world=w
	var headless:=DisplayServer.get_name()=="headless"
	if "--fallback" in OS.get_cmdline_user_args() or Engine.get_write_movie_path()!="":
		_fail("Remove movie capture and fallback models")
		return
	if not headless:DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	Engine.max_fps=0
	world.get_viewport().set_disable_input(true)
	world._start_play()
	var game=world.life
	var story=game.summer
	var football=game.football
	story.state.step=20
	story.state.minutes=1080
	world.detail.weather.mode=1
	world.detail.weather.set_quality(2)
	story.refresh()
	world.player.position=world._ground_point(-9,-69,.9)
	world.heading=.97*PI
	for tick in 300:await get_tree().physics_frame
	story.seconds=0.
	var settings:Dictionary={}
	if not headless:
		settings=_settings()
		print("ROUTE CONFIG ",JSON.stringify(settings))
		if settings.fallback:
			_fail("Renderer fallback, invalid comparison")
			return
		RenderingServer.frame_post_draw.connect(_frame)
	_mark("garage")
	for point in [Vector2(-12.9,-10),Vector2(-18,-10)]:
		await _walk(point)
		if failed:return
	_mark("tree")
	for point in [Vector2(-21,-7),Vector2(-23.5,-1),Vector2(-28,-3),Vector2(-34,-6),Vector2(-36.9,-10)]:
		await _walk(point)
		if failed:return
	world._do_action()
	if not game.dialog_open:
		_fail("No match dialogue")
		return
	for tick in 60:await get_tree().physics_frame
	_mark("derby")
	game.dialog_box.get_child(2).pressed.emit()
	if not football.squad or football.CENTER!=football.HOME:
		_fail("Missing home team")
		return
	for goal in 3:
		world.move_touch=Vector2.UP
		for i in 48:await get_tree().physics_frame
		world.move_touch=Vector2(.74 if goal%2 else -.74,-sqrt(1.-.74*.74))
		for i in 3:await get_tree().physics_frame
		world.move_touch=Vector2.ZERO
		world._do_action()
		for i in 180:
			await get_tree().physics_frame
			if football.goals==goal+1:break
		if football.goals!=goal+1:
			_fail("Shot %d missed"%[goal+1])
			return
	if story.film.scene_id!="C04":
		_fail("Missing C04")
		return
	_mark("C04")
	while story.film.scene_id=="C04":await get_tree().process_frame
	if not world.camera.current or story.current()[0]!="M07":
		_fail("Missing M07")
		return
	if not headless:
		await RenderingServer.frame_post_draw
		RenderingServer.frame_post_draw.disconnect(_frame)
		if settings!=_settings():
			_fail("Settings changed during route")
			return
		var total:=[]
		var result:={}
		for key in samples:
			if samples[key].is_empty():
				_fail("No frames in "+key)
				return
			result[key]=stats(samples[key])
			total.append_array(samples[key])
		result.total=stats(total)
		print("ROUTE RESULT ",JSON.stringify(result))
	print("ROUTE PASS · garage, tree, derby, C04, M07")
	get_tree().quit()
