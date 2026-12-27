extends SceneTree

# Integration test with the complete private cast installed in user://characters.
var world

func _initialize() -> void:
	_run.call_deferred()

func _at(x: float, z: float) -> void:
	world.move_touch = Vector2.ZERO
	world.player.velocity = Vector3.ZERO
	world.player.position = Vector3(x,0.85,z)
	world.avatar.rotation.y = PI

func _step(frames: int) -> void:
	for i in frames:
		await physics_frame

func _run() -> void:
	world = load("res://world/court.tscn").instantiate()
	root.add_child(world)
	var picker = world.get_child(-1)
	if not world.selecting:
		await _step(3)
		assert(not world.animated)
		print("PASS court fallback")
		quit()
		return
	assert(picker.slots.size() >= 6)
	for i in picker.slots.size():
		assert(picker.preview and picker.current == i)
		picker._select(1)
	picker._accept()
	await _step(15)
	assert(world.people.size() >= 11)
	var rider = world.people.filter(func(a):return world.Characters.mobility(a)=="wheel")[0]
	var wheels: Skeleton3D = rider.find_children("*","Skeleton3D",true,false)[0]
	var index := wheels.find_bone("WheelL")
	assert(index >= 0)
	var before := wheels.get_bone_pose_rotation(index)
	await _step(15)
	assert(not wheels.get_bone_pose_rotation(index).is_equal_approx(before))
	_at(-3.3,1.8)
	world._use()
	assert(world.mode=="Lift")
	await _step(110)
	assert(world.carrying)
	for side in [".L",".R"]:
		assert(world.grip.contacts[side].distance_to(world.grip.targets[side]) < 0.025)
	_at(0,1)
	await _step(4)
	world._use()
	await _step(66)
	assert(world.grip.squat > 0.9)
	for side in [".L",".R"]:
		assert(world.grip.contacts[side].distance_to(world.grip.targets[side]) < 0.04)
	await _step(45)
	assert(not world.carrying and world.yard.parcel.position.y < 0.15)
	world._use()
	await _step(112)
	assert(world.carrying)
	world._use()
	await _step(112)
	var npc = world.people[0]
	_at(npc.position.x,npc.position.z+0.64)
	world._use()
	await _step(21)
	assert(world.mode=="Talk")
	assert(world.friend.get_meta("motion_player").current_animation=="Talk")
	assert(world.friend.get_meta("gaze").partner!=null)
	world._response(true)
	assert(not world.life.mission.is_empty() or not world.friend.get_meta("profile").has("goal"))
	_at(0.2,-3.4)
	world._use()
	await _step(101)
	assert(world.opened)
	world.move_touch = Vector2(0,-0.41)
	await _step(64)
	assert(world.player.position.z < -4.65)
	_at(3.3,1.44)
	world._use()
	await _step(30)
	assert(world.mode=="Sit")
	for clip in ["Eat","Drink"]:
		world._begin(clip)
		await _step(84)
		assert(world.mode==clip)
		assert(world.grip.contacts[".R"].distance_to(world.grip.targets[".R"]) < 0.04)
		await _step(105)
		assert(world.mode=="Sit")
	world._use()
	_at(-4.9,-1)
	world._use()
	await _step(60)
	assert(world.mode=="Grill" and world.avatar.get_meta("motion_player").current_animation=="Grill")
	world._use()
	assert(not world.movement_locked and world.yard.kettle.visible)
	print("PASS court cast, wheels, pickup, contacts, drop, pickup again, conversation, entry, seat, meal, grill")
	quit()
