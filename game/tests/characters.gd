extends SceneTree
const Library=preload("res://scripts/characters.gd")

func _initialize() -> void:
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	run.call_deferred()

func check_preview_space(menu, view) -> void:
	# Reserve room for a leaning, turned head in both views. The portrait
	# needs room under the exit button, the full silhouette to its left.
	var rig: Skeleton3D = view.preview_rig
	var head := rig.to_global(rig.get_bone_global_rest(rig.find_bone("head")).origin)
	var camera: Camera3D = view.camera
	var leave: Rect2 = menu.leave.get_global_rect().grow(4.)
	var crown: Vector2 = view.global_position + camera.unproject_position(Vector3(.30, head.y + .20, 0.))
	if view.close_view:
		assert(crown.y >= leave.end.y)
	else:
		assert(crown.x <= leave.position.x)
	assert(view.global_position.x > menu.enter.get_global_rect().end.x)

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
			var view = world.menu.get_node("CastPreview")
			var preview = view.actor
			assert(preview != null and preview != world.avatar.model)
			var player: AnimationPlayer = preview.get_meta(&"motion_player")
			assert(player.current_animation == ("Portrait" if player.has_animation("Portrait") else "Idle"))
			assert(world.avatar.motion.current_animation != "Portrait")
			var portrait: Transform3D = view.camera.transform
			check_preview_space(world.menu, view)
			view._zoom()
			check_preview_space(world.menu, view)
			var edge: Vector2 = view.camera.unproject_position(Vector3(0, -.07, .52))
			assert(view.plinth.visible and edge.y > 0 and edge.y < view.skill.position.y)
			assert(view.shade.used >= 3 and view.shade.used <= 5)
			for stamp in view.shade.used:
				var contact: Transform3D = view.shade.multimesh.get_instance_transform(stamp)
				var radius := Vector2(contact.origin.x, contact.origin.z).length()
				assert(contact.is_finite() and radius + contact.basis.z.length() * .5 <= .521)
			view._zoom()
			assert(view.shade.multimesh.visible_instance_count == 0)
			assert(not view.plinth.visible and portrait.is_equal_approx(view.camera.transform))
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
		var crawler = world.npcs[8].node
		check_crawl_grade(world, crawler)
		var pause_position: Vector3 = crawler.position
		life.talk(1)
		for frame in 3:await process_frame
		assert(world.avatar.motion.current_animation=="Talk")
		assert(world.avatar.model.get_meta("gaze").partner==world.npcs[1].node.skeleton)
		for frame in 24:await process_frame
		assert(crawler.position.is_equal_approx(pause_position))
		assert(crawler.motion.current_animation == "Idle")
		assert(crawler.model.global_basis.y.normalized().distance_to(Vector3.UP) < .002)
		life.close_dialog()
		for frame in 24:await process_frame
		check_crawl_grade(world, crawler)
	check_resident_motion(world)
	check_workshop_paths(world)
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

# Same simulated time at two tick rates, including a paused conversation.
func check_resident_motion(world) -> void:
	var walker = world.npcs[1]
	var start: Vector2 = Vector2(walker.node.position.x, walker.node.position.z)
	for step in 6:
		world._advance_residents(1.0 / 60.0)
	var middle: Vector2 = Vector2(walker.node.position.x, walker.node.position.z)
	world.life.talk(1)
	assert(world.life.dialog_open)
	world._advance_residents(4.0)
	assert(walker.node.position.x == middle.x and walker.node.position.z == middle.y)
	world.life.close_dialog()
	for step in 3:
		world._advance_residents(1.0 / 30.0)
	var finish: Vector2 = Vector2(walker.node.position.x, walker.node.position.z)
	var arc := start - Vector2(walker.base)
	assert(middle.distance_to(walker.base + arc.rotated(-0.055)) < 0.0001)
	assert(finish.distance_to(walker.base + arc.rotated(-0.11)) < 0.0001)

# Check the entire paths, even if one actor pauses for the stage or dialogue.
func check_workshop_paths(world) -> void:
	var loop_ids:=[4,10,11]
	var shape:=CapsuleShape3D.new()
	shape.radius=.27
	shape.height=.86
	var query:=PhysicsShapeQueryParameters3D.new()
	query.shape=shape
	query.exclude=[world.player.get_rid()]
	var space=world.get_world_3d().direct_space_state
	for i in loop_ids:
		var resident=world.npcs[i]
		for j in loop_ids:
			if j<=i:continue
			var other=world.npcs[j]
			assert(resident.home.distance_to(other.home)-resident.radius-other.radius>.85)
		for sample in 64:
			var pos:Vector2=resident.home+Vector2.from_angle(TAU*sample/64.)*resident.radius
			var centre:=Geometry2D.get_closest_point_to_segment(pos,Vector2(-12.38,-9.29),Vector2(-12.88,.49))
			# Keep the collision probe clear of the kerb as well as the wall.
			assert(pos.distance_to(centre)+shape.radius<1.35)
			query.transform=Transform3D(Basis.IDENTITY,world._ground_point(pos.x,pos.y,.62))
			assert(space.intersect_shape(query,1).is_empty())
	print("WORKSHOP PASS · three separate loops, kerbs and fixed obstacles")

class Kerb:
	func _height(x: float, _z: float) -> float:
		return .15 if x > 500. else 0.

# Independently sample the grass under the first bend of the infant's path.
func check_crawl_grade(world, actor) -> void:
	var p: Vector3 = actor.global_position
	var dx: float = world._height(p.x + .1, p.z) - world._height(p.x - .1, p.z)
	var dz: float = world._height(p.x, p.z + .1) - world._height(p.x, p.z - .1)
	var normal := Vector3(-dx, .2, -dz).normalized()
	assert(actor.motion.current_animation == "Walk")
	assert(normal.distance_to(Vector3.UP) > .05)
	assert(actor.global_basis.y.normalized().is_equal_approx(Vector3.UP))
	assert(actor.model.global_basis.y.normalized().distance_to(normal) < .03)
	assert(actor.ground.crawl_normal(Kerb.new(), Vector3(500, 0, 500)) == Vector3.UP)
	print("CRAWL PASS ", p, " ", normal)
