extends Control
# Separate, draggable camera for the selected rig. Drop its instance while playing.
const Library=preload("res://scripts/characters.gd")
var stage:=SubViewport.new()
var camera:=Camera3D.new()
var actor:Node3D
var role:=""
var skill:=Label.new()
var world:Node
var auto_rotate:=true
var arc:=0.
var close_view:=true
var zoom:Button
var plinth:=Node3D.new()
var shade := preload("res://scripts/ground_shade.gd").new()
var preview_rig: Skeleton3D

func _refresh_skill():
	if not actor or not world or not world.life:return
	var experience:Dictionary=world.life.summer.state.experience.get(str(world.selected),{})
	var lines:=PackedStringArray()
	var specialty:=str(actor.get_meta("profile").get("skills","")).strip_edges()
	if not specialty.is_empty():lines.append(specialty)
	for key in experience:
		var label:String=world.life.activity.names.get(key,key)
		lines.append("%s · %d" % [label,int(experience[key])])
	skill.text="   ·   ".join(lines)
	skill.visible=not lines.is_empty()

func _ready():
	name="CastPreview"
	visibility_changed.connect(_update_preview)
	set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	# Leave the full-body silhouette clear of the top-right exit action.
	# The left edge still leaves an eight-pixel gap to the selector buttons.
	offset_left=-722
	offset_right=-72
	offset_top=-360
	offset_bottom=360
	var surface:=SubViewportContainer.new()
	surface.stretch=true
	add_child(surface)
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	surface.gui_input.connect(_drag)
	stage.transparent_bg=true
	stage.own_world_3d=true
	stage.render_target_update_mode=SubViewport.UPDATE_WHEN_VISIBLE
	if not OS.has_feature("mobile") and not OS.has_feature("web"):stage.msaa_3d=Viewport.MSAA_2X
	surface.add_child(stage)
	stage.add_child(camera)
	for light_data in [[-27.,-35.,1.24,"fff2da"],[-31.,141.,1.55,"ffd18d"],[-9.,48.,.50,"cce6ff"]]:
		var light:=DirectionalLight3D.new()
		stage.add_child(light)
		light.rotation_degrees=Vector3(light_data[0],light_data[1],0.)
		light.light_energy=light_data[2]
		light.light_color=Color(light_data[3])
	stage.add_child(plinth)
	plinth.add_child(shade)
	shade.prepare(5)
	for band in 2:
		var disc:=CylinderMesh.new()
		disc.top_radius=.52
		disc.bottom_radius=.52
		disc.height=.012 if band else .065
		var m:=MeshInstance3D.new()
		m.mesh=disc
		m.position.y=-.065 if band else -.03
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color("f3bb54") if band else Color("174142")
		m.material_override=mat
		plinth.add_child(m)
	skill.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	skill.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	skill.add_theme_constant_override("outline_size",6)
	skill.add_theme_font_size_override("font_size",17)
	skill.add_theme_stylebox_override("normal",world.hud_panel(Color("0a2829dd")))
	skill.position=Vector2(40,546)
	skill.size=Vector2(570,0)
	skill.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(skill)
	var actions:=HBoxContainer.new()
	add_child(actions)
	actions.position=Vector2(0,636)
	actions.size=Vector2(650,54)
	actions.add_theme_constant_override("separation",12)
	actions.alignment=BoxContainer.ALIGNMENT_CENTER
	zoom=world._button(actions,"Ganzkörper",_zoom)
	_style(zoom)
	if OS.has_feature("editor"):
		var studio=world._button(actions,"Charakterwerkstatt",func(): get_tree().change_scene_to_file("res://studio/editor.tscn"))
		_style(studio)

func _style(button:Button):
	world.style_action(button)
	button.add_theme_font_size_override("font_size",17)
	button.add_theme_color_override("font_color",Color("fff9ed"))
	button.custom_minimum_size.x=152

func _zoom():
	close_view=not close_view
	_frame_actor()

func _frame_actor():
	if not actor:return
	var rig := preview_rig
	var bone:=rig.find_bone("head")
	var neck:=1.6
	if bone>=0:neck=rig.to_global(rig.get_bone_global_rest(bone).origin).y
	plinth.visible=not close_view
	zoom.text="Ganzkörper" if close_view else "Porträt"
	camera.fov=27.
	# Tilt the portrait up to allow for hair, caps and the exit action.
	var centre:=neck-.135 if close_view else (neck+.2)*.48
	var distance:=2.17 if close_view else (neck+.28)*2.91
	camera.position=Vector3(0,neck+.06 if close_view else 1.15,distance)
	camera.look_at(Vector3(0,centre,0))
	# Keep the front edge of the plinth above the skills caption.
	skill.position.y = 546 if close_view else 566
	if not close_view:
		camera.position -= camera.basis.y * distance * .054
	_update_contacts()

func _update_contacts() -> void:
	shade.used = 0
	if plinth.visible and actor:
		# Same soft contact material as the pitch. Keep the footprint on the disc.
		shade.place(Vector3(0, .004, 0), Basis.IDENTITY.scaled(Vector3(.96, 1., .89)), .36)
		for foot_name in [&"foot.L", &"foot.R"]:
			var bone := preview_rig.find_bone(foot_name)
			if bone < 0: continue
			var pose := preview_rig.get_bone_global_pose(bone)
			var shoe := preview_rig.global_basis * pose.basis * preview_rig.get_bone_global_rest(bone).basis.inverse()
			var forward := shoe.z
			var orientation := Basis(Vector3.UP, atan2(forward.x, forward.z))
			var ankle := preview_rig.to_global(pose.origin)
			# The heel can lift independently of the toes in a relaxed pose.
			for offset in [-.018, .114]:
				var point := ankle + shoe * Vector3(0, -.094, offset)
				var strength := 1. - smoothstep(.02, .14, point.y)
				point.y = 0.
				var extent := minf(.145, .52 - point.length())
				if strength <= 0. or extent <= .01: continue
				var size := Vector3(extent * 1.55, 1., extent * 2.)
				shade.place(point + Vector3.UP * .005, orientation.scaled_local(size), .79 * strength)
	shade.multimesh.visible_instance_count = shade.used

func _update_preview():
	if is_visible_in_tree():
		select(role)
	elif actor:
		actor.free()
		actor=null
		preview_rig = null
		_update_contacts()

func select(id:String):
	if role==id and actor:
		_refresh_skill()
		return
	role=id
	if actor:
		actor.free()
		actor=null
		preview_rig = null
		_update_contacts()
	if role.is_empty() or not world.menu.is_visible_in_tree():return
	# Use the controlled mesh in the portrait, including its face and lids.
	actor=Library.load_id(id,Library.quality==0)
	skill.text=""
	skill.hide()
	zoom.visible=actor!=null
	visible=actor!=null or OS.has_feature("editor")
	if actor:
		auto_rotate=true
		arc=0.
		actor.rotation.y=-.26
		stage.add_child(actor)
		preview_rig = actor.find_children("*","Skeleton3D",true,false)[0]
		var player: AnimationPlayer = actor.get_meta(&"motion_player")
		Library.animate(actor, "Portrait" if player.has_animation("Portrait") else "Idle")
		_frame_actor()
		_refresh_skill()

func _drag(event:InputEvent):
	if actor and (event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT)):
		auto_rotate=false
		actor.rotate_y(.012*event.relative.x)

func _process(delta:float):
	if actor and auto_rotate and is_visible_in_tree():
		arc+=delta*.6
		actor.rotation.y=-.26+.26*sin(arc)
	if actor and plinth.visible and is_visible_in_tree():
		_update_contacts()
