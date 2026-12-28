extends "res://tests/visual_walk.gd"

# Fixed-camera graphics review only. M01 uses the shared movement driver.
# The final image seeds M06, so its counters exclude the journey there.
func assess(label:String):
	RenderingServer.render_loop_enabled=true
	paused=true
	var view:Transform3D=w.camera.global_transform
	var shade=game.football.arena.get_node_or_null("PitchShade") if game.football.active else null
	print("VIEW ",label," ",w.player.global_position," ",view.origin)
	for q in [2,1,0]:
		var key:String=["low","mid","high"][q]
		w.detail.weather.set_quality(q)
		# Refresh the light-dependent geometry without advancing animation.
		# The previous revision can run this same driver for comparison.
		for npc in w.npcs:
			if npc.node.has_method("_update_shadows"):npc.node._update_shadows()
		if shade:shade._process(0.)
		for i in 4:await RenderingServer.frame_post_draw
		print("COUNT ",label," ",key," ",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))," ",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
		assert(root.get_texture().get_image().save_png(folder.path_join(label+"_"+key+".png"))==OK)
		assert(w.camera.global_transform==view)
	w.detail.weather.set_quality(2)
	paused=false
	RenderingServer.render_loop_enabled=false

func run():
	if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or DisplayServer.get_name()=="headless" or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	summer.state.minutes=1090
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	await collect_kit()
	w.heading=PI
	w.pitch=-.28
	game.sprint=true
	for i in 65:await physics_frame
	var dest:=Vector2(-12.9,summer.letter.position.z)
	for tick in 155:
		if w.player.position.z>=-57.76:break
		var pos:Vector3=w.player.position
		w.move_touch=(dest-Vector2(pos.x,pos.z)).normalized().rotated(w.heading)
		await physics_frame
	assert(w.player.position.z>=-57.76)
	await assess("path")
	await walk(dest)
	game.sprint=false
	w.heading=PI*.5
	await walk(Vector2(-23.7,dest.y))
	game.drop_or_shoot()
	assert(game.held==-1 and summer.state.step==6)
	w.move_touch=Vector2.ZERO
	w.heading=.97*PI
	for i in 12:await physics_frame
	await assess("tree")
	game.notice_time=0.
	summer.state.step=20
	summer.refresh()
	game.football.start(false,0,"",true)
	for i in 5:await physics_frame
	await assess("derby")
	game.football.abandon()
	RenderingServer.render_loop_enabled=true
	await teardown()
	print("LIGHT PASS")
	quit()
