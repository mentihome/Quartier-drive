extends SceneTree
# Exercise the production scene and time/mission hooks in a clean test profile.
func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		push_error("Use an empty XDG_DATA_HOME")
		quit(2)
		return
	call_deferred("run")

func run():
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	w._start_play()
	await process_frame
	var detail=w.detail
	var summer=w.life.summer
	var weather=detail.weather
	var kit=detail.kit
	assert(kit.batches.size()>0 and not summer.built)
	var original=kit.batches.size()
	var markers={}
	for destination in w.life.destinations:
		markers[destination.id]=destination.pos
	assert(markers.has("pitch") and markers.has("fest") and markers.has("stage"))
	summer.state.step=28
	summer.state.choices["M12-build"]="Kleine Bühne"
	summer.refresh()
	assert(summer.built and kit.batches.size()>original)
	var count=kit.batches.size()
	summer.refresh()
	assert(kit.batches.size()==count)
	weather.set_quality(0)
	assert(not weather.sun.shadow_enabled)
	weather.set_quality(2)
	assert(weather.sun.shadow_enabled)
	weather.mode=2
	weather.update_sky(900,1)
	assert(weather.wet and kit.material("gravel").get_shader_parameter("wet")>0)
	weather.mode=1
	weather.update_sky(1260,1)
	assert(not weather.wet and kit.lights.front().visible)
	assert(kit.material("glass").get_shader_parameter("glow")>.5)
	weather._process(.1)
	summer.state.minutes=1260
	weather._process(.1)
	assert(weather.transition>0 and weather.minute<1200)
	weather._process(5.)
	assert(weather.minute==1260)
	summer.state.minutes=480
	weather._process(.1)
	assert(weather.minute<360 and summer.state.minutes==480)
	weather._process(5.)
	assert(weather.minute==480)
	for tournament in [false,true]:
		w.life.football.start(tournament,0)
		await process_frame
		await process_frame
		assert(is_instance_valid(detail.score))
		assert(detail.score.is_inside_tree())
		w.life.football.abandon()
		await process_frame
		assert(not is_instance_valid(detail.score))
	w.queue_free()
	await process_frame
	print("WORLD GRAPHICS PASS")
	quit()
