extends SceneTree
const Library=preload("res://scripts/characters.gd")

func _initialize() -> void:
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	run.call_deferred()

func run() -> void:
	var world=load("res://world/main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	await process_frame
	var actors="--cast" in OS.get_cmdline_user_args() or (ResourceLoader.exists("res://cast/adult0.res") and "--fallback" not in OS.get_cmdline_user_args())
	assert(world.npcs.size()==12 and world.profiles.size()==6)
	for i in 12:
		var avatar=world.npcs[i].node
		assert(avatar.role==Library.IDS[i] and avatar.role==world.npcs[i].id)
		if actors:
			assert(avatar.model!=null and avatar.motion.has_animation("Walk"),avatar.role)
			assert(not avatar.body.visible)
			if i==6:assert(avatar.skeleton.find_bone("WheelL")>=0)
			if i==8:assert(Library.mobility(avatar.model)=="crawl")
		else:assert(avatar.body.visible and not avatar.model)
	for i in 6:
		world._select(1)
		await process_frame
		await process_frame
		assert(world.avatar.role==Library.IDS[world.selected])
		assert(not world.npcs[world.selected].node.visible)
		if actors:
			assert(world.avatar.motion.has_animation("Grill"))
			assert(world.menu.get_node("CastPreview").actor!=null)
	world._start_play()
	var life=world.life
	var rider=world.npcs[6].node
	for frame in 8:await process_frame
	if actors:
		assert(rider.motion.current_animation=="Walk")
		assert(rider.motion.speed_scale>0.)
		var wheel:int=rider.skeleton.find_bone("WheelL")
		var start:Quaternion=rider.skeleton.get_bone_pose_rotation(wheel)
		for frame in 8:await process_frame
		assert(not start.is_equal_approx(rider.skeleton.get_bone_pose_rotation(wheel)))
		life.talk(1)
		for frame in 3:await process_frame
		assert(world.avatar.motion.current_animation=="Talk")
		assert(world.avatar.model.get_meta("gaze").partner==world.npcs[1].node.skeleton)
		life.close_dialog()
	life.enter_room(0)
	life.pick(1)
	for i in 45:await process_frame
	assert(life.held==1)
	if actors:
		assert(world.avatar.motion.current_animation=="Carry")
		assert(world.avatar.grip.weight==1.)
		for side in [".L",".R"]:
			assert(world.avatar.grip.contacts[side].distance_to(world.avatar.grip.targets[side])<.04)
	world._select(1)
	assert(world.selected==0)
	life.leave_room()
	life.save_progress()
	var wallet=life.summer.state.wallet.duplicate()
	world.queue_free()
	await process_frame
	world=load("res://world/main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	world._start_play()
	for i in 4:await process_frame
	assert(world.life.held==1 and world.life.zone=="outside")
	assert(world.life.summer.state.wallet.size()==wallet.size())
	for i in wallet.size():assert(float(world.life.summer.state.wallet[i])==float(wallet[i]))
	if actors:assert(world.avatar.motion.current_animation=="Carry")
	world.life.drop_or_shoot()
	for i in 45:await process_frame
	assert(world.life.items[1].node.get_child(0).position.is_zero_approx())
	world.life.activity.start("grill")
	for i in 4:await process_frame
	if actors:assert(world.avatar.motion.current_animation=="Grill")
	for i in 4:
		world.life.activity.phase=.65
		world.life.activity.action()
	world._open_menu()
	await process_frame
	if actors:
		var menu=world.menu.get_node("CastPreview")
		assert(menu.skill.text.contains("grillieren · 1"))
		world._select(1)
		for i in 3:await process_frame
		assert(not menu.skill.text.contains("grillieren · 1"))
	print("CHARACTERS PASS, full roster = ",actors)
	world.queue_free()
	await process_frame
	quit()
