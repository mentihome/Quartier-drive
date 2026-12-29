extends SceneTree
# Run in Godot 4.8 with --headless --path game -s "$PWD/tools/characters/bake_distance.gd".
# Never resolve user bindings or use an imported private avatar.
const LIMIT := .0052

func reduce(part:MeshInstance3D) -> ArrayMesh:
	var source:=part.mesh as ArrayMesh
	if not source or not part.skin or source.get_surface_count()!=1 or source.get_blend_shape_count()!=0:return null
	if source.surface_get_primitive_type(0)!=Mesh.PRIMITIVE_TRIANGLES:return null
	var arrays:=source.surface_get_arrays(0)
	var generator:=ImporterMesh.new()
	generator.add_surface(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var rest: Array[Transform3D]=[]
	rest.resize(part.skin.get_bind_count())
	rest.fill(Transform3D.IDENTITY)
	generator.generate_lods(25.,60.,rest)
	var reduced:=PackedInt32Array()
	for level in generator.get_surface_lod_count(0):
		if generator.get_surface_lod_size(0,level)>LIMIT:continue
		var indices:=generator.get_surface_lod_indices(0,level)
		if reduced.is_empty() or indices.size()<reduced.size():reduced=indices
	if reduced.is_empty():return null
	# Reindex every stream together. In particular, keep each survivor's
	# original tangent, joint indices and weights under animation.
	var streams:=generator.get_surface_arrays(0)
	var count:int=arrays[Mesh.ARRAY_VERTEX].size()
	assert(streams[Mesh.ARRAY_VERTEX]==arrays[Mesh.ARRAY_VERTEX])
	var lookup:={}
	var used:=PackedInt32Array()
	for i in reduced.size():
		var vertex:=reduced[i]
		if not lookup.has(vertex):
			lookup[vertex]=used.size()
			used.append(vertex)
		reduced[i]=lookup[vertex]
	for slot in Mesh.ARRAY_INDEX:
		var data=arrays[slot]
		if data==null:continue
		assert(data.size()%count==0)
		var stride:=int(data.size()/count)
		var dest=data.slice(0,0)
		dest.resize(used.size()*stride)
		for i in used.size():
			for c in stride:dest[i*stride+c]=data[used[i]*stride+c]
		arrays[slot]=dest
	arrays[Mesh.ARRAY_INDEX]=reduced
	var mesh:=ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays,[],{},source.surface_get_format(0)&Mesh.ARRAY_FLAG_USE_8_BONE_WEIGHTS)
	print(part.name," ",source.surface_get_array_index_len(0)/3," -> ",reduced.size()/3)
	return mesh

func _initialize():
	var folder:="res://world/crowd"
	DirAccess.make_dir_recursive_absolute(folder)
	for role in preload("res://scripts/characters.gd").IDS:
		var path:String="res://cast/"+role+".res"
		var asset:PackedScene=load(path)
		var model:=asset.instantiate()
		var cache:=Resource.new()
		var parts:={}
		print(role)
		for part in model.find_children("*","MeshInstance3D",true,false):
			if part.name not in [&"Henley",&"Face"]:continue
			var mesh:=reduce(part)
			if mesh:parts[part.name]=mesh
		model.free()
		if parts.is_empty():continue
		cache.set_meta("parts",parts)
		cache.set_meta("source",FileAccess.get_sha256(path))
		if asset.has_meta("license"):cache.set_meta("license",asset.get_meta("license"))
		assert(ResourceSaver.save(cache,folder.path_join(role+".res"),ResourceSaver.FLAG_COMPRESS)==OK)
	quit()
