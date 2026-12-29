extends CanvasLayer
## One hand tool at a time. Multiple accepted plots retain independent progress.
const Job=preload("res://scripts/leaf_orders.gd")
const Patch=preload("res://world/market/leaf_patch.gd")
var g
var w
var patches:Dictionary={}
var held:=""
var button:=Button.new()
var running:=false
var elapsed:=0.
var checkpoint:=0.
var dirty:=false
var saved:Array
var approach:Transform3D
var survey:=0.

func setup(game):
	g=game
	w=g.world
	layer=12
	add_child(button)
	button.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	button.offset_left=-180
	button.offset_right=180
	button.focus_mode=Control.FOCUS_NONE
	button.add_theme_font_size_override("font_size",19)
	button.add_theme_stylebox_override("normal",w.hud_panel(Color("#225448")))
	button.pressed.connect(toggle)
	button.hide()
	for id in g.summer.state.get("leaves",{}):build(id)

func discuss(person:int,mower:Callable):
	var choices:=[]
	if mower.is_valid():choices.append(["Freiwillig mähen · Garten 01a",mower])
	if Job.ready(g,person):
		choices.append(["Laub blasen · Garten "+Job.Orchard.garden_for(person),accept.bind(person)])
	if choices.is_empty():
		g._offer_help(person)
		return
	var line:="Chönntsch ds Laub bim Öpfuboum uf d Plane blase?"
	if mower.is_valid():line="Chönntsch mer bim Öpfuboum hälfe? S Gras isch z läng."
	choices.append(["Beim Fest helfen",g._offer_help.bind(person)])
	choices.append(["Vielleicht später",g.close_dialog])
	g._speak(person,line,choices)

func accept(person:int):
	if not Job.accept(g,person):return
	var id:=Job.Orchard.garden_for(person)
	g.close_dialog()
	build(id)
	g.notify("Garten "+id+" · Gelber Bläser beim Apfelbaum · Laub auf das grüne Tuch.")

func build(id:String):
	if patches.has(id):patches[id].queue_free()
	var patch:=Patch.new()
	w.add_child(patch)
	patch.setup(w,id,Job.read(g,id).groups)
	patches[id]=patch

func body()->Vector2:
	return Vector2(w.player.position.x,w.player.position.z)

func available()->bool:
	return w.playing and g.zone=="outside" and g.can_move() and g.held<0 and not g.basket_busy() and not g.mowing() and not g.washing() and not g.vending() and not g.football.active and not g.summer.dark() and not g.greetings.partner and g.summer.film.scene_id==""

func near()->String:
	if patches.is_empty() or not available():return ""
	for id in patches:
		if Job.active(g,id) and body().distance_to(patches[id].park)<.85:return id
	return ""

func _unhandled_key_input(event:InputEvent):
	if event is InputEventKey and event.keycode==KEY_R and event.pressed and not event.echo and button.visible:
		toggle()
		get_viewport().set_input_as_handled()

func toggle():
	if held!="":
		release()
		return
	held=near()
	if held.is_empty():return
	saved=Job.read(g,held).groups.duplicate()
	approach=patches[held].tool.transform
	elapsed=0.
	g.sprint_button.hide()

func power():
	if held=="" or not available() or not Job.active(g,held):return
	running=not running
	patches[held].motor(running)
	if not running:flush()

func release():
	if held=="":return
	flush()
	var patch:Patch=patches[held]
	patch.motor(false)
	patch.dock()
	patch.lift.fill(0.)
	patch.refresh(Job.read(g,held).groups,0,0.)
	if w.avatar.grip:
		w.avatar.grip.weight=0.
		w.avatar.grip.rings.clear()
	held=""
	running=false
	g.sprint_button.show()
	button.hide()

func flush():
	if not dirty:return
	checkpoint=0.
	dirty=false
	var groups:Array=Job.read(g,held).groups
	if g.save_progress():
		saved=groups.duplicate()
	else:
		Job.read(g,held).groups=saved.duplicate()
		patches[held].refresh(saved,0,0.)
		patches[held].motor(false)
		running=false

func drive(local:Vector2,dt:float)->Vector2:
	var relative:Vector2=body()-patches[held].base
	if not available() or not Job.active(g,held) or absf(relative.x)>1.55 or relative.y< -3.32 or relative.y>.6:
		release()
		return Vector2.ZERO
	elapsed+=dt
	w.avatar.rotation.y=rotate_toward(w.avatar.rotation.y,w.heading,dt*5.5)
	return Vector2.ZERO if elapsed<.48 else local*(.9 if running else 1.55)

func move_tool(dt:float):
	var patch:Patch=patches[held]
	var avatar=w.avatar
	var grip:Vector3=avatar.global_position+avatar.global_basis*Vector3(.24,.19,-.265)
	var target:=Transform3D(Basis(Vector3.UP,avatar.rotation.y),grip)
	patch.tool.transform=approach.interpolate_with(target,smoothstep(.18,.49,elapsed))
	avatar.shake_hand(patch.tool.position,smoothstep(0.,.43,elapsed))
	if avatar.grip:avatar.grip.rings[".R"]=patch.tool.position
	var info:=Job.read(g,held)
	var moving:=0
	if running and elapsed>.5:
		var tip:=patch.tool.to_global(Vector3(0.,-.48,-.5))
		var axis:Vector3=-patch.tool.global_basis.z
		var next:Array=info.groups.duplicate()
		moving=Job.gust(next,Vector2(tip.x,tip.z)-patch.base,Vector2(axis.x,axis.z),dt)
		if moving and next.count([])==Job.TOTAL:
			var done:=info.duplicate()
			done.groups=next
			done.done=int(g.summer.state.day)
			var owner:=Job.Orchard.PLOTS.find(held)
			if Job.store(g,held,done):
				dirty=false
				survey=1.8
				g.notify("Merci! Garten %s · Sympathie %d"%[held,g.greetings.score(g.summer,w.selected,owner)])
			release()
			return
		if moving:
			info.groups=next
			dirty=true
	if dirty:
		checkpoint+=dt
		if checkpoint>=.7:flush()
	patch.refresh(info.groups,moving,dt)

func inventory()->String:
	var lines:=PackedStringArray()
	for id in patches:
		if not Job.active(g,id):continue
		var progress:int=Job.read(g,id).groups.count([])
		var dist:=roundi(body().distance_to(patches[id].park))
		lines.append("Laub %s · %d/%d · Bläser beim Apfelbaum, %d m"%[id,progress,Job.TOTAL,dist])
	return "\n".join(lines)

func _process(dt:float):
	if patches.is_empty():return
	survey=maxf(0.,survey-dt)
	for id in patches:
		var done:=int(Job.read(g,id).done)
		patches[id].visible=done==0 or int(g.summer.state.day)-done<Job.REGROW
	if held!="" and (not available() or not Job.active(g,held)):release()
	var candidate:=near() if held=="" else held
	button.visible=candidate!=""
	if not button.visible:return
	g.hud.outdoor_action(button)
	button.text="Bläser nehmen   [R]" if held=="" else "Ablegen   [R]   ·   %d/%d auf dem Tuch"%[Job.read(g,held).groups.count([]),Job.TOTAL]
