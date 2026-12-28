extends CanvasLayer

# M11 uses the shared kettle. No financial or story state changes while
# cooking. The three orders and the reservation expire together on cancel.
const Table=preload("res://world/summer/grill_table.gd")
const MENU:=12
const SECONDS:=[3.8,2.5,3.15]
const ORDERS:=["Poulet","Peperoni","Mais"]
const KEYS:=[KEY_A,KEY_S,KEY_D]
const HELP:="A, S oder D · Beide Seiten bräunen und dann servieren."
enum { WAITING, FIRST, SECOND, SERVED }
var activity
var running:=false
var premium:=false
var bonus:=false
var reply:=""
var phase:=[WAITING,WAITING,WAITING]
var cooked:=[0.,0.,0.]
var charred:=[false,false,false]
var hint_time:=0.
var last_view:Transform3D
var last_fov:float
var served_time:=0.
var pads:Array[Button]=[]
var title:=Label.new()
var hint:=Label.new()
var table:Node3D
var hidden:Array[Node]=[]

func setup(a):
	activity=a
	a.add_child(self)
	layer=7
	hide()
	var hud:=Control.new()
	add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter=Control.MOUSE_FILTER_IGNORE
	title.add_theme_font_size_override("font_size",23)
	title.add_theme_color_override("font_color",Color("#ffdf93"))
	title.add_theme_stylebox_override("normal",a.world.hud_panel(Color("#102824ef")))
	title.position=Vector2(24,21)
	hud.add_child(title)
	var back:Button=a.life._button(hud,"Abbrechen   Esc",a.cancel)
	back.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	back.offset_left=-210
	back.offset_right=-24
	back.offset_top=21
	back.offset_bottom=76
	back.focus_mode=Control.FOCUS_NONE
	var stack:=VBoxContainer.new()
	hud.add_child(stack)
	stack.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	stack.offset_left=-415
	stack.offset_right=415
	stack.offset_top=-153
	stack.offset_bottom=-19
	stack.add_theme_constant_override("separation",8)
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",21)
	hint.add_theme_stylebox_override("normal",a.world.hud_panel(Color("#102824ef")))
	stack.add_child(hint)
	var row:=HBoxContainer.new()
	stack.add_child(row)
	row.add_theme_constant_override("separation",12)
	for i in 3:
		var pad:Button=a.life._button(row,"",press.bind(i))
		pad.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		pad.custom_minimum_size=Vector2(256,80)
		pad.focus_mode=Control.FOCUS_NONE
		pads.append(pad)

func available()->bool:
	var g=activity.life
	return not activity.active and activity.world.playing and not g.summer.dark() and g.held<0 \
		and g.summer.current()[0]=="M11" and g.zone=="outside" and not g.football.active

func invite():
	var g=activity.life
	var s=g.summer
	reply=str(s.state.choices.get("M10-find",""))
	bonus=false
	if reply=="Rätselduell":
		g._open_dialog("Rätselduell · Tal-Kicker",s.captain_line("M11")+"\n«Ich stand im Schuppen, glänzte wie ein Pokal und war voller Erde. Was bin ich?»",[
			["Der Wanderpokal",menu.bind(false)],["Der Blumentopf",menu.bind(true)]])
	else:
		menu(false)

func menu(correct:bool):
	if not available():return
	var g=activity.life
	var s=g.summer
	var line:String=s.captain_line("M11")
	if reply=="Rätselduell":
		bonus=correct
		line="«Richtig! Wir legen 6 QF in eure Kasse.»" if correct else "«Fast! Es war der Blumentopf. Wir helfen dir trotzdem beim Fest.»"
	var choices:Array=[]
	if s.state.club>=MENU:
		choices.append(["Festmenü · 12 QF Zutaten · 12 QF je Portion",begin.bind(true)])
	else:
		line+="\nDas Festmenü kostet 12 QF. Der Quartiervorrat reicht für alle."
	choices.append(["Quartiervorrat · gratis · 6 QF je Portion",begin.bind(false)])
	g._open_dialog("M11 · Frieden am Grill  /  FC %d QF"%s.state.club,
		line+"\nDrei Portionen für beide Teams. Lege die Spiesse einzeln auf. Wende sie bei Gold und serviere nach der zweiten Seite. Abrechnung erst nach dem Essen.",choices)

func begin(full:bool):
	var g=activity.life
	var w=activity.world
	if not available() or not g.dialog_open or (full and g.summer.state.club<MENU):return
	g.close_dialog()
	activity.audio.stop()
	activity.kind="grill"
	activity.active=true
	premium=full
	running=true
	phase.fill(WAITING)
	served_time=0.
	cooked.fill(0.)
	charred.fill(false)
	last_view=w.camera.global_transform
	last_fov=w.camera.fov
	for item in [w.status.get_parent(),w.avatar,w.action_button.get_parent(),g.ui]+w.find_children("*","Label3D",true,false):
		if item.visible:
			hidden.append(item)
			item.hide()
	for batch in w.detail.kit.batches:
		if batch[2]=="grillFood" and batch[0].visible:
			batch[0].hide()
			hidden.append(batch[0])
	table=Table.new()
	w.add_child(table)
	table.position=g.summer.destination("grill")
	table.setup()
	table.frame_camera(w.camera)
	w.move_touch=Vector2.ZERO
	w.look_id=-1
	w.move_id=-1
	show()
	message("Tippe auf eine Portion oder drücke A, S oder D zum Auflegen.")
	update_display()

func message(line:String):
	hint.text=line
	hint_time=2.4

func ready(i:int)->bool:
	return phase[i] in [FIRST,SECOND] and cooked[i]>=SECONDS[i]

func margin()->float:
	return 4.25 if reply=="Gegenstreich" else 2.5

func tick(dt:float):
	hint_time-=dt
	if hint_time<=0.:hint.text=HELP
	for i in 3:
		if phase[i]==SERVED:
			table.update_food(i,SERVED,0.,dt)
		if phase[i] not in [FIRST,SECOND]:continue
		cooked[i]+=dt
		if i==0 and reply=="Versöhnen" and phase[i]==FIRST and ready(i):
			press(i)
			message("Die Kapitänin hat das Poulet gewendet.")
		elif cooked[i]>SECONDS[i]+margin():
			phase[i]=WAITING
			charred[i]=true
			cooked[i]=0.
			message(ORDERS[i]+" ist angebrannt. Lege nur diese Portion neu auf.")
		table.update_food(i,phase[i],cooked[i]/SECONDS[i],dt)
	update_display()
	if phase.count(SERVED)==3:
		served_time+=dt
		if served_time<.84:return
		var result={"price":12 if premium else 6,"cost":MENU if premium else 0,
			"quality":charred.count(false),"bonus":6 if bonus else 0}
		activity.cancel()
		settle(result)

func press(i:int):
	if not running or i<0 or i>=3 or phase[i]==SERVED:return
	if phase[i]!=WAITING and not ready(i):
		message(ORDERS[i]+" braucht noch etwas Zeit.")
		return
	phase[i]+=1
	cooked[i]=0.
	table.update_food(i,phase[i],0.,0.)
	update_display()

func update_display():
	title.text="M11   /   "+("Festmenü" if premium else "Quartiervorrat")+"     ·     %d von 3 serviert"%phase.count(SERVED)
	for i in 3:
		var action:="Auflegen"
		var colour:="#ffefd7"
		if phase[i]==SERVED:
			action="Serviert"
			colour="#90dbbc"
		elif ready(i):
			action="Wenden" if phase[i]==FIRST else "Servieren"
			colour="#ffd067"
			if cooked[i]>SECONDS[i]+margin()-.9:action+="  !"
		elif phase[i]!=WAITING:
			action="Seite %d   ·   %.1f s"%[phase[i],SECONDS[i]-cooked[i]]
		var text:="%s   ·   %s\n%s"%["ASD"[i],ORDERS[i],action]
		if pads[i].text==text:continue
		pads[i].text=text
		for theme in ["font_color","font_hover_color","font_pressed_color"]:
			pads[i].add_theme_color_override(theme,Color(colour))

func settle(result:Dictionary):
	var g=activity.life
	var s=g.summer
	if not available() or s.state.rewarded.has("M11") or s.state.rewarded.has("Grillverkauf"):return
	if result.cost and not s.book("Grillzutaten",-result.cost,-1):return
	var gross:int=3*result.price+result.quality+result.bonus
	s.book("Grillverkauf",gross,-1)
	s.state.choices["M11-net"]=gross-result.cost
	s.state.choices["M11-quality"]=result.quality
	s.state.choices["M11-quiz"]=result.bonus>0
	s.state.choices["M11-invited"]=true
	s.state.unity+=1
	g.skills["grill"]=int(g.skills.get("grill",0))+1
	g.reputation+=3
	s.skill("grill")
	var line:="Beide Teams kommen ans Fest.\n3 × %d QF  ·  Zutaten −%d QF  ·  Qualität +%d QF"%[result.price,result.cost,result.quality]
	if result.bonus:line+="  ·  Rätsel +6 QF"
	line+="\nGrillabend +%d QF  ·  Auftrag +5 QF"%s.state.choices["M11-net"]
	if not g.Saves.restore().get("summer",{}).get("rewarded",{}).has("M11"):
		line+="\nSpeichern fehlgeschlagen. Bitte im Spiel erneut speichern."
	g._open_dialog("Einladung angenommen",line,[["Zur Bühne",g.close_dialog]])

func cancel():
	if not running:return
	running=false
	hide()
	var w=activity.world
	w.camera.global_transform=last_view
	w.camera.fov=last_fov
	table.hide()
	table.queue_free()
	for item in hidden:
		if is_instance_valid(item):item.show()
	hidden.clear()
