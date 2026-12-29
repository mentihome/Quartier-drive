extends "res://tests/chapter_one.gd"
const Saves=preload("res://scripts/save_service.gd")
func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or Saves.occupied(0) or Saves.active_slot()!=0:
		quit(2)
		return
	await start()
	s.film.finish()
	await walk(Vector2(-12,-10))
	await action()
	assert(s.state.step==1)
	# Old slots could put the player at a table centre or inside the net.
	var wallet:Variant=s.state.wallet.duplicate()
	var axis:=Vector2(.298,.955).normalized()
	var bed:Vector2=preload("res://world/homes/row.gd").SITES[2]+Vector2(axis.y,-axis.x)*3.38-axis*.66
	var fixtures := [Vector2(-26,-5),Vector2(-35,-4),Vector2(-55,-15),Vector2(-16.7,-6),bed,Vector2(-9.38,-14.),Vector2(-6.5,-62.5)]
	if "--hill" in OS.get_cmdline_user_args():
		var gardens = w.detail.gardens
		fixtures = [Vector2(20.66,2.5),Vector2(17.9,18.6),Vector2(16.8,9.),Vector2(14.8,9.9),
			Vector2(10.56,9.),gardens.OVEN,gardens.PEN,gardens.SPA,gardens.SWING+Vector2(.72,0)]
	for point in fixtures:
		w.player.position=w._ground_point(point.x,point.y,.9)
		var embedded:Vector3=w.player.position
		assert(g.save_progress())
		var old:=FileAccess.get_file_as_bytes(Saves.PATH)
		var backup:=FileAccess.get_file_as_bytes(Saves.PATH+".bak")
		w.queue_free()
		await process_frame
		w=load("res://world/main.tscn").instantiate()
		root.add_child(w)
		g=w.life
		s=g.summer
		await menu_ready()
		assert(w.player.position.distance_to(embedded)>.3)
		assert(w.player.position.distance_to(embedded)<2.4)
		assert(not w.detail.solids._overlaps(w.player.position,.39))
		if point==bed:
			var recovered:=Vector2(w.player.position.x,w.player.position.z)
			# A point inside the house can still pass a hollow trimesh query.
			assert((recovered-bed).dot(axis)< -1.05)
		assert(old==FileAccess.get_file_as_bytes(Saves.PATH))
		assert(backup==FileAccess.get_file_as_bytes(Saves.PATH+".bak"))
		print("RECOVER ",s.state.step," ",s.state.wallet," expected ",wallet)
		assert(s.state.step==1 and s.state.wallet.size()==wallet.size())
		for i in wallet.size():assert(s.state.wallet[i]==wallet[i])
		w._start_play()
		var from:Vector3=w.player.position
		var away:=Vector2(from.x-embedded.x,from.z-embedded.z).normalized()
		w.move_touch=away.rotated(w.heading)
		for i in 5:await physics_frame
		w.move_touch=Vector2.ZERO
		assert(w.player.position.distance_to(from)>.52)
		print("CLEAR ",point," to ",from)
	var clear:=Vector3(-12,1,-10)
	assert(w.detail.solids.restore_position(clear)==clear)
	print("OBSTACLE SAVE PASS · M01, wallet, original and backup, free movement")
	w.queue_free()
	await process_frame
	quit()
