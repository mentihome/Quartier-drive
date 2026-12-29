extends "res://tests/world_corridor.gd"
# Same lens, time, approach and player input on both revisions.
func run():
	var output:=OS.get_environment("ROW_CAPTURE")
	if not DirAccess.dir_exists_absolute(output) or FileAccess.file_exists("res://world/private_profiles.json") or DirAccess.dir_exists_absolute("res://private"):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	await start()
	w.ambience.stop()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(0 if "walk" in OS.get_cmdline_user_args() or "portable" in OS.get_cmdline_user_args() else 2)
	var preview:="preview" in OS.get_cmdline_user_args()
	if not preview: await collect_kit()
	if "festival" in OS.get_cmdline_user_args():
		summer.state.step=28
		summer.state.choices["M12-build"]="Kleine Bühne"
		summer.refresh()
	summer.state.minutes=1320 if "night" in OS.get_cmdline_user_args() else 1140
	if "morning" in OS.get_cmdline_user_args(): summer.state.minutes=428
	w.detail.weather.last_clock=-1
	w.detail.weather.transition=0
	for layer in w.find_children("*","CanvasLayer",true,false): layer.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label):label.hide()
	RenderingServer.render_loop_enabled=true
	if "walk" in OS.get_cmdline_user_args():
		game.sprint=true
		w.pitch=-.13
		w.heading=PI-.051
		w._update_camera(1)
		for i in 115:
			var pos:=Vector2(w.player.position.x,w.player.position.z)
			w.heading=PI-.051+.71*(smoothstep(31.,59.,i)-smoothstep(82.,111.,i))
			w.move_touch=(Vector2(-12.9,-10)-pos).normalized().rotated(w.heading)
			await shot(output,"walk-%03d"%i)
			if i%30==0: print(i," ",pos)
	else:
		var camera:=Camera3D.new()
		w.add_child(camera)
		camera.current=true
		camera.fov=51.
		var keys:=["panorama","second","fourth","lane","lawn"]
		if "festival" in OS.get_cmdline_user_args():
			keys=["panorama","gate","valley","cart","grove","net","pitch","hearth","garden"]
		if "sideline" in OS.get_cmdline_user_args(): keys=["touchline","court"]
		if "ridge" in OS.get_cmdline_user_args():
			keys=["entry","apron","roof","street","pair","plan"]
		if "zone" in OS.get_cmdline_user_args(): keys=["cart","patio","stage","hearth","grove","courtyard"]
		if "detail" in OS.get_cmdline_user_args(): keys=["cart","patio","courtyard","grove","close","trunk","stage"]
		if "review" in OS.get_cmdline_user_args(): keys=["patio","close","courtyard","stage"]
		if "picnic" in OS.get_cmdline_user_args(): keys=["bench","dinner","basket","courtyard","grove","stage"]
		if "studios" in OS.get_cmdline_user_args(): keys=["third","row","second","fourth","back"]
		if "gable" in OS.get_cmdline_user_args(): keys=["loft","violet","end","back","first"]
		if "extension" in OS.get_cmdline_user_args(): keys=["frontage","corner","third","facade","row","back"]
		if "approach" in OS.get_cmdline_user_args(): keys=["path","drive","entry3"]
		for key in keys:
			var view:Array={
				"stage":[w._ground_point(-27,-6,1.74),w._ground_point(-31,1,1.73)],
				"basket":[w._ground_point(-22.9,-6.73,.84),w._ground_point(-24,-6,.31)],
				"bench":[w._ground_point(-23.4,-7.5,1.52),w._ground_point(-26,-5,.92)],
				"dinner":[w._ground_point(-17.7,-5.1,1.38),w._ground_point(-20,-3,1.0)],
				"patio":[w._ground_point(-6.4,7.4,1.78),w._ground_point(-1,16,2.55)],
				"close":[w._ground_point(-3.8,12.9,1.64),w._ground_point(-.55,18.2,2.1)],
				"trunk":[w._ground_point(-23.8,-7.45,1.58),w._ground_point(-25,-10,2.51)],
				"courtyard":[w._ground_point(-22,-15,1.77),w._ground_point(-30,-3,1.84)],
				"entry":[Vector3(-23,15,-102),Vector3(-12,1,-50)],
				"apron":[w._ground_point(-10.8,-87.7,2.1),w._ground_point(-.9,-77,1.2)],
				"roof":[Vector3(-5,12,-65),Vector3(7,6,-50)],
				"street":[w._ground_point(-10.8,-61,1.75),w._ground_point(-6,-44,2.18)],
				"pair":[Vector3(-6.4,4.9,-45),Vector3(4.2,4.6,-28)],
				"plan":[Vector3(-8,154,-30),Vector3(-8,0,-29.9)],
				"panorama":[Vector3(-25,18,-85),Vector3(-9,2,-27)],
				"second":[Vector3(-11,2.2,-40),Vector3(0,3.1,-27)],
				"row":[Vector3(-43,23,-43),Vector3(1,3,-15)],
				"third":[Vector3(-14,3,-13),Vector3(-3,3.5,-3)],
				"corner":[w._ground_point(-19.8,-5.1,1.63),Vector3(-8,2.9,.3)],
				"facade":[w._ground_point(-15.25,-10.45,1.55),Vector3(-6.45,2.99,-3.55)],
				"frontage":[w._ground_point(-13.5,-12,1.58),Vector3(-6.5,2.96,-3.95)],
				"path":[w._ground_point(-11.1,-9.7,1.57),Vector3(-5.06,2.94,-3.96)],
				"drive":[w._ground_point(-12.92,-9.66,1.56),Vector3(-6.32,3.13,-3.88)],
				"entry3":[w._ground_point(-10.46,-10.63,1.61),Vector3(-5.68,3.1,-3.88)],
				"first":[Vector3(-12,3.1,-51),Vector3(2,3,-46)],
				"loft":[Vector3(-12,2.75,-13),Vector3(-3.7,3,-22)],
				"violet":[Vector3(-15,2.1,18),Vector3(-6,2.3,23)],
				"end":[Vector3(-19,3.5,-4),Vector3(-6,4,1)],
				"back":[Vector3(-9,13,1),Vector3(4,4,22)],
				"fourth":[Vector3(-15,2.2,10),Vector3(-3,3.2,21)],
				"lane":[Vector3(-12,1.72,-46),Vector3(-7,2,-25)],
				"hearth":[w._ground_point(-27.96,-9.47,1.54),w._ground_point(-29.64,-10.75,.49)],
				"garden":[w._ground_point(-26.83,-6.45,1.52),w._ground_point(-29.36,-9.56,1.04)],
				"gate":[Vector3(-13,17,-108),Vector3(-11,2,-50)],
				"valley":[Vector3(-25,10,-28),Vector3(-100,6,100)],
				"cart":[w._ground_point(-3,13.2,1.55),w._ground_point(-1,10,1.19)],
				"grove":[w._ground_point(-22.7,-6.8,1.69),w._ground_point(-27.5,-9.2,1.05)],
				"net":[w._ground_point(-31,-9,1.85),w._ground_point(-35,-4,1.25)],
				"touchline":[w._ground_point(-56,-12,4.3),w._ground_point(-42,-10,1.1)],
				"court":[w._ground_point(-49,1,5.6),w._ground_point(-44,-11,.7)],
				"pitch":[w._ground_point(-49,-25,3.6),w._ground_point(-42,-6,1.4)],
				"lawn":[Vector3(-10,1.4,-26),Vector3(-7.6,.8,-24)]}[key]
			camera.position=view[0]
			camera.look_at(view[1])
			if preview and "zone" not in OS.get_cmdline_user_args() and "ridge" not in OS.get_cmdline_user_args() and key not in ["panorama","second","garden","cart","net","touchline","court"]: continue
			if not preview:
				await process_frame
			if key=="stage" and "measure" in OS.get_cmdline_user_args():
				# Wait for shaders, then sample wall time without PNG encoding.
				for j in 3: await RenderingServer.frame_post_draw
				var samples:Array[float]=[]
				for j in 12:
					var start_us:=Time.get_ticks_usec()
					await RenderingServer.frame_post_draw
					samples.append((Time.get_ticks_usec()-start_us)*.001)
				samples.sort()
				print("stage ms median=",(samples[5]+samples[6])*.5," max=",samples[-1]," static_bytes=",OS.get_static_memory_usage()," samples=",samples)
			await shot(output,key)
			print(key," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
	w.queue_free()
	await process_frame
	quit()

func shot(output:String,key:String):
	await process_frame
	game.ui.hide()
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(output.path_join(key+".png"))==OK)
