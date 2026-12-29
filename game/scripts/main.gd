extends Node3D

var player: CharacterBody3D
var camera: Camera3D
var heading := PI
var pitch := -0.28
var move_touch := Vector2.ZERO
var touch_start := Vector2.ZERO
var move_id := -1
var look_id := -1
var status: Label
var credit:Label
var compact_hud:=true
var movement_hints:Array[Label]=[]
var map_data: Dictionary
var avatar: Node3D
const Saves=preload("res://scripts/save_service.gd")
const Avatar = preload("res://scripts/neighbor_avatar.gd")
const Detail = preload("res://scripts/neighborhood.gd")
const Life = preload("res://scripts/life_game.gd")
var life: Node
var action_button:Button
var profiles: Array = [
	{"name":"Grillmeister","task":"Pouletflügeli grillieren","shirt":"#a34139","beard":true},
	{"name":"Haushaltsprofi","task":"Wäsche waschen","shirt":"#e0e0df","long_hair":true},
	{"name":"Handwerker","task":"Rasen und Umbau","shirt":"#537b66","beard":true},
	{"name":"Partyplanerin","task":"Glacestand und Feste","shirt":"#aa87bd","hair":"#d0b178","long_hair":true},
	{"name":"Familienvater","task":"Spielen und entspannen","shirt":"#314660","beard":true},
	{"name":"Kreativprofi","task":"Backen und Garten","shirt":"#e4cfaa","hair":"#d3ba83","long_hair":true}
]
var selected := 0
var menu: Control
var menu_label: Label
var task_label: Label
var music_label: Label
var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var sound := preload("res://scripts/quarter_sound.gd").new()
var speech := preload("res://scripts/speech.gd").new()
var playing := false
var started := false
var quitting := false
var session_slot := -1
var npcs: Array[Dictionary] = []
var action_label: Label
var action_timer := 0.0
var detail: Node


func _ready() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -65, 0)
	sun.light_color = Color("#ffe0b0")
	sun.light_energy = 1.1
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
	_load_profiles()
	_load_map()
	detail = Detail.new()
	add_child(detail)
	detail.setup(self)
	_make_player()
	_make_hud()
	_make_npcs()
	_make_audio()
	_make_menu()
	get_tree().quit_on_go_back=false
	get_tree().auto_accept_quit=Saves.benchmark
	session_slot=Saves.active_slot()
	life=Life.new()
	add_child(life)
	life.setup(self)
	menu.sync()
	if OS.has_feature("android") and OS.is_debug_build():
		RenderingServer.frame_post_draw.connect(_report_android_frame, CONNECT_ONE_SHOT)
	if Saves.tour!="":
		var festival=preload("res://scripts/festival_route.gd").new()
		add_child(festival)
		festival.run.call_deferred(self)
	elif Saves.benchmark:
		var route=preload("res://scripts/pc_route.gd").new()
		add_child(route)
		route.run.call_deferred(self)

func _notification(what:int):
	if not life or quitting or not is_inside_tree():return
	if what==NOTIFICATION_WM_CLOSE_REQUEST and not Saves.benchmark:
		if life.summer.film.scene_id!="":life.summer.film.finish()
		if playing:_open_menu()
		if not menu.panel:menu.open("exit")
		return
	if what!=NOTIFICATION_WM_GO_BACK_REQUEST:return
	if life.summer.film.scene_id!="":life.summer.film.finish()
	elif playing:
		var back:=InputEventKey.new()
		back.keycode=KEY_ESCAPE
		back.pressed=true
		_unhandled_input(back)
	elif menu.panel:menu.close_panel()
	else:menu.open("exit")

# A launch without entering the world must leave even a legacy slot alone.
func exit_game():
	if quitting or playing or Saves.benchmark or not menu.panel:return
	if started and (session_slot<0 or session_slot!=Saves.active_slot() or not life.save_progress(true)):
		menu.panel.note.text="Speichern fehlgeschlagen. Das Spiel bleibt geöffnet. Bitte Speicherplatz und Spielstand prüfen."
		return
	quitting=true
	var tree:=get_tree()
	menu.panel.note.text="Gespeichert. Bis zum nächsten Mal!" if started else "Bis zum nächsten Mal!"
	menu.panel.back.disabled=true
	move_touch=Vector2.ZERO
	move_id=-1
	look_id=-1
	player.velocity=Vector3.ZERO
	life.sprint=false
	life.activity.audio.stop()
	speech.cancel()
	for kind in ["AudioStreamPlayer","AudioStreamPlayer3D"]:
		for channel in find_children("*",kind,true,false):
			channel.stop()
			channel.stream=null
	process_mode=Node.PROCESS_MODE_DISABLED
	# Give the mixer time to release Vorbis playback, even under fixed FPS.
	var until:=Time.get_ticks_msec()+650
	while Time.get_ticks_msec()<until:
		OS.delay_msec(5)
		await tree.process_frame
	print("EXIT PASS · shutdown complete")
	tree.quit()

func continue_point()->Vector2:
	return get_viewport().get_final_transform()*menu.enter.get_global_rect().get_center()

func _report_android_frame() -> void:
	# Report the live control in window pixels after letterboxing. Do not
	# log any of the profile, save location or selected character.
	var target:=continue_point()
	print("NEIGHBORS menu target ",roundi(target.x)," ",roundi(target.y))
	print("NEIGHBORS menu frame ", RenderingServer.get_current_rendering_method(),
			" lights ", ProjectSettings.get_setting_with_override("rendering/limits/opengl/max_lights_per_object"))

func _material(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 1.0
	return m

func _box(pos: Vector3, size: Vector3, color: Color, solid := false, angle := 0.0) -> MeshInstance3D:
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
	return mesh

func _load_map() -> void:
	map_data = {}
	var path := "res://world/quartier.json"
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			map_data = parsed
	preload("res://world/summer/layout.gd").apply(map_data)
	terrace.build(_source_height)
	_make_terrain()
	for road in map_data.get("roads", []):
		for i in range(road.points.size() - 1):
			var a := Vector2(road.points[i][0], road.points[i][1])
			var b := Vector2(road.points[i+1][0], road.points[i+1][1])
			_road_segment(a,b,float(road.width))
	for building in map_data.get("buildings", []):
		var center := Vector2.ZERO
		for p in building.points:
			center += Vector2(p[0],p[1])
		center /= building.points.size()
		if absf(center.x-3.3)<2 and absf(center.y+77.1)<2:
			continue # replace approximate garage footprint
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
	var spawn: Array = [-10.0,-59.0]
	player.position = Vector3(float(spawn[0]),_height(float(spawn[0]),float(spawn[1]))+2,float(spawn[1]))
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 1.7
	var collision := CollisionShape3D.new()
	collision.shape = capsule
	player.add_child(collision)
	avatar = Avatar.new()
	avatar.setup(profiles[selected])
	player.add_child(avatar)
	add_child(player)
	camera = Camera3D.new()
	camera.current = true
	camera.fov = 70
	camera.near=.08
	_boom.radius=.19
	_camera_sweep.shape=_boom
	_camera_sweep.exclude=[player.get_rid()]
	add_child(camera)
	_update_camera(1.0)

func hud_panel(tint:Color,accent:=false) -> StyleBoxFlat:
	var panel:=StyleBoxFlat.new()
	panel.bg_color=tint
	panel.set_corner_radius_all(10)
	panel.content_margin_left=15
	panel.content_margin_right=15
	panel.content_margin_top=8
	panel.content_margin_bottom=8
	if accent:
		panel.border_width_left=4
		panel.border_color=Color("#efc76f")
	return panel

func style_action(button:Button):
	button.add_theme_stylebox_override("normal",hud_panel(Color("#102a2dee")))
	button.add_theme_stylebox_override("hover",hud_panel(Color("#265554")))
	button.add_theme_stylebox_override("pressed",hud_panel(Color("#14786e")))
	button.add_theme_color_override("font_pressed_color",Color("#fff0b0"))

func _make_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	status = Label.new()
	status.position = Vector2(24,14)
	status.add_theme_stylebox_override("normal",hud_panel(Color("#102a2dec")))
	status.text = "NEIGHBORS  •  " + str(map_data.get("name","Testwelt"))
	status.add_theme_font_size_override("font_size",19)
	layer.add_child(status)
	credit = Label.new()
	credit.text = "© OpenStreetMap contributors • © swisstopo" if map_data.has("sources") else "Fiktive Testkarte"
	credit.position = Vector2(28,57)
	credit.add_theme_constant_override("outline_size",5)
	credit.add_theme_font_size_override("font_size",14)
	layer.add_child(credit)
	var left := Label.new()
	left.mouse_filter=Control.MOUSE_FILTER_IGNORE
	left.text = "LINKS ZIEHEN\nBewegen"
	left.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	left.offset_left = 28
	left.offset_top = -90
	left.add_theme_constant_override("outline_size",5)
	layer.add_child(left)
	var right := Label.new()
	right.mouse_filter=Control.MOUSE_FILTER_IGNORE
	right.text = "RECHTS ZIEHEN\nKamera"
	right.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	right.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	right.offset_left = -210
	right.offset_right = -28
	right.offset_top = -90
	right.add_theme_constant_override("outline_size",5)
	layer.add_child(right)
	movement_hints.assign([left,right])

func _unhandled_input(event: InputEvent) -> void:
	if not playing:
		return
	if life and life.blowing() and event is InputEventKey and event.keycode==KEY_E and event.echo:return
	if life and life.washing() and life.wash.spray_input(event):return
	if life and life.activity.grill.running:
		if event is InputEventKey and event.pressed and not event.echo:
			var lane:int=life.activity.grill.KEYS.find(event.keycode)
			if lane>=0:life.activity.grill.press(lane)
			elif event.keycode==KEY_ESCAPE:life.activity.cancel()
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if life and life.dialog_open: life.close_dialog()
		else: _open_menu()
		return
	if life and (life.conversation.speaker or life.conversation.detail):
		if event is InputEventKey and event.pressed and not event.echo:
			var choice:=int(event.keycode)-KEY_1
			if choice>=0 and choice<life.dialog_box.get_child_count()-3:
				life.dialog_box.get_child(2+choice).pressed.emit()
		return
	if life and life.activity.rehearsal.running:
		if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_A,KEY_D,KEY_LEFT,KEY_RIGHT]:
			life.activity.rehearsal.press(int(event.keycode in [KEY_D,KEY_RIGHT]))
		return
	if event is InputEventKey and event.keycode==KEY_E and life and life.football.drive:
		var meter=life.football.drive
		if not event.echo:
			if event.pressed:meter.press(meter.Source.KEY)
			else:meter.release(meter.Source.KEY)
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_E:
		if life and event.echo and (life.crate_approach.busy() or life.watering()):return
		_do_action()
		return
	if life and event is InputEventKey and event.pressed:
		if life.football.squad and not event.echo:
			if event.keycode==KEY_Q: life.pass_ball(); return
			if event.keycode==KEY_TAB: life.swap_control(); return
		if event.keycode==KEY_G and not event.echo:
			life.greetings.greet(life)
			return
		if event.keycode == KEY_F:
			life.drop_or_shoot()
			return
		if event.keycode == KEY_J:
			life.journal()
			return
	if life and life.dialog_open:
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
			var stick:Vector2=((event.position-touch_start)/85.0).limit_length(1.0)
			# Let a resting thumb drift a few pixels without sliding the feet.
			move_touch=stick.normalized()*clampf((stick.length()-.08)/.92,0.,1.)
		elif event.index == look_id:
			heading -= event.relative.x*0.004
			pitch = clampf(pitch-event.relative.y*0.004,-0.75,0.15)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		heading -= event.relative.x*0.004
		pitch = clampf(pitch-event.relative.y*0.004,-0.75,0.15)

# Change ground speed over several physics ticks, independently of rendering.
# A reversal plants the trailing foot before picking up speed in the new direction.
static func stride(current:Vector2,desired:Vector2,dt:float)->Vector2:
	if current.dot(desired)<0.:
		var stop:=current.length()/42.
		if dt<=stop:return current.move_toward(Vector2.ZERO,dt*42.)
		return Vector2.ZERO.move_toward(desired,32.*(dt-stop))
	var rate:=38. if desired.length_squared()<current.length_squared() else 32.
	return current.move_toward(desired,rate*dt)

func _physics_process(delta: float) -> void:
	var keyboard := Vector2(
		float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	if Saves.scripted():keyboard=Vector2.ZERO
	var driving:bool=playing and life and life.course.riding
	var direction := (keyboard+move_touch).limit_length(1.0) if playing and (driving or not life or life.can_move()) else Vector2.ZERO
	var local := Vector3(direction.x,0,direction.y).rotated(Vector3.UP,heading)
	var run_speed:=5.5 if (Input.is_physical_key_pressed(KEY_SHIFT) and not Saves.scripted()) or (life and life.sprint) else 3.5
	if run_speed>3.5 and life and life.zone=="outside" and life.summer.wears_shoes():run_speed=6.1
	var picking:bool=playing and life and life.crate_approach.busy()
	var pinning:bool=playing and life and life.linen and life.linen.moving>=0
	var watering:bool=playing and life and life.watering()
	if watering:
		local=detail.gardens.pour.walk(detail.gardens,delta)
		run_speed=1.
	elif pinning:
		local=life.linen.step(delta)
		run_speed=1.
	elif picking:
		local=life.crate_approach.velocity(life,delta)
		run_speed=1.
	elif life and life.football.squad and life.football.squad.approach_left>0.:
		local=life.football.squad.approach_velocity(delta)
		run_speed=1.
	elif playing and life and life.activity.kettle_walk>0.:
		local=life.activity.walk_to_grill(delta)
		run_speed=1.
	if life and life.football.drive:
		run_speed=life.football.drive.movement(delta,run_speed,not direction.is_zero_approx() and not picking)
	var planar:=Vector2(local.x,local.z)*run_speed
	# Football has a separate approach and release contract. Dialogues, film
	# returns and inactive controls must not inherit momentum from the last step.
	var roaming:bool=not picking and playing and life and life.zone=="outside" and life.can_move()
	if driving:
		planar=life.course.drive(Vector2(local.x,local.z),delta,run_speed>3.5)
	elif roaming:
		planar=stride(Vector2(player.velocity.x,player.velocity.z),planar,delta)
		planar=life.summer.approach_speaker(planar,delta)
		if life.washing():planar=Vector2.ZERO
		if life.blowing():planar=life.leaves.drive(Vector2(local.x,local.z),delta)
		if life.mowing():planar=life.care.drive(Vector2(local.x,local.z),delta)
		if life.vending():
			planar=life.ice.drive(direction,delta) if life.ice.rolling else Vector2.ZERO
	player.velocity.x=planar.x
	player.velocity.z=planar.y
	if not player.is_on_floor():
		player.velocity.y -= 19*delta
	else:
		player.velocity.y = -0.1
	player.move_and_slide()
	var speed := Vector2(player.velocity.x,player.velocity.z).length()
	if roaming:
		# Measure the displacement after sliding. A wall must not play a run cycle.
		var travelled:=player.get_position_delta()
		speed=Vector2(travelled.x,travelled.z).length()/delta
		if speed>.10 and not planar.is_zero_approx() and not life.vending() and not life.blowing():
			avatar.rotation.y=rotate_toward(avatar.rotation.y,atan2(-planar.x,-planar.y),delta*14.)
	elif speed>.1 and not picking and not pinning and not watering and not driving:
		avatar.rotation.y=lerp_angle(avatar.rotation.y,atan2(-local.x,-local.z),minf(delta*12,1))
	if life and life.mowing() and roaming:life.care.move_tool(delta)
	if roaming and life.vending():life.ice.follow(delta)
	avatar.animate(delta,speed)
	if playing and not driving:sound.stride(player.get_position_delta(),delta)
	if roaming and life.blowing():life.leaves.move_tool(delta)
	_advance_residents(delta)
	if action_timer>0:
		avatar.gesture(action_timer)
		action_timer-=delta
		if action_timer<=0:
			action_label.text=""
	if life: life.tick(delta)
	_update_camera(delta)
	if playing and life and life.wash:life.wash.camera(delta)
	if playing and life:life._size_world_labels()

func _advance_residents(delta: float) -> void:
	var witness=life.summer.approach_actor() if life and playing else null
	if witness and (witness.global_position-player.global_position).slide(Vector3.UP).length()>1.3:
		witness=null
	for n in npcs:
		if life and (life.dialog_open or (life.football.squad and life.football.tournament)): continue
		if life and n.node in life.activity.rehearsal.actors:continue
		if life and life.summer.patrol.guard==n.node:
			n.node.animate(delta,0.)
			continue
		if life and life.greetings.partner==n.node:
			n.node.pace=0.
			continue
		# A moving witness can close the gap after the player has stopped.
		# Pause the route without replacing the actor's position or phase.
		if witness==n.node:
			witness.pace=0.
			continue
		# Advance each route only while its owner is free to walk. Rendering
		# time and minutes spent in a dialogue must not add any distance.
		var t := fposmod(float(n.phase) + delta * 0.55, TAU)
		n.phase = t
		var radius:float=n.get("radius",1.3) if n.base==n.home else 1.3
		var p:Vector2=n.base+Vector2(sin(t),cos(t))*radius
		if life and life.ice and life.ice.road.progress>0. and not life.ice.road.stopped:
			var chassis:Vector3=life.ice.road.station.pos
			p=life.ice.road.Route.pass_by(p,Vector2(chassis.x,chassis.z))
		n.node.position=_ground_point(p.x,p.y,.76*n.node.scale.y)
		var facing:=atan2(-cos(t),sin(t))
		if n.node.returning_from_talk:
			n.node.rotation.y=rotate_toward(n.node.rotation.y,facing,delta*4.)
			n.node.returning_from_talk=absf(angle_difference(n.node.rotation.y,facing))>.001
		else:
			n.node.rotation.y=facing
		n.node.animate(delta,1.1)

# One camera for walking, rooms and football. StoryFilm suspends the physics loop.
var _boom:=SphereShape3D.new()
var _camera_sweep:=PhysicsShapeQueryParameters3D.new()
var _arm_length:=0.0
var _line_focus:=0.
var _water_focus:=0.
var _water_orbit:=0.
var _yard_focus:=0.
var _leaf_focus:=0.
var _cart_focus:=0.
var _counter_focus:=0.

func _update_camera(delta: float) -> void:
	if life and life.activity.grill.running:return
	if life and life.activity.rehearsal.running:
		life.activity.rehearsal.frame_stage()
		return
	if life and life.conversation.frame(self):return
	var outside:bool=life!=null and life.zone=="outside"
	var arena:bool=life!=null and life.zone=="football"
	if arena and (not life.football.tournament or life.football.squad!=null):
		# Keep both ball and controlled player in shot during passes.
		var focus:Vector3=player.position.lerp(life.football.ball.global_position,.42)
		focus.y=life.football.CENTER.y+.48
		var elevated:=Vector3(0,7.8,8.7).rotated(Vector3.RIGHT,pitch+.38).rotated(Vector3.UP,heading)
		elevated.y=maxf(elevated.y,4.)
		camera.position=focus+elevated
		# Keep the line of sight on the pitch even beside the stand roof.
		if life.football.tournament:
			var x:float=life.football.CENTER.x
			camera.position.x=clampf(camera.position.x,x-9.1,x+9.1)
		camera.fov=65.
		camera.look_at(focus)
		return
	var target:=player.global_position+Vector3.UP*(.55 if outside else .8)
	var distance:=3.65 if outside else (6. if arena else 3.15)
	var speed:=Vector2(player.velocity.x,player.velocity.z).length()
	var fov:=58.0+smoothstep(3.5,5.5,speed)*4.0 if outside else 70.0
	camera.fov=lerpf(camera.fov,fov,1.-exp(-delta*7.))
	var tending:bool=outside and life.care and life.care.near_handle()
	_yard_focus=move_toward(_yard_focus,1. if tending else 0.,delta*2.6)
	var angle:=pitch
	if _yard_focus>0. and outside and life.care:
		# Frame the hands and the grass in front of the player. Keep normal
		# orbit input and the same wall, near-plane and foliage probes.
		var focus:Vector3=life.care.machine.global_position
		var garden_centre:=target.lerp(focus,.53)
		target=target.lerp(garden_centre,_yard_focus)
		angle=lerpf(pitch,clampf(pitch-.50,-1.28,-.54),_yard_focus)
		distance=lerpf(distance,3.1,_yard_focus)
	var aiming:bool=outside and life.leaves and (life.blowing() or life.leaves.survey>0.)
	_leaf_focus=move_toward(_leaf_focus,float(aiming),delta*2.6)
	if outside and _leaf_focus>0.:
		target+=Vector3(.15,-.62,-1.15).rotated(Vector3.UP,heading)*_leaf_focus
		angle=lerpf(angle,clampf(pitch-.62,-1.21,-.61),_leaf_focus)
		distance=lerpf(distance,3.12,_leaf_focus)
	var pushing:bool=outside and life.ice and life.ice.rolling
	var serving:bool=outside and life.ice and life.ice.in_line()
	_cart_focus=move_toward(_cart_focus,float(pushing),delta*1.9)
	_counter_focus=move_toward(_counter_focus,float(serving),delta*1.9)
	var yaw:=heading
	if outside and life.course.riding:
		distance=3.85
		angle=clampf(pitch+.04,-.58,-.22)
	if outside and life.ice:
		if _cart_focus>0.:
			var axis:Vector2=life.ice.road.tangent
			target+=Vector3(axis.x,-.13,axis.y)*(.89*_cart_focus)
			yaw-=.68*_cart_focus
			distance+=.35*_cart_focus
			angle=lerpf(angle,clampf(pitch-.1,-.7,-.12),_cart_focus)
		if _counter_focus>0.:
			target=target.lerp(life.ice.counter_view(),_counter_focus)
			yaw=lerp_angle(yaw,1.93,_counter_focus)
			angle=lerpf(angle,-.17,_counter_focus)
			distance=lerpf(distance,1.92,_counter_focus)
	# Choose the nearer side once, then keep orbit input live during the pour.
	var at_bed:bool=outside and life.watering() and detail.gardens.pour.approach<=0.
	if at_bed and _water_focus==0.:
		var side:=1. if sin(heading)>=0. else -1.
		_water_orbit=angle_difference(heading,1.16*side)
	_water_focus=move_toward(_water_focus,float(at_bed),delta*1.45)
	if outside and _water_focus>0.:
		var close:=smoothstep(0.,1.,_water_focus)
		yaw+=_water_orbit*close
		target+=Vector3(0.,-.42,.41)*close
		distance=lerpf(distance,2.16,close)
		angle=lerpf(angle,clampf(pitch,-.51,-.16),close)
	var by_line:bool=outside and life.linen and life.linen.framing()
	_line_focus=move_toward(_line_focus,float(by_line),delta*2.25)
	if outside and _line_focus>0.:
		# Offset the view so both palms and the cloth stay visible. Leave
		# the user's look direction and the collision sweep in control.
		yaw+=.87*_line_focus
		target.y-=.035*_line_focus
		angle=lerpf(angle,clampf(pitch+.12,-.65,.06),_line_focus)
		distance=lerpf(distance,2.15,_line_focus)
	var lower:bool=life and life.cellar
	if lower:
		target.y-=.33
		distance=2.65
		angle=clampf(angle-.08,-.37,.23)
		yaw+=.36
	var orbit:=Vector3.BACK.rotated(Vector3.RIGHT,angle)*distance
	orbit.y+=1.5 if arena else .15
	orbit.x=lerpf(.52,.61,_yard_focus) if outside else 0.
	orbit.x*=1.-maxf(_water_focus,maxf(_cart_focus,_counter_focus))
	if lower:orbit.x=.44
	orbit=orbit.rotated(Vector3.UP,yaw)
	if outside:
		orbit.y+=detail.seat_camera_lift(player.global_position-Vector3.UP*.85,target+orbit)
	# Sweep a sphere around the near plane. Retract immediately, ease out after a wall.
	_camera_sweep.transform=Transform3D(Basis.IDENTITY,target)
	_camera_sweep.motion=orbit
	var fractions:=get_world_3d().direct_space_state.cast_motion(_camera_sweep)
	var safe:=orbit.length()
	if fractions.size()==2 and fractions[0]<1.:
		safe=maxf(.04,safe*fractions[0]-.04)
	if outside and life.orchard:
		safe=detail.market.camera_reach(target,orbit,safe)
	if _arm_length==0. or safe<_arm_length: _arm_length=safe
	else: _arm_length=lerpf(_arm_length,safe,1.-exp(-delta*8.))
	camera.global_position=target+orbit.normalized()*_arm_length
	var shoulder:=Vector3.RIGHT.rotated(Vector3.UP,yaw)
	var aim:=target+shoulder*orbit.dot(shoulder)*(_arm_length/orbit.length())
	camera.look_at(aim)

var terrace:=preload("res://world/summer/terrace.gd").new()

func _height(x: float,z: float) -> float:
	if terrace.contains(x,z) and not terrace.rows.is_empty():
		return terrace.sample(x,z)
	return _source_height(x,z)

func _source_height(x: float,z: float) -> float:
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
			var step:=1 if terrace.contains(x,z) else 10
			for j in range(z,z+10,step):
				for i in range(x,x+10,step):
					var a := _ground_point(i,j)
					var b := _ground_point(i+step,j)
					var c := _ground_point(i,j+step)
					var d := _ground_point(i+step,j+step)
					for v in [a,b,c,b,d,c]:
						surface.add_vertex(v)
	surface.index()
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

func _load_profiles() -> void:
	if Saves.benchmark:return
	var path := "res://world/private_profiles.json"
	if FileAccess.file_exists(path):
		var names: Variant=JSON.parse_string(FileAccess.get_file_as_string(path))
		if names is Array:
			for i in mini(names.size(),profiles.size()):
				profiles[i].name=str(names[i])

func _make_npcs() -> void:
	var coords := [Vector2(-21,-5),Vector2(-11,-25),Vector2(-10,-40),Vector2(-26,-9),Vector2(-12.45,-8.15),Vector2(-11,14)]
	for i in profiles.size():
		var a := Avatar.new()
		a.setup(profiles[i])
		add_child(a)
		npcs.append({"node":a,"base":coords[i],"phase":i*1.3})
	var kids := [
		{"scale":.8,"chair":true,"shirt":"#b94b43"},
		{"scale":.57,"shirt":"#e8a9b8","long_hair":true},
		{"scale":.35,"shirt":"#b7c9df"},
		{"scale":.55,"shirt":"#b8abd0","long_hair":true},
		{"scale":.58,"shirt":"#418a9a"},
		{"scale":.42,"shirt":"#83a798"}
	]
	for i in kids.size():
		var a := Avatar.new()
		a.setup(kids[i])
		add_child(a)
		npcs.append({"node":a,"base":Vector2(-23.5-i%3*3.3,-1+i*2.2),"phase":i*1.9})
	
func _make_audio() -> void:
	ambience=AudioStreamPlayer.new()
	ambience.bus=&"Umgebung"
	speech.bus=&"Stimmen"
	add_child(ambience)
	add_child(speech)
	if ResourceLoader.exists("res://audio/neighborhood.ogg"):
		ambience.stream=load("res://audio/neighborhood.ogg")
		ambience.stream.loop=true
		ambience.volume_db=6
		if DisplayServer.get_name()!="headless": ambience.play()
	music=AudioStreamPlayer.new()
	music.bus=&"Musik"
	add_child(music)
	music.volume_db=-15
	add_child(sound)
	sound.setup(self)
	if Saves.benchmark:return
	for path in ["res://audio/neighbors.ogg","user://neighbors.ogg","user://neighbors.mp3"]:
		if path.begins_with("res://") and ResourceLoader.exists(path):
			music.stream=load(path)
		elif FileAccess.file_exists(path):
			if path.ends_with(".mp3"):
				music.stream=AudioStreamMP3.load_from_file(path)
			else:
				music.stream=AudioStreamOggVorbis.load_from_file(path)
		if music.stream:
			music.stream.loop=true
			music.play()
			break

func _button(parent:Control,label:String,callback:Callable) -> Button:
	var btn:=Button.new()
	btn.text=label
	btn.custom_minimum_size=Vector2(0,52)
	btn.add_theme_font_size_override("font_size",21)
	btn.pressed.connect(callback)
	parent.add_child(btn)
	return btn

func _make_menu() -> void:
	var ui:=CanvasLayer.new()
	ui.layer=5
	add_child(ui)
	action_label=Label.new()
	action_label.position=Vector2(28,90)
	action_label.add_theme_font_size_override("font_size",24)
	ui.add_child(action_label)
	var controls:=HBoxContainer.new()
	controls.alignment=BoxContainer.ALIGNMENT_END
	controls.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	controls.offset_left=-280
	controls.offset_right=-20
	controls.offset_top=18
	ui.add_child(controls)
	action_button=_button(controls,"Aktion / E",_do_action)
	style_action(action_button)
	style_action(_button(controls,"Menü",_open_menu))
	menu=preload("res://scripts/title_menu.gd").new()
	ui.add_child(menu)
	menu.setup(self,controls)
	_select(0)

func _select(step:int) -> void:
	if life and (life.held>=0 or life.basket_busy()) and step!=0:
		task_label.text="Vor dem Wechsel zuerst ablegen."
		return
	selected=posmod(selected+step,profiles.size())
	menu.choice()
	menu_label.text=str(profiles[selected].name)
	task_label.text=str(profiles[selected].task)
	if avatar:
		avatar.queue_free()
	avatar=Avatar.new()
	avatar.setup(profiles[selected])
	player.add_child(avatar)
	for i in npcs.size():
		npcs[i].node.visible=(i!=selected)

func _start_play() -> void:
	if quitting:return
	started=true
	if life.summer.current()[1]=="bring" and life.held<0: life.notify("Hol den abgelegten Gegenstand beim Zielmarker.")
	playing=true
	life.summer.refresh()
	if avatar.grip:life.course.resume()
	else:life.course.resume.call_deferred()
	var stored:bool=life.save_progress()
	if OS.has_feature("android") and OS.is_debug_build():
		print("NEIGHBORS continue save ",stored)
	menu.hide()

func _open_menu() -> void:
	if Saves.tour!="":
		Saves.change_tour(get_tree(),"")
		return
	if life:
		life.greetings.clear(life)
		if life.watering():detail.gardens.pour.stop(detail.gardens)
		life.course.park()
		if life.orchard:life.orchard.pause()
		if life.care:life.care.release()
		if life.leaves:life.leaves.release()
		if life.ice:life.ice.pause()
		if life.washing():life.wash.release()
		if life.linen:life.linen.cancel()
		life.crate_approach.cancel()
		life.close_dialog()
		menu.save_failed=not life.save_progress()
		if life.football.active: life.football.abandon()
		life.activity.cancel()
	playing=false
	sound.stop_world()
	move_touch=Vector2.ZERO
	move_id=-1
	look_id=-1
	menu.show()
	if OS.has_feature("android") and OS.is_debug_build():print("NEIGHBORS pause open")

func _do_action() -> void:
	if not playing:
		return
	if life and life.football.drive:
		var meter=life.football.drive
		if meter.source!=meter.Source.NONE:
			meter.release(meter.Source.BUTTON)
			return
	if life: life.interact()
