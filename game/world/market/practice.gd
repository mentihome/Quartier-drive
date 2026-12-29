extends CanvasLayer
## Optional, save-free manual tour. No inventory, timer, prices or payout.
const PICK_ORDER:=[2,3,8,9,14,15]
var free_choice:=true
var w
var m
var button:=Button.new()
var garden:=""
var count:=0
var phase:="pick"
var target:=""
var time:=0.
var start_pose:Transform3D
var moving:MultiMeshInstance3D
var sound:=AudioStreamPlayer3D.new()

func begin(world,tour:=true):
	w=world
	m=w.detail.market
	free_choice=tour
	if tour:m.dock_cart(true)
	process_priority=5
	layer=12
	add_child(button)
	button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	button.offset_left=-193
	button.offset_right=193
	button.offset_top=-139
	button.offset_bottom=-81
	button.focus_mode=Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size",20)
	button.add_theme_stylebox_override("normal",w.hud_panel(Color("#19483d")))
	button.add_theme_stylebox_override("disabled",w.hud_panel(Color("#243733ee")))
	button.add_theme_color_override("font_disabled_color",Color("#ffefc7"))
	button.pressed.connect(activate)
	sound.bus=&"Effekte"
	w.add_child(sound)
	sound.stream=rustle()

func rustle()->AudioStreamWAV:
	# Short contact noise with a damped wood resonance, generated offline per tour.
	var rng:=RandomNumberGenerator.new()
	rng.seed=331
	var bytes:=PackedByteArray()
	bytes.resize(7000)
	for i in 3500:
		var sample:=rng.randf_range(-.32,.32)*exp(-i*.002)+sin(i*.044)*.29*exp(-i*.0017)
		bytes.encode_s16(i*2,int(sample*25000.))
	var clip:=AudioStreamWAV.new()
	clip.mix_rate=22050
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	clip.data=bytes
	return clip

func _unhandled_key_input(event:InputEvent):
	if (event is InputEventKey and event.keycode==KEY_H and event.pressed and not event.echo):
		if button.visible and not button.disabled:
			activate()
			get_viewport().set_input_as_handled()

func near(point:Vector3,radius:float)->bool:
	var p:Vector3=w.player.position-point
	return Vector2(p.x,p.z).length()<radius

func anchor(suffix:String)->Marker3D:
	return m.anchors["garden/"+garden+"/"+suffix]

func face(point:Vector3):
	if not near(point,.01):
		w.avatar.look_at(Vector3(point.x,w.avatar.global_position.y,point.z))

func fruit_index()->int:
	return PICK_ORDER[count]

func reach_fruit()->bool:
	return near(anchor("approach").position,1.)

func place_pose()->Transform3D:
	return Transform3D(m.SIDE,m.anchors["market/apple/table"].position)

func activate():
	if not button.visible or button.disabled or time>0.:return
	if phase=="pick":
		garden=target
		phase="pluck"
		var apple:Marker3D=anchor("pick/"+str(fruit_index()))
		moving=m.batch(m,"Apple",m.skin,[Transform3D.IDENTITY],[Color("#d92f13")])
		moving.position=apple.global_position
		moving.hide()
		face(apple.global_position)
	elif phase=="lift" or phase=="carry":
		start_pose=anchor("basket").global_transform
		phase="lifting" if phase=="lift" else "placing"
		var at:Vector3=start_pose.origin if phase=="lifting" else place_pose().origin
		face(at)
	else:return
	time=.88
	button.disabled=true

func held_pose()->Transform3D:
	return Transform3D(w.avatar.global_basis.orthonormalized(),w.avatar.global_position+w.avatar.global_basis*Vector3(0,.024,-.47))

func _process(delta:float):
	button.visible=w.playing and w.life.zone=="outside" and w.life.held<0 and w.life.can_move()
	if not button.visible:return
	w.life.objective.text="Marktrunde · 6 Äpfel pflücken und zum Stand beim Parkplatz tragen"
	transfer(delta)
	tour_hint()

# Use the same reach, arc, basket and rig anchors on both routes.
func transfer(delta:float):
	var grip=w.avatar.grip
	if time>0.:
		time=maxf(0.,time-delta)
		var t:=1.-time/.88
		var basket:=anchor("basket")
		# Walking away cancels a reach. Never transfer fruit or a load across the garden.
		var cancel:=phase=="pluck" and not reach_fruit()
		cancel=cancel or (phase=="lifting" and not near(start_pose.origin,1.25))
		cancel=cancel or (phase=="placing" and not near(place_pose().origin,1.35))
		if cancel:
			if phase=="pluck":
				m.set_fruit(garden,fruit_index(),"ripe")
				moving.queue_free()
				if free_choice and count==0:garden=""
				phase="pick"
			elif phase=="lifting":
				basket.global_transform=start_pose
				phase="lift"
			else:
				phase="carry"
			time=0.
			if grip:
				grip.weight=1. if phase=="carry" else 0.
				grip.squat=0.
				grip.rings.clear()
			return
		if phase=="pluck":
			var slot:int=fruit_index()
			var point:=anchor("pick/"+str(slot)).global_position
			if t>=.35:
				moving.show()
				m.set_fruit(garden,slot,"picked")
				var u:=smoothstep(.35,.95,t)
				moving.position=point.lerp(basket.position+Vector3.UP*(.11 if free_choice else .217),u)+Vector3.UP*.12*sin(u*PI)
			if grip:
				grip.targets={".R":moving.position}
				grip.weight=smoothstep(0.,.3,t)*(1.-smoothstep(.71,1.,t))
				grip.squat=.7*sin(smoothstep(.38,1.,t)*PI)
			if time<=0.:
				moving.queue_free()
				count+=1
				m.fill(garden,count)
				phase="lift" if count==6 else "pick"
		else:
			var up:=phase=="lifting"
			var u:=smoothstep(.24,.87,t)
			var goal:=held_pose() if up else place_pose()
			basket.global_transform=start_pose.interpolate_with(goal,u)
			basket.position.y+=.11*sin(PI*u)
			if grip:
				grip.squat=(1.-u)*smoothstep(0.,.24,t) if up else 0.
				grip.weight=smoothstep(0.,.23,t) if up else 1.-smoothstep(.78,1.,t)
			if time<=0.:
				phase="carry" if up else "done"
				if not up and grip:grip.rings.clear()
		if time<=0.:
			sound.position=basket.position
			sound.pitch_scale=1.42 if count<6 else .85
			sound.play()
	if phase in ["lifting","carry","placing"]:
		if phase=="carry":anchor("basket").global_transform=held_pose()
		if grip:
			grip.targets={".L":anchor("left").global_position,".R":anchor("right").global_position}
			grip.rings=grip.targets.duplicate()

func tour_hint():
	button.disabled=true
	if phase=="pick":
		target=""
		for id in m.GARDENS:
			if (garden=="" or garden==id) and near(m.anchors["garden/"+id+"/approach"].position,.74):
				target=id
				break
		button.disabled=target==""
		button.text="Zum Apfelbaum gehen" if target=="" else "Pflücken   %d / 6    [H]"%count
	elif phase=="lift":
		button.disabled=not near(anchor("basket").position,1.1)
		button.text="Korb aufnehmen   [H]"
	elif phase=="carry":
		button.disabled=not near(m.anchors["market/apple/table"].position,1.16)
		button.text="Zum Apfelstand beim Parkplatz" if button.disabled else "Korb abstellen   [H]"
	elif phase=="done":
		button.text="6 Äpfel bereit zum Verkauf"
		if near(m.anchors["market/ice/order"].position,1.68):button.text="Glacewagen · Ausgabe"
		if near(m.anchors["market/wash/order"].position,1.68):button.text="Autowäsche · Anmeldung"
		if near(m.anchors["market/wash/tool"].position,2.):button.text="Autowäsche · Schlauch und Eimer"
	else:button.text="Pflücken …" if phase=="pluck" else "Korb übergeben …"
