extends SceneTree
# Only called by fixture_cast.py on its newly generated synthetic roster.
# Keep the original .blend, .glb and authoring profiles outside the project.
# GLTFDocument bakes even constant bone tracks at the sampling rate.
# Retain a key on each constant track: a missing track would leave the
# previous clip's pose on that bone. Never approximate moving channels.
func compact(clip:Animation) -> Vector2i:
	var counts:=Vector2i.ZERO
	for track in clip.get_track_count():
		var count:=clip.track_get_key_count(track)
		counts.x+=count
		if count>=2 and clip.track_get_type(track) in [Animation.TYPE_POSITION_3D, Animation.TYPE_ROTATION_3D, Animation.TYPE_SCALE_3D] and clip.track_get_interpolation_type(track) in [Animation.INTERPOLATION_LINEAR,Animation.INTERPOLATION_NEAREST]:
			var first=clip.track_get_key_value(track,0)
			var stationary:=true
			for i in range(1,count):
				if clip.track_get_key_value(track,i)!=first:
					stationary=false
					break
			if stationary:
				for i in range(count-1,0,-1):
					clip.track_remove_key(track,i)
		counts.y+=clip.track_get_key_count(track)
	return counts

func bake(data:PackedByteArray,metadata:Dictionary,role:String):
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	assert(doc.append_from_buffer(data,"",state)==OK)
	var model:=doc.generate_scene(state,24.,true,false) as Node3D
	var player:AnimationPlayer=model.find_children("*","AnimationPlayer",true,false)[0]
	var counts:=Vector2i.ZERO
	for key in player.get_animation_list():
		var clip:=player.get_animation(key)
		clip.loop_mode=Animation.LOOP_LINEAR
		counts+=compact(clip)
	var scene:=PackedScene.new()
	assert(scene.pack(model)==OK)
	scene.set_meta("profile",metadata)
	var skeleton:Skeleton3D=model.find_children("*","Skeleton3D",true,false)[0]
	if skeleton.find_bone("Gaze.L")>=0 and role=="adult0":
		var notice:=FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../tools/characters/pilot/LICENSE-Rocketbox.md"))
		assert(notice.contains("Copyright (c) 2020 Microsoft"))
		scene.set_meta("license",notice)
	var path:="res://cast/"+role+".res"
	assert(ResourceSaver.save(scene,path,ResourceSaver.FLAG_COMPRESS)==OK)
	model.free()
	print("PACKED ",role," keys ",counts.x," to ",counts.y)

func _initialize():
	var folder:=OS.get_environment("SYNTHETIC_RUNTIME")
	if folder.is_empty() or not folder.is_absolute_path():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute("res://cast")
	var roster:=preload("res://scripts/characters.gd").IDS + preload("res://scripts/characters.gd").VISITORS
	if OS.get_environment("SYNTHETIC_PILOT_ONLY")=="1":
		roster.resize(1)
	for i in roster.size():
		var role:String=roster[i]
		var slot:int=[41,42,44,45,46,47,43,48,49,50,51,52,53,54,55][i]
		var base:=folder.path_join(str(slot))
		var profile:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(base+".json"))
		var metadata:Dictionary={}
		for key in ["mobility","playable","walk_cycle","run_cycle"]:
			if profile.has(key): metadata[key]=profile[key]
		assert(preload("res://scripts/characters.gd").valid_profile("adult0" if i>=12 else role,metadata))
		var data:=FileAccess.get_file_as_bytes(base+("_mid.glb" if i<=6 or i==12 else "_lod.glb"))
		assert(data.size()>0)
		bake(data,metadata,role)
	quit()
