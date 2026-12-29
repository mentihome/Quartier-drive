extends SceneTree
# Test the local overlay against the actual adult0 fallback in the game bundle.
const Cast = preload("res://scripts/characters.gd")

func _initialize():
	run.call_deferred()

func biped_map(skeleton: Skeleton3D) -> BoneMap:
	var map := BoneMap.new()
	map.profile = SkeletonProfileHumanoid.new()
	var roles := {
		"Root":"root", "Hips":"spine05", "Spine":"spine04",
		"Chest":"spine02", "UpperChest":"spine01", "Head":"head", "Jaw":"Jaw",
	}
	for side in ["Left", "Right"]:
		var suffix := ".L" if side == "Left" else ".R"
		var limbs := {"UpperArm":"upperarm01","LowerArm":"lowerarm01","Hand":"wrist",
				"UpperLeg":"upperleg01","LowerLeg":"lowerleg01","Foot":"foot"}
		for part in limbs:
			roles[side + part] = limbs[part] + suffix
	for role in roles:
		assert(map.profile.find_bone(role) >= 0 and skeleton.find_bone(roles[role]) >= 0)
		map.set_skeleton_bone_name(role, roles[role])
	return map

func run():
	var source := Cast.public_actor("adult0")
	assert(source != null)
	root.add_child(source)
	var original: Skeleton3D = source.find_children("*","Skeleton3D",true,false)[0]
	var from_map := biped_map(original)
	var library: AnimationPlayer = source.get_meta("motion_player")
	var clips: PackedStringArray
	for suffix in ["", "_mid", "_lod"]:
		var actor := Cast.load_model("user://atelier/runtime/41" + suffix + ".glb")
		assert(actor != null)
		root.add_child(actor)
		var rig: Skeleton3D = actor.find_children("*","Skeleton3D",true,false)[0]
		var to_map := biped_map(rig)
		var player: AnimationPlayer = actor.get_meta("motion_player")
		var body := actor.find_child("Pilot", true, false) as MeshInstance3D
		assert(body and body.skin and body.mesh.get_surface_count() == 2)
		var cloth: ShaderMaterial = actor.get_meta("jersey")
		assert(cloth.get_shader_parameter("bump_map") != null)
		assert(cloth.get_shader_parameter("surface_map") != null)
		var face := body.get_active_material(1) as StandardMaterial3D
		assert(face and face.normal_texture and face.roughness_texture)
		var size := 2048 if suffix == "" else (1024 if suffix == "_mid" else 512)
		assert(face.albedo_texture.get_width() == size)
		if suffix == "":
			clips = player.get_animation_list()
		assert(player.get_animation_list() == clips)
		for name in ["Walk","Run","Pickup","Talk","Grill"]:
			assert(player.has_animation(name))
			player.play(name)
			player.seek(.3, true)
			for i in rig.get_bone_count():
				assert(rig.get_bone_global_pose(i).is_finite())
		# Transfer a clip from the bundled character through Humanoid roles.
		# Both skins use the same rest transforms, so no axis conversion is needed.
		var walk: Animation = library.get_animation("Walk").duplicate()
		var mapped := 0
		for i in walk.get_track_count():
			var path := walk.track_get_path(i)
			if path.get_subname_count() != 1: continue
			var key := from_map.find_profile_bone_name(path.get_subname(0))
			if key == &"": continue
			var target := to_map.get_skeleton_bone_name(key)
			var track := str(player.get_node(player.root_node).get_path_to(rig)) + ":" + str(target)
			walk.track_set_path(i, NodePath(track))
			mapped += 1
		assert(mapped >= 12)
		var transferred := AnimationLibrary.new()
		transferred.add_animation("Walk", walk)
		player.add_animation_library("Transferred", transferred)
		player.play("Transferred/Walk")
		var ankle := rig.find_bone("foot.L")
		player.seek(0., true)
		var initial := rig.get_bone_global_pose(ankle).origin
		player.seek(walk.length * .25, true)
		assert(initial.distance_to(rig.get_bone_global_pose(ankle).origin) > .12)
		print("PILOT ", size, " px, ", clips.size(), " clips, ", mapped, " tracks")
		actor.free()
	source.free()
	print("PILOT PASS")
	quit()
