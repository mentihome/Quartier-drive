extends Node
# Short original skill challenges. No loot boxes, real-money purchases or streaks.
const Grip=preload("res://scripts/grip.gd")
const Setlist=preload("res://scripts/setlist.gd")
var audio:=Setlist.new()
var grill:=preload("res://scripts/grill_night.gd").new()
var rehearsal:=preload("res://scripts/rehearsal.gd").new()
var life:Node
var world:Node3D
var active:=false
var at_kettle:=false
var kettle_walk:=0.
var stand_point:=Vector3.ZERO
var kettle_grip:Grip
var kettle_yaw:=0.
var restore_skewers:=false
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
	grill.setup(self)
	rehearsal.setup(self)
	audio.setup(world)

func program_dialog(id:String):
	var s=life.summer
	var n:=Setlist.count(s)
	var tracks:=Setlist.files()
	var available:=0
	for i in range(1,n+1):
		if tracks.has(i):available+=1
	var body:=Setlist.program(s)+" · %d lokale Dateien"%available
	var buttons:Array=[]
	if id=="party" and s.current()[0]=="M27":
		s.finale.offer(s,0,available>0)
		return
	if id=="party" and s.state.step!=30:
		body+="\n"+instructions[id]+" Die freigespielten Plätze zählen auch ohne Ton."
		buttons.append(["Fest starten",begin.bind(id,0)])
		if available and s.state.step>=46:buttons.append(["Song auswählen",playlist.bind(1)])
		if s.current()[1]=="free":buttons.append(["Schlussfilm ansehen",s.finale.replay.bind(s)])
	elif id=="party":
		life._open_dialog(names[id],instructions[id],[["Dekoration anbringen",begin.bind(id,0)]])
		return
	else:
		if s.state.step<31 or (id=="dance" and s.state.step<32):
			life.notify("Bereite zuerst die Bühne und die Bandprobe vor.")
			return
		var slot:=1 if id=="band" else mini(n+1,Setlist.LIMIT)
		body+="\nA oder D im grünen Moment drücken oder die passende Seite antippen. Sechs von acht Treffern genügen."
		if not tracks.has(slot):body+="\nMusik noch nicht bereitgestellt. Stumme Übung."
		elif slot>n:body+="\nStumme Übung zum Freischalten."
		elif Setlist.catalog()[slot].cues.is_empty():body+="\nZeitmarken fehlen. Stumme Übung."
		buttons.append(["Probe %02d starten"%slot,begin.bind(id,slot)])
		if id=="dance" and n>=2:buttons.append(["Bestwert verbessern",repeat_dialog.bind(n)])
	life._open_dialog("Sommerfest" if id=="party" else ("Bandprobe" if id=="band" else "Karaoke-Duell"),body,buttons)

func playlist(first:int):
	var library:=Setlist.catalog()
	var n:=Setlist.count(life.summer)
	var choices:=[]
	for i in range(first,n+1):
		if not library.has(i) or library[i].path=="":continue
		if choices.size()==4:
			choices.append(["Weitere Songs",playlist.bind(i)])
			break
		choices.append(["%02d    %s"%[i,library[i].title.left(42)],begin.bind("party",i)])
	if first>1:choices.append(["Zum Anfang",playlist.bind(1)])
	life._open_dialog("Frescoflow",Setlist.program(life.summer),choices)

func repeat_dialog(slot:int):
	var count:=Setlist.count(life.summer)
	var title:="Probe %02d · Bestwert %d/8"%[slot,Setlist.best(life.summer,slot)]
	life._open_dialog(title,"Eine Wiederholung verbessert den Bestwert. Jeder Platz zählt einmal.",[
		["Nochmal proben",begin.bind("dance",slot)],
		["Vorheriger Platz",repeat_dialog.bind(count if slot==1 else slot-1)],
		["Nächster Platz",repeat_dialog.bind(1 if slot==count else slot+1)]])

func begin(id:String,slot:int):
	if id=="party" and life.summer.current()[0]=="M27":
		life.summer.finale.offer(life.summer,slot,false)
		return
	life.close_dialog()
	start(id,slot)

# The free grill exercise shares the existing station. The purchased bowl
# uses start("grill") without changing its portable animation or ownership.
func practice_at_kettle():
	life.close_dialog()
	if active or life.summer.current()[0]=="M11":return
	var p:Vector3=life.summer.destination("grill")
	var delta:Vector3=(p-world.player.global_position)*Vector3(1,0,1)
	if delta.length()>1.10 or delta.length()<.8:
		# Enter the exercise only after the body has walked into reach.
		# Use the controller and its normal collisions, with a bounded timeout.
		var outward:Vector3=-delta.normalized() if delta.length()>.01 else world.avatar.global_basis.z
		stand_point=p+outward*.97
		kettle_walk=2.5
		active=true
		kind="grill"
		life.notify("Zum Grill gehen …")
		return
	at_kettle=true
	# Offset the body so the right hand is over the grate.
	kettle_yaw=atan2(-delta.x,-delta.z)+atan2(.23,.695)
	var resting:Node3D=world.detail.dressing.resting_food
	restore_skewers=resting.visible
	resting.hide()
	var rig:Skeleton3D=world.avatar.skeleton
	if rig:
		for modifier in rig.get_children():
			if modifier is Grip and modifier.motion:
				kettle_grip=modifier
				kettle_grip.grate_y=p.y+preload("res://world/summer/grill_table.gd").GRATE_TOP
				break
	start("grill")

func walk_to_grill(delta:float)->Vector3:
	var path:Vector3=(stand_point-world.player.global_position)*Vector3(1,0,1)
	kettle_walk=maxf(0.,kettle_walk-delta)
	if path.length()<.035:
		kettle_walk=0.
		active=false
		practice_at_kettle()
		return Vector3.ZERO
	if kettle_walk==0.:
		cancel()
		life.notify("Der Weg ist versperrt. Versuche es von der anderen Seite.")
		return Vector3.ZERO
	return path.normalized()*minf(1.85,path.length()*9.)

func _leave_kettle():
	kettle_walk=0.
	if not at_kettle:return
	if is_instance_valid(kettle_grip):kettle_grip.grate_y=-INF
	kettle_grip=null
	if restore_skewers:world.detail.dressing.resting_food.show()
	at_kettle=false

func start(id:String,slot:=1) -> void:
	if active: return
	if id=="grill" and life.summer.current()[0]=="M11":
		life.notify("Beide Teams warten am Grill beim Festbaum.")
		return
	audio.stop()
	kind=id
	active=true
	hit_count=0
	mistakes=0
	time_left=25.0
	phase=0.0
	if id in ["band","dance"]:
		audio.play(life.summer,slot,Setlist.Mode.PRACTICE)
		rehearsal.begin(slot)
		return
	if id=="party" and life.summer.state.step>=46:audio.play(life.summer,slot)
	panel.show()
	life.notify(str(instructions[id]))

func leave_stage():
	if audio.player.playing and not active:
		if life.zone!="outside" or life.summer.dark() or life._distance(life.summer.destination("stage"))>18.:
			audio.stop()

func tick(delta:float) -> void:
	if not active or kettle_walk>0.:return
	if rehearsal.running:
		rehearsal.tick(delta)
		return
	if at_kettle:
		world.avatar.rotation.y=rotate_toward(world.avatar.rotation.y,kettle_yaw,delta*8.)
	time_left-=delta
	phase=fmod(phase+delta*.56,1.0)
	bar.value=phase
	text.text=str(names[kind])+"   "+str(hit_count)+"/4   |   "+str(ceili(maxf(time_left,0)))+" s"
	if time_left<=0:
		finish(false)

func action() -> void:
	if not active or grill.running or kettle_walk>0.: return
	if rehearsal.running:
		life.notify("A oder D drücken oder die Seite antippen.")
		return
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
	_leave_kettle()
	active=false
	panel.hide()
	if kind!="party" or not ok:audio.stop()
	if rehearsal.running:
		rehearsal.cancel()
		var s=life.summer
		if not ok:
			life.notify("%d/8 · Für die nächste Probe brauchst du sechs Treffer."%rehearsal.hits)
			return
		var debut:bool=s.current()[0]=="M15" and kind=="dance"
		if Setlist.record(s,rehearsal.slot,rehearsal.hits):
			life.reputation+=3
			s.practice("Musik")
			life.skills[kind]=int(life.skills.get(kind,0))+1
			var reached:=Setlist.count(s)
			if reached in [3,6,10]:
				s.book("Festprogramm %02d"%reached,reached*5,-1)
				s.refresh()
		s.event("game",kind)
		life.save_progress()
		life.notify("%d/8 · "%rehearsal.hits+Setlist.program(s))
		if debut and s.current()[0]=="M16":s.film.play("C08")
		return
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
	_leave_kettle()
	grill.cancel()
	audio.stop()
	rehearsal.cancel()
	active=false
	panel.hide()
