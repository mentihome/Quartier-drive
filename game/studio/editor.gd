extends Control

const Library = preload("res://scripts/characters.gd")
const GROUPS = {
	"Person":[["name","Name",""],["years","Alter",30,0,120,1],["height","Grösse in m",1.72,0.55,2.3,0.01],
		["base","Grundform",["masculine","feminine"]],["bulk","Körperfülle",0.36,0,1,0.01],
		["head","Kopfgrösse",1,0.9,1.85,0.01],["mobility","Bewegung",["walk","wheel","crawl"]],
		["notes","Annahmen",""],["auto","Bildwerte übernehmen",true]],
	"Kopf":[["face_width","Gesichtsbreite",1,0.88,1.14,0.01],["jaw","Kiefer",0.0,-0.7,0.7,0.01],
		["square","Kopfform",0,-0.7,0.7,0.01],["cheek","Wangen",0,-0.7,0.7,0.01],
		["malar","Jochbein",0,-0.7,0.7,0.01],["ear","Ohren",0,-0.55,0.55,0.01],
		["eye_spacing","Augenabstand",0,-0.005,0.005,0.0001],["aperture","Augenöffnung",0,-0.5,0.5,0.01],
		["brow","Brauen",0,-0.6,0.6,0.01],["mouth","Mundbreite",0,-0.6,0.6,0.01],
		["lip","Oberlippe",0,-0.6,0.6,0.01],["lower","Unterlippe",0,-0.6,0.6,0.01],
		["corner","Mundwinkel",0,-0.6,0.6,0.01],["hairline","Haaransatz",0,-0.012,0.012,0.001],
		["nose","Nasenbreite",0.12,-0.3,0.65,0.01],["projection","Nasenprofil",0,-0.01,0.015,0.001],
		["smile","Mimik",0.65,0.1,1.2,0.01],["style","Frisur",["short","fine","long","curls","coils","bun","bald"]],
		["length","Haarlänge",0.31,0.15,0.48,0.01],["beard","Bart",["none","stubble","full"]],
		["skin","Haut",Color("c68966")],["haircol","Haare",Color("492e22")],["iris","Augen",Color("584133")]],
	"Stil":[["outfit","Oberteil",["tee","tank","long","dress"]],["pattern","Stoff",["plain","print","check","vest"]],
		["hem","Hosensaum",0.55,0.12,0.73,0.01],["topcol","Oberteil",Color("466382")],["jean","Hose",Color("485677")],
		["shoes","Schuhe",Color("504537")],["accessory","Accessoire",["none","glasses","cap","beanie","helmet"]]],
	"Alltag":[["personality","Persönlichkeit","gesellig"],["skills","Fähigkeiten",""],["favorites","Hobbys",""],
		["activity","Aktivität",["auto","Dance","Football","Craft","Garden","Grill","Gesture","Smile"]],
		["home","Haus",""],["relations","Beziehungen",""],["mood","Stimmung","ruhig"],
		["reaction","Reaktion",["Smile","Gesture","Concern","Dance"]],
		["schedule","Tagesablauf","0 Home, 7 Walk, 9 Hobby, 12 Home, 14 Social, 17 Hobby, 20 Home"]],
	"Dialog":[["dialog","Begrüssung","Hoi! Hast du kurz Zeit?"],["accept","Zusage","Gern!"],["decline","Absage","Später."],
		["mission","Auftrag","Tanze mit mir."],["goal","Ziel",["Dance","Football","Craft","Garden","Gesture","Jump","Lift","Deliver","Grill"]]]
}
const VIEWS = {"front":"Gesicht", "side":"Profil", "body":"Ganzkörper"}
var folder := ""
var id := ""
var fields := {}
var thumbs := {}
var binding := OptionButton.new()
var library := OptionButton.new()
var clip := OptionButton.new()
var message := Label.new()
var stage := SubViewport.new()
var camera := Camera3D.new()
var actor: Node3D
var blender := LineEdit.new()
var worker := Thread.new()
var building := false
var panel := VBoxContainer.new()
var zoom := false

func _button(parent: Node,text: String,callback: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(callback)
	b.custom_minimum_size.y = 38
	b.size_flags_horizontal = SIZE_EXPAND_FILL
	parent.add_child(b)
	return b

func _heading(parent: Node, text: String, size := 16) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size",size)
	label.modulate = Color("e7bd80")
	parent.add_child(label)

func _row(parent: Node) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",10)
	parent.add_child(row)
	return row

func _ready() -> void:
	folder = ProjectSettings.globalize_path("user://atelier")
	for sub in ["references","profiles","runtime","source"]:
		DirAccess.make_dir_recursive_absolute(folder.path_join(sub))
	var bg := ColorRect.new()
	bg.color = Color("17242b")
	add_child(bg)
	bg.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	var padding := MarginContainer.new()
	add_child(padding)
	padding.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	for side in ["left","right","top","bottom"]:
		padding.add_theme_constant_override("margin_"+side,20)
	var body := _row(padding)
	body.add_child(panel)
	panel.custom_minimum_size.x = 514
	panel.add_theme_constant_override("separation",10)
	_heading(panel,"NEIGHBORS    /    CHARAKTERWERKSTATT",20)
	var line := _row(panel)
	library.custom_minimum_size.x = 248
	library.item_selected.connect(_open)
	line.add_child(library)
	_button(line,"+ Neu",_new)
	_button(line,"Speichern",_save)
	binding.add_item("Ohne Spielrolle")
	for role in Library.IDS:binding.add_item(role)
	panel.add_child(binding)
	var tabs := TabContainer.new()
	tabs.size_flags_vertical = SIZE_EXPAND_FILL
	panel.add_child(tabs)
	for key in GROUPS:
		var scroll := ScrollContainer.new()
		scroll.name = key
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		tabs.add_child(scroll)
		var rows := VBoxContainer.new()
		rows.size_flags_horizontal = SIZE_EXPAND_FILL
		scroll.add_child(rows)
		for spec in GROUPS[key]:
			_field(rows,spec)
	line = _row(panel)
	for view in VIEWS:
		var b := _button(line,VIEWS[view]+" +",_pick.bind(view))
		b.add_theme_constant_override("icon_max_width",36)
		thumbs[view]=b
	line = _row(panel)
	blender.text = OS.get_environment("BLENDER") if OS.has_environment("BLENDER") else "blender"
	blender.placeholder_text = "Pfad zu Blender"
	blender.size_flags_horizontal = SIZE_EXPAND_FILL
	line.add_child(blender)
	_button(line,"Blender → Godot",_export)
	message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	message.custom_minimum_size = Vector2(470,50)
	panel.add_child(message)
	var display := VBoxContainer.new()
	display.size_flags_horizontal = SIZE_EXPAND_FILL
	body.add_child(display)
	var surface := SubViewportContainer.new()
	surface.stretch = true
	surface.size_flags_vertical = SIZE_EXPAND_FILL
	display.add_child(surface)
	stage.own_world_3d = true
	stage.transparent_bg = true
	surface.add_child(stage)
	stage.add_child(camera)
	camera.fov = 39
	for angle in [-35,115,38]:
		var sun := DirectionalLight3D.new()
		sun.rotation_degrees = Vector3(-26,angle,0)
		sun.light_energy = 1.25 if angle==-35 else 0.67
		stage.add_child(sun)
	surface.gui_input.connect(_drag)
	line = _row(display)
	clip.custom_minimum_size.x = 155
	clip.item_selected.connect(_animate)
	line.add_child(clip)
	_button(line,"Drehen ↻",func():
		if actor: actor.rotate_y(PI/4))
	_button(line,"Gesicht",func():
		zoom = not zoom
		_frame())
	_button(line,"Hauptmenü",func():
		if not building:get_tree().change_scene_to_file("res://world/main.tscn"))
	_list()
	if library.item_count:_open(0)
	else:_new()

func _field(parent: Node, spec: Array) -> void:
	var row := _row(parent)
	var label := Label.new()
	label.text = spec[1]
	label.custom_minimum_size.x = 188
	row.add_child(label)
	var field: Control
	match typeof(spec[2]):
		TYPE_ARRAY:
			field = OptionButton.new()
			for item in spec[2]:field.add_item(item)
		TYPE_BOOL: field = CheckBox.new()
		TYPE_COLOR:
			field = ColorPickerButton.new()
			field.edit_alpha = false
		TYPE_STRING: field = LineEdit.new()
		_:
			field = SpinBox.new()
			field.min_value=spec[3]
			field.max_value=spec[4]
			field.step=spec[5]
	field.size_flags_horizontal = SIZE_EXPAND_FILL
	field.custom_minimum_size.y = 32
	row.add_child(field)
	fields[spec[0]] = field

func _list() -> void:
	library.clear()
	var files := DirAccess.get_files_at(folder+"/profiles")
	files.sort()
	for file in files:
		if file.ends_with(".json") and file.get_basename().is_valid_int():
			var data = JSON.parse_string(FileAccess.get_file_as_string(folder+"/profiles/"+file))
			if data is Dictionary:
				library.add_item(file.get_basename()+"    "+str(data.get("name","")))
				library.set_item_metadata(library.item_count-1,file.get_basename())

func _open(index: int) -> void:
	if building:return
	id = library.get_item_metadata(index)
	library.select(index)
	_select_role()
	_fill(JSON.parse_string(FileAccess.get_file_as_string(folder+"/profiles/"+id+".json")))
	_preview()

func _new() -> void:
	if building:return
	var number := 1
	while FileAccess.file_exists(folder+"/profiles/%02d.json"%number) or FileAccess.file_exists(folder+"/runtime/%02d.glb"%number) or DirAccess.dir_exists_absolute(folder+"/references/%02d"%number):
		number+=1
	id="%02d"%number
	library.select(-1)
	binding.select(0)
	_fill({})
	_preview()

func _fill(data: Dictionary) -> void:
	for group in GROUPS.values():
		for spec in group:
			var field = fields[spec[0]]
			var value = data.get(spec[0],spec[2])
			if field is OptionButton:field.select(maxi(0,spec[2].find(value)))
			elif field is CheckBox:field.button_pressed=value
			elif field is LineEdit:field.text=value
			elif field is ColorPickerButton:field.color=Color(value)
			else:field.value=value
	for view in VIEWS:
		thumbs[view].icon=null
		var path := _image_path(view)
		if FileAccess.file_exists(path):thumbs[view].icon=ImageTexture.create_from_image(Image.load_from_file(path))

func _select_role() -> void:
	var key=Library.bindings().find_key(id)
	binding.select(Library.IDS.find(key)+1 if key is String else 0)

func _save() -> bool:
	if building:return false
	var data := {}
	for key in fields:
		var field = fields[key]
		if field is OptionButton:data[key]=field.text
		elif field is CheckBox:data[key]=field.button_pressed
		elif field is LineEdit:data[key]=field.text.strip_edges()
		elif field is ColorPickerButton:data[key]=field.color.to_html(false)
		else:
			if field.get_line_edit().has_focus():field.apply()
			data[key]=field.value
	if data.name.is_empty():
		message.text="Bitte einen Namen eingeben."
		return false
	var links:=Library.bindings()
	var previous=links.find_key(id)
	if previous!=null:links.erase(previous)
	if binding.selected>0:
		var role:String=Library.IDS[binding.selected-1]
		var mode:String="crawl" if data.years<2 and data.mobility!="wheel" else data.mobility
		if not Library.valid_profile(role,{"playable":data.years>=18,"mobility":mode}):
			message.text="Alter oder Bewegungsprofil passt nicht zur Rolle."
			return false
		links[role]=id
	var out := FileAccess.open(folder+"/profiles/"+id+".json",FileAccess.WRITE)
	if not out:
		message.text="Profil nicht schreibbar."
		return false
	out.store_string(JSON.stringify(data,"  "))
	out.close()
	var roles:=FileAccess.open(Library.BINDINGS,FileAccess.WRITE)
	if not roles:
		message.text="Spielrollen nicht schreibbar."
		return false
	roles.store_string(JSON.stringify(links,"  "))
	roles.close()
	_list()
	for i in library.item_count:
		if library.get_item_metadata(i)==id:library.select(i)
	message.text="Profil gespeichert. Änderungen mit Blender → Godot übernehmen."
	return true

func _image_path(view: String) -> String:
	return folder+"/references/"+id+"/"+view+".png"

func _pick(view: String) -> void:
	if building:return
	var dialog := FileDialog.new()
	dialog.access=FileDialog.ACCESS_FILESYSTEM
	dialog.file_mode=FileDialog.FILE_MODE_OPEN_FILE
	dialog.filters=PackedStringArray(["*.jpg,*.png,*.jpeg,*.webp ; Bilder"])
	dialog.file_selected.connect(_import.bind(view))
	dialog.visibility_changed.connect(func():
		if not dialog.visible:dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered_ratio(0.76)

func _import(path: String,view: String) -> void:
	var img := Image.load_from_file(path)
	if not img or img.is_empty():
		message.text="Bild unlesbar"
		return
	while maxi(img.get_width(),img.get_height())>4096 and mini(img.get_width(),img.get_height())>=2:
		img.shrink_x2()
	DirAccess.make_dir_recursive_absolute(_image_path(view).get_base_dir())
	if img.save_png(_image_path(view))!=OK:
		message.text="Bild konnte nicht gespeichert werden."
		return
	thumbs[view].icon=ImageTexture.create_from_image(img)
	message.text="Lokal importiert. Für automatische Schätzungen „Bildwerte übernehmen“ aktivieren."

func _export() -> void:
	if not _save():return
	var tool := ProjectSettings.globalize_path("res://").path_join("../tools/characters/build.py").simplify_path()
	if not FileAccess.file_exists(folder+"/data/3dobjs/base.obj"):
		message.text="CC0-Basis fehlt in "+folder+"/data"
		return
	building=true
	panel.mouse_filter=Control.MOUSE_FILTER_STOP
	library.disabled=true
	message.text="Blender erstellt Rig, Aktionen und LOD …"
	worker.start(_launch.bind(blender.text,tool,folder,id))

func _launch(exe: String,tool: String,path: String,key: String) -> void:
	var output := []
	var code := OS.execute(exe,["--factory-startup","-b","-t","2","--python-exit-code","1","-P",tool,"--",path,key],output,true)
	_finished.call_deferred(code,str(output).right(360))

func _finished(code: int, report: String) -> void:
	worker.wait_to_finish()
	building=false
	library.disabled=false
	if code!=0:
		message.text="Blender-Fehler %d. Pfad und Daten prüfen."%code
		printerr(report)
		return
	_preview()
	var data = JSON.parse_string(FileAccess.get_file_as_string(folder+"/runtime/"+id+".json"))
	if data.auto:
		_fill(data)
		fields.auto.button_pressed=false
	message.text="GLB + LOD erstellt. Ergänzt: "+str(data.missing)+" · Mit Speichern die Profilwerte übernehmen."

func _exit_tree() -> void:
	if worker.is_started():worker.wait_to_finish()

func _preview() -> void:
	if actor:actor.free()
	clip.clear()
	var path := folder+"/runtime/"+id+".glb"
	if not FileAccess.file_exists(path):
		message.text="Neues Profil "+id+" · Bilder importieren und exportieren."
		return
	actor=Library.load_model(path)
	if not actor:
		message.text="GLB nicht lesbar"
		return
	stage.add_child(actor)
	_frame()
	var player: AnimationPlayer=actor.get_meta("motion_player")
	for key in player.get_animation_list():
		clip.add_item(key)
		if key=="Idle":clip.select(clip.item_count-1)
	Library.animate(actor,"Idle")
	message.text="3D-Vorschau mit der Maus drehen. Änderungen erfordern einen neuen Export."

func _frame() -> void:
	if not actor:return
	var rig: Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
	var y: float=fields.height.value
	if fields.mobility.text=="wheel":y*=0.75
	if fields.mobility.text=="crawl":y*=0.56
	camera.position=Vector3(0,y*0.5,y*1.76+0.18)
	if zoom:
		camera.position=Vector3(0,rig.to_global(rig.get_bone_global_pose(rig.find_bone("head")).origin).y+0.03,0.83)
	camera.rotation=Vector3.ZERO

func _animate(index: int) -> void:
	if actor:Library.animate(actor,clip.get_item_text(index),0.18)

func _drag(event: InputEvent) -> void:
	if actor and (event is InputEventScreenDrag or (event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT)):
		actor.rotate_y(event.relative.x*0.012)
