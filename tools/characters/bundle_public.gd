extends SceneTree
# Only called by fixture_cast.py on its newly generated synthetic roster.
# Keep the original .blend, .glb and authoring profiles outside the project.
func _initialize():
	var folder:=OS.get_environment("SYNTHETIC_RUNTIME")
	if folder.is_empty() or not folder.is_absolute_path():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute("res://cast")
	var roster:=preload("res://scripts/characters.gd").IDS + preload("res://scripts/characters.gd").VISITORS
	for i in roster.size():
		var role:String=roster[i]
		var slot:int=[41,42,44,45,46,47,43,48,49,50,51,52,53,54,55][i]
		var base:=folder.path_join(str(slot))
		var profile:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(base+".json"))
		var metadata:Dictionary={}
		for key in ["mobility","playable","walk_cycle","run_cycle"]:
			if profile.has(key): metadata[key]=profile[key]
		assert(preload("res://scripts/characters.gd").valid_profile("adult0" if i>=12 else role,metadata))
		var body:=Resource.new()
		body.set_meta("profile",metadata)
		var data:=FileAccess.get_file_as_bytes(base+("_mid.glb" if i<=6 or i==12 else "_lod.glb"))
		assert(data.size()>0)
		body.set_meta("model",data)
		assert(ResourceSaver.save(body,"res://cast/"+role+".res",ResourceSaver.FLAG_COMPRESS)==OK)
		print("PACKED ",role)
	quit()
