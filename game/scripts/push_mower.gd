extends CanvasLayer
## One physical lawn job near the first apple tree. All play uses the normal player.
const Job=preload("res://scripts/reel_care.gd")
const MOWER=preload("res://world/market/HandMower.glb")
var g
var w
var machine:Node3D
var blades:MultiMeshInstance3D
var sound:AudioStreamPlayer3D
var action:=Button.new()
var pushing:=false
var yaw:=PI
var axle:=Job.PARK
var elapsed:=0.
var last_cut:=""
var operator_role:=-1
var survey:=0.
var pull_from:=Job.PARK
var probe:=PhysicsShapeQueryParameters3D.new()
const GRASP:=.36

func setup(game):
	g=game
	w=g.world
	layer=12
	var hull:=CylinderShape3D.new()
	hull.radius=.32
	hull.height=.24
	probe.shape=hull
	probe.exclude=[w.player.get_rid()]
	add_child(action)
	action.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	action.offset_left=-190
	action.offset_right=190
	action.offset_top=-147
	action.offset_bottom=-88
	action.focus_mode=Control.FOCUS_NONE
	action.add_theme_font_size_override("font_size",19)
	action.add_theme_stylebox_override("normal",w.hud_panel(Color("#25504e")))
	action.pressed.connect(toggle)
	action.hide()
	if not g.summer.state.get("care",{}).is_empty():build()

func discuss(person:int):
	if person!=Job.OWNER or not Job.ready(g):
		g._offer_help(person)
		return
	g._speak(person,"Chönntsch mir bim Mäie hälfe? Näb em Öpfuboum het’s no höchs Gras.",[
		["Freiwillig mähen · Garten 01a",accept],
		["Beim Fest helfen",g._offer_help.bind(person)],
		["Vielleicht später",g.close_dialog]])

func accept():
	if not Job.accept(g):return
	g.close_dialog()
	build()
	g.notify("Grünes Quadrat · Handmäher im ersten Garten beim Apfelbaum.")

func build():
	if not machine:
		machine=MOWER.instantiate()
		for part in machine.get_children():
			if part is GeometryInstance3D:part.visibility_range_end=32.
		w.add_child(machine)
		sound=AudioStreamPlayer3D.new()
		machine.add_child(sound)
		sound.stream=click_track()
		sound.unit_size=2.
		sound.max_distance=10.
		blades=MultiMeshInstance3D.new()
		var grass:=MultiMesh.new()
		grass.transform_format=MultiMesh.TRANSFORM_3D
		grass.use_colors=true
		grass.mesh=w.detail.kit.meshes["tuft"]
		grass.instance_count=Job.TOTAL*6
		blades.multimesh=grass
		blades.material_override=w.detail.kit.material("grass",Color.WHITE)
		blades.visibility_range_end=26.
		blades.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		w.add_child(blades)
	yaw=PI
	axle=Job.PARK
	pose()
	refresh()

func refresh():
	var cut:String=g.summer.state.care.cuts
	for i in Job.TOTAL:
		if not last_cut.is_empty() and cut[i]==last_cut[i]:continue
		var point:=Job.position(i)
		var short:=cut[i]=="1"
		for j in 6:
			var n:=i*6+j
			var at:=point+Vector2.from_angle(n*2.4)*(.038+.012*j)
			var height:=.053 if short else (.21+.12*absf(cos(n*1.8)))
			var basis:=Basis(Vector3.UP,n*1.8).scaled(Vector3(.29,height,.29))
			var tuft:=Transform3D(basis,w._ground_point(at.x,at.y,.025))
			blades.multimesh.set_instance_transform(n,tuft)
			var tint:=Color("#c9d968") if short else Color("#72ad47")
			blades.multimesh.set_instance_color(n,tint.darkened(.17*absf(cos(n))).srgb_to_linear())
	last_cut=cut

func click_track()->AudioStreamWAV:
	# Five small ratchet sounds per revolution. Pitch follows signed travel.
	var sample:=AudioStreamWAV.new()
	var bytes:=PackedByteArray()
	bytes.resize(8820)
	var rng:=RandomNumberGenerator.new()
	rng.seed=6145
	for j in 4410:
		var u:=j%882
		var tick:float=(sin(.17*u)+rng.randf_range(-1.,1.))*exp(-.014*u)
		bytes.encode_s16(j*2,roundi(4500.*tick))
	sample.mix_rate=22050
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.data=bytes
	sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sample.loop_end=4410
	return sample

func direction(angle:float)->Vector2:
	return Vector2(-sin(angle),-cos(angle))

func body()->Vector2:
	return Vector2(w.player.position.x,w.player.position.z)

func approach()->Vector2:
	return axle-direction(yaw)*Job.HANDLE

func near_handle()->bool:
	return pushing or survey>0. or (machine and available() and body().distance_to(approach())<1.18)

func available()->bool:
	return Job.active(g) and Job.owner_for(g) and w.playing and g.zone=="outside" and g.can_move() and not g.football.active and g.held<0 and not g.basket_busy() and not g.greetings.partner and g.summer.film.scene_id==""

func clear_path(from:Vector2,to:Vector2)->bool:
	if not Job.PAD.has_point(to):return false
	var origin:Vector3=w._ground_point(from.x,from.y,.2)
	probe.transform=Transform3D(Basis.IDENTITY,origin)
	probe.motion=w._ground_point(to.x,to.y,.2)-origin
	var space=w.get_world_3d().direct_space_state
	return space.cast_motion(probe)[0]>.999 and space.intersect_shape(probe,1).is_empty()

func pose():
	var f:=direction(yaw)
	var at:Vector3=w._ground_point(axle.x,axle.y)
	var ahead:Vector3=w._ground_point(axle.x+f.x*.35,axle.y+f.y*.35)
	machine.position=at
	machine.look_at(ahead,Vector3.UP)

func _unhandled_key_input(event:InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_R and action.visible:
		toggle()
		get_viewport().set_input_as_handled()

func toggle():
	if pushing:
		release()
		return
	if not available() or body().distance_to(approach())>.6:return
	if not clear_path(axle,body()+direction(yaw)*Job.HANDLE):return
	operator_role=w.selected
	pushing=true
	g.sprint_button.hide()
	elapsed=0.
	pull_from=axle

func release():
	if not pushing:return
	pushing=false
	g.sprint_button.show()
	sound.stop()
	if w.avatar.grip:
		w.avatar.grip.weight=0.
		w.avatar.grip.rings.clear()
	action.hide()

func drive(desired:Vector2,delta:float)->Vector2:
	if not available() or operator_role!=w.selected:
		release()
		return Vector2.ZERO
	if elapsed<GRASP or desired.length()<.01:return Vector2.ZERO
	var forward:=direction(yaw)
	var backwards:=forward.dot(desired.normalized())<-.65
	var aim:=-desired if backwards else desired
	var angle:=rotate_toward(yaw,atan2(-aim.x,-aim.y),delta*2.75)
	var heading:=direction(angle)
	var move:=heading*aim.length()*maxf(0.,heading.dot(aim.normalized()))*(-.94 if backwards else 1.45)
	# Keep the machine and hands in the agreed work area. The player's
	# standard capsule still resolves walls, the trunk and uneven ground.
	var pivot:=body()+heading*Job.HANDLE
	if not clear_path(axle,pivot):return Vector2.ZERO
	yaw=angle
	if not clear_path(axle,pivot+move*delta):return Vector2.ZERO
	return move

func move_tool(delta:float):
	var old:=axle
	var forward:=direction(yaw)
	var aligning:=elapsed<GRASP
	elapsed+=delta
	var target:=body()+forward*Job.HANDLE
	if aligning:target=pull_from.lerp(target,smoothstep(0.,GRASP,elapsed))
	if not clear_path(old,target):
		release()
		return
	axle=target
	var distance:=(axle-old).dot(forward)
	pose()
	w.avatar.rotation.y=rotate_toward(w.avatar.rotation.y,yaw,delta*10.) if aligning else yaw
	machine.get_node("Wheels").rotate_x(-distance/.151)
	machine.get_node("Reel").rotate_x(-maxf(0.,distance)*2./.104)
	if distance>.001 and not aligning:
		sound.pitch_scale=clampf(distance/delta*.6,.3,1.35)
		if not sound.playing:sound.play()
		var gained:=Job.cut(g,old,axle,forward)
		if gained<0:
			release()
			return
		if gained>0:
			refresh()
			if not Job.active(g):
				release()
				survey=2.
				var level:int=g.greetings.score(g.summer,g.world.selected,Job.OWNER)
				g.notify("Garten 01a gemäht · Merci! · Sympathie %d"%level)
				return
	elif sound.playing:sound.stop()
	var grip=w.avatar.grip
	if grip:
		grip.weight=smoothstep(.06,GRASP,elapsed)
		grip.targets={".L":machine.to_global(Vector3(-.245,.99,.92)),".R":machine.to_global(Vector3(.245,.99,.92))}
		grip.rings=grip.targets.duplicate()

func inventory()->String:
	var info:Dictionary=g.summer.state.get("care",{})
	if not Job.active(g):return ""
	var percent:=int(100.*info.cuts.count("1")/Job.TOTAL)
	var note:="Morgen bei Tageslicht" if g.summer.dark() else "Grünes Quadrat · R am Griff"
	return "Rasenhilfe 01a · %d %% · %s"%[percent,note]

func _process(delta:float):
	survey=maxf(0.,survey-delta)
	if survey>0. and (not w.playing or body().distance_to(axle)>2.):survey=0.
	action.hide()
	if not machine:return
	var task:Dictionary=g.summer.state.care
	var regrown:bool=task.finished>0 and g.summer.state.day-task.finished>=Job.NEXT_GROWTH
	blades.visible=not regrown
	machine.visible=not regrown
	if not available():
		release()
		return
	var distance:=body().distance_to(approach())
	if not pushing and distance>.6:return
	var percent:=int(100.*last_cut.count("1")/Job.TOTAL)
	action.text=("Loslassen" if pushing else "Handmäher greifen")+" · %d %%   [R]"%percent
	action.offset_top=-147-g.hud.inset.w
	action.offset_bottom=-88-g.hud.inset.w
	action.show()
