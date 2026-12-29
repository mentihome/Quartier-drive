extends "res://tests/chapter_one.gd"

# Two group wins, one real loss and a win in the final. Leave the controls
# untouched for different lengths of time after the whistle and after goals.
func run():
	Engine.physics_ticks_per_second=60
	await start()
	s.film.finish()
	s.state.step=43
	s.state.team=[4,3,2]
	s.state.strip="Gold"
	s.refresh()
	w.player.position=w._ground_point(-10,-62,.9)
	for i in 7:await physics_frame
	for game_id in 4:
		var f=g.football
		w._do_action()
		assert(g.dialog_open)
		g.dialog_box.get_child(2).pressed.emit()
		assert(f.active and f.squad and f.squad.roles==[4,3])
		assert(f.ball.material_overlay is ShaderMaterial)
		if game_id==1:
			for tick in 2100:
				await physics_frame
				if not f.active:break
			assert(f.cpu_goals==3 and f.goals==0 and not f.active)
		else:
			for delay in [6,45,120]:
				await attack(f,delay)
		assert(not f.active and g.dialog_open and w.selected==0)
		key(KEY_ESCAPE)
		await restart()
	assert(s.state.wins==2 and s.state.champion and g.trophies==1 and s.current()[0]=="M26")
	print("CUP 60 PASS · delayed starts, 9 passes and goals, CPU win, 4 reloads")
	w.queue_free()
	await process_frame
	quit()

func attack(f,delay:int):
	var who:int=w.selected
	var score:int=f.goals
	var clock:float=f.timer
	var defender:Vector2=f.cpu_pos
	for i in delay:await physics_frame
	assert(f.timer==clock and f.cpu_pos==defender and f.ball_pos==Vector2.ZERO)
	w.move_touch=Vector2.UP
	for i in 48:await physics_frame
	assert(f.kickoff_left==0 and f.timer<clock)
	w.move_touch=Vector2.ZERO
	var origin:Vector2=f.ball_pos
	key(KEY_Q)
	assert(f.squad.approach_left>0. and f.ball_velocity.is_zero_approx())
	var launched:=false
	for i in 62:
		await physics_frame
		if not launched and f.ball_velocity.length()>8.:
			var offset:Vector3=w.player.position-f.CENTER
			assert(Vector2(offset.x,offset.z).distance_to(origin)<=.41)
			launched=true
		if w.selected!=who:break
	assert(launched and w.selected!=who)
	for i in 8:await physics_frame
	assert(not f.squad.trapping)
	var p:Vector3=w.player.position-f.CENTER
	assert(absf(Vector2(p.x,p.z).distance_to(f.ball_pos)-.56)<.02)
	w.move_touch=Vector2(-.17*signf(f.ball_pos.x),-1.).normalized()
	for i in 6:await physics_frame
	w.move_touch=Vector2.ZERO
	key(KEY_E)
	for i in 160:
		await physics_frame
		if f.goals>score:break
	assert(f.goals==score+1)
