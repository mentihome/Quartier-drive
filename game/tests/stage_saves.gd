extends "res://tests/obstacles.gd"

# Exercise the small stage in addition to the large one in the festival
# tour. The second fixture emulates a save inside either old hollow wing.
func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or Saves.active_slot()!=0 or Saves.occupied(0) or Saves.occupied(1) or Saves.benchmark:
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
	await drum_exit(2.03,-1.)
	w.queue_free()
	await process_frame
	var small:=FileAccess.get_file_as_bytes(Saves.PATH)
	var copy:=FileAccess.get_file_as_bytes(Saves.PATH+".bak")
	assert(Saves.select_slot(1,true))
	await load_stage("Grosse Bühne")
	for x in [-35,-27]:
		await restore_at(w._ground_point(x,1,.85))
		var surface:Vector3=w._ground_point(x,1,1.65)
		assert(w.player.position.distance_to(surface)<.03)
		w._start_play()
		w.heading=0
		steer(true,true)
		for tick in 22:await physics_frame
		steer(true,false)
		assert(w.player.position.z<-.9)
		print("STAGE ESCAPE ",x," offset ",w.player.position-surface)
	await drum_exit(2.146667,1.)
	assert(Saves.active_slot()==1)
	assert(small==FileAccess.get_file_as_bytes(Saves.PATH))
	assert(copy==FileAccess.get_file_as_bytes(Saves.PATH+".bak"))
	w.queue_free()
	await process_frame
	print("STAGE SAVES PASS · small stage, two wing saves, backup, wallet, touch")
	quit()

# These z coordinates are consecutive steps recorded before the drum kit
# existed. Physics resolves the two old positions to opposite sides.
func drum_exit(z:float,side:float):
	var origin:Vector3=w.detail.stage_stairs.base
	var saved:=Vector3(origin.x,origin.y+1.451,z)
	await restore_at(saved)
	var settled:Vector3=w.player.position
	var shift:=settled-saved
	assert(absf(shift.x)<.03 and absf(shift.y)<.06)
	assert(shift.z*side>.75 and shift.z*side<1.05,str(shift))
	w._start_play()
	w.heading=0
	w.move_touch=Vector2(0,-side)
	for tick in 14:await physics_frame
	assert(w.player.position.distance_to(settled)<.06)
	w.move_touch=Vector2(0,side)
	for tick in 18:await physics_frame
	w.move_touch=Vector2.ZERO
	var distance:float=(w.player.position.z-settled.z)*side
	assert(distance>1.4 and w.life.save_progress())
	print("DRUM EXIT PASS ",w.life.summer.stage_size," moved ",shift," walked ",distance)

func restore_at(at:Vector3):
	var path:=Saves.slot_path(Saves.active_slot())
	var role:int=w.selected
	var initial=w.life.summer.state.wallet.duplicate()
	var size:String=w.life.summer.stage_size
	w.player.position=at
	assert(w.life.save_progress())
	var original:=FileAccess.get_file_as_bytes(path)
	var backup:=FileAccess.get_file_as_bytes(path+".bak")
	assert(not original.is_empty() and not backup.is_empty())
	w.queue_free()
	await process_frame
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for tick in 12:await physics_frame
	assert(w.life.summer.stage_size==size and w.life.summer.state.step==32)
	assert(w.selected==role and w.life.summer.state.wallet.size()==initial.size())
	for i in initial.size():assert(w.life.summer.state.wallet[i]==initial[i])
	assert(original==FileAccess.get_file_as_bytes(path))
	assert(backup==FileAccess.get_file_as_bytes(path+".bak"))
