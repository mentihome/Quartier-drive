extends SceneTree

const Gaze = preload("res://scripts/gaze.gd")

func _initialize() -> void:
	run.call_deferred()

func rig(count: int) -> Skeleton3D:
	var sk := Skeleton3D.new()
	root.add_child(sk)
	sk.add_bone("head")
	for i in count:
		var eye := sk.add_bone(["Gaze.L", "Gaze.R"][i])
		sk.set_bone_parent(eye, 0)
		# The eyes have a non-identity rest basis and an authored movement.
		var rest := Transform3D(Basis(Vector3.RIGHT, 0.45), Vector3(0.033 if i == 0 else -0.033, 0.045, 0.07))
		sk.set_bone_rest(eye, rest)
		sk.set_bone_pose(eye, Transform3D(Basis(Vector3.UP, 0.012) * rest.basis, rest.origin))
	return sk

# Read the actual modified poses before Skeleton3D restores the animation.
func observe(sk: Skeleton3D, partner: Skeleton3D, errors: Array[float]) -> void:
	var head := sk.get_bone_global_pose(0)
	for eye in [1, 2]:
		var pose := sk.get_bone_global_pose(eye)
		var expected := sk.to_local(partner.global_position) - pose.origin
		var axis := pose.basis * sk.get_bone_global_rest(eye).basis.inverse() * Vector3.BACK
		var original := head.basis * Basis(Vector3.UP, 0.012) * Vector3.BACK
		errors[eye - 1] = axis.angle_to(expected)
		errors[eye + 1] = original.angle_to(expected)
		assert((head.affine_inverse() * pose.origin).is_equal_approx(sk.get_bone_rest(eye).origin))

# Verify the shipped resource, not only the maths on the small rigs above.
func check_pilot() -> void:
	var actor := preload("res://scripts/characters.gd").public_actor("adult0")
	var notice: String = actor.get_meta("cast_source").get_meta("license")
	assert(notice.contains("Copyright (c) 2020 Microsoft"))
	var sk: Skeleton3D = actor.find_children("*", "Skeleton3D", true, false)[0]
	var mesh: MeshInstance3D = actor.find_child("Face", true, false)
	var counts := {"Gaze.L": 0, "Gaze.R": 0, "Blink": 0, "LidRaise": 0}
	var surface := mesh.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var weights: PackedFloat32Array = surface[Mesh.ARRAY_WEIGHTS]
	var joints: PackedInt32Array = surface[Mesh.ARRAY_BONES]
	assert(weights.size() == vertices.size() * 4)
	var binds: Array[String] = []
	for i in mesh.skin.get_bind_count():
		var index := mesh.skin.get_bind_bone(i)
		binds.append(sk.get_bone_name(index) if index >= 0 else mesh.skin.get_bind_name(i))
	for i in vertices.size():
		for j in range(i * 4, i * 4 + 4):
			var bone := binds[joints[j]]
			if weights[j] <= 0.0 or not counts.has(bone):
				continue
			counts[bone] += 1
			if bone.begins_with("Gaze."):
				# No eyelid, cheek or second-eye influence on either cornea.
				assert(weights[j] > 0.999)
				var local := mesh.skin.get_bind_pose(joints[j]) * vertices[i]
				assert(local.length() < 0.021 and signf(vertices[i].x) == (1. if bone == "Gaze.L" else -1.))
	for bone in ["Gaze.L", "Gaze.R"]:
		var eye := sk.find_bone(bone)
		var rest := sk.get_bone_global_rest(eye)
		assert(sk.get_bone_parent(eye) == sk.find_bone("head"))
		assert(rest.basis.z.dot(Vector3.BACK) > 0.999)
		assert(absf(rest.origin.x - (0.033 if bone == "Gaze.L" else -0.033)) < 0.003)
		assert(counts[bone] > 200)
	assert(counts.Blink > 40 and counts.LidRaise > 40)
	var player: AnimationPlayer = actor.get_meta("motion_player")
	assert(player.get_animation_list().size() == 21)
	for name in player.get_animation_list():
		var anim := player.get_animation(name)
		for bone in counts:
			var rotation: bool = bone.begins_with("Gaze.")
			var kind := Animation.TYPE_ROTATION_3D if rotation else Animation.TYPE_POSITION_3D
			var track := anim.find_track(NodePath("Biped/Skeleton3D:" + bone), kind)
			assert(track >= 0)
			if rotation or name == "Talk":
				assert(anim.track_get_key_count(track) > 1)
	print("PILOT SKIN PASS ", counts)
	actor.free()

func run() -> void:
	check_pilot()
	var partner := rig(0)
	partner.position = Vector3(0.6, -0.2, 1.4)
	for count in [0, 1, 2]:
		var sk := rig(count)
		var gaze := Gaze.new()
		sk.add_child(gaze)
		var errors: Array[float] = [0., 0., 0., 0.]
		if count == 2:
			gaze.modification_processed.connect(observe.bind(sk, partner, errors))
		gaze.partner = partner
		var start := sk.get_bone_pose(1) if count else Transform3D.IDENTITY
		for frame in 36:
			await process_frame
		assert(gaze.angles.x > 0.3 and gaze.angles.y > 0.1)
		if count < 2:
			assert(gaze._eye_turns == [Vector2.ZERO, Vector2.ZERO])
		else:
			print("Angular error in radians ", errors)
			assert(errors[0] < errors[2] and errors[1] < errors[3])
			assert(gaze._eye_turns[0].x < gaze._eye_turns[1].x)
			assert(gaze._eye_turns[0].y > 0.0)
			for offset in gaze._eye_turns:
				assert(absf(offset.x) <= 0.1151 and absf(offset.y) <= 0.0851)
		gaze.partner = null
		for frame in 36:
			await process_frame
		assert(gaze._eye_turns == [Vector2.ZERO, Vector2.ZERO])
		if count:
			assert(start.is_equal_approx(sk.get_bone_pose(1)))
		sk.free()
	partner.free()
	print("EYE CONTACT PASS")
	quit()
