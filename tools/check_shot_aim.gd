extends "res://tests/match_input.gd"
## Check the home pitch with the normal clock. Frame cadence is set by the
## caller. No test values are assigned to the physics rate, ball or players.
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or not FileAccess.file_exists("user://aim-test"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60)
	var scenario:=OS.get_environment("AIM")
	var sticks:={"parry":.50,"goal":.8,"wide":1.1}
	assert(sticks.has(scenario))
	await fixture()
	var f=game.football
	w.move_touch=Vector2.UP
	await wait_ticks(30)
	keyboard(KEY_E,true)
	await wait_ticks(18)
	w.move_touch=Vector2(sticks[scenario],-.866).normalized()
	await wait_ticks(4)
	w.move_touch=Vector2.ZERO
	keyboard(KEY_E,false)
	await wait_for_shot(f)
	var velocity:Vector2=f.ball_velocity
	assert(velocity.y< -12. and velocity.x>0.)
	var actual:=""
	for step in 100:
		await physics_frame
		if game.notice.contains("Parade"):
			actual="parry"
			break
		if f.goals>0:
			actual="goal"
			break
		if f.ball_velocity.y>0. and is_equal_approx(f.ball_pos.y,-f.HALF_LENGTH):
			actual="wide"
			break
	print("AIM ",scenario," ",velocity," outcome ",actual)
	assert(actual==scenario and f.cpu_goals==0)
	f.abandon()
	w.queue_free()
	await process_frame
	print("AIM PASS ",scenario)
	quit()
