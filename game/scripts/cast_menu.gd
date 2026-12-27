extends VBoxContainer
# An optional extension of the existing menu. Selection still belongs to the world.
const Library = preload("res://scripts/characters.gd")
var stage := SubViewport.new()
var actor: Node3D
var role := ""
var skill := Label.new()
var world:Node
var auto_rotate:=true

func _refresh_skill() -> void:
	if not actor or not world or not world.life:return
	var experience:Dictionary=world.life.summer.state.experience.get(str(world.selected),{})
	var lines:=PackedStringArray()
	var specialty:=str(actor.get_meta("profile").get("skills","")).strip_edges()
	if not specialty.is_empty():lines.append(specialty)
	for key in experience:
		var label:String=world.life.activity.names.get(key,key)
		lines.append("%s · %d" % [label,int(experience[key])])
	skill.text="\n".join(lines)
	actor.get_meta("motion_player").active=is_visible_in_tree()


func _ready() -> void:
	name="CastPreview"
	visibility_changed.connect(_refresh_skill)
	set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	offset_left=-342
	offset_right=-24
	offset_top=-258
	offset_bottom=258
	var surface:=SubViewportContainer.new()
	surface.stretch=true
	surface.size_flags_vertical=Control.SIZE_EXPAND_FILL
	add_child(surface)
	surface.gui_input.connect(_drag)
	stage.transparent_bg=true
	stage.own_world_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	surface.add_child(stage)
	var camera:=Camera3D.new()
	stage.add_child(camera)
	camera.position=Vector3(0,1,3.3)
	camera.look_at(Vector3(0,.91,0))
	camera.fov=38
	for angle in [-32,125]:
		var light:=DirectionalLight3D.new()
		stage.add_child(light)
		light.rotation_degrees=Vector3(-30,angle,0)
		light.light_energy=1.05 if angle<0 else .65
	skill.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	skill.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	add_child(skill)
	if OS.has_feature("editor"):
		var studio:=Button.new()
		studio.text="Charakterwerkstatt"
		studio.custom_minimum_size.y=48
		studio.pressed.connect(func():get_tree().change_scene_to_file("res://studio/editor.tscn"))
		add_child(studio)

func select(id: String) -> void:
	if role==id:return
	role=id
	if actor:actor.free()
	actor=Library.load_id(id,true)
	skill.text=""
	if actor:
		auto_rotate=true
		stage.add_child(actor)
		Library.animate(actor,"Idle")
		_refresh_skill()
	visible=actor!=null or OS.has_feature("editor")

func _drag(event:InputEvent) -> void:
	if actor and (event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT)):
		auto_rotate=false
		actor.rotate_y(.012*event.relative.x)

func _process(delta:float) -> void:
	if actor and auto_rotate and is_visible_in_tree(): actor.rotate_y(delta*.24)
