extends "res://tests/chapter_one.gd"

func run():
	assert("--residents" in OS.get_cmdline_user_args())
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await menu_ready()
	var panel=w.menu.get_node("CastPreview")
	for i in 6:
		var id:="adult"+str(i)
		assert(panel.role==id and w.selected==i and w.avatar.model.get_meta("resident"))
		var main:Node3D=w.avatar.model
		for other in [panel.actor,w.npcs[i].node.model]:
			assert(other.get_meta("resident") and other.get_meta("slot")==id)
			assert(main.get_meta("motion_player")!=other.get_meta("motion_player"))
			assert(main.get_meta("jersey")!=other.get_meta("jersey"))
		assert(main.get_meta("cast_source")==panel.actor.get_meta("cast_source"))
		assert(w.npcs[i].node.model.get_meta("cast_source").resource_path.ends_with("_mid.res"))
		panel.zoom.pressed.emit()
		assert(panel.plinth.visible)
		panel.zoom.pressed.emit()
		w._select(1)
		for step in 3:await process_frame
	w.menu.enter.pressed.emit()
	await physics_frame
	assert(w.playing)
	print("RESIDENT MENU PASS")
	g=w.life
	s=g.summer
	s.film.finish()
	var before:Vector3=w.player.position
	await walk(Vector2(-12,-10))
	assert(w.player.position.distance_to(before)>1.)
	assert(w.avatar.model.get_meta("resident"))
	print("RESIDENT SELECT PASS ",before.distance_to(w.player.position)," m")
	w.queue_free()
	await process_frame
	quit()
