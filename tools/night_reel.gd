extends "res://tests/world_corridor.gd"

# The route stages the evening of M15 only. No teleports, animation commands,
# camera nodes, direct answers or state edits after input begins.
func wait_ticks(count:int):
	for tick in count:await physics_frame

func key(code:Key):
	var event:=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	w._unhandled_input(event)

func look(yaw:float):
	var change:=clampf(angle_difference(w.heading,yaw),-.046,.046)
	var finger:=InputEventScreenDrag.new()
	finger.index=1
	finger.relative=Vector2(-change/.004,0)
	w._unhandled_input(finger)

func touch(down:bool):
	var finger:=InputEventScreenTouch.new()
	finger.index=1
	finger.position=Vector2(945,370)
	finger.pressed=down
	w._unhandled_input(finger)

func turn(yaw:float,count:int):
	touch(true)
	for i in count:
		look(yaw)
		await physics_frame
	touch(false)

func travel(point:Vector2):
	touch(true)
	for i in 360:
		var to:=point-Vector2(w.player.position.x,w.player.position.z)
		if to.length()<.29:
			touch(false)
			w.move_touch=Vector2.ZERO
			return
		look(atan2(-to.x,-to.y))
		w.move_touch=to.normalized().rotated(w.heading)
		await physics_frame
	push_error("N02 blocked at %s heading to %s"%[w.player.position,point])
	quit(1)

func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json") or DirAccess.dir_exists_absolute("user://frescoflow") or ResourceLoader.exists("res://audio/neighbors.ogg"):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	summer.film.finish()
	w.music.stop()
	summer.state.step=32
	summer.state.minutes=1135
	summer.refresh()
	w.detail.weather.set_quality(2)
	w.heading=1.39
	w.pitch=-.17
	w.avatar.rotation.y=1.39
	w.player.position=w._ground_point(-16,-10,.91)
	await wait_ticks(16)
	RenderingServer.render_loop_enabled=true
	await wait_ticks(64)
	key(KEY_J)
	await wait_ticks(84)
	assert(game.dialog_box.get_child(4).text=="Nachtwache starten")
	game.dialog_box.get_child(4).pressed.emit()
	await wait_ticks(78)
	await travel(Vector2(-20.95,-9.6))
	await turn(1.13,48)
	w._do_action()
	assert(game.conversation.speaker and summer.patrol.guard==game.conversation.speaker)
	await wait_ticks(331)
	key(KEY_1)
	await turn(.05,56)
	await travel(Vector2(-19.2,-17.7))
	await turn(.48,92)
	assert(summer.patrol.in_view())
	w._do_action()
	await wait_ticks(190)
	assert(game.conversation.detail and summer.state.patrol.bands==2)
	key(KEY_2)
	assert(summer.state.patrol.phase=="marked")
	await wait_ticks(155)
	await turn(2.9,81)
	await travel(Vector2(-20.95,-9.6))
	await turn(1.13,58)
	w._do_action()
	assert(game.conversation.speaker)
	await wait_ticks(152)
	key(KEY_1)
	await wait_ticks(198)
	key(KEY_ESCAPE)
	await turn(-.1,40)
	await travel(Vector2(-18.2,-10.))
	await wait_ticks(32)
	assert(not game.dialog_open and game.can_move() and summer.state.unity==1)
	assert(summer.state.patrol.phase=="done" and summer.state.night=="hint" and summer.state.step==32)
	assert(game.Saves.restore().summer.patrol.phase=="done")
	print("NIGHT REEL PASS ",Engine.get_process_frames()," frames, N02 -> N03, M15 preserved")
	w.queue_free()
	await wait_ticks(4)
	quit()
