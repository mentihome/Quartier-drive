extends SceneTree
const Library=preload("res://scripts/characters.gd")

func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	run.call_deferred()

func run():
	assert(not Library.valid_profile("adult6",{"playable":true,"mobility":"walk"}))
	assert(not Library.valid_profile("child3",{"mobility":"walk"}))
	assert(not Library.valid_profile("adult0",{"playable":true,"mobility":"walk","years":9}))
	assert(not Library.valid_profile("adult0",{"playable":"true","mobility":"walk"}))
	assert(not Library.valid_profile("child0",{"playable":false,"mobility":"walk"}))
	assert(not Library.valid_profile("child5",{"playable":true,"mobility":"walk"}))
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 3:await process_frame
	var g=w.life
	var rider=w.npcs[6].node
	var fixtures="--fixtures" in OS.get_cmdline_user_args()
	if fixtures:
		assert(w.avatar.model.get_meta("slot")=="41")
		assert(rider.model and rider.skeleton.find_bone("WheelL")>=0)
		assert(w.npcs[1].node.model.get_meta("slot")=="42")
		assert(not w.npcs[7].node.model)
	w._start_play()
	w.player.position=w._ground_point(-8,-65.2,.9)
	for i in 185:await physics_frame
	assert(rider.route.arrivals==1 and rider.route.point==rider.route.end)
	w._do_action()
	assert(g.held==0)
	for i in 50:
		await process_frame
		if fixtures and i in [24,30,48]:
			for side in [".L",".R"]:
				assert(w.avatar.grip.contacts[side].distance_to(w.avatar.grip.targets[side])<.04)
	g.drop_or_shoot()
	var mesh=g.items[0].node.get_child(0)
	for i in 6:await process_frame
	if fixtures:assert(mesh.position.length()>.3)
	for i in 44:await process_frame
	assert(mesh.position.is_zero_approx())
	w.player.position=rider.position+Vector3(.95,.3,0)
	w._do_action()
	for i in 3:await process_frame
	assert(g.dialog_open and g.dialog_box.get_child(0).text==w.npcs[6].name)
	if fixtures:assert(w.avatar.model.get_meta("gaze").partner==rider.skeleton)
	g.close_dialog()
	# Exercise the shared event guards and checkpoint across each chapter.
	var s=g.summer
	for index in 14:
		var step=s.current()
		if step[1] in ["meet","invite"]:
			for npc in [2,3,4]:s.event(step[1],npc)
		elif step[1]=="bring":s.event("bring",s.STEPS[index-1][2])
		elif s.registry.entries[index].has("choices"):s.event(step[1],s.registry.entries[index].choices.keys()[0])
		else:s.event(step[1],step[2])
		assert(s.state.step==index+1)
		if s.film.scene_id=="C03":s.film.skip_button.pressed.emit()
		if index in [5,9,13]:
			w._open_menu()
			w._select(1 if w.selected==0 else -1)
			w._start_play()
			for i in 3:await process_frame
			assert(w.avatar.role=="adult"+str(w.selected))
			if fixtures:assert(w.avatar.model.get_meta("slot")==str(41+w.selected))
			assert(s.state.step==index+1)
	g.enter_room(0)
	g.leave_room()
	g.save_progress()
	w.queue_free()
	await process_frame
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 3:await process_frame
	assert(w.selected==1 and w.avatar.role=="adult1")
	assert(w.life.summer.state.step==14 and w.life.summer.state.club==265)
	if fixtures:assert(w.avatar.model.get_meta("slot")=="42")
	print("CAST QUALITY PASS fixtures=",fixtures)
	w.queue_free()
	await process_frame
	quit()
