extends SceneTree

func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	run.call_deferred()

func run():
	Engine.physics_ticks_per_second=15
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await physics_frame
	w._start_play()
	var g=w.life
	var f=g.football
	var s=g.summer
	s.state.step=14
	s.refresh()
	f.start(false,0,"pass")
	f.kick()
	assert(not f.struck)
	f.abandon()
	assert(s.state.step==14 and g.matches==0)
	for id in ["pass","dribble","shoot"]:
		assert(s.current()[2]==id)
		var checkpoint:int=s.state.step
		var before:Vector3=w.player.position
		f.start(false,0,id)
		assert(f.ball.material_overlay==null)
		await preload("res://tests/drill_input.gd").play(w,self)
		assert(s.state.step==checkpoint+1 and g.Saves.restore().summer.step==s.state.step)
		assert(g.zone=="outside" and w.player.position.distance_to(before)<.4)
		print("Completed ",id)
		for i in 12: await physics_frame
	assert(g.matches==0 and s.state.club==255)
	f.start(false,0,"pass")
	await preload("res://tests/drill_input.gd").play(w,self)
	assert(s.state.club==255 and s.state.step==17)
	# Pass to the supporting runner, then play a separate full training match.
	f.start(false,0,"",true)
	w.move_touch=Vector2.UP
	for i in 12: await physics_frame
	w.move_touch=Vector2.ZERO
	assert(g.swap_button.get_global_rect().end.y<=root.get_visible_rect().size.y-90)
	assert(not g.map_view.visible and not g.score_label.visible)
	g.pass_button.pressed.emit()
	for i in 19: await physics_frame
	assert(w.selected!=0)
	f.abandon()
	f.start(false,0,"",true)
	# A straight kickoff must now be saved. No edits to ball or goalkeeper.
	w.move_touch=Vector2.UP
	for i in 12: await physics_frame
	w.move_touch=Vector2.ZERO
	w._do_action()
	for i in 18: await physics_frame
	assert(f.goals==0 and f.ball_velocity.y>0)
	print("Central shot saved")
	f.abandon()
	f.start(false,0,"",true)
	for goal in 3:
		w.move_touch=Vector2.UP
		for i in 12: await physics_frame
		w.move_touch=Vector2(.50 if goal%2 else -.50,-.866)
		await physics_frame
		w.move_touch=Vector2.ZERO
		w._do_action()
		print("Shot ",f.ball_velocity)
		for i in 45:
			await physics_frame
			if f.goals==goal+1: break
		assert(f.goals==goal+1)
	assert(not f.active and not g.dialog_open and g.matches==1)
	assert(s.film.scene_id==s.film.RESULT and s.film.camera.current)
	assert(f.goals==3 and f.cpu_goals==0 and "3   :   0" in s.film.result_label.text)
	var receipt:Dictionary=g.Saves.restore()
	assert(receipt.matches==1 and receipt.summer.step==17 and receipt.summer.club==255)
	for i in 28:await physics_frame
	s.film.skip_button.pressed.emit()
	assert(w.camera.current and w.is_physics_processing() and s.film.scene_id=="")
	assert(g.Saves.restore()==receipt and g.matches==1)
	w.queue_free()
	await process_frame
	print("TRAINING PASS")
	quit()
