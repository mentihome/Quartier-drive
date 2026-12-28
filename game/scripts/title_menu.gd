extends Control
# The title view uses the real neighbourhood and the same selection and save callbacks.
const GOLD:=Color("ffca6c")
const LIGHT:=Color("fffaef")
const SEA:=Color("0a2829")
const SOFT:=Color("c4d9d4")
const LABEL_LAYER:=1<<19
var world
var vista:=Camera3D.new()
var selector:=Label.new()
var enter:Button
var ambience:Button
var score:Button
var label_layers:Dictionary={}
var shortcuts:Control

func setup(owner_world:Node3D,buttons:Control):
	world=owner_world
	shortcuts=buttons
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.add_child(vista)
	vista.fov=52
	vista.cull_mask=world.camera.cull_mask & ~LABEL_LAYER
	vista.global_transform=world.detail.corridor.shot("C00",.055)
	if not preload("res://scripts/save_service.gd").benchmark and ResourceLoader.exists("res://world/private_menu.png"):
		var photo:=TextureRect.new()
		photo.texture=load("res://world/private_menu.png")
		photo.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
		add_child(photo)
		photo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var shade:=TextureRect.new()
	var gradient:=GradientTexture2D.new()
	gradient.gradient=Gradient.new()
	gradient.gradient.offsets=PackedFloat32Array([0.,.31,.61,1.])
	gradient.gradient.colors=PackedColorArray([Color("051d20ff"),Color("092b2bf5"),Color("0a333550"),Color("0d313119")])
	gradient.fill_from=Vector2(0.,.55)
	gradient.fill_to=Vector2(1.,.45)
	shade.texture=gradient
	shade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var screen:=Control.new()
	add_child(screen)
	screen.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	screen.position=Vector2(76,-332)
	screen.size=Vector2(530,664)
	screen.offset_top=-332
	screen.offset_bottom=332
	_text(screen,"BÄRAU    /    DER SOMMER, DER ALLES VERÄNDERT",34,16,SOFT)
	_text(screen,"NEIGHBORS",53,78,LIGHT,true)
	_text(screen,"U N I T E D   B Y   T H E   F E N C E",159,19,GOLD,true)
	var line:=ColorRect.new()
	screen.add_child(line)
	line.color=Color("78a29482")
	line.position=Vector2(0,227)
	line.size=Vector2(474,1)
	screen.add_child(selector)
	selector.position=Vector2(0,263)
	selector.add_theme_font_size_override("font_size",17)
	selector.add_theme_color_override("font_color",GOLD)
	world.menu_label=_text(screen,"",293,39,LIGHT,true)
	world.task_label=_text(screen,"",351,21,SOFT)
	for label in [world.menu_label,world.task_label]:
		label.clip_text=true
		label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size.x=337 if label==world.menu_label else 474
	_action(screen,"‹",Vector2(349,299),Vector2(56,58),world._select.bind(-1),34)
	_action(screen,"›",Vector2(418,299),Vector2(56,58),world._select.bind(1),34)
	enter=_action(screen,"Quartier betreten    →",Vector2(0,414),Vector2(474,68),world._start_play,25,true)
	_action(screen,"Proberunde spielen",Vector2(0,492),Vector2(225,49),_tour.bind("play"),17)
	_action(screen,"90 s ansehen",Vector2(239,492),Vector2(235,49),_tour.bind("auto"),17)
	ambience=_action(screen,"",Vector2(0,550),Vector2(225,50),_ambient,17)
	score=_action(screen,"",Vector2(239,550),Vector2(235,50),_music,17)
	world.music_label=_text(screen,"",604,15,SOFT)
	_sound_caption()
	var source:="© OpenStreetMap contributors  ·  © swisstopo" if world.map_data.has("sources") else "Fiktive Testkarte"
	_text(screen,source,632,14,SOFT)
	visibility_changed.connect(sync)

func _text(parent:Control,words:String,y:float,pt:int,ink:Color,bold:=false) -> Label:
	var label:=Label.new()
	label.text=words
	label.position=Vector2(0,y)
	label.add_theme_font_size_override("font_size",pt)
	if bold:
		var font:=FontVariation.new()
		font.base_font=ThemeDB.fallback_font
		font.variation_embolden=.65
		label.add_theme_font_override("font",font)
	label.add_theme_color_override("font_color",ink)
	parent.add_child(label)
	return label

func _action(parent:Control,words:String,at:Vector2,extent:Vector2,fn:Callable,pt:int,gold:=false) -> Button:
	var btn:Button=world._button(parent,words,fn)
	btn.custom_minimum_size=extent
	btn.size=extent
	btn.position=at
	btn.add_theme_font_size_override("font_size",pt)
	for state in ["normal","hover","pressed","disabled","focus"]:
		var panel:=StyleBoxFlat.new()
		panel.set_corner_radius_all(10)
		panel.bg_color=GOLD if gold else Color("224648")
		if state=="hover":panel.bg_color=panel.bg_color.lightened(.12)
		if state=="pressed":panel.bg_color=panel.bg_color.darkened(.11)
		if state=="disabled":panel.bg_color=Color("19383a")
		if state=="focus":
			panel.draw_center=false
			panel.set_border_width_all(2)
			panel.border_color=LIGHT
		btn.add_theme_stylebox_override(state,panel)
	for state in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:
		btn.add_theme_color_override(state,SEA if gold else LIGHT)
	btn.add_theme_color_override("font_disabled_color",Color("a7bdb7"))
	return btn

func _tour(mode:String):
	if not world.playing:
		world.life.Saves.change_tour(get_tree(),mode,world.selected)

func _ambient():
	world.ambience.stream_paused=not world.ambience.stream_paused
	_sound_caption()

func _music():
	world.music.stream_paused=not world.music.stream_paused
	_sound_caption()

func _sound_caption():
	ambience.disabled=world.ambience.stream==null
	ambience.text="Umgebung  ·  "+("Aus" if ambience.disabled or world.ambience.stream_paused else "Ein")
	score.disabled=world.music.stream==null
	score.text="Musik  ·  "+("Nicht geladen" if score.disabled else ("Aus" if world.music.stream_paused else "Ein"))
	world.music_label.text="Frescoflow  ·  Neighbors" if not score.disabled else ""

func choice():
	selector.text="FIGUR    %02d   /   %02d"%[world.selected+1,world.profiles.size()]

func sync():
	if not is_inside_tree() or not world:return
	var opened:=is_visible_in_tree()
	world.status.get_parent().visible=not opened
	shortcuts.visible=not opened
	world.action_label.visible=not opened
	if opened:
		if world.life:
			world.life.ui.hide()
			enter.text="Weiterspielen    →" if world.life.Saves.restore().size()>0 else "Quartier betreten    →"
		# Do not hide prompts permanently when returning from the menu.
		for label in world.find_children("*","Label3D",true,false):
			if not label_layers.has(label):label_layers[label]=label.layers
			label.layers=LABEL_LAYER
		vista.current=true
	else:
		for label in label_layers:
			if is_instance_valid(label):label.layers=label_layers[label]
		label_layers.clear()
		world.camera.current=true

func _unhandled_key_input(event:InputEvent):
	if not is_visible_in_tree() or not event.pressed or event.is_echo():return
	if event.keycode in [KEY_LEFT,KEY_RIGHT]:
		world._select(-1 if event.keycode==KEY_LEFT else 1)
	elif event.keycode==KEY_ENTER and not get_viewport().gui_get_focus_owner():
		enter.pressed.emit()
	else:return
	get_viewport().set_input_as_handled()
