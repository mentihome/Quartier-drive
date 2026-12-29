extends "res://tests/match_input.gd"
# Cancellations and held direction at the normal 60 Hz physics rate.
# All inputs start with an ordinary kick-off at the M06 checkpoint.
func run():
	var profile := OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile + "/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second == 60)
	await fixture()
	var f = game.football
	var owner: int = w.selected
	var saved = game.Saves.restore()
	for trial in ["left", "right", "swap", "focus", "lost", "return", "past", "exit"]:
		if not f.active: f.start(false, 0, "", true)
		await wait_ticks(26)
		w.move_touch = Vector2.UP
		await wait_ticks(30)
		keyboard(KEY_E, true)
		await wait_ticks(18)
		if trial in ["left", "right"]:
			w.move_touch = Vector2(-.8 if trial == "left" else .8, -.866).normalized()
			await wait_ticks(4)
		if trial in ["return", "past"]:
			await wait_ticks(18 if trial == "return" else 22)
			# The tackle has cancelled our charge. Releasing the old key
			# cannot steal the ball. A return needs a fresh first-time kick.
			assert(f.ball_velocity.y > 7. and not f.drive.pressing())
			keyboard(KEY_E, false)
			assert(f.squad.approach_left == 0. and not f.struck)
			keyboard(KEY_E, true)
			assert(f.drive.pressing())
		w.move_touch = Vector2.ZERO
		if trial == "lost": await wait_ticks(19)
		var p: Vector3 = w.player.position - f.CENTER
		var aim: Vector2 = f.direction(Vector2(p.x, p.z))
		var speed := 12.5 + 6. * smoothstep(.1, .8, f.drive.held)
		var initial: Vector2 = f.ball_pos
		keyboard(KEY_E, false)
		assert(not f.struck)
		if trial == "past":
			assert(f.squad.approach_left == 0. and f.ball_velocity.y > 7.)
		else:
			assert(f.squad.approach_left > 0. and f.squad.pass_hint() == -1)
		match trial:
			"swap":
				keyboard(KEY_TAB, true)
				keyboard(KEY_TAB, false)
				assert(w.selected != owner)
			"focus":
				f.drive.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			"left", "right":
				w.move_touch = Vector2(-signf(aim.x), 0.)
				keyboard(KEY_Q, true)
				keyboard(KEY_Q, false)
				assert(f.squad.receiver == -1)
			"exit": f.abandon()
		await wait_for_shot(f)
		if trial in ["left", "right", "return"]:
			assert(f.struck and f.ball_velocity.distance_to(aim * speed) < .001)
			var delta: Vector2 = f.ball_pos - initial
			if trial == "return":
				# Only the incoming segment up to the foot, no movement behind us.
				assert(delta.y > 0. and delta.length() <= 7.5 / 60.)
				assert(f.ball_pos.y < w.player.position.z - f.CENTER.z)
			else: assert(delta.is_zero_approx())
			var launch: Vector2 = f.ball_pos
			await physics_frame
			assert((f.ball_pos - launch).dot(aim) > .18)
		else:
			if trial == "lost": assert(f.ball_velocity.y > 5.)
			await wait_ticks(24)
			assert(not f.struck and (not f.squad or f.squad.pending_shot.is_zero_approx()))
		w.move_touch = Vector2.ZERO
		f.abandon()
		await wait_ticks(4)
		assert(w.selected == owner and saved == game.Saves.restore())
		print("SHOT STEP ", trial)
	w.queue_free()
	await wait_ticks(4)
	print("SHOT STEP PASS")
	quit()
