extends SceneTree

func _initialize() -> void:
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		push_error("Tests benötigen ein leeres XDG_DATA_HOME.")
		quit(2)
		return
	call_deferred("run")

func run() -> void:
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	assert(w.menu.visible)
	assert(w.profiles.size()==6)
	w._select(1)
	assert(w.selected==1)
	w._start_play()
	assert(w.playing and not w.menu.visible)
	w.move_touch=Vector2(0,-1)
	var initial:Vector3=w.player.position
	for i in range(45):
		await physics_frame
	assert(w.player.position.distance_to(initial)>0.3)
	w.move_touch=Vector2.ZERO
	var g:Node=w.life
	assert(g.mission==0)
	# Talk to an adult through context prompt, accept the help dialogue.
	w.player.position=w.npcs[0].node.position+Vector3(0,0,.4)
	w._do_action()
	assert(g.dialog_open)
	g._offer_help(0)
	assert(g.mission==1)
	g.close_dialog()
	# Pick up and drop crate at actual destination.
	w.player.position=g.items[0].node.position+Vector3.UP*.7
	g.interact()
	for tick in 180:
		if g.crate_approach.index<0:break
		await physics_frame
	assert(g.held==0)
	w.player.position=g.destinations[0].pos+Vector3.UP*.8
	g.drop_or_shoot()
	assert(g.mission==2 and g.held==-1)
	# Enter room, pick up basket, exit while carrying, deliver.
	w.player.position=g.doors[0].pos+Vector3.UP*.8
	g.enter_room(0)
	assert(g.zone=="room0")
	w.player.position=g.items[1].node.position+Vector3.UP*.7
	g.interact()
	assert(g.held==1)
	g.leave_room()
	assert(g.zone=="outside" and g.held==1)
	w.player.position=g.destinations[1].pos+Vector3.UP*.8
	g.drop_or_shoot()
	assert(g.mission==3)
	w.player.position=g.items[2].node.position+Vector3.UP*.7
	g.pick(2)
	w.player.position=g.destinations[2].pos+Vector3.UP*.8
	g.drop_or_shoot()
	assert(g.mission==4)
	# Real shot control, then three simulated goal crossings to check scoring.
	var f:Node=g.football
	f.start(false,0)
	assert(f.active)
	w.player.position=f.CENTER+Vector3(0,1,.6)
	w.avatar.rotation.y=0
	f.cooldown=0
	f.kick()
	assert(f.ball_velocity.length()>5)
	for i in range(3):
		f.ball_pos=Vector2(0,-11.1)
		f.ball_velocity=Vector2(0,-2)
		f.tick(.016)
	assert(not f.active and g.mission==5)
	g.close_dialog()
	# Tournament progression, three actual scoring matches.
	for round in range(3):
		f.start(true,round)
		for i in range(3):
			f.ball_pos=Vector2(0,-11.1)
			f.ball_velocity=Vector2(0,-2)
			f.tick(.016)
		g.close_dialog()
	assert(g.mission==6 and g.trophies==1)
	# The shared tree gives priority to the active campaign interaction.
	g.destination(0)
	assert(g.mission==6 and g.dialog_open)
	g.dialog_box.get_child(2).pressed.emit()
	g.close_dialog()
	assert(g.summer.state.step==1)
	g.destination(0)
	assert(g.mission==7)
	g.close_dialog()
	# Skill challenge: perform four timing actions.
	g.activity.start("grill")
	for i in range(4):
		g.activity.phase=.65
		g.activity.action()
	assert(not g.activity.active and g.skills.grill==1)
	# Save and inspect progress.
	g.save_progress()
	var data:Variant=JSON.parse_string(FileAccess.get_file_as_string(g.Saves.PATH))
	assert(data.mission==7 and data.trophies==1)
	w._open_menu()
	assert(w.menu.visible and not w.playing)
	print("NEIGHBORS STORY SMOKE PASS: dialogue, carry/drop, interior, goals, tournament, save")
	w.queue_free()
	await process_frame
	quit()
