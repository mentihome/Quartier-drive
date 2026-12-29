extends "res://tests/chapter_one.gd"
func run():
	assert(not OS.get_environment("XDG_DATA_HOME").is_empty())
	assert(not FileAccess.file_exists("user://atelier/bindings.json"))
	Engine.physics_ticks_per_second=60
	await start()
	s.film.finish()
	w.detail.weather.set_quality(0)
	for i in 12:await physics_frame
	var filming=OS.get_environment("FILM")=="true"
	var initial:Vector3=w.player.position
	var cam=Camera3D.new()
	w.add_child(cam)
	cam.fov=37
	var old=""
	var prev=0.
	var switches=0
	var error=0.
	var motion:AnimationPlayer=w.avatar.motion
	var slot=w.avatar.model.get_meta("slot")
	assert(slot=="adult0")
	for npc in w.npcs:assert(npc.node.model.get_meta("slot")==npc.node.role)
	print("BUNDLED CAST ",slot," ",w.npcs.size())
	print("ROLL ",Engine.get_process_frames())
	if filming:RenderingServer.render_loop_enabled=true
	for i in 138:
		w.move_touch=Vector2.UP.rotated((.0 if i<48 else .34 if i<90 else -.16))*(.39 if i<25 or i in range(52,73) or i>=106 else 1.)
		g.sprint=i in range(25,52) or i in range(73,106)
		if i>=124:w.move_touch=Vector2.ZERO
		if i==3:cam.make_current()
		if i>=3:
			var p:Vector3=w.player.position
			var aim:Vector3=p+Vector3.UP*.13
			var pos:Vector3=aim+Vector3(0, .39, -3.69).rotated(Vector3.UP,w.heading+1.04-.012*i)
			cam.global_position=pos
			cam.look_at(aim)
		await process_frame
		var clip=motion.current_animation
		var phase=motion.current_animation_position/motion.current_animation_length
		if clip!=old:
			print("CHANGE ",i," ",old," ",prev," -> ",clip," ",phase," ",w.player.position)
			if old in ["Run","Walk"] and clip in ["Run","Walk"]:
				switches+=1
				error+=absf(wrapf(phase-prev,-.5,.5))
		old=clip
		prev=phase
		if i%12==0:print("ROUTE ",i," ",w.player.position)
	RenderingServer.render_loop_enabled=false
	w.move_touch=Vector2.ZERO
	g.sprint=false
	print("STRIDE RESULT ",switches," ",error," ",initial.distance_to(w.player.position)," ",Engine.get_frames_drawn())
	assert(switches>=3 and initial.distance_to(w.player.position)>8)
	w.ambience.stop()
	w.queue_free()
	for i in 4:await process_frame
	quit()
