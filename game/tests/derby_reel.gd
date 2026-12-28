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
	w.heading=PI*.5
	w.player.position=w._ground_point(-30,-10,.9)
	for i in 12: await physics_frame
	if not folder.is_empty():
		assert(DisplayServer.get_name()!="headless")
		RenderingServer.frame_post_draw.connect(record)
	await walk(Vector2(-36.9,-10))
	var entry:Vector3=w.player.position
	w._do_action()
	assert(game.dialog_open)
	for i in 18: await physics_frame
	game.dialog_box.get_child(2).pressed.emit()
	var f=game.football
	assert(f.squad and f.CENTER==f.HOME)
	for goal in 3:
		w.move_touch=Vector2.UP
		for i in 12: await physics_frame
		if w.avatar.model and w.avatar.model.get_meta("slot")=="adult0":
			assert(w.avatar.uniform_on and f.squad.players[0].uniform_on and not f.opponent.uniform_on)
		w.move_touch=Vector2(.50 if goal%2 else -.50,-.866)
		await physics_frame
		w.move_touch=Vector2.ZERO
		w._do_action()
		for i in 45:
			await physics_frame
			if f.goals==goal+1: break
		assert(f.goals==goal+1)
		print("GOAL ",f.goals," ",f.cpu_goals)
	assert(summer.film.scene_id=="C04" and not f.active)
	assert(game.Saves.restore().summer.step==21)
	for i in 900:
		if summer.film.scene_id=="": break
		await process_frame
	assert(w.camera.current and w.player.position.distance_to(entry)<.3)
	assert(summer.state.wallet[0]==125 and summer.current()[0]=="M07")
	for i in 16: await physics_frame
	if not folder.is_empty(): RenderingServer.frame_post_draw.disconnect(record)
	print("DERBY REEL PASS frames=",frame)
	w.queue_free()
	for i in 3: await process_frame
	quit()

func record():
	var file:=folder.path_join("%04d.jpg"%frame)
	assert(root.get_texture().get_image().save_jpg(file,.94)==OK)
	frame+=1
