extends SceneTree
# Replay the last two steps on the empty deck from 250a779 in a clean
# profile. Then load that profile in the build with the new backline.
const Saves=preload("res://scripts/save_service.gd")
func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/"):
		quit(2)
		return
	Engine.physics_ticks_per_second=30
	run.call_deferred()
func run():
	var old:=OS.get_environment("PHASE")=="start"
	var role:=int(OS.get_environment("ROLE"))
	assert(role>=0 and role<6 and Saves.occupied(0)!=old)
	var size: String="Kleine Bühne" if role<3 else "Grosse Bühne"
	var data=Saves.restore()
	var record:PackedByteArray
	var backup:PackedByteArray
	if not old:
		record=FileAccess.get_file_as_bytes(Saves.PATH)
		backup=FileAccess.get_file_as_bytes(Saves.PATH+".bak")
		assert(not backup.is_empty() and not record.is_empty())
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 12:await physics_frame
	var s=w.life.summer
	if old:
		assert(FileAccess.get_file_as_string("res://world/BUILD.txt").strip_edges()=="NEIGHBORS@"+OS.get_environment("STAMP"))
		assert(w.detail.kit.get_node_or_null("Backline")==null)
		w._select(role-w.selected)
		w._start_play()
		s.film.finish()
		s.state.step=32
		s.state.choices["M12-build"]=size
		s.state.choices["M14-game"]="band"
		s.state.wallet[role]=137+role
		s.refresh()
		w.player.position=w._ground_point(-31.,1.,1.64)
		w.heading=0
		for i in 10:await physics_frame
		assert(w.life.save_progress() and role==w.selected)
		w.move_touch=Vector2.DOWN
		for i in (10 if role<3 else 11):await physics_frame
		w.move_touch=Vector2.ZERO
		var p:Vector3=w.player.position
		print("RECORD ",role," ",p)
		assert(absf(p.x+31.)<.05 and absf(p.z-2.05)<.2)
		assert(w.life.save_progress())
		print("ORIGINAL PASS ",role," ",size)
	else:
		assert(w.detail.kit.get_node_or_null("Backline")!=null)
		assert(s.stage_size==size and s.state.step==32 and w.selected==role and s.state.wallet[role]==137+role)
		var original:=Vector3(data.location[1],data.location[2],data.location[3])
		var settled:Vector3=w.player.position
		var delta:=settled-original
		print("RESOLVE ",role," ",original," delta ",delta)
		assert(delta.length()<1.15)
		assert(record==FileAccess.get_file_as_bytes(Saves.PATH) and backup==FileAccess.get_file_as_bytes(Saves.PATH+".bak"))
		w._start_play()
		w.heading=0
		var direction:Vector2=[Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN][role%3]
		# Pushing back into the instrument must stop. Follow the free side.
		if role%3==2:
			var away:Vector2=Vector2.DOWN if delta.z>0. else Vector2.UP
			w.move_touch=-away
			for i in 14:await physics_frame
			w.move_touch=Vector2.ZERO
			var impact:float=w.player.position.distance_to(settled)
			assert(impact<.06,str(impact))
			print("STOP ",role," ",impact)
			direction=away
		w.move_touch=direction
		for i in 18:await physics_frame
		w.move_touch=Vector2.ZERO
		var movement:Vector3=w.player.position-settled
		var dist:float=Vector2(movement.x,movement.z).dot(direction)
		print("ESCAPE ",role," ",dist," ",movement)
		assert(dist>1.4 and w.life.save_progress())
		var newdata=Saves.restore()
		assert(newdata.selected==role and newdata.summer.wallet[role]==137+role and newdata.summer.step==32)
		assert(FileAccess.get_file_as_bytes(Saves.PATH+".bak").size()>0)
		print("DRUM TRANSFER PASS ",role," ",size)
	w.queue_free()
	await process_frame
	quit()
