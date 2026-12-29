extends "res://tests/match_input.gd"
# Real clock, isolated derby checkpoint. Walk to the first ball, cut
# outside a defender, try a direct shot and sprint down the wing.
func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60)
	await fixture()
	var f=game.football
	var match_ball:MeshInstance3D=f.ball
	var film_ball:MeshInstance3D=summer.film.ball.get_child(0)
	assert(match_ball.mesh==film_ball.mesh and film_ball.material_overlay==null)
	assert(match_ball.material_overlay is ShaderMaterial)
	var original:int=w.selected
	for attack in 3:
		var seconds:float=f.timer
		var opponent:Vector2=f.cpu_pos
		await wait_ticks([55,38,68][attack])
		assert(f.kickoff_left>0. and f.timer==seconds and f.cpu_pos==opponent)
		if attack==1:
			w.move_touch=Vector2.UP
			await wait_ticks(30)
			keyboard(KEY_E,true)
			await wait_ticks(18)
			w.move_touch=Vector2(-.8,-.866).normalized()
			await wait_ticks(4)
		else:
			var prev:int=w.selected
			var sprint:=attack==2
			if sprint:keyboard(KEY_SHIFT,true)
			w.move_touch=Vector2.UP
			await wait_ticks(37 if sprint else 58)
			w.move_touch=Vector2.RIGHT
			await wait_ticks(35 if sprint else 48)
			if sprint:keyboard(KEY_SHIFT,false)
			w.move_touch=Vector2.ZERO
			keyboard(KEY_Q,true)
			keyboard(KEY_Q,false)
			assert(f.squad.approach_left>0.)
			for i in 70:
				await physics_frame
				if w.selected!=prev:break
			assert(w.selected!=prev and f.squad.trapping)
			keyboard(KEY_E,true)
			await wait_ticks(13)
			w.move_touch=Vector2(-.19 if sprint else -.18,-1.).normalized()
			await wait_ticks(6)
			print("WING PASS ",prev," to ",w.selected," sprint ",sprint)
		w.move_touch=Vector2.ZERO
		keyboard(KEY_E,false)
		await wait_for_shot(f)
		assert(f.kickoff_left==0. and f.ball_velocity.y< -12.)
		for i in 105:
			await physics_frame
			if f.goals>attack:break
		print("FINISH ",f.goals," : ",f.cpu_goals)
		assert(f.goals==attack+1 and f.cpu_goals==0)
	assert(not f.active and summer.film.scene_id=="C04")
	var saved=game.Saves.restore()
	assert(saved.summer.step==21 and w.selected==original)
	for i in 900:
		if summer.film.scene_id=="":break
		await physics_frame
	assert(w.camera.current and w.is_physics_processing() and game.Saves.restore()==saved)
	assert(not is_instance_valid(match_ball) and film_ball.material_overlay==null)
	var entry:Vector3=w.player.position
	w.move_touch=Vector2.RIGHT
	await wait_ticks(33)
	assert(w.player.position.distance_to(entry)>1.2 and summer.current()[0]=="M07")
	print("WING DERBY PASS · two passes, three goals, C04, M07")
	w.queue_free()
	await wait_ticks(3)
	quit()
