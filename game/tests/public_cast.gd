extends SceneTree
# Exercise the real title view, player and match. Only use an empty test profile.
const Cast=preload("res://scripts/characters.gd")

func _initialize():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or FileAccess.file_exists(Cast.BINDINGS) or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	run.call_deferred()

func run():
	var fallback:="--fallback" in OS.get_cmdline_user_args()
	for id in Cast.IDS+Cast.VISITORS:
		var source=load("res://cast/"+id+".res")
		assert(source is PackedScene and not source.has_meta("model"))
		for key in source.get_meta("profile"):
			assert(key in ["mobility","playable","walk_cycle","run_cycle"])
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 4:await process_frame
	var ui=w.menu
	var panel=ui.get_node("CastPreview")
	assert(ui.vista.current and not w.status.get_parent().visible and not ui.shortcuts.visible)
	# The old score toggle now lives in the library and audio settings.
	assert(w.music_label.text.is_empty()==(w.music.stream==null))
	ui.open("songs")
	assert(ui.panel.cards.size()==10 and ui.panel.preview.disabled)
	assert(not w.life.activity.audio.player.playing)
	ui.close_panel()
	assert(ui.panel==null and ui.vista.current)
	var layers:Dictionary=ui.label_layers.duplicate()
	assert(not layers.is_empty())
	for item in layers:assert(item.layers & ui.vista.cull_mask==0)
	for i in 6:
		assert(w.selected==i and panel.role==Cast.IDS[i])
		if fallback:
			assert(not panel.actor and not panel.zoom.visible)
		else:
			var model=w.avatar.model
			var npc=w.npcs[i].node.model
			for other in [npc,panel.actor]:
				assert(model.get_meta("cast_source")==other.get_meta("cast_source"))
				assert(model.get_meta("motion_player")!=other.get_meta("motion_player"))
				assert(model.get_meta("gaze")!=other.get_meta("gaze"))
				assert(model.get_meta("jersey")!=other.get_meta("jersey"))
				assert(w.avatar.skeleton!=other.find_children("*","Skeleton3D",true,false)[0])
			var old_position:Vector3=panel.camera.position
			panel.zoom.pressed.emit()
			assert(panel.plinth.visible and panel.camera.position!=old_position)
			panel.zoom.pressed.emit()
			assert(not panel.plinth.visible and panel.camera.position==old_position)
		w._select(1)
		for frame in 2:await process_frame
	ui.enter.pressed.emit()
	assert(w.life.summer.film.scene_id=="C00" and not ui.vista.current and not panel.actor)
	w.life.summer.film.finish()
	assert(w.camera.current and w.status.get_parent().visible and ui.shortcuts.visible)
	for item in layers:
		if is_instance_valid(item):assert(item.layers==layers[item])
	w.life.summer.state.step=20
	w.life.summer.refresh()
	var match_game=w.life.football
	match_game.start(false,0,"",true)
	for i in 4:await process_frame
	assert(match_game.active)
	for i in 6:
		match_game.squad.control(i%2)
		for j in 3:await process_frame
		assert(not panel.actor and w.avatar.role==Cast.IDS[w.selected])
	w._open_menu()
	for i in 3:await process_frame
	assert(not match_game.active and ui.vista.current and panel.role==w.avatar.role)
	assert((panel.actor!=null)!=fallback)
	assert(ui.enter.text.begins_with("Weiterspielen"))
	ui.enter.pressed.emit()
	assert(w.life.summer.film.scene_id=="" and w.camera.current and not panel.actor)
	w.queue_free()
	for i in 3:await process_frame
	print("CAST MENU PASS, fallback = ",fallback)
	quit()
