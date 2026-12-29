extends "res://tests/world_corridor.gd"
# Production UI from an isolated M06 checkpoint. No ball, score or timer writes.
var folder:=OS.get_environment("NEIGHBORS_FRAMES")
var frame:=0

func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	Engine.physics_ticks_per_second=15
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	summer.state.step=20
	summer.state.minutes=1080
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	summer.refresh()
	w.heading=PI*.9
	w.player.position=w._ground_point(-23.7,-10,.9)
	for i in 12: await physics_frame
	if not folder.is_empty():
		assert(DisplayServer.get_name()!="headless")
		RenderingServer.frame_post_draw.connect(record)
	await walk(Vector2(-21,-7))
	await walk(Vector2(-23.5,-1))
	for i in 18:
		w.heading=lerpf(PI*.9,PI*.45,smoothstep(0.,17.,i))
		await physics_frame
	await walk(Vector2(-28,-3))
	await walk(Vector2(-34,-6))
	await walk(Vector2(-36.9,-10))
	var entry:Vector3=w.player.position
	w._do_action()
	assert(game.dialog_open)
	for i in 18: await physics_frame
	game.dialog_box.get_child(2).pressed.emit()
	var f=game.football
	assert(f.squad and f.CENTER==f.HOME)
	assert(f.strip and f.strip.clock.text=="1:30" and f.strip.score.text=="0 : 0")
	assert(not game.objective.visible and not w.status.visible)
	assert(summer.film.ball.get_child(0).mesh==f.ball.mesh)
	for goal in 3:
		w.move_touch=Vector2.UP
		for i in 12: await physics_frame
		if w.avatar.model and w.avatar.model.get_meta("slot")=="adult0":
			assert(w.avatar.uniform_on and f.squad.players[0].uniform_on and not f.opponent.uniform_on)
		if goal==0:
			game.pass_button.pressed.emit()
			for i in 16:
				await physics_frame
				if w.selected!=0: break
			assert(w.selected!=0)
			var hud:Rect2=f.strip.get_global_rect()
			assert(hud.end.y<=56 and hud.end.x<600 and hud.size.x>250)
			assert(not hud.intersects(w.action_button.get_global_rect()))
			assert(not hud.has_point(w.camera.unproject_position(f.ball.global_position)))
			print("SCORE STRIP PASS ",hud)
			print("PASS ",f.ball_pos," ",w.player.position-f.CENTER)
			w.move_touch=Vector2.ZERO
			for i in 2: await physics_frame
		w.move_touch=Vector2(-.095,-.995) if goal==0 else Vector2(.50 if goal%2 else -.50,-.866)
		await physics_frame
		w.move_touch=Vector2.ZERO
		w._do_action()
		await wait_for_shot(f)
		assert(f.ball_velocity.length()>12.)
		for i in 45:
			await physics_frame
			if f.goals==goal+1: break
		assert(f.goals==goal+1)
		if f.active:assert(f.strip.score.text=="%d : 0"%f.goals)
		print("GOAL ",f.goals," ",f.cpu_goals)
	assert(summer.film.scene_id=="C04" and not f.active)
	assert(game.Saves.restore().summer.step==21)
	for i in 900:
		if summer.film.scene_id=="": break
		await process_frame
	assert(w.camera.current and w.player.position.distance_to(entry)<.3)
	# Check the return before waiting for another physics tick.
	assert(not w.avatar.uniform_on)
	assert(game.hud.focus and game.hud.focus.scale.x>.05)
	assert(game.map_view.visible and game.journal_button.visible and not game.swap_button.visible and not game.pass_button.visible)
	assert(w.action_button.text=="Benutzen" and w.action_button.visible and "M07" in game.objective.text)
	assert(not f.strip and w.status.visible!=w.compact_hud and game.objective.visible)
	assert(summer.state.wallet[0]==125 and summer.current()[0]=="M07")
	await physics_frame
	for i in 28:
		w.heading=lerpf(PI*.45,-PI*.5,smoothstep(0.,27.,i))
		await physics_frame
	await walk(Vector2(-31.5,-12.2))
	await walk(Vector2(-27.7,-12.2))
	await walk(Vector2(-26.5,-10))
	for i in 12: await physics_frame
	if not folder.is_empty(): RenderingServer.frame_post_draw.disconnect(record)
	print("DERBY REEL PASS frames=",frame)
	w.queue_free()
	for i in 3: await process_frame
	quit()

func record():
	var file:=folder.path_join("%04d.jpg"%frame)
	assert(root.get_texture().get_image().save_jpg(file,.94)==OK)
	frame+=1
