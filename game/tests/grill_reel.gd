extends "res://tests/cup_reel.gd"

# Replay M11 after a saved choice in M10. Only the approach starts at a
# checkpoint. Every skewer goes through the touch controls in real time.
func run():
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	s.film.finish()
	s.state.step=28
	s.state.choices["M10-find"]="Rätselduell"
	s.state.minutes=1080
	w.detail.weather.mode=1
	w.detail.weather.set_quality(0)
	s.refresh()
	w.player.position=w._ground_point(-28,-9,.9)
	w.heading=0.
	w.pitch=-.26
	for i in 12:await physics_frame
	if not folder.is_empty():
		assert(DisplayServer.get_name()!="headless" and folder.is_absolute_path())
		RenderingServer.frame_post_draw.connect(record)
	await walk()
	key(KEY_E)
	assert(g.dialog_open)
	for i in 34:await physics_frame
	g.dialog_box.get_child(3).pressed.emit()
	for i in 40:await physics_frame
	var opening:int=s.state.club
	g.dialog_box.get_child(2).pressed.emit()
	var grill=g.activity.grill
	assert(grill.running and grill.bonus and grill.premium)
	assert(not w.detail.dressing.resting_food.visible)
	assert(w.detail.kit.get_node("Grate").find_children("*","MultiMeshInstance3D",false,false)[0].multimesh.instance_count==13)
	for i in 23:await physics_frame
	for lane in 3:
		grill.pads[lane].pressed.emit()
		for i in 9:await physics_frame
	for i in 16*Engine.physics_ticks_per_second:
		await physics_frame
		if not grill.running:break
		assert(not w.avatar.visible and w.camera.current)
		for lane in 3:
			if grill.ready(lane) and grill.cooked[lane]>grill.SECONDS[lane]+.48:
				grill.pads[lane].pressed.emit()
	assert(g.dialog_open and not grill.running and w.avatar.visible)
	assert(w.detail.dressing.resting_food.visible)
	assert(s.current()[0]=="M12" and s.state.club==opening+38)
	assert(g.Saves.restore().summer.choices["M11-net"]==33)
	for i in 35:await physics_frame
	key(KEY_ESCAPE)
	for i in 15:await physics_frame
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(record)
	print("GRILL REEL PASS ",frame)
	w.queue_free()
	for i in 3:await process_frame
	quit()
