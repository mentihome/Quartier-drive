extends PanelContainer

const Setlist=preload("res://scripts/setlist.gd")
const BEAT:=1.1
const WINDOW:=.215
var slot:=1
var beat:=0
var elapsed:=0.
var hits:=0
var answered:=false
var sequence:Array[int]=[]
var highlighted:=-1
var highlight:StyleBoxFlat
var pads:Array[Button]=[]
var idle_pad:StyleBoxFlat
var ready_pad:StyleBoxFlat
var next_pad:StyleBoxFlat
var lights:Array[Label]=[]
var label:=Label.new()
var timing:=Label.new()
var activity
var running:=false
var actors:={}
var concealed:Array[Node]=[]
var previous_view:Transform3D
var previous_fov:float
var light:=OmniLight3D.new()

func setup(a):
	activity=a
	light.hide()
	light.omni_range=4.5
	a.world.add_child(light)
	a.life.ui.add_child(self)
	set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	# Keep the full row below the projected soles. Large pads stay within
	# thumb reach and the cues do not shift when the score changes.
	offset_left=-467
	offset_right=467
	offset_top=-162
	offset_bottom=-20
	add_theme_stylebox_override("panel",a.world.hud_panel(Color("#0b2329f5")))
	idle_pad=a.world.hud_panel(Color("#24454b"))
	next_pad=a.world.hud_panel(Color("#ffce77"))
	ready_pad=a.world.hud_panel(Color("#72efbf"))
	var controls:=HBoxContainer.new()
	add_child(controls)
	controls.add_theme_constant_override("separation",18)
	var stack:=VBoxContainer.new()
	stack.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	stack.alignment=BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation",5)
	for i in 2:
		var pad:Button=a.life._button(controls,["A\nLinks","D\nRechts"][i],press.bind(i))
		pad.custom_minimum_size=Vector2(165,104)
		pad.add_theme_font_size_override("font_size",25)
		pad.focus_mode=Control.FOCUS_NONE
		pads.append(pad)
		if i==0:controls.add_child(stack)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",19)
	stack.add_child(label)
	var row:=HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",8)
	stack.add_child(row)
	var cell:=StyleBoxFlat.new()
	cell.bg_color=Color("#284850")
	cell.set_corner_radius_all(7)
	for i in Setlist.CUES:
		var cue:=Label.new()
		cue.custom_minimum_size=Vector2(56,47)
		cue.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		cue.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		cue.add_theme_stylebox_override("normal",cell)
		cue.add_theme_font_size_override("font_size",27)
		row.add_child(cue)
		lights.append(cue)
	timing.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	timing.add_theme_font_size_override("font_size",22)
	stack.add_child(timing)
	hide()

func _pads(side:int,style:StyleBoxFlat):
	if highlighted==side and highlight==style:return
	highlighted=side
	highlight=style
	for i in 2:
		var box:=style if i==side else idle_pad
		for state in ["normal","hover","pressed"]:
			pads[i].add_theme_stylebox_override(state,box)
		for state in ["font_color","font_hover_color","font_pressed_color"]:
			pads[i].add_theme_color_override(state,Color("#10272d") if i==side else Color("#def0ec"))

func begin(number:int):
	slot=number
	running=true
	elapsed=0.
	hits=0
	beat=0
	enter_stage()
	answered=false
	sequence.clear()
	# A visual input pattern only, independent of any recording.
	var rng:=RandomNumberGenerator.new()
	rng.seed=1701+slot
	for i in Setlist.CUES:
		var side:=rng.randi_range(0,1)
		if i>1 and sequence[i-1]==sequence[i-2]:side=1-sequence[i-1]
		sequence.append(side)
		lights[i].text=["A","D"][side]
		lights[i].modulate=Color("#91b2ae")
	show()
	refresh()

func in_window()->bool:
	return absf(elapsed-BEAT*.64)<=WINDOW

func update_score():
	label.text="Probe %02d   ·   %d/8 Treffer   ·   Ziel 6   ·   Bestwert %d"%[slot,hits,Setlist.best(activity.life.summer,slot)]

func refresh():
	update_score()
	var ready:=in_window()
	lights[beat].modulate=Color("#70ffbf") if ready else Color("#ffd17a")
	timing.text="Jetzt   ·   "+["Links","Rechts"][sequence[beat]] if ready else ("Bereit…" if elapsed<BEAT*.64 else "Verpasst")
	_pads(sequence[beat],ready_pad if ready else next_pad)
	timing.modulate=lights[beat].modulate

func press(side:int):
	if not running or answered:return
	answered=true
	var good:=in_window() and side==sequence[beat]
	if good:
		hits+=1
		update_score()
		light.light_energy=2.1
	timing.text="Treffer" if good else "Daneben"
	lights[beat].modulate=Color("#70ffbf") if good else Color("#ff907c")
	lights[beat].text="+" if good else "×"
	timing.modulate=lights[beat].modulate
	_pads(-1,idle_pad)

func tick(delta:float):
	elapsed+=delta
	light.light_energy=move_toward(light.light_energy,.8,delta*3.5)
	while elapsed>=BEAT:
		if not answered:press(-1)
		elapsed-=BEAT
		beat+=1
		if beat==Setlist.CUES:
			activity.finish(hits>=Setlist.HITS)
			return
		answered=false
	if not answered:refresh()

func enter_stage():
	var w=activity.world
	var g=activity.life
	var film=g.summer.film
	previous_view=w.camera.global_transform
	previous_fov=w.camera.fov
	for i in [w.selected,(w.selected+1)%6]:
		var actor=w.npcs[i].node
		actors[actor]=[actor.transform,actor.visible]
	for item in w.find_children("*","Label3D",true,false)+w.movement_hints+[w.avatar,g.hint,g.journal_button.get_parent(),g.objective]:
		if item.visible:
			concealed.append(item)
			item.hide()
	film.stage_duet()
	var centre:Vector3=w._ground_point(-31,1)
	light.position=centre+Vector3(0,2.75,-1.5)
	light.light_color=Color("#ffe1b8")
	light.light_energy=.8
	light.show()
	frame_stage()

func frame_stage():
	var w=activity.world
	var centre:Vector3=w._ground_point(-31,1)
	var t:=smoothstep(0.,1.,(beat+elapsed/BEAT)/Setlist.CUES)
	w.camera.position=centre+Vector3(-1.84+.22*t,2.22,-3.84+.26*t)
	w.camera.look_at(centre+Vector3(0,1.23,0))
	w.camera.fov=47.

func cancel():
	if not running:return
	var w=activity.world
	w.camera.global_transform=previous_view
	w.camera.fov=previous_fov
	light.hide()
	for actor in actors:
		actor.transform=actors[actor][0]
		actor.visible=actors[actor][1]
		actor.stage_pose("")
	actors.clear()
	for item in concealed:
		if is_instance_valid(item):item.show()
	concealed.clear()
	running=false
	hide()
