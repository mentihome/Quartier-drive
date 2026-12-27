extends Node
# Short original skill challenges. No loot boxes, real-money purchases or streaks.
var life:Node
var world:Node3D
var active:=false
var kind:=""
var amount:=0
var time_left:=0.0
var phase:=0.0
var started:=0.0
var current_target:=.5
var hit_count:=0
var mistakes:=0
var bar:ProgressBar
var text:Label
var panel:PanelContainer
var names:Dictionary={
	"grill":"Pouletflügeli grillieren",
	"wash":"Wäsche sortieren",
	"garden":"Rasenmähen",
	"gelato":"Glace servieren",
	"cake":"Torte dekorieren",
	"party":"Fest vorbereiten"
}
var instructions:Dictionary={
	"grill":"Wende die Flügeli im goldenen Bereich.",
	"wash":"Drücke im goldenen Bereich, um die Wäsche sauber zu sortieren.",
	"garden":"Drücke im goldenen Bereich am Ende jeder Mähbahn.",
	"gelato":"Drücke im goldenen Bereich, um eine Kugel zu portionieren.",
	"cake":"Drücke im goldenen Bereich, um die Torte zu dekorieren.",
	"party":"Drücke im goldenen Bereich, um die Festdekoration anzubringen."
}
func setup(g:Node,w:Node3D) -> void:
	life=g
	world=w
	panel=PanelContainer.new()
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	panel.offset_left=-250
	panel.offset_right=250
	panel.offset_top=-220
	panel.offset_bottom=-145
	life.ui.add_child(panel)
	var box:=VBoxContainer.new()
	panel.add_child(box)
	text=Label.new()
	text.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	text.add_theme_font_size_override("font_size",19)
	box.add_child(text)
	bar=ProgressBar.new()
	bar.custom_minimum_size=Vector2(500,29)
	bar.max_value=1.0
	bar.show_percentage=false
	var fill:=StyleBoxFlat.new()
	fill.bg_color=Color("#e8b954")
	bar.add_theme_stylebox_override("fill",fill)
	box.add_child(bar)
	var label:=Label.new()
	label.text="Ziel: 55–80 %  •  Aktion / E"
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(label)
	panel.hide()

func start(id:String) -> void:
	if active: return
	kind=id
	active=true
	hit_count=0
	mistakes=0
	time_left=25.0
	phase=0.0
	panel.show()
	life.notify(str(instructions[id]))

func tick(delta:float) -> void:
	if not active: return
	time_left-=delta
	phase=fmod(phase+delta*.56,1.0)
	bar.value=phase
	text.text=str(names[kind])+"   "+str(hit_count)+"/4   |   "+str(ceili(maxf(time_left,0)))+" s"
	if time_left<=0:
		finish(false)

func action() -> void:
	if not active: return
	if phase>=.55 and phase<=.80:
		hit_count+=1
		world.action_timer=.8
		phase=0
		if hit_count>=4: finish(true)
	else:
		mistakes+=1
		phase=0
		time_left=maxf(0,time_left-1.5)
		life.notify("Noch einmal versuchen.")
	
func finish(ok:bool) -> void:
	active=false
	panel.hide()
	if ok:
		life.reputation+=3
		var count:int=int(life.skills.get(kind,0))
		life.skills[kind]=count+1
		life.notify(str(names[kind])+" geschafft! +3 Ruf · Stufe "+str(count+1))
		life.summer.skill(kind)
		life.save_progress()
	else:
		life.notify("Zeit abgelaufen. Du kannst die Aufgabe jederzeit wiederholen.")

func cancel() -> void:
	active=false
	panel.hide()
