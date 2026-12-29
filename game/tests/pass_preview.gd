extends "res://tests/match_input.gd"
# In the same fixture play to either wing and turn across the defender.
# Exercise both real buttons and keyboard, without moving the defenders.
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60)
	await fixture()
	var f=game.football
	var original:int=w.selected
	var saved=game.Saves.restore()
	for side in [-1,1]:
		for turn in [false,true]:
			if not f.active:f.start(false,0,"",true)
			var marker:Control=f.drive.pass_marker
			await wait_ticks(26)
			assert(not marker.visible and f.squad.pass_hint()==-1)
			assert(marker.mouse_filter==Control.MOUSE_FILTER_IGNORE)
			w.move_touch=Vector2.UP
			await wait_ticks(58)
			w.move_touch=Vector2(side,0.)
			await wait_ticks(14)
			if turn:
				w.move_touch=-w.move_touch
				await wait_ticks(2)
			var near:=int(side>0)
			var target:=1-near if turn else near
			var role:int=f.squad.roles[target]
			assert(f.squad.nearest()==near and f.squad.pass_hint()==target)
			assert(f.squad.under_pressure(target)==turn)
			if side>0:
				keyboard(KEY_Q,true)
				keyboard(KEY_Q,false)
			else:
				touch_button(game.pass_button,true)
				touch_button(game.pass_button,false)
			assert(f.squad.receiver==target and f.squad.pass_hint()==target)
			w.move_touch=Vector2.ZERO
			await wait_ticks(6)
			assert(marker.visible and marker.blocked==turn)
			var head:Vector3=f.squad.players[target].global_position+Vector3.UP*1.14
			assert(marker.position.distance_to(w.camera.unproject_position(head))<34.)
			for i in 90:
				await physics_frame
				if f.squad.receiver==-1:break
			assert(f.squad.receiver==-1 and f.squad.pass_hint()==-1)
			if turn:assert(w.selected==original and f.ai_cooldown>.5 and f.ball_velocity.y>4.)
			else:assert(w.selected==role and f.squad.trapping)
			print("PASS LANE ",side," cross ",turn," role ",w.selected)
			await wait_ticks(5)
			assert(not marker.visible)
			f.abandon()
			await wait_ticks(5)
			assert(not is_instance_valid(marker) and w.selected==original)
	f.start(false,0,"",true)
	w.move_touch=Vector2.UP
	await wait_ticks(52)
	var cue:Control=f.drive.pass_marker
	assert(cue.visible)
	touch_button(w.action_button,true)
	await wait_ticks(6)
	# Releasing the movement thumb must not cancel the shot.
	var thumb:=InputEventScreenTouch.new()
	thumb.index=1
	thumb.position=root.get_final_transform()*Vector2(187,460)
	thumb.pressed=true
	Input.parse_input_event(thumb)
	Input.flush_buffered_events()
	var lift:=thumb.duplicate() as InputEventScreenTouch
	lift.pressed=false
	Input.parse_input_event(lift)
	Input.flush_buffered_events()
	assert(f.drive.pressing() and not cue.visible and f.squad.pass_hint()==-1)
	touch_button(w.action_button,false,Vector2(0,120))
	await wait_ticks(6)
	assert(not f.drive.pressing() and not f.struck and cue.visible)
	keyboard(KEY_TAB,true)
	keyboard(KEY_TAB,false)
	w.move_touch=Vector2.ZERO
	await wait_ticks(6)
	assert(w.selected!=original and not cue.visible)
	f.abandon()
	assert(w.selected==original and saved==game.Saves.restore())
	# No intervening motion event. The release position itself must count.
	for inside in [false,true]:
		f.start(false,0,"",true)
		w.move_touch=Vector2.UP
		await wait_ticks(52)
		mouse_shot(true,Vector2.ZERO)
		await wait_ticks(6)
		assert(f.drive.pressing())
		mouse_shot(false,Vector2.ZERO if inside else Vector2(-160,0))
		await wait_ticks(6)
		await wait_for_shot(f)
		assert(not f.drive.pressing() and f.struck==inside)
		assert((f.ball_velocity.length()>10.)==inside)
		f.abandon()
		await wait_ticks(5)

	w.queue_free()
	await wait_ticks(5)
	print("PASS PREVIEW PASS · both wings, two interceptions, touch, mouse, shot, swap, exit")
	quit()

func mouse_shot(down:bool,offset:Vector2):
	var e:=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=root.get_final_transform()*(w.action_button.get_global_rect().get_center()+offset)
	e.global_position=e.position
	e.pressed=down
	e.button_mask=MOUSE_BUTTON_MASK_LEFT if down else 0
	Input.parse_input_event(e)
	Input.flush_buffered_events()
