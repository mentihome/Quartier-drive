extends SceneTree

const Cast := preload("res://scripts/characters.gd")
const POCKET := ^"Jacket:PocketFit"
const OTHER := ^"Jacket:Flutter"

func _initialize() -> void:
	_run.call_deferred()

func shape(clip: Animation, path: NodePath, value: float) -> void:
	var index := clip.add_track(Animation.TYPE_BLEND_SHAPE)
	clip.track_set_path(index, path)
	clip.blend_shape_track_insert_key(index, 0., value)

func _run() -> void:
	# Exercise the real preparation and mixer with an anonymous mesh.
	var root_model := Node3D.new()
	root_model.add_child(Skeleton3D.new())
	var jacket := MeshInstance3D.new()
	jacket.name = "Jacket"
	var mesh := ArrayMesh.new()
	mesh.add_blend_shape("PocketFit")
	mesh.add_blend_shape("Flutter")
	var face := []
	face.resize(Mesh.ARRAY_MAX)
	face[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3.ZERO, Vector3.RIGHT, Vector3.UP])
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, face, [face, face])
	jacket.mesh = mesh
	root_model.add_child(jacket)
	var player := AnimationPlayer.new()
	root_model.add_child(player)
	var library := AnimationLibrary.new()
	for name in ["Idle", "Portrait", "Walk", "Run", "Carry"]:
		var clip := Animation.new()
		if name == "Idle":
			shape(clip, POCKET, .08)
			shape(clip, OTHER, 0.)
		if name == "Portrait":
			shape(clip, POCKET, 1.)
			shape(clip, OTHER, .5)
		if name == "Carry":
			shape(clip, POCKET, .36)
		library.add_animation(name, clip)
	player.add_animation_library("", library)
	assert(Cast.prepare_actor(root_model, "", {"mobility":"walk"}) == root_model)
	root.add_child(root_model)
	for name in ["Walk", "Run", "Carry"]:
		player.play("Portrait", 0.)
		player.advance(.1)
		assert(is_equal_approx(jacket.get_blend_shape_value(0), 1.))
		player.play(name, .2)
		for frame in 6: player.advance(1. / 60.)
		var partial := jacket.get_blend_shape_value(0)
		print(name, " midpoint ", partial)
		var expected := .36 if name == "Carry" else .08
		assert(partial > expected and partial < 1., "Pocket shape stuck during " + name)
		for frame in 12: player.advance(1. / 60.)
		assert(is_equal_approx(jacket.get_blend_shape_value(0), expected))
		assert(player.get_animation(name).find_track(OTHER, Animation.TYPE_BLEND_SHAPE) == -1)
		assert(player.get_animation(name).get_track_count() == 1)
	root_model.free()
	print("POCKET BLEND PASS · walk, run, authored carry")
	quit()
