extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var heading := 0.0
var pitch := -0.28
var move_touch := Vector2.ZERO
var touch_start := Vector2.ZERO
var move_id := -1
var look_id := -1
var status: Label
var map_data: Dictionary
var avatar: MeshInstance3D

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.shadow_enabled = true
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#b6c3cb")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#e5e7df")
	env.environment.ambient_light_energy = 0.72
	add_child(env)
	_load_map()
	_make_player()
	_make_hud()

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m

func _box(pos: Vector3, size: Vector3, color: Color, solid := false, angle := 0.0) -> void:
	var mesh := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mesh.mesh = b
	mesh.material_override = _material(color)
	mesh.position = pos
	mesh.rotation.y = angle
	add_child(mesh)
	if solid:
		var body := StaticBody3D.new()
		body.position = pos
		body.rotation.y = angle
		var collision := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		collision.shape = shape
		body.add_child(collision)
		add_child(body)

func _load_map() -> void:
	map_data = {}
	var path := "res://world/quartier.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			map_data = parsed
	_make_terrain()
	for road in map_data.get("roads", []):
		for i in range(road.points.size() - 1):
			var a := Vector2(road.points[i][0], road.points[i][1])
			var b := Vector2(road.points[i+1][0], road.points[i+1][1])
			_road_segment(a,b,float(road.width))
	for building in map_data.get("buildings", []):
		_building(building)
	for edge in [-249.5,249.5]:
		_box(Vector3(edge,0,0),Vector3(1,250,500),Color("#60795a"),true)
		_box(Vector3(0,0,edge),Vector3(500,250,1),Color("#60795a"),true)

func _building(data: Dictionary) -> void:
	var outline := PackedVector2Array()
	for p in data.points:
		outline.append(Vector2(p[0],p[1]))
	var indices := Geometry2D.triangulate_polygon(outline)
	if indices.is_empty():
		return
	var floor_y := 1e9
	var top_y := -1e9
	for p in outline:
		floor_y = minf(floor_y,_height(p.x,p.y))
		top_y = maxf(top_y,_height(p.x,p.y))
	var height := top_y + float(data.height)
	var ridge := _gable_ridge(outline,height,float(data.height))
	var eaves := height
	if not ridge.is_empty():
		eaves = ridge[2].y
	var wall_colors := [Color("#d0c6b4"),Color("#dedad2"),Color("#c8c3b6"),Color("#b4b6cb"),Color("#c1b09b"),Color("#b8c5af")]
	var palette_index := posmod(int(round(outline[0].x*13+outline[0].y*17)),wall_colors.size())
	var wall_color: Color = wall_colors[palette_index]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,indices.size(),3):
		for j in [0,1,2]:
			var p := outline[indices[i+j]]
			surface.add_vertex(Vector3(p.x,eaves,p.y))
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var av := Vector3(a.x,floor_y-0.3,a.y)
		var bv := Vector3(b.x,floor_y-0.3,b.y)
		var at := Vector3(a.x,eaves,a.y)
		var bt := Vector3(b.x,eaves,b.y)
		for v in [av,bv,at,bv,bt,at]:
			surface.add_vertex(v)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var m := _material(wall_color)
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = m
	add_child(mesh)
	mesh.create_trimesh_collision()
	if not ridge.is_empty():
		_make_gable(outline,ridge,wall_color)
	_make_windows(outline,top_y,eaves)

# Rectangular footprints can receive a simplified local-style pitched roof.
# Irregular footprints retain their original flat top instead of inventing a roof.
func _gable_ridge(outline: PackedVector2Array,height: float,building_height: float) -> PackedVector3Array:
	if outline.size()!=4 or building_height<4.0:
		return PackedVector3Array()
	var lengths := PackedFloat32Array()
	for i in range(4):
		var a := outline[(i+1)%4]-outline[i]
		var b := outline[(i+2)%4]-outline[(i+1)%4]
		if a.length()<2.5 or absf(a.normalized().dot(b.normalized()))>0.18:
			return PackedVector3Array()
		lengths.append(a.length())
	var short_side := 0 if lengths[0]<lengths[1] else 1
	var width := lengths[short_side]
	if absf(lengths[short_side]-lengths[(short_side+2)%4])>width*0.2:
		return PackedVector3Array()
	var a := (outline[short_side]+outline[(short_side+1)%4])/2
	var b := (outline[(short_side+2)%4]+outline[(short_side+3)%4])/2
	var rise := minf(clampf(width*0.35,0.9,3.0),building_height-2.6)
	return PackedVector3Array([Vector3(a.x,height,a.y),Vector3(b.x,height,b.y),Vector3(float(short_side),height-rise,0)])

func _make_gable(outline: PackedVector2Array,ridge: PackedVector3Array,wall_color: Color) -> void:
	var idx := int(ridge[2].x)
	var eaves := ridge[2].y
	var corners := PackedVector3Array()
	for i in range(4):
		var p := outline[(idx+i)%4]
		corners.append(Vector3(p.x,eaves,p.y))
	var roof := SurfaceTool.new()
	roof.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [corners[1],corners[2],ridge[0],corners[2],ridge[1],ridge[0],corners[3],corners[0],ridge[1],corners[0],ridge[0],ridge[1]]:
		roof.add_vertex(v)
	roof.generate_normals()
	var roof_mesh := MeshInstance3D.new()
	roof_mesh.mesh = roof.commit()
	var roof_mat := _material(Color("#595854"))
	roof_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	roof_mesh.material_override = roof_mat
	add_child(roof_mesh)
	var ends := SurfaceTool.new()
	ends.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [corners[0],corners[1],ridge[0],corners[2],corners[3],ridge[1]]:
		ends.add_vertex(v)
	ends.generate_normals()
	var end_mesh := MeshInstance3D.new()
	end_mesh.mesh = ends.commit()
	var end_mat := _material(wall_color)
	end_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	end_mesh.material_override = end_mat
	add_child(end_mesh)

func _make_windows(outline: PackedVector2Array,ground_y: float,eaves: float) -> void:
	if eaves-ground_y<2.5:
		return
	var area := 0.0
	for i in outline.size():
		area += outline[i].cross(outline[(i+1)%outline.size()])
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := 0
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var edge := b-a
		if edge.length()<3.2:
			continue
		var along := edge.normalized()
		var outward := Vector2(along.y,-along.x)* (1.0 if area>0 else -1.0)
		var columns := mini(5,maxi(1,int(edge.length()/3.0)))
		var levels := mini(3,maxi(1,int((eaves-ground_y)/2.6)))
		for level in range(levels):
			var bottom := ground_y+1.1+level*2.5
			var top := bottom+1.05
			if top>eaves-0.25:
				continue
			for column in range(columns):
				var center := a+edge*(float(column+1)/float(columns+1))+outward*0.035
				var left := center-along*0.45
				var right := center+along*0.45
				for v in [Vector3(left.x,bottom,left.y),Vector3(right.x,bottom,right.y),Vector3(left.x,top,left.y),Vector3(right.x,bottom,right.y),Vector3(right.x,top,right.y),Vector3(left.x,top,left.y)]:
					surface.add_vertex(v)
				count+=1
	if count==0:
		return
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var glass := _material(Color("#3e4d54"))
	glass.cull_mode = BaseMaterial3D.CULL_DISABLED
	glass.roughness = 0.45
	mesh.material_override = glass
	add_child(mesh)

func _make_player() -> void:
	player = CharacterBody3D.new()
	var spawn: Array = map_data.get("spawn",[0,10])
	player.position = Vector3(float(spawn[0]),_height(float(spawn[0]),float(spawn[1]))+2,float(spawn[1]))
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.7
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	player.add_child(collision)
	avatar = MeshInstance3D.new()
	var shape := CapsuleMesh.new()
	shape.radius = 0.4
	shape.height = 1.7
	avatar.mesh = shape
	avatar.material_override = _material(Color("#d79a47"))
	player.add_child(avatar)
	add_child(player)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 70
	add_child(camera)
	_update_camera(1.0)

func _make_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status = Label.new()
	status.position = Vector2(24,20)
	status.text = "QUARTIER DRIVE  •  " + str(map_data.get("name","Testwelt"))
	status.add_theme_font_size_override("font_size",24)
	layer.add_child(status)
	var credit := Label.new()
	credit.text = "© OpenStreetMap contributors • © swisstopo" if map_data.has("sources") else "Fiktive Testkarte"
	credit.position = Vector2(24,54)
	credit.add_theme_font_size_override("font_size",14)
	layer.add_child(credit)
	var left := Label.new()
	left.text = "LINKS ZIEHEN\nBewegen"
	left.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	left.offset_left = 28
	left.offset_top = -90
	layer.add_child(left)
	var right := Label.new()
	right.text = "RECHTS ZIEHEN\nKamera"
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	right.offset_left = -210
	right.offset_right = -28
	right.offset_top = -90
	layer.add_child(right)

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x < get_viewport().get_visible_rect().size.x/2 and move_id == -1:
				move_id = event.index
				touch_start = event.position
			elif look_id == -1:
				look_id = event.index
		else:
			if event.index == move_id:
				move_id = -1
				move_touch = Vector2.ZERO
			if event.index == look_id:
				look_id = -1
	elif event is InputEventScreenDrag:
		if event.index == move_id:
			move_touch = ((event.position-touch_start)/85.0).limit_length(1.0)
		elif event.index == look_id:
			heading -= event.relative.x*0.004
			pitch = clampf(pitch-event.relative.y*0.004,-0.75,0.15)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		heading -= event.relative.x*0.004
		pitch = clampf(pitch-event.relative.y*0.004,-0.75,0.15)

func _physics_process(delta: float) -> void:
	var keyboard := Vector2(
		float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	var direction := (keyboard+move_touch).limit_length(1.0)
	var local := Vector3(direction.x,0,direction.y).rotated(Vector3.UP,heading)
	player.velocity.x = local.x*5.5
	player.velocity.z = local.z*5.5
	if not player.is_on_floor():
		player.velocity.y -= 19*delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	_update_camera(delta)

func _update_camera(delta: float) -> void:
	var target := player.global_position+Vector3.UP*0.8
	var offset := Vector3(0,0,6).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,heading)
	offset.y += 1.5
	var desired := target+offset
	var query := PhysicsRayQueryParameters3D.create(target,desired)
	query.exclude = [player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		desired = hit.position+(target-hit.position).normalized()*0.25
	camera.global_position = camera.global_position.lerp(desired,minf(delta*12,1))
	if camera.global_position.distance_to(target)>0.01:
		camera.look_at(target)

func _height(x: float,z: float) -> float:
	if not map_data.has("terrain"):
		return 0.0
	var heights: Array = map_data.terrain.heights
	var gx := clampf((x+250)/10,0,50)
	var gz := clampf((z+250)/10,0,50)
	var ix := mini(int(gx),49)
	var iz := mini(int(gz),49)
	var u := gx-ix
	var v := gz-iz
	var a := float(heights[iz][ix])
	var b := float(heights[iz][ix+1])
	var c := float(heights[iz+1][ix])
	var d := float(heights[iz+1][ix+1])
	if u+v<=1:
		return a+(b-a)*u+(c-a)*v
	return d+(c-d)*(1-u)+(b-d)*(1-v)

func _ground_point(x: float,z: float, lift: float = 0.0) -> Vector3:
	return Vector3(x,_height(x,z)+lift,z)

func _make_terrain() -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for z in range(-250,250,10):
		for x in range(-250,250,10):
			var a := _ground_point(x,z)
			var b := _ground_point(x+10,z)
			var c := _ground_point(x,z+10)
			var d := _ground_point(x+10,z+10)
			for v in [a,b,c,b,d,c]:
				surface.add_vertex(v)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var m := _material(Color("#729253"))
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = m
	add_child(mesh)
	mesh.create_trimesh_collision()

func _road_segment(a: Vector2,b: Vector2,width: float) -> void:
	if a.distance_to(b)<0.02:
		return
	var side := (b-a).normalized().orthogonal()*width/2
	var p := a+side
	var q := a-side
	var r := b+side
	var t := b-side
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for v in [p,q,r,q,t,r]:
		surface.add_vertex(_ground_point(v.x,v.y,0.15))
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var m := _material(Color("#4c5256"))
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = m
	add_child(mesh)
