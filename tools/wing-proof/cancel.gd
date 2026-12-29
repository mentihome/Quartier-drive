extends "res://tests/match_input.gd"
# Same thumb release below the active button, then Tab. No forced score.
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/"):
		quit(2)
		return
	await fixture()
	var f=game.football
	var original:int=w.selected
	await wait_ticks(16)
	w.move_touch=Vector2.UP
	await wait_ticks(37)
	touch_button(w.action_button,true)
	await wait_ticks(21)
	assert(f.drive.pressing())
	w.move_touch=Vector2.ZERO
	var drop:=Vector2(0,120)
	var rect:Rect2=w.action_button.get_global_rect()
	assert(not rect.has_point(rect.get_center()+drop))
	print("RELEASE ",rect.get_center()+drop," rect ",rect)
	touch_button(w.action_button,false,drop)
	await wait_ticks(7)
	print("KICK ",f.struck," velocity ",f.ball_velocity)
	keyboard(KEY_TAB,true)
	keyboard(KEY_TAB,false)
	await wait_ticks(7)
	print("SWITCH ",original," -> ",w.selected)
	await wait_ticks(18)
	f.abandon()
	w.queue_free()
	await wait_ticks(3)
	print("CANCEL REPLAY PASS")
	quit()
