extends "res://tests/derby_reel.gd"
# Normal M06 play starting at the public fixture. Drive through the production
# viewport. The match, clock, ball and opponents never receive test values.

func keyboard(code:Key,down:bool):
	var input:=InputEventKey.new()
	input.keycode=code
	input.physical_keycode=code
	input.pressed=down
	Input.parse_input_event(input)
	Input.flush_buffered_events()

func touch_button(b:Button,down:bool,offset:=Vector2.ZERO):
	var e:=InputEventScreenTouch.new()
	e.index=2
	e.position=root.get_final_transform()*(b.get_global_rect().get_center()+offset)
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()

func wait_ticks(count:int):
	for i in count:await physics_frame

func fixture():
	await start()
	w.ambience.stop()
	summer.state.step=20
	summer.state.minutes=1080
	summer.refresh()
	w.detail.weather.set_quality(0)
	w.player.position=w._ground_point(-36.9,-10,.9)
	await wait_ticks(12)
	w._do_action()
	await wait_ticks(4)
	assert(game.dialog_open)
	game.dialog_box.get_child(2).pressed.emit()
	assert(game.football.squad and game.football.CENTER==game.football.HOME)

func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/"):
		quit(2)
		return
	var movie:=not folder.is_empty()
	if movie:
		assert(DisplayServer.get_name()!="headless" and not ResourceLoader.exists("res://audio/neighbors.ogg"))
		RenderingServer.render_loop_enabled=false
	Engine.physics_ticks_per_second=15
	await fixture()
	var f=game.football
	var meter=f.drive
	if movie:
		RenderingServer.render_loop_enabled=true
		RenderingServer.frame_post_draw.connect(record)
	for attempt in 3:
		# Same approach on every attack. Vary the side and how long the
		# player holds the action, including the Android button on shot 2.
		keyboard(KEY_W,true)
		for i in 12:
			if attempt==2 and i==0:keyboard(KEY_E,true)
			if attempt==1 and i==6:touch_button(w.action_button,true)
			await physics_frame
		keyboard(KEY_W,false)
		var dir:=Vector2(.5 if attempt==1 else -.5,-.866)
		var press:=InputEventScreenTouch.new()
		press.position=Vector2(196,476)
		press.index=1
		press.pressed=true
		root.push_input(press,true)
		var drag:=InputEventScreenDrag.new()
		drag.index=1
		drag.position=press.position+dir*90.
		root.push_input(drag,true)
		await physics_frame
		press.pressed=false
		root.push_input(press,true)
		if attempt==0:keyboard(KEY_E,true)
		assert(meter.pressing())
		var hold:float=meter.held
		if attempt==1:touch_button(w.action_button,false)
		else:keyboard(KEY_E,false)
		assert(not meter.pressing())
		await wait_for_shot(f)
		var speed:float=f.ball_velocity.length()
		print("STRIKE ",attempt," at ",hold," s ",speed," m/s ",f.ball_velocity)
		assert(f.ball_velocity.y<0 and signf(f.ball_velocity.x)==signf(dir.x))
		if attempt==0:assert(is_equal_approx(speed,12.5))
		elif attempt==1:assert(speed>14. and speed<17.)
		else:assert(is_equal_approx(speed,18.5))
		for tick in 48:
			await physics_frame
			if f.goals+f.cpu_goals==attempt+1:break
		assert(f.goals==attempt+1)
	assert(not f.active and not f.drive and summer.film.scene_id=="C04")
	if movie:
		await wait_ticks(12)
		RenderingServer.frame_post_draw.disconnect(record)
		RenderingServer.render_loop_enabled=false
	print("SHOT INPUT PASS · tap, touch hold, keyboard hold, alternating aim, C04, frames ",frame)
	summer.film.finish()
	assert(game.Saves.restore().summer.step==21)
	# A fresh free match has no story reward at stake.
	f.start(false,0,"",true)
	meter=f.drive
	var original:int=w.selected
	await wait_ticks(3)
	keyboard(KEY_E,true)
	await wait_ticks(3)
	assert(meter.pressing())
	game.swap_control()
	assert(not meter.pressing() and w.selected!=original)
	keyboard(KEY_E,false)
	assert(f.ball_velocity.is_zero_approx())
	game.swap_control()
	if w.selected!=original:f.squad.control(f.squad.roles.find(original))
	assert(w.selected==original)
	# First thumb controls movement. The other is released outside the
	# shot button, then a focus interruption cancels a keyboard hold.
	var thumb:=InputEventScreenTouch.new()
	thumb.index=1
	thumb.position=root.get_final_transform()*Vector2(196,476)
	thumb.pressed=true
	Input.parse_input_event(thumb)
	Input.flush_buffered_events()
	var steer:=InputEventScreenDrag.new()
	steer.index=1
	steer.position=root.get_final_transform()*Vector2(281,476)
	Input.parse_input_event(steer)
	Input.flush_buffered_events()
	await wait_ticks(2)
	assert(w.move_touch.x>.95)
	touch_button(w.action_button,true)
	await wait_ticks(3)
	assert(meter.pressing() and meter.held>.1 and w.move_touch.x>.95)
	touch_button(w.action_button,false,Vector2(0,-120))
	thumb.pressed=false
	Input.parse_input_event(thumb)
	Input.flush_buffered_events()
	await process_frame
	await wait_ticks(2)
	assert(not meter.pressing() and w.move_touch==Vector2.ZERO and f.ball_velocity.is_zero_approx())
	keyboard(KEY_E,true)
	await wait_ticks(2)
	meter.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	keyboard(KEY_E,false)
	assert(not meter.pressing() and f.ball_velocity.is_zero_approx())
	print("TOUCH STEER PASS · simultaneous shot, release outside and focus loss")
	# Sprint along the touchline and change direction before the corner.
	var top:=0.
	var drained:=false
	touch_button(game.sprint_button,true)
	touch_button(game.sprint_button,false)
	assert(game.sprint)
	for i in 96:
		var pos:Vector3=w.player.position-f.CENTER
		if pos.x<5.5 and i<22:w.move_touch=Vector2.RIGHT
		else:w.move_touch=Vector2.UP if i<55 else Vector2.DOWN
		await physics_frame
		top=maxf(top,w.player.velocity.slide(Vector3.UP).length())
		if meter.tired.has(original):
			drained=true
			break
	assert(top>5. and drained and not game.sprint)
	w.move_touch=Vector2.ZERO
	game.swap_control()
	assert(meter.energy[w.selected]==1.)
	await wait_ticks(52)
	assert(not meter.tired.has(original) and meter.energy[original]>.32 and meter.energy[original]<.65)
	w._open_menu()
	assert(not f.active and not f.drive and not game.sprint)
	print("ENERGY PASS · sprint, fatigue, swap, recovery and exit")
	w.queue_free()
	await process_frame
	quit()
