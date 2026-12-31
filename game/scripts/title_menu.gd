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
var build:Label
var enter:Button
const Saves=preload("res://scripts/save_service.gd")
const Panels=preload("res://scripts/menu_panels.gd")
const PREFS:="user://summer_options.cfg"
var screen:=Control.new()
var panel
var progress:Label
var volumes:=[100,100,100,100]
var profile:=-1
var resume:=false
var save_failed:=false
var leave:Button
var pointer_exit:=false
var gameplay_lod:=1.
var label_layers:Dictionary={}
var shortcuts:Control

static func identify(stamp:String)->String:
	var version:=str(ProjectSettings.get_setting("application/config/version"))
	var key:=stamp.trim_suffix("\n").trim_prefix("NEIGHBORS@")
	if not stamp.begins_with("NEIGHBORS@") or key.length()!=40:
		return "Version "+version+"  ·  lokal"
	for digit in key:
		if not digit in "0123456789abcdef":
			return "Version "+version+"  ·  lokal"
	return "Version "+version+"  ·  "+key.left(8)

func setup(owner_world:Node3D,buttons:Control):
	world=owner_world
	shortcuts=buttons
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	world.add_child(vista)
	vista.fov=52
	gameplay_lod=get_viewport().mesh_lod_threshold
	_load_options()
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
	add_child(screen)
	screen.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	screen.position=Vector2(76,-332)
	screen.size=Vector2(530,664)
	screen.offset_top=-332
	screen.offset_bottom=332
	_text(screen,"BÄRAU    /    DER SOMMER, DER ALLES VERÄNDERT",17,16,SOFT)
	_text(screen,"NEIGHBORS",32,78,LIGHT,true)
	_text(screen,"U N I T E D   B Y   T H E   F E N C E",133,19,GOLD,true)
	var line:=ColorRect.new()
	screen.add_child(line)
	line.color=Color("78a29482")
	line.position=Vector2(0,188)
	line.size=Vector2(474,1)
	screen.add_child(selector)
	selector.position=Vector2(0,210)
	selector.add_theme_font_size_override("font_size",17)
	selector.add_theme_color_override("font_color",GOLD)
	var path:="res://world/BUILD.txt"
	var stamp:=FileAccess.get_file_as_string(path) if FileAccess.file_exists(path) else ""
	build=_text(screen,identify(stamp),210,16,SOFT)
	build.add_theme_constant_override("outline_size",3)
	build.add_theme_color_override("font_outline_color",Color("#102629"))
	build.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
	build.position.x=164
	build.size.x=310
	world.menu_label=_text(screen,"",237,39,LIGHT,true)
	world.task_label=_text(screen,"",294,21,SOFT)
	for label in [world.menu_label,world.task_label]:
		label.clip_text=true
		label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size.x=337 if label==world.menu_label else 474
	_action(screen,"‹",Vector2(349,245),Vector2(56,58),world._select.bind(-1),34)
	_action(screen,"›",Vector2(418,245),Vector2(56,58),world._select.bind(1),34)
	progress=_text(screen,"",343,17,LIGHT)
	progress.clip_text=true
	progress.size.x=474
	progress.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	enter=_action(screen,_entry_caption(false),Vector2(0,389),Vector2(474,66),world._start_play,25,true)
	for i in 4:
		var titles:=["Neues Spiel","Spielstände","Aufträge & Karte","Musikbibliothek"]
		_action(screen,titles[i],Vector2((i%2)*242,463+floori(i/2.)*55),Vector2(232,47),open.bind(["new","saves","guide","songs"][i]),18)
	if OS.has_feature("web"):enter.add_theme_font_override("font",preload("res://fonts/DejaVuSans.ttf"))
	_action(screen,"Proberunde spielen",Vector2(0,573),Vector2(181,47),_tour.bind("play"),16)
	_action(screen,"90 s ansehen",Vector2(189,573),Vector2(129,47),_tour.bind("auto"),16)
	_action(screen,"Einstellungen",Vector2(326,573),Vector2(148,47),open.bind("options"),16)
	leave=_action(self,"Spiel beenden",Vector2.ZERO,Vector2(252,58),open.bind("exit"),20)
	leave.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT,Control.PRESET_MODE_KEEP_SIZE,36)
	world.music_label=_text(screen,"",623,14,GOLD)
	if world.music.stream:world.music_label.text="Neighbors   /   Frescoflow    ·    Seasons of the Valley"
	var source:="© OpenStreetMap contributors  ·  © swisstopo" if world.map_data.has("sources") else "Fiktive Testkarte"
	_text(screen,source,644,14,SOFT)
	visibility_changed.connect(sync)

func _entry_caption(saved:bool) -> String:
	# The built-in Web typeface has no right arrow on a clean browser.
	return ("Weiterspielen" if saved else "Quartier betreten")+("" if OS.has_feature("web") else "    →")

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
	btn.clip_text=true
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
		if save_failed and not world.life.save_progress():return
		world.life.Saves.change_tour(get_tree(),mode,world.selected)

func _load_options():
	if Saves.benchmark or not FileAccess.file_exists(PREFS):return
	var config:=ConfigFile.new()
	if config.load(PREFS)!=OK:return
	for i in volumes.size():
		var value:Variant=config.get_value("volume",str(i),100)
		if value is int:set_volume(i,clampi(value,0,100))
	var captions:Variant=config.get_value("speech","captions",0)
	var voices:Variant=config.get_value("speech","enabled",true)
	if captions is int and captions>=0 and captions<=2:world.speech.mode=captions
	if voices is bool:world.speech.enabled=voices
	var compact:Variant=config.get_value("display","compact",true)
	if compact is bool:world.compact_hud=compact
	var quality:Variant=config.get_value("display","quality",-1)
	if quality is int and quality>=0 and quality<=2:
		profile=quality
		world.detail.weather.set_quality(profile)

func set_volume(index:int,percent:int):
	volumes[index]=percent
	world.sound.set_level(index,percent)

func save_options()->bool:
	if Saves.benchmark:return false
	var config:=ConfigFile.new()
	for i in volumes.size():config.set_value("volume",str(i),volumes[i])
	config.set_value("display","quality",profile)
	config.set_value("display","compact",world.compact_hud)
	config.set_value("speech","captions",world.speech.mode)
	config.set_value("speech","enabled",world.speech.enabled)
	return config.save(PREFS)==OK

# Characters bind after the first menu layout. Keep their draggable
# viewport below the exit button and any panel that is already open.
func attach_preview(preview:Control):
	add_child(preview)
	move_child(preview,leave.get_index())

func open(section:String):
	if panel or Saves.benchmark or world.quitting:return
	if save_failed and section in ["new","saves"]:
		if not world.life.save_progress():return
		save_failed=false
	panel=Panels.new()
	add_child(panel)
	panel.setup(self,section)
	# A click gives the button focus before opening the panel. Do not turn
	# the next Enter into another exit request after a pointer cancellation.
	if section=="exit" and pointer_exit and panel.previous==leave:panel.previous=null
	pointer_exit=false

func close_panel():
	if not panel:return
	world.life.activity.audio.stop()
	var focus=panel.previous
	remove_child(panel)
	panel.queue_free()
	panel=null
	if is_instance_valid(focus) and focus.is_visible_in_tree():focus.grab_focus()

func back():
	if panel:close_panel()
	elif resume and not enter.disabled:enter.pressed.emit()

func _input(event:InputEvent):
	if not is_visible_in_tree():return
	if not panel and (event is InputEventMouseButton or event is InputEventScreenTouch) and event.pressed:
		pointer_exit=leave.get_global_rect().has_point(event.position)
	if not event is InputEventKey or not event.pressed or event.echo:return
	pointer_exit=false
	if event.keycode==KEY_ESCAPE:
		back()
		get_viewport().set_input_as_handled()
	elif panel and event.keycode in [KEY_LEFT,KEY_RIGHT,KEY_ENTER] and not get_viewport().gui_get_focus_owner():
		panel.back.grab_focus()
		get_viewport().set_input_as_handled()

func choice():
	selector.text="FIGUR    %02d   /   %02d"%[world.selected+1,world.profiles.size()]

func sync():
	if not is_inside_tree() or not world:return
	var opened:=is_visible_in_tree()
	world.status.get_parent().visible=not opened
	shortcuts.visible=not opened
	world.action_label.visible=not opened
	# Preserve the distant hills while reducing mesh detail under the title.
	get_viewport().mesh_lod_threshold=maxf(4.,gameplay_lod) if opened else gameplay_lod
	if opened:
		if world.life:
			world.life.ui.hide()
			if not panel:leave.move_to_front()
			leave.text="Speichern & Beenden" if world.started else "Spiel beenden"
			var saved:=not Saves.restore().is_empty() or not Saves.legacy().is_empty()
			enter.text=_entry_caption(saved)
			enter.disabled=Saves.active_slot()<0
			progress.text=world.life.summer.prompt() if saved else "Dein Sommer beginnt mit einem Brief am Zaun."
			if enter.disabled:progress.text="Bitte wähle einen Spielstand aus."
			elif saved:progress.text="Tag %d    /    "%world.life.summer.state.day+progress.text
			if save_failed:progress.text="Speichern fehlgeschlagen. Bitte erneut versuchen."
		# Do not hide prompts permanently when returning from the menu.
		for label in world.find_children("*","Label3D",true,false):
			if not label_layers.has(label):label_layers[label]=label.layers
			label.layers=LABEL_LAYER
		vista.current=true
	else:
		resume=true
		close_panel()
		for label in label_layers:
			if is_instance_valid(label):label.layers=label_layers[label]
		label_layers.clear()
		world.camera.current=true

func _unhandled_key_input(event:InputEvent):
	if panel or not is_visible_in_tree() or not event.pressed or event.is_echo():return
	if event.keycode in [KEY_LEFT,KEY_RIGHT]:
		world._select(-1 if event.keycode==KEY_LEFT else 1)
	elif event.keycode==KEY_ENTER and not enter.disabled and not get_viewport().gui_get_focus_owner():
		enter.pressed.emit()
	else:return
	get_viewport().set_input_as_handled()
