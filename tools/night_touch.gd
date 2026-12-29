extends "res://tests/night_watch.gd"

# Actual screen coordinates through Godot, including letterbox offsets.
func tap(button:Button):
	await process_frame
	var rect:=button.get_global_rect()
	assert(button.is_visible_in_tree() and root.get_visible_rect().encloses(rect))
	var at:=root.get_final_transform()*rect.get_center()
	assert(Rect2(Vector2.ZERO,root.size).has_point(at))
	print("TAP ",button.text," ",at)
	for down in [true,false]:
		var tap_event:=InputEventScreenTouch.new()
		tap_event.position=at
		tap_event.pressed=down
		Input.parse_input_event(tap_event)
		Input.flush_buffered_events()
		await process_frame
	await wait_ticks(6)

func run():
	RenderingServer.render_loop_enabled=false
	Input.emulate_mouse_from_touch=true
	await start()
	s.film.finish()
	w.compact_hud=true
	s.state.step=32
	s.refresh()
	w.player.position=w._ground_point(-20.95,-9.6,.91)
	await wait_ticks(10)
	await tap(g.journal_button)
	await tap(g.dialog_box.get_child(4))
	assert(s.dark() and g.nearest().kind=="watch")
	await tap(w.action_button)
	assert(g.conversation.speaker and root.get_visible_rect().encloses(g.dialog.get_global_rect()))
	await tap(g.dialog_box.get_child(3))
	assert(s.state.patrol.post=="line")
	await walk(Vector2(-18,-10))
	await walk(Vector2(-12,-10))
	await walk(Vector2(-8,-10))
	await walk(Vector2(-2.2,-10.2))
	await turn(-.82)
	await tap(w.action_button)
	assert(g.conversation.detail and root.get_visible_rect().encloses(g.dialog.get_global_rect()))
	var centre:Vector3=s.patrol.lamp.light.global_position
	var projected:Vector2=w.camera.unproject_position(centre)
	assert(projected.x<g.dialog.position.x-80 and projected.x>80)
	await tap(g.dialog_box.get_child(3))
	assert(s.state.patrol.phase=="seek" and not g.conversation.detail)
	await tap(w.action_button)
	await tap(g.dialog_box.get_child(2))
	assert(s.state.patrol.phase=="marked" and not g.dialog_open)
	await walk(Vector2(-8,-10))
	await walk(Vector2(-12,-10))
	await walk(Vector2(-18,-10))
	await walk(Vector2(-20.95,-9.6))
	await tap(w.action_button)
	await tap(g.dialog_box.get_child(2))
	assert(s.state.patrol.phase=="done" and s.state.unity==1)
	await tap(g.dialog_box.get_child(2))
	assert(not g.dialog_open and g.can_move() and g.map_view.visible)
	print("NIGHT TOUCH PASS ",root.size," viewport ",root.get_visible_rect())
	w.queue_free()
	await wait_ticks(4)
	quit()
