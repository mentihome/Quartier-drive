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
const Characters = preload("res://scripts/characters.gd")
var avatar: Node3D
var selecting := false
var animated := false
var action_clip := ""
var movement_locked := false
var camera_distance := 6.0
var action_speed := 1.0
var life := preload("res://scripts/neighborhood.gd").new()
var mobility := "walk"
var jump_left := 0.0
var in_court := false

func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -30, 0)
	sun.shadow_enabled = true
	sun.light_energy = 0.62
	add_child(sun)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color("#acc4d3")
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color("#e5e7df")
	env.environment.ambient_light_energy = 0.54
	add_child(env)
	_load_map()
	_make_player()
	_make_hud()
	add_child(life)
	var selector := Characters.new()
	selector.chosen.connect(_choose)
	add_child(selector)
	selecting = not selector.slots.is_empty()
	if selecting:
		camera.cull_mask = 0

func _choose(model: Node3D) -> void:
	var tier:=Characters.quality
	get_viewport().scaling_3d_scale=[.59,.75,1.,1.][tier]
	get_viewport().msaa_3d=[Viewport.MSAA_DISABLED,Viewport.MSAA_DISABLED,Viewport.MSAA_2X,Viewport.MSAA_4X][tier]
	for light in find_children("*","DirectionalLight3D",false,false):
		light.shadow_enabled=tier>=2
	selecting = false
	camera.cull_mask = 0xfffff
	if model:
		avatar.queue_free()
		avatar = model
		avatar.position.y = -0.85
		player.add_child(avatar)
		animated = true
		Characters.animate(avatar, "Idle")
		mobility=Characters.mobility(model)
		match mobility:
			"wheel": action_speed = 0.58
			"crawl": action_speed = 0.18
		life.populate(self,avatar)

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
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(0,indices.size(),3):
		for j in [0,1,2]:
			var p := outline[indices[i+j]]
			surface.add_vertex(Vector3(p.x,height,p.y))
	for i in outline.size():
		var a := outline[i]
		var b := outline[(i+1)%outline.size()]
		var av := Vector3(a.x,floor_y-0.3,a.y)
		var bv := Vector3(b.x,floor_y-0.3,b.y)
		var at := Vector3(a.x,height,a.y)
		var bt := Vector3(b.x,height,b.y)
		for v in [av,bv,at,bv,bt,at]:
			surface.add_vertex(v)
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var m := _material(Color("#c8bba7"))
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = m
	add_child(mesh)
	mesh.create_trimesh_collision()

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
	var fallback := MeshInstance3D.new()
	avatar = fallback
	var shape := CapsuleMesh.new()
	shape.radius = 0.4
	shape.height = 1.7
	fallback.mesh = shape
	fallback.material_override = _material(Color("#d79a47"))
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
	status.text = "NEIGHBORS  •  " + str(map_data.get("name","Testwelt"))
	status.add_theme_font_size_override("font_size",24)
	layer.add_child(status)
	var travel := Button.new()
	travel.text = "   Bärau   " if in_court else "   Testhof   "
	layer.add_child(travel)
	travel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	travel.position += Vector2(-175, 16)
	travel.custom_minimum_size = Vector2(150, 54)
	travel.pressed.connect(func():
		get_tree().change_scene_to_file("res://world/main.tscn" if in_court else "res://world/court.tscn"))
	if OS.has_feature("editor"):
		var atelier := Button.new()
		layer.add_child(atelier)
		atelier.text="Werkstatt"
		atelier.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		atelier.position+=Vector2(-335,16)
		atelier.custom_minimum_size=Vector2(145,54)
		atelier.pressed.connect(func():get_tree().change_scene_to_file("res://studio/editor.tscn"))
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
	if selecting:
		return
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
	if selecting:
		return
	if animated:
		life.tick(delta)
		jump_left=maxf(0,jump_left-delta)
		if Input.is_action_just_pressed("ui_accept") and player.is_on_floor() and not movement_locked and mobility=="walk" and avatar.get_meta("motion_player").has_animation("Jump"):
			jump_left=0.78
			player.velocity.y=5.8
			life.event("Jump")
	var keyboard := Vector2(
		float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	var direction := Vector2.ZERO if movement_locked else (keyboard+move_touch).limit_length(1.0)
	var local := Vector3(direction.x,0,direction.y).rotated(Vector3.UP,heading)
	var walking := Input.is_key_pressed(KEY_SHIFT) or direction.length() < 0.55
	var speed := 1.65 if walking and keyboard.length_squared() > 0 else 5.5
	speed *= action_speed
	player.velocity.x = local.x * speed
	player.velocity.z = local.z * speed
	if animated:
		var clip := "Idle"
		if local.length_squared() > 0.001:
			avatar.rotation.y = lerp_angle(avatar.rotation.y, atan2(local.x, local.z), 1.0-exp(-14.0*delta))
			clip = "Walk" if walking else "Run"
		if jump_left>0 and action_clip.is_empty():clip="Jump"
		Characters.animate(avatar, clip if action_clip.is_empty() else action_clip, 0.19)
		var animator: AnimationPlayer = avatar.get_meta(&"motion_player")
		var pace := local.length() * speed
		animator.speed_scale = 1.0
		if action_clip.is_empty() and clip not in ["Idle","Jump"]:
			if mobility=="wheel":
				animator.speed_scale = maxf(0.1,pace * animator.current_animation_length / (TAU*0.325*0.792))
			else:
				var nominal := 1.65 if walking else 5.5
				animator.speed_scale = Characters.playback(avatar,clip,pace,clampf(pace/(nominal*action_speed),0.28,1.45))
	if not player.is_on_floor() or player.velocity.y>0:
		player.velocity.y -= 19*delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	_update_camera(delta)

func _update_camera(delta: float) -> void:
	var target := player.global_position+Vector3.UP*0.8
	var offset := Vector3(0,0,camera_distance).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,heading)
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
	var m := _material(Color("#78935f"))
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = m
	add_child(mesh)
	mesh.create_trimesh_collision()

func _road_segment(a: Vector2,b: Vector2,width: float) -> void:
	if a.distance_to(b)<0.02:
		return
	var side := (b-a).normalized().orthogonal()*width/2
	# Follow the same height field as the collision surface, including across
	# long segments. Keep only a small depth offset to avoid flicker.
	var rows:=ceili(a.distance_to(b))
	var columns:=maxi(1,ceili(width))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous:=PackedVector3Array()
	for row in range(rows+1):
		var center:=a.lerp(b,float(row)/rows)
		var line:=PackedVector3Array()
		for col in range(columns+1):
			var point:=center+side*(1.-2.*col/columns)
			line.append(_ground_point(point.x,point.y,.014))
			if col==0 or row==0:continue
			for vertex in [previous[col-1],previous[col],line[col-1],previous[col],line[col],line[col-1]]:
				surface.add_vertex(vertex)
		previous=line
	surface.generate_normals()
	var mesh := MeshInstance3D.new()
	mesh.mesh = surface.commit()
	var m := _material(Color("#545858"))
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = m
	add_child(mesh)
