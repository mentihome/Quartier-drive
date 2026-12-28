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
var pads:Array[Button]=[]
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
	offset_left=-310
	offset_right=310
	offset_top=-296
	offset_bottom=-108
	add_theme_stylebox_override("panel",a.world.hud_panel(Color("#102a2df8")))
	var stack:=VBoxContainer.new()
	add_child(stack)
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(label)
	var row:=HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	stack.add_child(row)
	for i in Setlist.CUES:
		var light:=Label.new()
		light.custom_minimum_size.x=58
		light.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		light.add_theme_font_size_override("font_size",26)
		row.add_child(light)
		lights.append(light)
	timing.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	timing.add_theme_font_size_override("font_size",20)
	stack.add_child(timing)
	var controls:=HBoxContainer.new()
	stack.add_child(controls)
	for i in 2:
		var pad:Button=a.life._button(controls,["A   ·   Links","D   ·   Rechts"][i],press.bind(i))
		pad.custom_minimum_size.y=58
		pad.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pad.focus_mode=Control.FOCUS_NONE
		pads.append(pad)
	hide()

func begin(number:int):
	slot=number
	running=true
	enter_stage()
	elapsed=0.
	hits=0
	beat=0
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
	for i in 2:pads[i].modulate=lights[beat].modulate if sequence[beat]==i else Color.WHITE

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
	for item in w.find_children("*","Label3D",true,false)+[w.avatar,g.hint,g.journal_button.get_parent(),g.objective]:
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
	var t:=(beat+elapsed/BEAT)/Setlist.CUES
	w.camera.position=centre+Vector3(1.15-2.3*t,2.05,-4.25+.42*t)
	w.camera.look_at(centre+Vector3(0,1.54,0))
	w.camera.fov=43.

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
