extends SceneTree

# Test harness only. Uses the main scene's controller, interactions and skinned GLBs.
var w
var output:String
var elapsed:Array[int]=[]
var calls:Array[int]=[]
var primitives:Array[int]=[]

func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.size()!=3 or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("res://world/private_profiles.json"):
		quit(2)
		return
	output=args[0]
	if args[2]=="before":
		var baseline:Shader=preload("res://scripts/textile.gdshader")
		baseline.code=FileAccess.get_file_as_string(args[1])
		set_meta("baseline",baseline)
	run.call_deferred()

func shot(where:Vector3,focus:Vector3,fov:float):
	w.camera.position=where
	w.camera.look_at(focus)
	w.camera.fov=fov

func record(path:String):
	var error=root.get_texture().get_image().save_png(output+"/"+path+".png")
	assert(error==OK)

func portraits(actor,tag:String):
	var p:Vector3=actor.global_position
	var eye:float={"a":.88,"b":.67,"c":.42}[tag]
	var centre:=p+Vector3.UP*.1
	for label in ["front","side","back","face"]:
		var angle:float={"front":0.,"side":PI/2.,"back":PI,"face":.23}[label]
		var offset:=Vector3(0,.27,-3.32).rotated(Vector3.UP,angle)
		if label=="face":
			var target:=p+Vector3.UP*eye
			shot(target+Vector3(.19,.04,-1.04),target,34.)
		else:
			shot(centre+offset,centre,41.)
		await RenderingServer.frame_post_draw
		record(tag+"-"+label)
		await process_frame

func run():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	# The capture has no soundtrack. Release looping streams immediately,
	# while the audio server is still processing, before the first shot.
	for player in [w.ambience,w.music]:
		player.stop()
		player.stream=null
	for i in 3:await process_frame
	var g=w.life
	var rider=w.npcs[6].node
	w.heading=0.
	w._start_play()
	w.set_physics_process(false)
	for node in w.find_children("*","Label3D",true,false):node.hide()
	for node in w.status.get_parent().get_children():
		if not (node is Label and node.text.begins_with("©")):node.hide()
	w.action_label.get_parent().hide()
	g.ui.hide()
	w.player.position=w._ground_point(-8,-63.8,.85)
	for i in 2:
		if i==1:w._select(4)
		for frame in 10:await process_frame
		assert(w.avatar.model.get_meta("slot")==str(41+i))
		await portraits(w.avatar,"a" if i==0 else "b")
	w._select(-4)
	w.player.position=w._ground_point(-15,-61,.85)
	rider.position=w._ground_point(-8,-63.8,.76*rider.scale.y)
	rider.rotation.y=0.
	for frame in 10:await process_frame
	assert(rider.model.get_meta("slot")=="43")
	await portraits(rider,"c")
	# Stage a meeting on the same street before recording. No cuts or
	# repositioning once inputs begin. Keep the real chair path planner.
	rider.route=preload("res://scripts/chair_route.gd").new(Vector2(-8,-55))
	w.player.position=w._ground_point(-8,-63.8,.85)
	w.set_physics_process(true)
	for i in 10:await process_frame
	var seen:={}
	var last:=Time.get_ticks_usec()
	for i in 400:
		match i:
			20:w.move_touch=Vector2(0,-.4)
			40:w.move_touch=Vector2.ZERO
			46:w._do_action()
			70:w.move_touch=Vector2(0,-.4)
			98:w.move_touch=Vector2.ZERO
			106:g.drop_or_shoot()
			134:w.move_touch=Vector2(.9,.4)*.4
			146:w.move_touch=Vector2(0,.43)
			172:g.sprint=true
			259:w._do_action()
			352:g.close_dialog()
		if i>=172 and i<259:
			var diff:Vector3=rider.position-w.player.position
			var direction:=Vector2(diff.x,diff.z)
			g.sprint=direction.length()>4.
			w.move_touch=direction.normalized()*(1. if g.sprint else .42) if direction.length()>1.2 else Vector2.ZERO
		if i==259:w.move_touch=Vector2.ZERO
		await process_frame
		g.ui.hide()
		for item in g.items:item.node.get_child(1).hide()
		var p:Vector3=w.player.position
		var t:=smoothstep(130.,198.,float(i))
		var talk:=smoothstep(202.,265.,float(i))
		var focus:Vector3=p.lerp(rider.position,talk*.46)+Vector3.UP*(.13+.2*talk)
		var arm:=Vector3(2.8,.59,-1.94).rotated(Vector3.UP,-1.14*t)
		shot(focus+arm,focus,41.-talk*6.)
		seen[w.avatar.motion.current_animation]=true
		await RenderingServer.frame_post_draw
		elapsed.append(Time.get_ticks_usec()-last)
		calls.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		primitives.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		record("frames/%04d"%i)
		if i in [53,91,166,328]:record("action-%d"%i)
		last=Time.get_ticks_usec()
	print("CLIPS ",seen," stops ",rider.route.arrivals)
	for series in [elapsed,calls,primitives]:
		series.sort()
		print("P50 P95 MAX ",series[199]," ",series[379]," ",series[-1])
	for clip in ["Walk","Run","Pickup","PutDown","Talk"]:assert(seen.has(clip),clip)
	if OS.get_cmdline_user_args()[2]=="after":
		g.close_dialog()
		for j in 4:await process_frame
		var film=g.summer.film
		for scene in ["C00","C03"]:
			film.play(scene)
			film.elapsed=16.35 if scene=="C00" else .2
			for j in 9:await process_frame
			assert(rider.motion.current_animation==("Talk" if scene=="C00" else "Gesture"))
			await RenderingServer.frame_post_draw
			record(scene)
			if scene=="C00":
				var actor=w.npcs[4].node
				assert(actor.model.get_meta("slot")=="42")
				for side in [".L",".R"]:
					var error:float=actor.grip.contacts[side].distance_to(actor.grip.targets[side])
					print("PALM ",side," ",error)
					assert(is_finite(error) and error<.08)
			await process_frame
			film.finish()
			for j in 5:await process_frame
			assert(w.is_physics_processing() and w.camera.current)
	w._open_menu()
	for i in 3:await process_frame
	w.queue_free()
	w=null
	for i in 6:await process_frame
	print("REVIEW PASS")
	quit()
