extends "res://tests/obstacles.gd"
# Same starting poses and input durations on both revisions. Use an empty tour profile.
func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w.detail.weather.set_quality(0)
	for i in 15: await physics_frame
	assert(Saves.benchmark and not Saves.scripted() and w.playing)
	var axis:=Vector2(.298,.955).normalized()
	var along:=Vector2(axis.y,-axis.x)
	var anchor:Vector2=Houses.SITES[2]
	var bed:=anchor+along*3.45-axis*1.25
	var hedge:=Vector2(-9.38,-14.)
	for touch in [false,true]:
		await trial("workshop_bed",bed,axis,.07,touch)
		await trial("drive_hedge",hedge,Vector2.RIGHT,.26,touch)
	print("GARDEN drives ",results," missed ",failures)
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	for frame in 5: await process_frame
	if failures or results!=4:
		quit(1)
		return
	print("GARDEN ACCESS PASS")
	quit()
