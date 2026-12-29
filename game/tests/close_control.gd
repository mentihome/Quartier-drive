extends "res://tests/match_input.gd"
# Play M06 from the existing derby checkpoint. Only the move vector,
# match buttons and keys drive play after the dialogue opens.
func relative() -> Vector2:
	var p:Vector3=w.player.position-game.football.CENTER
	return game.football.ball_pos-Vector2(p.x,p.z)

func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60)
	await fixture()
	var f=game.football
	var owner:int=w.selected
	var save=game.Saves.restore()
	for trial in ["cut","covered","pass","shoot","switch","sprint","turn"]:
		if trial!="cut":
			f.start(false,0,"",true)
		var side:=Vector2.LEFT if trial=="covered" else Vector2.RIGHT
		var sprint:bool=trial=="sprint"
		if sprint:keyboard(KEY_SHIFT,true)
		w.move_touch=Vector2.UP
		await wait_ticks(37 if sprint else 58)
		assert(f.squad.carry_direction.y<-.9)
		w.move_touch=side
		var peak:=0.
		for i in 48:
			var prev:Vector2=f.ball_pos
			await physics_frame
			peak=maxf(peak,f.ball_pos.distance_to(prev)*60.)
			assert(relative().length()<.82)
		assert(peak<=7.21 and relative().dot(side)>.48)
		print("CUT ",trial," at ",f.ball_pos," lead ",relative().dot(side)," speed ",peak)
		if sprint:keyboard(KEY_SHIFT,false)
		w.move_touch=Vector2.ZERO
		match trial:
			"cut","covered":
				w.move_touch=Vector2(side.x*.4,-1.).normalized()
				await wait_ticks(41)
				if trial=="cut":
					assert(relative().dot(w.move_touch)>.52)
					w.move_touch=Vector2.ZERO
					await wait_ticks(18)
					assert(f.ball_velocity.is_zero_approx() and relative().length()<.72)
					w.move_touch=Vector2(.8,1.).normalized()
					await wait_ticks(40)
				# A stationary player and a marked winger can both be tackled.
				assert(f.ball_velocity.y>3. and relative().length()>2.)
			"pass":
				keyboard(KEY_Q,true)
				keyboard(KEY_Q,false)
				for i in 70:
					await physics_frame
					if w.selected!=owner:break
				assert(w.selected!=owner and f.squad.trapping)
				for i in 9:
					await physics_frame
					assert(relative().length()>.44)
				assert(not f.squad.trapping and absf(relative().length()-.56)<.03)
			"shoot":
				keyboard(KEY_E,true)
				await wait_ticks(16)
				keyboard(KEY_E,false)
				await wait_for_shot(f)
				assert(f.ball_velocity.length()>13.)
				await wait_ticks(6)
				assert(relative().length()>1.6 and f.ball_velocity.length()>12.)
			"switch":
				game.swap_button.pressed.emit()
				assert(w.selected!=owner)
				await wait_ticks(2)
				assert(relative().length()>1. and f.ball_velocity.length()>2.)
			"turn":
				w.move_touch=Vector2.LEFT
				await wait_ticks(9)
				assert(relative().length()>1.4 and f.ball_velocity.x>2.)
			"sprint":
				assert(relative().dot(side)>.66)
		assert(f.squad.carry_direction.is_zero_approx() or sprint)
		w.move_touch=Vector2.ZERO
		f.abandon()
		await wait_ticks(3)
		assert(w.selected==owner and game.Saves.restore()==save)
	w.queue_free()
	await wait_ticks(3)
	print("CLOSE CONTROL PASS · two wings, pressure, pass, shot, switch, sprint and reversal")
	quit()
