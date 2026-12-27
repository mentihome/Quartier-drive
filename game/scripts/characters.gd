extends CanvasLayer

const LEVELS := ["Niedrig","Mittel","Hoch","Ultra · PC"]
static var quality := 1 if OS.has_feature("mobile") else 2

static func playback(actor: Node3D, clip: String, speed: float, fallback: float) -> float:
	var cycle:=float(actor.get_meta("profile").get(clip.to_lower()+"_cycle",0))
	if cycle<=0:return fallback
	var player: AnimationPlayer=actor.get_meta("motion_player")
	return clampf(speed*player.current_animation_length/cycle,.22,2.0)

signal chosen(model: Node3D)
static func directory() -> String:
	# A portable editor-only review bundle keeps GLBs outside res://.
	if OS.has_feature("editor") and ProjectSettings.get_setting("review/local_bundle",false):
		return ProjectSettings.globalize_path("res://").path_join("../runtime/").simplify_path().trim_suffix("/") + "/"
	var local := ProjectSettings.globalize_path("user://atelier/runtime/")
	if OS.has_feature("editor") and DirAccess.dir_exists_absolute(local) and not DirAccess.get_files_at(local).is_empty():
		return local
	return "user://characters/"

static func roster() -> Array[String]:
	var files: Array[String] = []
	var folder := directory()
	if DirAccess.dir_exists_absolute(folder):
		for file in DirAccess.get_files_at(folder):
			if file.ends_with(".glb") and file.get_basename().is_valid_int():
				files.append(folder+file)
	files.sort()
	return files

static func profile(path: String) -> Dictionary:
	var key := path.get_basename().trim_suffix("_lod")
	if FileAccess.file_exists(key+".json"):
		var data = JSON.parse_string(FileAccess.get_file_as_string(key+".json"))
		if data is Dictionary:
			return data
	# Preserve the original model-only bundle.
	var slot := key.get_file()
	return {"name":"Figur "+slot, "mobility":{"03":"wheel","05":"crawl"}.get(slot,"walk"),"playable":true}

static func mobility(model: Node3D) -> String:
	return model.get_meta(&"profile").get("mobility","walk")


const LABELS := {"Idle":"Atmen", "Walk":"Gehen", "Run":"Rennen", "Sit":"Sitzen",
	"Gesture":"Gestikulieren", "Carry":"Tragen", "Grill":"Grillieren", "Talk":"Gespräch",
	"Reach":"Greifen", "Eat":"Essen", "Drink":"Trinken","Dance":"Tanzen","Craft":"Handwerk",
	"Football":"Fussball","Jump":"Springen","Smile":"Lächeln","Garden":"Garten",
	"Pickup":"Aufnehmen","PutDown":"Abstellen","Concern":"Sorge","OpenDoor":"Tür öffnen"}

var slots: Array[String] = []
var current := 0
var preview: Node3D
var stage: SubViewport
var title: Label
var clips: OptionButton
var confirm: Button
var turning := true

static func load_model(path: String) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK:
		return null
	# Retain constant channels to restore the rest pose after another clip.
	var model := doc.generate_scene(state, 24.0, true, false) as Node3D
	if not model:
		return null
	var rigs := model.find_children("*", "Skeleton3D", true, false)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty() or rigs.is_empty():
		model.free()
		return null
	if rigs[0].find_bone("Blink")>=0:
		var materials := {}
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			for surface in mesh.mesh.get_surface_count():
				var source=mesh.mesh.surface_get_material(surface)
				if not source is StandardMaterial3D or not source.normal_texture:continue
				if not materials.has(source):
					var fabric:=ShaderMaterial.new()
					fabric.shader=preload("res://scripts/textile.gdshader")
					fabric.set_shader_parameter("weave",source.albedo_texture)
					fabric.set_shader_parameter("twill",source.normal_texture)
					fabric.set_shader_parameter("detail",quality>0)
					materials[source]=fabric
				mesh.set_surface_override_material(surface,materials[source])
	var player: AnimationPlayer = players[0]
	for clip in ["Idle", "Walk", "Run"]:
		if not player.has_animation(clip):
			model.free()
			return null
	for clip in player.get_animation_list():
		player.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	if rigs[0].find_bone("WheelL") >= 0 or (player.has_animation("Grill") and rigs[0].find_bone("Tongs") >= 0):
		var push := preload("res://scripts/grip.gd").new()
		push.motion = player
		rigs[0].add_child(push)
	model.set_meta(&"motion_player", player)
	model.set_meta(&"slot", path.get_file().get_basename().trim_suffix("_lod"))
	model.set_meta(&"profile",profile(path))
	var gaze := preload("res://scripts/gaze.gd").new()
	rigs[0].add_child(gaze)
	model.set_meta(&"gaze",gaze)
	return model

static func animate(model: Node3D, clip: String, blend := 0.0) -> void:
	var player: AnimationPlayer = model.get_meta(&"motion_player")
	if player.has_animation(clip) and player.current_animation != clip:
		player.play(clip, blend)

func _button(parent: Container, caption: String, action: Callable) -> Button:
	var button := Button.new()
	button.text = caption
	button.custom_minimum_size = Vector2(80, 58)
	button.pressed.connect(action)
	parent.add_child(button)
	return button

func _ready() -> void:
	layer = 3
	for path in roster():
		if profile(path).get("playable",true):
			slots.append(path)
	if slots.is_empty():
		queue_free()
		return
	var background := ColorRect.new()
	background.color = Color("#18222b")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var surface := SubViewportContainer.new()
	background.add_child(surface)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.stretch = true
	surface.gui_input.connect(_drag)
	stage = SubViewport.new()
	stage.own_world_3d = true
	stage.transparent_bg = true
	surface.add_child(stage)
	var camera := Camera3D.new()
	stage.add_child(camera)
	camera.position = Vector3(0, 1.25, 3.65)
	camera.look_at(Vector3(0, 0.86, 0))
	camera.fov = 39
	for angle in [-35, 135]:
		var light := DirectionalLight3D.new()
		light.rotation_degrees = Vector3(-32, angle, 0)
		light.light_energy = 1.45 if angle < 0 else 0.8
		stage.add_child(light)
	title = Label.new()
	background.add_child(title)
	title.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	title.grow_horizontal = Control.GROW_DIRECTION_BOTH
	title.position.y = 22
	title.add_theme_font_size_override("font_size", 24)
	if OS.has_feature("editor"):
		var tools := HBoxContainer.new()
		background.add_child(tools)
		tools.position=Vector2(24,18)
		_button(tools,"  Werkstatt  ",func():get_tree().change_scene_to_file("res://studio/editor.tscn"))
	var bar := HBoxContainer.new()
	background.add_child(bar)
	bar.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	bar.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	bar.offset_bottom = -20
	_button(bar, "‹", _select.bind(-1)).disabled = slots.size() < 2
	clips = OptionButton.new()
	clips.custom_minimum_size.x = 165
	bar.add_child(clips)
	clips.item_selected.connect(func(i: int): animate(preview, clips.get_item_metadata(i), 0.18))
	_button(bar, "›", _select.bind(1)).disabled = slots.size() < 2
	var quality_box:=OptionButton.new()
	for label in LEVELS.slice(0,3 if OS.has_feature("mobile") else 4):
		quality_box.add_item(label)
	quality_box.select(quality)
	quality_box.item_selected.connect(_set_quality)
	bar.add_child(quality_box)
	confirm = _button(bar, "  Spielen  ", _accept)
	_button(bar, "  Überspringen  ", _finish.bind(null))
	_select(0)

func _select(step: int) -> void:
	current = wrapi(current + step, 0, slots.size())
	if preview:
		preview.free()
	clips.clear()
	preview = load_model(slots[current])
	confirm.disabled = preview == null
	if not preview:
		title.text = "Modell nicht lesbar"
		return
	stage.add_child(preview)
	title.text = "%s    /    Zum Drehen ziehen" % preview.get_meta(&"profile").get("name","Figur")
	var player: AnimationPlayer = preview.get_meta(&"motion_player")
	for clip in player.get_animation_list():
		if clip != "RESET":
			clips.add_item(LABELS.get(clip, clip))
			clips.set_item_metadata(clips.item_count - 1, clip)
			if clip == "Idle":
				clips.select(clips.item_count - 1)
	animate(preview, "Idle")
	turning = true

func _process(delta: float) -> void:
	if preview and turning:
		preview.rotate_y(delta * 0.35)

func _drag(event: InputEvent) -> void:
	if preview and (event is InputEventScreenDrag or (
			event is InputEventMouseMotion and event.button_mask & MOUSE_BUTTON_MASK_LEFT)):
		turning = false
		preview.rotate_y(event.relative.x * 0.012)

func _accept() -> void:
	animate(preview, "Idle")
	preview.rotation = Vector3.ZERO
	stage.remove_child(preview)
	_finish(preview)

func _finish(model: Node3D) -> void:
	set_process(false)
	chosen.emit(model)
	queue_free()

func _set_quality(index: int) -> void:
	quality=index
	if not preview:return
	for mesh in preview.find_children("*","MeshInstance3D",true,false):
		for surface in mesh.mesh.get_surface_count():
			var fabric=mesh.get_surface_override_material(surface)
			if fabric is ShaderMaterial and fabric.shader==preload("res://scripts/textile.gdshader"):
				fabric.set_shader_parameter("detail",quality>0)
