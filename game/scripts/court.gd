extends "res://scripts/main.gd"

const Yard = preload("res://scripts/courtyard.gd")
const Grip = preload("res://scripts/grip.gd")
var yard: Yard
var people: Array[Node3D] = []
var friend: Node3D
var grip: Grip
var skeleton: Skeleton3D
var prompt: Button
var eat: Button
var drink: Button
var mode := ""
var elapsed := 0.0
var carrying := false
var opened := false
var origin := Vector3.ZERO
var destination := Vector3.ZERO
var start_yaw := 0.0
var end_yaw := 0.0
var scale_factor := 1.0
var initial_parcel := Vector3.ZERO
var available := ""
var info := Label.new()
var activity := OptionButton.new()
var performance := ""
var duration := 0.0
var props := preload("res://scripts/activity.gd").new()


func _load_map() -> void:
	in_court = true
	add_child(props)
	var sun: DirectionalLight3D = find_children("*","DirectionalLight3D",false,false)[0]
	sun.light_energy = 0.57
	sun.directional_shadow_max_distance = 24
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	var sky: WorldEnvironment = find_children("*","WorldEnvironment",false,false)[0]
	sky.environment.ambient_light_energy = 0.53
	map_data = {"name":"Testhof", "spawn":[0,4.5]}
	camera_distance = 3.7
	pitch = -0.13
	yard = Yard.new()
	add_child(yard)

func _make_hud() -> void:
	super()
	status.custom_minimum_size.x=790
	status.add_theme_constant_override("outline_size",5)
	status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	status.add_theme_font_size_override("font_size",19)
	for child in status.get_parent().get_children():
		if child is Label and child.text=="Fiktive Testkarte":child.hide()
	status.get_parent().add_child(info)
	info.position=Vector2(24,92)
	info.add_theme_constant_override("outline_size",5)
	status.get_parent().add_child(activity)
	activity.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	activity.position+=Vector2(-230,90)
	activity.custom_minimum_size=Vector2(205,48)
	activity.visible=false
	for action in ["","Dance","Football","Craft","Garden","Gesture","Jump","Smile","Concern"]:
		activity.add_item(Characters.LABELS.get(action,"Aktivität"))
		activity.set_item_metadata(activity.item_count-1,action)
	activity.item_selected.connect(func(i:int):
		_perform(activity.get_item_metadata(i))
		activity.select(0))
	prompt = _action_button(0, _use)
	eat = _action_button(-225, _response.bind(true))
	drink = _action_button(225, _response.bind(false))
	eat.text = "F   Essen"
	drink.text = "G   Trinken"
	_controls()

func _action_button(x: int, callback: Callable) -> Button:
	var button := Button.new()
	status.get_parent().add_child(button)
	button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	button.position += Vector2(x-106, -82)
	button.custom_minimum_size = Vector2(212, 62)
	button.pressed.connect(callback)
	button.focus_mode = Control.FOCUS_NONE
	return button

func _choose(model: Node3D) -> void:
	super(model)
	if not model:
		return
	activity.visible=true
	skeleton = avatar.find_children("*","Skeleton3D",true,false)[0]
	grip = Grip.new()
	skeleton.add_child(grip)
	scale_factor = skeleton.global_basis.get_scale().y
	people = life.actors
	status.text = "TESTHOF   /   %d Figuren" % (1+people.size())

func _input(event: InputEvent) -> void:
	if selecting:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_E: _use()
			KEY_F: _response(true)
			KEY_G: _response(false)
	if event is InputEventScreenTouch and event.pressed and event.position.y > get_viewport().get_visible_rect().size.y-100 and absf(event.position.x-get_viewport().get_visible_rect().size.x/2)<335:
		return
	super(event)

func _controls() -> void:
	var seated := mode == "Sit"
	eat.visible = seated or mode=="Talk"
	drink.visible = eat.visible
	activity.disabled = not mode.is_empty() or carrying
	if mode=="Talk":
		var data: Dictionary=friend.get_meta("profile")
		info.text="Haus %s  ·  %s  ·  %s" % [data.get("home","–"),life.states[friend].mood,data.get("favorites","")]
		eat.text="F   "+str(data.get("accept","Gern!"))
		drink.text="G   "+str(data.get("decline","Später"))
	else:
		eat.text="F   Essen"
		drink.text="G   Trinken"
	prompt.visible = not available.is_empty()
	prompt.text = "E   " + available

func _find_action() -> String:
	if mode in ["Talk","Sit","Grill"]:
		return {"Talk":"Verabschieden","Sit":"Aufstehen","Grill":"Grill verlassen"}[mode]
	if mode != "" or not animated:
		return ""
	if carrying:
		return "Abstellen"
	var pos := player.position * Vector3(1,0,1)
	if mobility!="crawl" and pos.distance_to(yard.parcel.position * Vector3(1,0,1)) < 1.55:
		return "Greifen"
	if mobility!="crawl" and pos.distance_to(Vector3(0,0,-4)) < 1.75:
		return "Tür schliessen" if opened else "Tür öffnen"
	if pos.distance_to(yard.stool.position)<1.42 and mobility=="walk":
		return "Sitzen"
	if pos.distance_to(yard.kettle.position)<1.5 and avatar.get_meta("motion_player").has_animation("Grill"):
		return "Grillieren"
	var closest := 1.7
	friend = null
	for npc in people:
		var distance := pos.distance_to(npc.position)
		if distance < closest:
			closest = distance
			friend = npc
	return "Reden" if friend else ""

func _use() -> void:
	if selecting:
		return
	match _find_action():
		"Greifen": _begin("Lift")
		"Abstellen": _begin("Drop")
		"Tür öffnen","Tür schliessen": _begin("Door")
		"Sitzen": _begin("Sit")
		"Grillieren": _begin("Grill")
		"Reden": _begin("Talk")
		"Aufstehen","Verabschieden","Grill verlassen": _end()

func _begin(next: String) -> void:
	if not animated or (next in ["Eat","Drink"] and mode!="Sit"):
		return
	mode = next
	elapsed = 0
	origin = player.position
	destination = origin
	start_yaw = avatar.rotation.y
	end_yaw = start_yaw
	initial_parcel = yard.parcel.position
	match mode:
		"Lift":
			destination = yard.parcel.position + Vector3.BACK*(0.68 if initial_parcel.y>0.5 else 0.53)
			end_yaw = PI
		"Door":
			var side := 1.0 if origin.z>=-4 else -1.0
			destination = Vector3(0.33 if side>0 else 0.66,0,-4+side*0.51)
			end_yaw = PI if side>=0 else 0.0
		"Sit":
			destination = yard.stool.position
			end_yaw = 0
			yard.stool.scale.y = scale_factor
		"Grill":
			destination = yard.kettle.position + Vector3(-0.23,0,0.695)*scale_factor
			end_yaw = PI
			yard.kettle.hide()
		"Talk":
			end_yaw = atan2(friend.position.x-origin.x,friend.position.z-origin.z)
			friend.rotation.y = end_yaw+PI
			Characters.animate(friend,"Talk",0.22)
			status.text = life.talk(friend)
	destination.y = origin.y
	movement_locked = true
	move_touch = Vector2.ZERO
	action_clip = "Reach" if next in ["Door","Lift","Drop"] else next
	if next in ["Eat","Drink"]:
		action_clip = "Sit"
	available = _find_action()
	_controls()

func _end() -> void:
	if mode == "Talk":
		life.finish()
		Characters.animate(friend,"Idle",0.22)
		status.text = "TESTHOF   /   %d Figuren" % (1+people.size())
	if mode in ["Eat","Drink"]:
		yard.cup.hide()
		yard.snack.hide()
		mode = "Sit"
		action_clip = "Sit"
		grip.weight = 0
		return
	yard.kettle.show()
	if mode=="Sit":
		player.position.z += 0.47
	mode = ""
	action_clip = ""
	movement_locked = false
	grip.weight = 0
	grip.targets.clear()
	grip.squat = 0.0

func _hold() -> void:
	var offset := scale_factor * Vector3(0,1.09,0.39)
	if mobility!="walk":
		offset.y = scale_factor*(0.69 if mobility=="wheel" else 0.37)
	var rest := avatar.global_transform * offset
	var t := smoothstep(0.43,1.16,elapsed)
	var pos := rest
	if mode=="Lift":
		pos = initial_parcel.lerp(rest,t)
	if mode=="Drop":
		pos = rest.lerp(avatar.global_transform * Vector3(0,0.14,0.53),t)
	if mobility=="walk":
		grip.squat = (1.0-smoothstep(0.16,0.93,pos.y)) * smoothstep(0.0,0.39,elapsed)
		if mode == "Drop":
			grip.squat *= 1.0-smoothstep(1.26,1.68,elapsed)
	yard.parcel.position = pos
	yard.parcel.rotation.y = avatar.rotation.y
	var handle := avatar.global_basis.x*0.20
	grip.targets = {".L":pos+handle,".R":pos-handle}
	grip.weight = smoothstep(0,0.42,elapsed)
	if mode=="Drop":
		grip.weight = 1.0-smoothstep(1.16,1.30,elapsed)
	if elapsed>=1.69 and mode in ["Lift","Drop"]:
		carrying = mode=="Lift"
		if carrying:life.event("Lift")
		elif yard.parcel.position.distance_to(yard.kettle.position)<1.85:life.event("Deliver")
		_end()

func _act(delta: float) -> void:
	elapsed += delta
	if movement_locked:
		var t := smoothstep(0,0.36,elapsed)
		player.position = origin.lerp(destination,t)
		avatar.rotation.y = lerp_angle(start_yaw,end_yaw,t)
	if carrying or mode in ["Lift","Drop"]:
		_hold()
	elif mode=="Performance" and elapsed>=duration:
		life.event(performance)
		props.clear()
		_end()
	elif mode=="Grill" and elapsed>=3.5 and elapsed-delta<3.5:
		life.event("Grill")
	elif mode=="Door":
		var t := smoothstep(0.34,1.22,elapsed)
		yard.hinge.rotation.y = (1-t if opened else t)*1.65
		grip.targets = {".R":yard.hinge.to_global(Vector3(1.21,1.14,0.12))}
		var contact_time := 1.56-elapsed if opened else elapsed
		grip.weight = smoothstep(0,0.32,contact_time)*(1-smoothstep(0.36,0.51,contact_time))
		if elapsed>=1.56:
			opened = not opened
			_end()
	elif mode in ["Eat","Drink"]:
		var drinking := mode=="Drink"
		var item := yard.cup if drinking else yard.snack
		var duration := 3.0 if drinking else 2.66
		var t := 0.5-0.5*cos(TAU*elapsed/duration)
		item.show()
		var mouth := Vector3(0,1.154 if drinking else 1.17,0.21)
		item.position = avatar.global_transform * (Vector3(-0.24,0.73,0.33).lerp(mouth,t)*scale_factor)
		item.rotation.x = t*0.72
		grip.targets = {".R":item.position+Vector3(-0.04,0,0)}
		grip.weight = smoothstep(0,0.18,elapsed)*(1-smoothstep(duration-0.18,duration,elapsed))
		if elapsed>=duration:
			_end()
	available = _find_action()
	_controls()

func _physics_process(delta: float) -> void:
	if selecting:
		return
	if animated:
		var seconds := int(life.clock*60)
		info.text = "%02d:%02d   ·   %s" % [int(seconds/60.0),seconds%60,life.notification if life.flash>0 else life.mission.get("title","Freies Spiel")]
		info.text += "   ·   %s   %d FPS" % [Characters.LEVELS[Characters.quality], Engine.get_frames_per_second()]
		_act(delta)
	super(delta)


func _response(accept: bool) -> void:
	if mode=="Talk":
		life.answer(accept)
		_end()
	elif mode=="Sit":
		_begin("Eat" if accept else "Drink")

func _perform(clip: String) -> void:
	if not animated or carrying or mode!="" or not avatar.get_meta("motion_player").has_animation(clip):
		return
	_begin("Performance")
	performance=clip
	action_clip=clip
	duration=avatar.get_meta("motion_player").get_animation(clip).length
	props.play(avatar,clip)
