extends "res://tests/world_corridor.gd"
# Run outside the editor with --fixed-fps 12 and a fresh test profile.
var output:=OS.get_environment("CORRIDOR_CAPTURE")
var camera:Camera3D

func run():
	if output.is_empty() or not DirAccess.dir_exists_absolute(output) or FileAccess.file_exists("res://world/private_profiles.json") or DirAccess.dir_exists_absolute("res://private"):
		push_error("Use generic fixtures and a separate output directory")
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	if "cast" in OS.get_cmdline_user_args():
		await process_frame
		await process_frame
		for npc in w.npcs: assert(npc.node.model!=null)
		assert(w.avatar.model!=null)
		print("12 generic actor models loaded")
	if "portable" in OS.get_cmdline_user_args(): w.detail.weather.set_quality(0)
	w.detail.weather.mode=1
	w.detail.weather.minute=-1
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	if "film" in OS.get_cmdline_user_args():
		await opening_shots()
	elif "houses" in OS.get_cmdline_user_args():
		await visit_houses()
	elif "tour" in OS.get_cmdline_user_args():
		await visit_festival()
	elif "walk" in OS.get_cmdline_user_args():
		await collect_kit()
		summer.state.minutes=1140 if "evening" in OS.get_cmdline_user_args() else 570
		w.detail.weather.last_clock=-1
		w.detail.weather.transition=0
		await record_walk()
	else:
		camera=Camera3D.new()
		w.add_child(camera)
		camera.current=true
		camera.fov=61
		RenderingServer.render_loop_enabled=true
		if "profile" in OS.get_cmdline_user_args():
			await profile()
		elif "intro" in OS.get_cmdline_user_args():
			for i in 72:
				camera.transform=w.detail.corridor.shot("C00",float(i)/71)
				await capture("intro-%03d"%i)
		else:
			await views()
	w.queue_free()
	await process_frame
	await process_frame
	quit()

# Rehearse the full route with normal player input before recording it.
func visit_houses():
	# Walk the original lane with the player controller and shoulder camera.
	await walk(Vector2(-12.9,-61))
	summer.state.minutes=1140
	w.detail.weather.last_clock=-1
	w.detail.weather.transition=0
	game.sprint=false
	w.pitch=-.09
	w.heading=-2.36
	w._update_camera(1)
	var stills:="stills" in OS.get_cmdline_user_args()
	var dry:="dry" in OS.get_cmdline_user_args()
	w.detail.weather.set_quality(2 if stills else 0)
	for i in 360:
		var p:=Vector2(w.player.position.x,w.player.position.z)
		var target:=Vector2(-12.9,21.)
		var aim:=Vector2(0,[-49.,-26.,-3.,20.][mini(3,int((p.y+66.)/23.))])-p
		w.heading=lerp_angle(w.heading,atan2(-aim.x,-aim.y),.092)
		w.move_touch=(target-p).limit_length(.82).rotated(w.heading)
		var render:=not dry and (not stills or i in [29,120,213,310,350])
		RenderingServer.render_loop_enabled=render
		if render: await capture("walk-%03d"%i)
		else: await process_frame
	print("Row walk final ",w.player.position)
	assert(w.player.position.z>19.)

func visit_festival():
	summer.state.step=28
	summer.state.choices["M12-build"]="Kleine Bühne"
	summer.refresh()
	await walk(Vector2(-12.9,-10))
	await walk(Vector2(-13,12))
	await walk(Vector2(-4.2,12.3))
	summer.state.minutes=1140
	w.detail.weather.last_clock=-1
	w.detail.weather.transition=0
	game.sprint=false
	w.pitch=-.13
	w.heading=-1.22
	w._update_camera(1)
	var stills:="stills" in OS.get_cmdline_user_args()
	if stills: w.detail.weather.set_quality(2)
	var record:="dry" not in OS.get_cmdline_user_args()
	RenderingServer.render_loop_enabled=record
	var points:=[Vector2(-3,12.2),Vector2(-13,12),Vector2(-13,-10),Vector2(-18,-10),Vector2(-21,-7),Vector2(-23.5,-1),Vector2(-28,-3),Vector2(-34,-6),Vector2(-34,-10),Vector2(-34,-6),Vector2(-28,-3),Vector2(-23.5,-1),Vector2(-21,-7)]
	var leg:=0
	for i in 360:
		var here:=Vector2(w.player.position.x,w.player.position.z)
		if leg<points.size() and here.distance_to(points[leg])<.37:
			print("gate ",leg," frame ",i)
			leg+=1
		var dir:Vector2=(points[leg]-here).normalized() if leg<points.size() else Vector2.ZERO
		var aim:=dir
		if i<45: aim=(Vector2(-1,10)-here).normalized()
		elif leg>=6 and leg<=7: aim=(Vector2(-31,1)-here).normalized()
		elif leg>=10: aim=(Vector2(-25,-10)-here).normalized()
		elif leg>=8: aim=(Vector2(-29.65,-10.75)-here).normalized()
		w.heading=lerp_angle(w.heading,atan2(-aim.x,-aim.y),.12)
		w.move_touch=dir.rotated(w.heading) if i>=29 and not (203<=i and i<225) else Vector2.ZERO
		# Forward+ stills use the same game camera and inputs as the film.
		var render:=record and (not stills or i in [22,46,149,177,214,260,320,355])
		RenderingServer.render_loop_enabled=render
		if render: await capture("walk-%03d"%i)
		else: await process_frame
	print("Tour legs ",leg," final ",w.player.position)
	assert(leg==points.size())

func record_walk():
	var stroll:="stroll" in OS.get_cmdline_user_args()
	game.sprint=not stroll
	w.pitch=-.12
	w.heading=PI-.051
	w._update_camera(1)
	RenderingServer.render_loop_enabled=true
	var onward:=stroll and "full_route" in OS.get_cmdline_user_args()
	var total:=360 if onward else 348
	var route:=[Vector2(-18,-10),Vector2(-21,-7),Vector2(-23.5,-1),Vector2(-28,-3),Vector2(-34,-6),Vector2(-37,-10)]
	var leg:=0
	var previous_heading:float=w.heading
	for i in range(total if stroll else 240):
		var pos:=Vector2(w.player.position.x,w.player.position.z)
		var dest:=Vector2(-12.9,-10) if pos.y< -10.2 else Vector2(-23.7,-10)
		var offset:=dest-pos
		w.heading=lerp_angle(PI-.051,PI/2,smoothstep(112.,136.,i))
		if stroll:
			var glance:=smoothstep(12.,50.,i)-smoothstep(82.,126.,i)
			w.heading=lerp_angle(PI-.051+.42*glance,PI/2,smoothstep(176.,218.,i))
		if game.held>=0 and offset.length()<.32 and dest.x<-20:
			game.drop_or_shoot()
		w.move_touch=offset.normalized().rotated(w.heading) if game.held>=0 else Vector2.ZERO
		if game.held<0 and onward:
			# Follow the same gates as world_corridor after handing over the kit.
			if leg<route.size() and pos.distance_to(route[leg])<.34:
				leg+=1
			if leg<route.size():
				var forward:Vector2=(route[leg]-pos).normalized()
				w.heading=lerp_angle(previous_heading,atan2(-forward.x,-forward.y),.19)
				w.move_touch=forward.rotated(w.heading)
			else:
				w.heading=previous_heading
		elif game.held<0:
			w.heading=lerp_angle(PI/2,PI*.94,smoothstep(247.,324.,i) if stroll else smoothstep(158.,222.,i))
		previous_heading=w.heading
		await capture("walk-%03d"%i)
		if i%30==0: print(i," ",w.player.position," held=",game.held)
	assert(summer.state.step==6 and game.held==-1)
	if onward:
		print("M01 route legs ",leg," final ",w.player.position)
		assert(leg==route.size())

func views():
	# Use the live M03 interaction to unlock the goals before framing C03.
	summer.state.step=13
	summer.refresh()
	await walk_to_goals()
	if "film" in summer: summer.film.finish()
	camera.current=true
	await walk_to_stage()
	if w.detail.weather.transition>0: w.detail.weather.transition=0.
	for minute in [570,1150,1280]:
		summer.state.minutes=minute
		summer.refresh()
		w.detail.weather.last_clock=-1
		for view in ["entrance","house","tree","pitch","stage","cart","garden"]:
			match view:
				"entrance": camera.transform=w.detail.corridor.shot("C00",.048)
				"house":
					camera.position=Vector3(-15,2,-10)
					camera.look_at(Vector3(-4,3.2,1))
				"stage":
					camera.position=w._ground_point(-26,-8,1.82)
					camera.look_at(w._ground_point(-31,1,1.72))
				"cart":
					camera.position=w._ground_point(-4,13.6,1.65)
					camera.look_at(w._ground_point(-1,10,1.2))
				"garden":
					camera.position=w._ground_point(-23,4.4,1.8)
					camera.look_at(w._ground_point(-32,-2,1.1))
				"tree":
					camera.position=Vector3(-16.8,2.1,-13.8)
					camera.look_at(Vector3(-25,1.8,-10))
				"pitch": camera.transform=w.detail.corridor.shot("C03",.15)
			await process_frame
			await capture("%s-%d"%[view,minute])

func walk_to_goals():
	RenderingServer.render_loop_enabled=false
	await walk(Vector2(-13,-10))
	await walk(Vector2(-18,-10))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-23.5,-1))
	await walk(Vector2(-28,-3))
	await walk(Vector2(-34,-6))
	await walk(Vector2(-37,-10))
	w._do_action()
	game.dialog_box.get_child(2).pressed.emit()
	assert(summer.built)
	RenderingServer.render_loop_enabled=true

func walk_to_stage():
	RenderingServer.render_loop_enabled=false
	await walk(Vector2(-34,-6))
	await walk(Vector2(-28,-3))
	await walk(Vector2(-30,-2))
	for i in summer.STEPS.size():
		if summer.STEPS[i][0]=="M12" and summer.STEPS[i][1]=="build":
			summer.state.step=i
			break
	summer.refresh()
	w._do_action()
	assert(game.dialog_open)
	game.dialog_box.get_child(2).pressed.emit()
	assert(summer.stage_size=="Kleine Bühne")
	RenderingServer.render_loop_enabled=true

func opening_shots():
	var film=summer.film
	for id in ["C00","C03"]:
		if id=="C03":
			summer.state.step=13
			summer.refresh()
			await walk_to_goals()
			assert(film.scene_id=="C03")
			film.finish()
		for time in [570,1280]:
			summer.state.minutes=time
			summer.refresh()
			w.detail.weather.last_clock=-1
			film.play(id)
			RenderingServer.render_loop_enabled=true
			var end:float=w.detail.corridor.ESTABLISHING_SECONDS[id]
			var i:=0
			while film.elapsed<end-.085:
				await capture("%s-%d-%03d"%[id,time,i])
				i+=1
			film.finish()
			assert(w.camera.current and w.is_physics_processing())
			RenderingServer.render_loop_enabled=false
			summer.state.minutes=570
			summer.refresh()
			w.detail.weather.last_clock=-1

func capture(title:String):
	await process_frame
	game.ui.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label): label.hide()
	await RenderingServer.frame_post_draw
	var image:=root.get_texture().get_image()
	var result:=image.save_png(output.path_join(title+".png"))
	if result!=OK:
		push_error("Cannot save "+title)
		quit(1)

func profile():
	camera.transform=w.detail.corridor.shot("C00",.7)
	for preset in 3:
		w.detail.weather.set_quality(preset)
		for frame in 5: await RenderingServer.frame_post_draw
		print("preset=",preset,
			" size=",root.size,
			" calls=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			" primitives=",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME),
			" static_bytes=",OS.get_static_memory_usage())
