extends "res://tests/world_corridor.gd"
# Sample actual movie timelines. These are comparison stills, not a playthrough.
var output:=OS.get_environment("NEIGHBORS_FRAMES")

func run():
	if output.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	w.detail.weather.mode=1
	w.detail.weather.set_quality(2)
	var film=summer.film
	for scene in ["C00","C03","C04","C05","C06"]:
		summer.state.step={"C00":0,"C03":14,"C04":21,"C05":22,"C06":28}[scene]
		summer.state.minutes=550 if scene=="C00" else 1090
		summer.refresh()
		w.detail.weather.update_sky(summer.state.minutes,1)
		film.play(scene)
		for moment in {"C00":[.72,15.85,19.5,23.],"C03":[2.4,6.6],"C04":[4.1],"C05":[2.2,6.5],"C06":[4.6,8.]}[scene]:
			film.elapsed=moment
			film.paused=false
			await RenderingServer.frame_post_draw
			film.paused=true
			for i in 4: await RenderingServer.frame_post_draw
			var path:=output.path_join("%s-%.2f.jpg"%[scene,moment])
			assert(root.get_texture().get_image().save_jpg(path,.97)==OK)
			if scene=="C04":
				var a:Vector3=film.actors.captain.grip.contacts[".R"]
				var b:Vector3=film.actors.adult0.grip.contacts[".R"]
				print("Handshake distance ",a.distance_to(b))
		film.finish()
		assert(w.camera.current)
	w.queue_free()
	for i in 4: await process_frame
	print("FIELD VIEWS PASS")
	quit()
