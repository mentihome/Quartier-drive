extends SceneTree
# Test driver for the real main scene. Fixed 20 Hz. Use a disposable user directory.
var w
var out:String
var timings:Array[int]=[]
var draws:Array[int]=[]
var primitives:Array[int]=[]

func _initialize():
	var args=OS.get_cmdline_user_args()
	if args.is_empty() or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json") or FileAccess.file_exists("res://world/private_profiles.json"):
		quit(2)
		return
	out=args[0]
	run.call_deferred()

func camera(target:Vector3,offset:Vector3,fov:float):
	w.camera.position=target+offset
	w.camera.look_at(target)
	w.camera.fov=fov

func run():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 3:await process_frame
	var g=w.life
	var rider=w.npcs[6].node
	w.heading=0.
	w.player.position=w._ground_point(-8,-63.8,.87)
	w._start_play()
	# Keep attribution, remove touch controls and floating labels from close-ups.
	for node in w.find_children("*","Label3D",true,false):node.hide()
	for node in w.status.get_parent().get_children():
		if not (node is Label and node.text.begins_with("©")):node.hide()
	w.action_label.get_parent().hide()
	for i in 9:await process_frame
	var last:=Time.get_ticks_usec()
	for i in 320:
		match i:
			20:w.move_touch=Vector2(0,-.4)
			40:w.move_touch=Vector2.ZERO
			44:w._do_action()
			62:w.move_touch=Vector2(0,-.4)
			82:w.move_touch=Vector2.ZERO
			85:g.drop_or_shoot()
			105:w.move_touch=Vector2(.6,.8)*.45
			122:
				g.sprint=true
				w.move_touch=Vector2(.18,.98)
			162:
				g.sprint=false
				w.move_touch=Vector2.ZERO
			174:w._do_action()
			194:
				g.leave_room()
				w._open_menu()
				w._select(1)
				w._start_play()
				w.player.position=w._ground_point(-8,-63.8,.87)
				w.avatar.rotation.y=0
			238:
				w.player.position=rider.position+Vector3(2.1,.38,0)
				w.avatar.rotation.y=PI/2
			253:w.move_touch=Vector2(-.37,0)
			266:w.move_touch=Vector2.ZERO
			270:w._do_action()
		await process_frame
		g.ui.hide()
		for item in g.items:item.node.get_child(1).hide()
		var p:Vector3=w.player.position
		if i<20:
			camera(p+Vector3.UP*.94,Vector3(.34-i*.018,.01,-1.08),34)
		elif i<105:
			camera(p+Vector3(0,.14,-.33),Vector3(2.84,.51,-1.75),42)
		elif i<174:
			camera(p+Vector3.UP*.15,Vector3(2.9,.68,2.14),40)
		elif i<194:
			camera(p+Vector3.UP*.08,Vector3(1,.48,-3.2),41)
		elif i<217:
			camera(p+Vector3.UP*.71,Vector3(0,.03,-1.09).rotated(Vector3.UP,(i-194)*.071),35)
		elif i<241:
			camera(rider.position+Vector3.UP*.13,Vector3(-1.85,.54,1.76),37)
		elif i<282:
			camera((p+rider.position)*.5+Vector3.UP*.13,Vector3(-.25,.78,-3.65),40)
		else:
			camera(p+Vector3.UP*.62,Vector3(-1.06,-.07,-.82),32)
		await RenderingServer.frame_post_draw
		var now:=Time.get_ticks_usec()
		timings.append(now-last)
		draws.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
		primitives.append(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
		if out!="metrics":
			var err=root.get_texture().get_image().save_png(out+"/%04d.png"%i)
			assert(err==OK)
		last=Time.get_ticks_usec()
		if i%10==0 or i in [44,174,270]:print(i," ",p," ",g.zone," ",w.avatar.motion.current_animation," held=",g.held," rider=",rider.route.arrivals)
	for series in [timings,draws,primitives]:
		series.sort()
		print("median / p95 / max ",series[159]," ",series[303]," ",series[-1])
	g.close_dialog()
	w.queue_free()
	for i in 3:await process_frame
	quit()
