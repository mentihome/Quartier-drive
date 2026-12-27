extends SceneTree

# Run with an optional, locally provisioned first slot.
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var world = load("res://world/main.tscn").instantiate()
	root.add_child(world)
	await process_frame
	if not FileAccess.file_exists("user://characters/01.glb"):
		assert(not world.animated)
		print("PASS: fallback")
		quit()
		return
	var picker = world.get_child(-1)
	assert(world.selecting and picker.preview != null)
	var drag := InputEventScreenDrag.new()
	drag.relative = Vector2(80, 0)
	picker._drag(drag)
	assert(not picker.turning and abs(picker.preview.rotation.y) > 0.5)
	if picker.slots.size() > 1:
		picker._select(1)
		assert(picker.current == 1)
		picker._select(-1)
	var model: Node3D = picker.preview
	var player: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	var skeleton: Skeleton3D = model.find_children("*", "Skeleton3D", true, false)[0]
	print("Rig: ", skeleton.get_bone_count(), " joints")
	var initial := []
	for clip in ["Idle", "Walk", "Run", "Sit", "Gesture", "Carry", "Grill"]:
		assert(player.has_animation(clip))
		player.play(clip)
		player.advance(0)
		var start := []
		for i in skeleton.get_bone_count():
			start.append(skeleton.get_bone_pose(i))
		if clip == "Idle":
			initial = start
		player.advance(player.current_animation_length * 0.25)
		var changed := 0
		for i in skeleton.get_bone_count():
			var pose := skeleton.get_bone_pose(i)
			assert(pose.is_finite())
			if not pose.is_equal_approx(start[i]):
				changed += 1
		assert(changed > 0)
		print(clip, " ", player.current_animation_length, "s, changed joints ", changed)
	player.play("Idle")
	player.advance(0)
	for i in skeleton.get_bone_count():
		assert(skeleton.get_bone_pose(i).is_equal_approx(initial[i]), skeleton.get_bone_name(i))
	picker._accept()
	await process_frame
	assert(world.animated and not world.selecting)
	assert(model.get_parent() == world.player)
	assert(player.current_animation == "Idle")
	print("PASS: selection and spawn")
	quit()
