extends "res://scripts/pc_route.gd"
var start_frame:int
var g
var s
var f
const Saves=preload("res://scripts/save_service.gd")
signal route_started
var interactive:=false
var settings:Dictionary
var original_cap:=0
var summary:=""
var leave:Label
const TICKS:=90*60

# Both modes run the production scene in a disposable profile at the same
# point after the band rehearsal. No in-route teleports or quest rewards.
func _fail(reason:String):
	if failed:return
	failed=true
	if not interactive:
		super._fail(reason)
	else:
		_release()
		g._open_dialog("Rundgang unterbrochen",reason,[["Zurück zum Titel",world._open_menu]])

# Consume only automatic playback inputs. Escape or the always-visible exit
# returns to the original menu even during a slow frame or the C08 film.
func _input(event:InputEvent):
	if not interactive or not Saves.scripted():return
	get_viewport().set_input_as_handled()
	var exit_key:bool=event is InputEventKey and event.pressed and event.keycode==KEY_ESCAPE
	var tap:bool=(event is InputEventScreenTouch or event is InputEventMouseButton) and event.pressed
	if exit_key or (tap and leave.get_global_rect().has_point(event.position)):
		Engine.max_fps=original_cap
		world._open_menu.call_deferred()

func _watch():
	var ui:=CanvasLayer.new()
	ui.layer=50
	add_child(ui)
	leave=Label.new()
	ui.add_child(leave)
	leave.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	leave.offset_left=-294
	leave.offset_top=8
	leave.offset_bottom=74
	leave.offset_right=-13
	leave.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	leave.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	leave.add_theme_stylebox_override("normal",world.hud_panel(Color("#102824")))
	leave.text="Probe beenden    ×"
	leave.add_theme_font_size_override("font_size",21)
	s.film.pause_button.hide()
	s.film.skip_button.hide()

func _release():
	world.move_touch=Vector2.ZERO
	if RenderingServer.frame_post_draw.is_connected(_frame):
		RenderingServer.frame_post_draw.disconnect(_frame)
	Engine.max_fps=original_cap
	if leave:leave.hide()
	s.film.pause_button.show()
	s.film.skip_button.show()
	Saves.tour="play"

func mark(section:String):
	_mark(section)
	print("TOUR ",section," ",(Engine.get_physics_frames()-start_frame)/60.0," s ",world.player.position)

func settle(ticks:int):
	for i in ticks:await get_tree().physics_frame

func walk(point:Vector2,amount:float,angle:float):
	if failed:return
	for tick in 1600:
		var p:Vector3=world.player.position
		var delta:=point-Vector2(p.x,p.z)
		if delta.length()<.21:
			world.move_touch=Vector2.ZERO
			return
		world.heading=rotate_toward(world.heading,angle,1.35/60.)
		world.move_touch=delta.normalized().rotated(world.heading)*amount
		await get_tree().physics_frame
	_fail("Blocked at %s on the way to %s"%[world.player.position,point])

func attack():
	var who:int=world.selected
	var score:int=f.goals
	world.move_touch=Vector2.UP
	await settle(48)
	world.move_touch=Vector2.ZERO
	g.pass_button.pressed.emit()
	for i in 62:
		await get_tree().physics_frame
		if world.selected!=who:break
	if world.selected==who or not f.squad or not f.active:
		_fail("pass")
		return
	await settle(8)
	world.move_touch=Vector2(-.17*signf(f.ball_pos.x),-1.).normalized()
	await settle(6)
	world.move_touch=Vector2.ZERO
	world._do_action()
	for i in 160:
		await get_tree().physics_frame
		if f.goals>score:return
	_fail("shot")

func run(w):
	world=w
	g=w.life
	s=g.summer
	f=g.football
	interactive=Saves.from_menu
	original_cap=Engine.max_fps
	var manual:=Saves.tour=="play"
	if manual:w._select(Saves.tour_role)
	s.state.step=32
	s.state.minutes=1080
	w.detail.weather.mode=1
	var quality:=0 if OS.has_feature("mobile") or "--tour-low" in OS.get_cmdline_user_args() else 2
	w.detail.weather.set_quality(quality)
	s.state.choices["M12-build"]="Grosse Bühne"
	s.state.choices["M14-game"]="band"
	w.player.position=w._ground_point(-9,-69,.9)
	w.heading=PI
	w.pitch=-.24
	w.avatar.rotation.y=PI
	# Optional start in the existing save-free manual tour only.
	if manual and "--festival-zone" in OS.get_cmdline_user_args():
		w.player.position=w._ground_point(-4.2,12.3,.9)
		w.heading=-1.05
		w.pitch=-.14
		w.avatar.rotation.y=w.heading
		s.state.minutes=1140
		w.detail.weather.last_clock=-1
		w.detail.weather.transition=0
	g._apply_progress()
	w._start_play()
	if manual and "--market-zone" in OS.get_cmdline_user_args():
		w.player.position=w._ground_point(-8,-54,.9)
		w.heading=-1.76
		w.avatar.rotation.y=w.heading
		var practice:=preload("res://world/market/practice.gd").new()
		practice.name="MarketPractice"
		w.add_child(practice)
		practice.begin(w)
		return
	if manual:
		g.notify("Proberunde · Spiele am Platz 3 gegen 3 und besuche die Bühne. Menü beendet die Runde.")
		return
	if Engine.physics_ticks_per_second!=60 or Engine.get_write_movie_path()!="":
		_fail("Die Route braucht 60 Physikschritte pro Sekunde ohne Movie Maker.")
		return
	if interactive:_watch()
	else:get_viewport().set_disable_input(true)
	Engine.max_fps=0
	await settle(60)
	if DisplayServer.get_name()!="headless":
		settings=_settings()
		settings.warmup_ticks=60
		if settings.fallback:
			_fail("Grafiktreiber weicht von der Auswahl ab.")
			return
		print("TOUR CONFIG ",JSON.stringify(settings))
		if not "--tour-capture" in OS.get_cmdline_user_args() and not "--fixed-fps" in OS.get_cmdline_args():
			RenderingServer.frame_post_draw.connect(_frame)
	start_frame=Engine.get_physics_frames()
	route_started.emit()
	mark("garage")
	await settle(75)
	await walk(Vector2(-11.5,-58),.52,PI*.94)
	await walk(Vector2(-12,-42),.72,PI*1.1)
	await walk(Vector2(-12.9,-10),1.,PI*.96)
	await walk(Vector2(-18,-10),.7,PI*.64)
	mark("tree")
	await walk(Vector2(-21,-7),.68,PI*.75)
	await walk(Vector2(-23.5,-1),.65,PI*.57)
	await walk(Vector2(-28,-3),.65,PI*.35)
	await walk(Vector2(-34,-6),.8,PI*.45)
	await walk(Vector2(-36.9,-10),.7,PI*.44)
	if failed:return
	await settle(32)
	world._do_action()
	if not g.dialog_open:
		_fail("pitch")
		return
	await settle(120)
	mark("match")
	g.dialog_box.get_child(3).pressed.emit()
	if not f.squad or f.CENTER!=f.HOME:
		_fail("3v3")
		return
	for i in 3:
		await settle(55)
		await attack()
		if failed:return
	mark("dialog")
	if f.active or s.film.scene_id!=s.film.RESULT or f.goals!=3:
		_fail("missing result")
		return
	await settle(150)
	s.film.skip_button.pressed.emit()
	if not w.camera.current or not w.is_physics_processing():
		_fail("result handoff")
		return
	for i in 90:
		w.heading=lerp_angle(PI*.44,PI*1.22,smoothstep(0.,89.,i))
		await get_tree().physics_frame
	await walk(Vector2(-34,-6),.62,PI*1.17)
	if failed:return
	await settle(40)
	w._do_action()
	if not g.dialog_open:
		_fail("stage")
		return
	await settle(140)
	mark("stage")
	g.dialog_box.get_child(2).pressed.emit()
	var r=g.activity.rehearsal
	if not r.running or r.slot!=2:
		_fail("probe")
		return
	while r.running:
		if r.in_window() and r.elapsed>.67 and not r.answered:
			r.pads[r.sequence[r.beat]].pressed.emit()
		await get_tree().physics_frame
	if s.film.scene_id!="C08" or r.hits!=8 or g.activity.Setlist.count(s)!=2:
		_fail("C08")
		return
	mark("C08")
	while s.film.scene_id=="C08":await get_tree().physics_frame
	if not w.camera.current or not w.is_physics_processing() or s.current()[0]!="M16":
		_fail("M16")
		return
	mark("free")
	await walk(Vector2(-26,-8),.64,PI*1.4)
	await walk(Vector2(-20,-9.5),.52,PI*1.56)
	await walk(Vector2(-16,-9.5),.55,PI*1.4)
	if failed:return
	while Engine.get_physics_frames()-start_frame<TICKS:await get_tree().physics_frame
	if Engine.get_physics_frames()-start_frame!=TICKS or world.player.position.distance_to(world._ground_point(-16,-9.5,.9))>.6:
		_fail("Endpunkt verfehlt")
		return
	if RenderingServer.frame_post_draw.is_connected(_frame):
		await RenderingServer.frame_post_draw
		RenderingServer.frame_post_draw.disconnect(_frame)
		var final:=_settings()
		final.warmup_ticks=60
		if settings!=final:
			_fail("Grafikprofil gewechselt")
			return
		var all_frames:=[]
		var result:={}
		for section in samples:
			if samples[section].is_empty():
				_fail("Keine Bilder für "+section)
				return
			result[section]=stats(samples[section])
			all_frames.append_array(samples[section])
		result.total=stats(all_frames)
		print("TOUR RESULT ",JSON.stringify(result))
		summary="%s · %s · %s\n%d Bilder · p50 / p95 / p99 in ms\n%.1f / %.1f / %.1f · %d über 100 ms"%[
			settings.adapter,settings.actual,settings.internal_3d,result.total.frames,result.total.p50_ms,
			result.total.p95_ms,result.total.p99_ms,result.total.over_100ms]
		if settings.software:summary+="\nSoftware-Renderer · keine Geräteabnahme"
	print("TOUR PASS · 5400 ticks, 3 passes, 3 goals, rehearsal, C08, M16")
	if interactive:
		_release()
		g._open_dialog("Proberunde · 90 Sekunden",summary+"\nDu kannst ohne Speichern weiterspielen.",[["Zurück zum Titel",world._open_menu]])
	else:
		get_tree().quit()
