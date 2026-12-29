extends "res://tests/obstacles.gd"
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or folder.is_empty():
		quit(2)
		return
	assert(not FileAccess.file_exists("user://atelier/bindings.json"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg"))
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	for tick in 18:await physics_frame
	assert(Saves.benchmark and not Saves.scripted() and w.playing)
	assert(w.life.summer.stage_size=="Grosse Bühne")
	var camera:=Camera3D.new()
	w.add_child(camera)
	camera.fov=39.
	var target:Vector3=w._ground_point(-25.8,1,1.03)
	camera.global_position=target+Vector3(3.16,1.67,-6.16)
	camera.look_at(target, Vector3.UP)
	camera.make_current()
	for layer in w.find_children("*","CanvasLayer",true,false):layer.visible=false
	RenderingServer.frame_post_draw.connect(capture)
	await trial("stage",Vector2(-31,1),Vector2.LEFT,5.5,false,true)
	RenderingServer.frame_post_draw.disconnect(capture)
	assert(not FileAccess.file_exists(Saves.PATH) and camera.current)
	var before:bool="--before" in OS.get_cmdline_user_args()
	assert(frames>=38 and results==1 and failures==(1 if before else 0))
	print("EDGE PASS ",frames," before ",before," end ",pos())
	w.queue_free()
	await process_frame
	quit()
