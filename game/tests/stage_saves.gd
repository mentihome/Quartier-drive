extends "res://tests/obstacles.gd"

# Exercise the small stage in addition to the large one in the festival
# tour. The second fixture emulates a save inside either old hollow wing.
func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or Saves.occupied(0) or Saves.benchmark:
		quit(2)
		return
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func load_stage(size:String):
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for tick in 12:await physics_frame
	w._start_play()
	var summer=w.life.summer
	summer.film.finish()
	summer.state.step=32
	summer.state.choices["M12-build"]=size
	summer.state.choices["M14-game"]="band"
	summer.refresh()
	for tick in 8:await physics_frame
	assert(summer.stage_size==size and w.playing)

func run():
	await load_stage("Kleine Bühne")
	for touch in [false,true]:
		await trial("stage",w.terrace.STAGE,Vector2.RIGHT if touch else Vector2.LEFT,2.5,touch)
	assert(failures==0 and results==2)
	w.queue_free()
	await process_frame
	await load_stage("Grosse Bühne")
	var role:int=w.selected
	var initial=w.life.summer.state.wallet.duplicate()
	for x in [-35,-27]:
		w.player.position=w._ground_point(x,1,.85)
		assert(w.life.save_progress())
		var original:=FileAccess.get_file_as_bytes(Saves.PATH)
		var backup:=FileAccess.get_file_as_bytes(Saves.PATH+".bak")
		w.queue_free()
		await process_frame
		w=load("res://world/main.tscn").instantiate()
		root.add_child(w)
		for tick in 12:await physics_frame
		assert(w.life.summer.stage_size=="Grosse Bühne" and w.life.summer.state.step==32)
		assert(w.selected==role and w.life.summer.state.wallet.size()==initial.size())
		for i in initial.size():assert(w.life.summer.state.wallet[i]==initial[i])
		assert(original==FileAccess.get_file_as_bytes(Saves.PATH))
		assert(backup==FileAccess.get_file_as_bytes(Saves.PATH+".bak"))
		var surface:Vector3=w._ground_point(x,1,1.65)
		assert(w.player.position.distance_to(surface)<.03)
		w._start_play()
		w.heading=0
		steer(true,true)
		for tick in 22:await physics_frame
		steer(true,false)
		assert(w.player.position.z<-.9)
		print("STAGE ESCAPE ",x," offset ",w.player.position-surface)
	w.queue_free()
	await process_frame
	print("STAGE SAVES PASS · small stage, two wing saves, backup, wallet, touch")
	quit()
