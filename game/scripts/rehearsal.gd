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

func setup(a):
	activity=a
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

func refresh():
	var ready:=in_window()
	label.text="Probe %02d   ·   %d/8 Treffer   ·   Ziel 6   ·   Bestwert %d"%[slot,hits,Setlist.best(activity.life.summer,slot)]
	lights[beat].modulate=Color("#70ffbf") if ready else Color("#ffd17a")
	timing.text="Jetzt   ·   "+["Links","Rechts"][sequence[beat]] if ready else ("Bereit…" if elapsed<BEAT*.64 else "Verpasst")
	for i in 2:pads[i].modulate=lights[beat].modulate if sequence[beat]==i else Color.WHITE

func press(side:int):
	if not running or answered:return
	answered=true
	var good:=in_window() and side==sequence[beat]
	if good:hits+=1
	timing.text="Treffer" if good else "Daneben"
	lights[beat].modulate=Color("#70ffbf") if good else Color("#ff907c")
	lights[beat].text="+" if good else "×"

func tick(delta:float):
	elapsed+=delta
	while elapsed>=BEAT:
		if not answered:press(-1)
		elapsed-=BEAT
		beat+=1
		if beat==Setlist.CUES:
			activity.finish(hits>=Setlist.HITS)
			return
		answered=false
	if not answered:refresh()

func cancel():
	running=false
	hide()
