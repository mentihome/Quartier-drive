extends SceneTree

# Matched positions in the actual M15 neighbourhood. No player profiles.
var w
func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	var folder:=OS.get_environment("NIGHT_VIEWS")
	if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not DirAccess.get_files_at(folder).is_empty():
		quit(2)
		return
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://summer_v2.json.bak") or FileAccess.file_exists("user://neighbors_story_v1.json") or FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json"):
		quit(2)
		return
	run.call_deferred()

func pose(label:String, point:Vector2, heading:float, post:String):
	var s=w.life.summer
	s.state.erase("patrol")
	if post!="":s.state.patrol={"post":post,"phase":"seek","bands":2 if post=="gate" else 1}
	s.refresh()
	w.player.position=w._ground_point(point.x,point.y,.91)
	w.player.velocity=Vector3.ZERO
	w.heading=heading
	w.pitch=-.17
	w.avatar.rotation.y=heading
	for i in 22:await physics_frame
	await RenderingServer.frame_post_draw
	var file:=OS.get_environment("NIGHT_VIEWS").path_join(label+".jpg")
	assert(root.get_texture().get_image().save_jpg(file,.95)==OK)
	print("NIGHT VIEW ",label," ",w.player.position)
	if OS.get_environment("NIGHT_INSERTS")!="":
		w._do_action()
		assert(w.life.dialog_open)
		for i in 14:await physics_frame
		await RenderingServer.frame_post_draw
		var close:=OS.get_environment("NIGHT_VIEWS").path_join(label+"-close.jpg")
		assert(root.get_texture().get_image().save_jpg(close,.95)==OK)
		w.life.close_dialog()
		for i in 5:await physics_frame

func run():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	w._start_play()
	w.life.summer.film.finish()
	w.detail.weather.set_quality(2)
	var s=w.life.summer
	s.state.step=32
	s.state.night="hint"
	s.state.minutes=1260
	await pose("tree",Vector2(-20.95,-9.6),1.13,"")
	await pose("gate",Vector2(-19.2,-17.7),.48,"gate")
	await pose("line",Vector2(-2.2,-10.2),-.82,"line")
	w.queue_free()
	for i in 5:await process_frame
	print("NIGHT VIEWS PASS")
	quit()
