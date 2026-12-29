extends SceneTree
const Saves=preload("res://scripts/save_service.gd")
const BROKEN='{"version":2,"summer":{"wallet":[100,100,100,100,100,100],"step":0},"objects":{}}'

func _initialize():
	if OS.get_environment("XDG_DATA_HOME")=="" or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/"):
		quit(2)
		return
	call_deferred("run")

func put(path:String, data:String):
	assert(not FileAccess.file_exists(path))
	var f:=FileAccess.open(path,FileAccess.WRITE)
	f.store_string(data)
	f.close()

func run():
	var old:=OS.get_user_data_dir().get_base_dir().path_join("Quartier Drive")
	assert(DirAccess.make_dir_absolute(old)==OK)
	put(old.path_join(Saves.LEGACY),'{"mission":5,"reputation":73}')
	put(old.path_join("model.ref"),"fixture")
	put(Saves.PATH,BROKEN)
	assert(Saves.restore().is_empty())
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	w._start_play()
	var g=w.life
	assert(g.mission==5 and g.summer.state.step==0 and g.reputation==73)
	g._manual_save()
	assert(g.notice=="Spielstand gespeichert.")
	var v:=Saves.restore()
	assert(v.version==2 and v.mission==5 and v.summer.step==0)
	assert(FileAccess.get_file_as_string(old.path_join("model.ref"))=="fixture")
	var found:=false
	for file in DirAccess.get_files_at("user://"):
		if file.begins_with("summer_v2.json.corrupt-"):
			found=FileAccess.get_file_as_string("user://"+file)==BROKEN
	assert(found)
	for key in v:
		var bad:=v.duplicate(true)
		bad.erase(key)
		# Older V2 profiles predate the optional terrain revision.
		assert(Saves.valid(bad)==(key=="ground_revision"),key)
	for pair in [["ground_revision",2],["ground_revision","1"],["held",9],["selected",6],["selected",0.5],["location",["room6",-90,180,0]],["location",["room1",0,0,0]],["skills",{"wash":[]}]]:
		var bad:=v.duplicate(true)
		bad[pair[0]]=pair[1]
		assert(not Saves.valid(bad))
	for pair in [["wallet",[1,2,3,4,5,"6"]],["step",48],["seen",[6]],["team",[1,1]],["experience",{"1":[]}],["night",false],["owned",6]]:
		var bad:=v.duplicate(true)
		bad.summer[pair[0]]=pair[1]
		assert(not Saves.valid(bad))
	for step in [18,19,44]:
		var bad:=v.duplicate(true)
		bad.summer.step=step
		assert(not Saves.valid(bad))
	v.objects.kit=["room4",0]
	assert(not Saves.write(v))
	assert(DirAccess.make_dir_absolute(Saves.PATH+".tmp")==OK)
	g.reputation=99
	g._manual_save()
	assert(g.notice=="Speichern fehlgeschlagen!" and Saves.restore().reputation==73)
	assert(DirAccess.remove_absolute(Saves.PATH+".tmp")==OK)
	assert(g.save_progress())
	var file:=FileAccess.open(Saves.PATH,FileAccess.WRITE)
	file.store_string(BROKEN)
	file.close()
	assert(Saves.restore().reputation==73)
	assert(g.save_progress() and Saves.read_file(Saves.PATH+".bak").reputation==73)
	# Save in the garage, walk out with the kit and reload it outdoors.
	g.summer.state.step=4
	g.enter_room(4)
	g.pick(6)
	assert(g.held==6 and g.summer.state.step==5 and g.save_progress())
	for zone in ["room4","outside"]:
		w.queue_free()
		await process_frame
		w=load("res://world/main.tscn").instantiate()
		root.add_child(w)
		await process_frame
		w._start_play()
		g=w.life
		assert(g.zone==zone and g.held==6 and g.summer.state.step==5)
		if zone=="room4":
			g.leave_room()
			for i in 3: await physics_frame
			assert(g.save_progress())
	w.queue_free()
	await process_frame
	print("SAVE INTEGRITY PASS")
	quit()
