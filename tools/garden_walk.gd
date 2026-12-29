extends "festival_ramp.gd"

# Regular movement, prompts and camera throughout. Only the starting pose is staged.
const PATH:=[[-10,-67],[-10.5,-55],[5,-59.5],[16,-61],[27,-59],[26,-47],[24.55,-42],[23.65,-37],[16,-37.2,0],
	[22.9,-36.4],[22.15,-25],[21.15,-19],[20.0,-10.1],[11,-10],[11,-12.7],[10.78,-14.07,1],
	[11,-12.35],[11,-10],[20.0,-10.1],[19.28,-5],[19.3,3.3],[16.4,3.48],[12.7,5.9,4],[10,5.6],[8.6,4.7],[4.05,4.62],[3.24,6.5],[3.92,9.16],[6.35,8.5,2],
	[3,10.7],[-.45,12.2],[-6,12.3],[-12.94,11.8],[-12.36,-10],[-19,-10],[-22.2,-10]]
var length_m:=0.

func run():
	var home:=OS.get_environment("XDG_DATA_HOME")
	assert(not home.is_empty() and OS.get_user_data_dir().begins_with(home+"/"))
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg") and not FileAccess.file_exists("user://atelier/bindings.json"))
	RenderingServer.render_loop_enabled=false
	await start()
	summer.film.finish()
	w.music.stop()
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Musik"),true)
	summer.state.step=32
	summer.state.minutes=1130
	summer.state.choices["M12-build"]="Grosse Bühne"
	summer.state.choices["M14-game"]="band"
	summer.refresh()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(0)
	if "wide" in OS.get_cmdline_user_args():
		var body:CollisionShape3D=w.player.get_child(0)
		body.shape=body.shape.duplicate()
		body.shape.radius=.49
		print("WIDTH ",body.shape.radius*2.)
	w.heading=-2.4
	w.pitch=-.18
	w.player.position=w._ground_point(-9,-74,.91)
	for i in 32:await physics_frame
	if not folder.is_empty():
		RenderingServer.frame_post_draw.connect(capture)
		RenderingServer.render_loop_enabled=true
	for target in PATH:
		var to:=Vector2(target[0],target[1])
		for tick in 700:
			var p:=Vector2(w.player.position.x,w.player.position.z)
			var delta:=to-p
			if delta.length()<.22:break
			if tick==699:
				push_error("BLOCKED %s to %s"%[p,to])
				quit(1)
				return
			var yaw:=atan2(-delta.x,-delta.y)
			w.heading=rotate_toward(w.heading,yaw,.033)
			w.move_touch=delta.normalized().rotated(w.heading)
			await physics_frame
			length_m+=p.distance_to(Vector2(w.player.position.x,w.player.position.z))
		print("ARRIVE ",to)
		w.move_touch=Vector2.ZERO
		if target.size()==3:
			for j in 85:
				w.heading=rotate_toward(w.heading,-2.98 if target[2]==4 else (.79 if target[2]==1 else .21),.045)
				await physics_frame
			var c:Dictionary=game.nearest()
			print("PROMPT ",c)
			assert(c.get("kind")=="garden" and c.index==target[2])
			w._do_action()
			for j in (262 if c.index==0 else 165):await physics_frame
			var gardens=w.detail.gardens
			if c.index==0:
				assert(gardens.baking==0 and gardens.pie.visible)
				w._do_action()
				assert(not gardens.pie.visible)
			if c.index==1:assert(gardens.jets)
			if c.index==2:assert(gardens.feed.visible)
			if c.index==4:
				for tick in 300:
					if not game.watering():break
					await physics_frame
				assert(not game.watering() and gardens.bloom>0.)
	for j in 62:await physics_frame
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
	assert(w.camera.current and w.playing and w.player.is_on_floor() and summer.current()[0]=="M15")
	print("GARDEN WALK PASS ",frames," distance ",length_m)
	w.queue_free()
	for j in 4:await process_frame
	quit()
