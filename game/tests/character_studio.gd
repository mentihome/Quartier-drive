extends SceneTree

func _initialize() -> void:
	# Only run against an empty disposable atelier containing the CC0 base data.
	if not "--test-studio" in OS.get_cmdline_user_args() or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	for path in ["profiles","source","runtime","references","build"]:
		if DirAccess.dir_exists_absolute("user://atelier/"+path):
			quit(2)
			return
	if FileAccess.file_exists("user://atelier/bindings.json") or not FileAccess.file_exists("user://atelier/data/3dobjs/base.obj"):
		quit(2)
		return
	run.call_deferred()

func run() -> void:
	var editor=load("res://studio/editor.tscn").instantiate()
	root.add_child(editor)
	current_scene=editor
	await process_frame
	editor.fields.name.text="Testfigur"
	editor.fields.skills.text="Handwerk"
	editor.binding.select(7)
	assert(not editor._save())
	editor.binding.select(1)
	editor._export()
	while editor.building:await process_frame
	assert(editor.actor and editor.actor.get_meta("motion_player").has_animation("Grill"))
	assert(FileAccess.file_exists("user://atelier/source/01.blend"))
	assert(FileAccess.file_exists("user://atelier/runtime/01_lod.glb"))
	for button in editor.find_children("*","Button",true,false):
		if button.text=="Hauptmenü":
			button.pressed.emit()
			break
	await scene_changed
	await process_frame
	assert(current_scene.avatar.role=="adult0" and current_scene.avatar.model)
	assert(current_scene.menu.get_node("CastPreview").skill.text=="Handwerk")
	print("STUDIO PASS")
	quit()
