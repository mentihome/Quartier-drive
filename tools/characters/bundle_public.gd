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

func bake(data:PackedByteArray,metadata:Dictionary,role:String,path:="",population:=false):
	var doc:=GLTFDocument.new()
	var state:=GLTFState.new()
	assert(doc.append_from_buffer(data,"",state)==OK)
	var model:=doc.generate_scene(state,24.,true,false) as Node3D
	if population:
		prepare_surfaces(state)
		add_distance_indices(model)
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
	if skeleton.find_bone("Gaze.L")>=0 and (role=="adult0" or population):
		var notice:=FileAccess.get_file_as_string(ProjectSettings.globalize_path("res://").path_join("../tools/characters/pilot/LICENSE-Rocketbox.md"))
		assert(notice.contains("Copyright (c) 2020 Microsoft"))
		scene.set_meta("license",notice)
	if path.is_empty():path="res://cast/"+role+".res"
	assert(ResourceSaver.save(scene,path,ResourceSaver.FLAG_COMPRESS)==OK)
	model.free()
	print("PACKED ",role," keys ",counts.x," to ",counts.y)

# Use Godot's own screen-space LOD selector. Keep the original skin,
# atlas slots and vertex streams, even for multi-material skinned meshes.
func add_distance_indices(model:Node3D):
	for node in model.find_children("*","MeshInstance3D",true,false):
		var mesh:=node.mesh as ArrayMesh
		if not node.skin or not mesh or mesh.get_surface_count()<2:continue
		var generator:=ImporterMesh.new()
		for i in mesh.get_surface_count():
			generator.add_surface(Mesh.PRIMITIVE_TRIANGLES,mesh.surface_get_arrays(i),
				[],{},mesh.surface_get_material(i),mesh.surface_get_name(i))
		var rest:Array[Transform3D]=[]
		rest.resize(node.skin.get_bind_count())
		rest.fill(Transform3D.IDENTITY)
		generator.generate_lods(25.,60.,rest)
		var count:=0
		for i in mesh.get_surface_count():
			count+=generator.get_surface_lod_count(i)
		assert(count>0)
		var result:=generator.get_mesh()
		result.resource_name=mesh.resource_name
		node.mesh=result
		print("LOD ",count)

# WebP storage in a Godot resource avoids requiring a browser glTF decoder.
func prepare_surfaces(state:GLTFState):
	for mat in state.get_materials():
		if not mat is StandardMaterial3D:continue
		if mat.resource_name.begins_with("Rocketbox_opacity"):
			mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
			mat.alpha_scissor_threshold=.39
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		for prop in ["albedo_texture","normal_texture","roughness_texture"]:
			var texture=mat.get(prop)
			if not texture is ImageTexture:continue
			var pixels:Image=texture.get_image()
			if not pixels.has_mipmaps():pixels.generate_mipmaps(prop=="normal_texture")
			var packed:=PortableCompressedTexture2D.new()
			packed.keep_compressed_buffer=true
			packed.create_from_image(pixels,PortableCompressedTexture2D.COMPRESSION_MODE_LOSSY,false,.94)
			packed.resource_name=texture.resource_name
			mat.set(prop,packed)

func population(folder:String,base:String):
	var dst:="res://cast/population"
	DirAccess.make_dir_recursive_absolute(dst)
	var ref=JSON.parse_string(FileAccess.get_file_as_string(base))
	var roster=JSON.parse_string(FileAccess.get_file_as_string(get_script().resource_path.get_base_dir().path_join("population/people.json")))
	for i in 6:
		var key:="adult"+str(i)
		var stem:=folder.path_join(key)
		var stats=JSON.parse_string(FileAccess.get_file_as_string(stem+".json"))
		var profile:={"mobility":"walk","playable":true,"walk_cycle":ref.walk_cycle*stats.scale,"run_cycle":ref.run_cycle*stats.scale}
		assert(roster[i].id==key)
		var mm:Array=roster[i].tongs_mm
		profile["tongs_offset"]=Vector2(mm[0],mm[1])*.001
		for suffix in ["","_mid","_lod"]:
			var file:String=stem+suffix+".glb"
			var bytes:=FileAccess.get_file_as_bytes(file)
			assert(not bytes.is_empty())
			bake(bytes,profile,key,dst.path_join(key+suffix+".res"),true)

func _initialize():
	var folder:=OS.get_environment("SYNTHETIC_RUNTIME")
	if folder.is_empty() or not folder.is_absolute_path():
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute("res://cast")
	var fixture:=OS.get_environment("POPULATION_BASE")
	if not fixture.is_empty():
		population(folder,fixture)
		quit()
		return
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
