extends CanvasLayer
## The board and the hose are on opposite sides of the road. The driver
## walks back to the sign and pays the agreed worker after the inspection.
const Order=preload("res://scripts/wash_order.gd")
const BOARD:=Vector2(-13.49,-79.86)
const COLOUR:=Color("#52dcfc")
var guest=preload("res://scripts/market_customer.gd").new()
var g
var w
var m
var car
var lance
var control:=Button.new()
var marker:=MeshInstance3D.new()
var arriving:=false
var collecting:=false
var holding:=false
var pickup:=0.
var towards:=Vector3.ZERO
var pointer:=-1
var cursor:=Vector2.ZERO
var exposure:=PackedFloat32Array()
var intro:=0.
var tracking:=false
var focus:=0.
var exchange:=0.
var meeting:=false
var centre:=Vector3.ZERO
var restoring:=false
var sign_cut:=0.

func setup(game):
	g=game
	w=g.world
	m=w.detail.market
	car=w.get_node("WashVehicle")
	w.add_child(guest)
	var ring:=TorusMesh.new()
	ring.outer_radius=.38
	ring.inner_radius=.32
	ring.rings=32
	ring.ring_segments=6
	marker.mesh=ring
	marker.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=COLOUR
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	marker.material_override=mat
	marker.hide()
	w.add_child(marker)
	layer=12
	add_child(control)
	control.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	control.offset_left=-229
	control.offset_right=229
	control.focus_mode=Control.FOCUS_NONE
	control.add_theme_font_size_override("font_size",18)
	control.add_theme_stylebox_override("normal",w.hud_panel(Color("#11546c")))
	control.pressed.connect(action)
	control.hide()
	exposure.resize(Order.CELLS)
	# Keep both original parking obstacles even before the first order.
	# Wait for clear ground when an interrupted drive saved someone in the bay.
	restoring=w.player.position.distance_to(car.destination)<3.1
	car.display(not restoring)
	car.coat(Order.read(g).get("clean",Order.CLEAN))

func position2()->Vector2:
	return Vector2(w.player.position.x,w.player.position.z)

func free_hands()->bool:
	return w.playing and g.zone=="outside" and not g.summer.dark() and g.can_move() and g.held<0 and not g.football.active and not g.mowing() and not g.vending() and not g.basket_busy() and not g.greetings.partner and g.summer.film.scene_id==""

func tool()->Vector2:
	var anchor:Vector3=m.anchors["market/wash/tool"].global_position
	return Vector2(anchor.x,anchor.z)+Vector2(.45,.40)

func goal()->Vector2:
	if Order.assigned(g) and Order.read(g).clean!=Order.CLEAN:return tool()
	return BOARD

func progress()->int:
	var bits:=int(Order.read(g).get("clean",0))
	var count:=0
	for i in Order.CELLS:count+=(bits>>i)&1
	return count

func inventory()->String:
	if Order.due(g):return "Autowäsche · beim blauen Punkt für %d QF"%Order.FEE
	var row:=Order.read(g)
	if row.paid:return "Autowäsche · bezahlt · morgen neuer Auftrag"
	return "Autowäsche · %s · %d/%d · %s"%[w.profiles[row.worker].name,progress(),Order.CELLS,"am Schild kassieren" if row.clean==Order.CLEAN else "zum Schlauch"]

func _unhandled_key_input(event:InputEvent):
	if event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_V and control.visible:
		action()
		get_viewport().set_input_as_handled()

func action():
	if holding:
		release()
		return
	if not free_hands() or arriving or restoring:return
	var row:=Order.read(g)
	if position2().distance_to(BOARD)<.63:
		if Order.due(g):
			# Check the lane in the physics tick before the driver enters.
			collecting=true
		elif Order.assigned(g) and at_counter() and guest.ticket==Order.receipt(row.number):
			if row.clean!=Order.CLEAN:
				g.notify("An der Tür ist noch Schlamm. Bitte die ganze Seite abspülen.")
			elif Order.settle(g,row.number):
				guest.departing=true
				guest.stop=guest.ORDER_STOP+1
				guest.delay=1.45
				exchange=1.36
				g.notify("Wie neu, danke!  +%d QF · neu %d QF"%[Order.FEE,g.summer.state.wallet[w.selected]])
		return
	if not Order.assigned(g) or row.clean==Order.CLEAN or position2().distance_to(tool())>.35:return
	if not lance:
		lance=preload("res://world/market/wash_lance.gd").new()
		w.add_child(lance)
		lance.setup(m)
	holding=true
	g.sprint_button.hide()
	for label in w.movement_hints:label.hide()
	pickup=0.
	pointer=-1
	towards=car.to_global(Vector3(-.4,.74,.88))
	w.move_id=-1
	w.look_id=-1
	w.move_touch=Vector2.ZERO
	g.sprint=false
	exposure.fill(0.)
	g.notify("Auf die braunen Stellen drücken und langsam ziehen.")

func release():
	collecting=false
	if holding:
		g.sprint_button.show()
		for label in w.movement_hints:label.show()
	holding=false
	pointer=-1
	intro=0.
	control.hide()
	if lance:lance.park()
	if w.avatar.grip:
		w.avatar.grip.weight=0.
		w.avatar.grip.rings.clear()

func start_drive():
	collecting=false
	if not free_hands() or position2().distance_to(BOARD)>=.63 or not Order.due(g):return
	if not car.clear_at(car.pose_at(car.LANE)) or not car.clear_at(car.pose_at(0.)):
		g.notify("Einfahrt besetzt · gleich nochmals rufen.")
		return
	if not Order.accept(g):return
	if guest.actor:guest.dismiss()
	# Frame the sign if the player was looking at the bay when booking.
	# The replacement car enters from the road outside the shot.
	sign_cut=.94 if w.camera.is_position_in_frustum(car.position) else 0.
	car.left=car.LANE
	car.transform=car.pose_at(car.left)
	car.display(true)
	car.coat(0)
	arriving=true
	intro=1.
	g.notify("Auftrag angenommen · verschmutzte Seite für %d QF reinigen"%Order.FEE)

func visitor(from_car:bool):
	var row:=Order.read(g)
	var walk:Array=m.ROUTES.wash
	if from_car:
		walk=[Vector2(-4.04,-80.4),Vector2(-7.86,-79.7),walk[0]]
	guest.approach(w,walk,(int(row.number)-1)%3,Order.receipt(row.number))
	exchange=0.

func _physics_process(dt:float):
	if restoring:
		# A player may have saved in the still empty bay during the approach.
		if not car.clear_at(car.pose_at(0.)):return
		car.display(true)
		restoring=false
	if collecting:start_drive()
	if not w.playing or g.dialog_open:return
	if arriving:
		if not car.advance(dt):
			intro=0.
			if g.notice_time<=0.:g.notify("Bitte die Einfahrt freihalten.")
		elif car.left==0.:
			arriving=false
			visitor(true)
			g.notify("Die Tür ist voller Schlamm. Bitte zum blauen Ring am Schlauch.")
		return
	if intro>0.:intro=maxf(0.,intro-dt)
	var row:=Order.read(g)
	if row.is_empty():return
	if g.zone!="outside" or g.summer.dark() or position2().distance_to(BOARD)>25.:
		if guest.actor:guest.dismiss()
		if holding:release()
		return
	if not guest.actor and not row.paid:visitor(false)
	if guest.actor:
		guest.walk(dt)
		if guest.ready_to_serve() and guest.path.size()==3:
			guest.path=m.ROUTES.wash
			guest.stop=1
		if at_counter() or exchange>0.:greet(dt)
	if holding:
		if not free_hands() or not Order.assigned(g):release()
		else:aim(dt)

func at_counter()->bool:
	return guest.ready_to_serve() and guest.path==m.ROUTES.wash and position2().distance_to(BOARD)<.66

func greet(dt:float):
	var player=w.avatar
	var buyer=guest.actor
	var offset:Vector3=buyer.global_position-player.global_position
	centre=player.global_position+offset*.5+Vector3.UP*.33
	var near:bool=free_hands() and offset.length()<1.58 and w.player.velocity.slide(Vector3.UP).length()<.15
	if near:player.rotation.y=rotate_toward(player.rotation.y,atan2(-offset.x,-offset.z),dt*5.8)
	if exchange<=0.:return
	exchange=maxf(0.,exchange-dt)
	var reach:=smoothstep(.07,.47,exchange)*(1.-smoothstep(.76,1.32,exchange))
	var touch:=centre+Vector3.UP*.038*sin(exchange*13.)
	if near:player.shake_hand(touch,reach)
	buyer.shake_hand(touch,reach if near else 0.)

# Release even over a UI element that consumes unhandled events.
func _input(event:InputEvent):
	if not holding:return
	if event is InputEventScreenTouch and not event.pressed and event.index==pointer:pointer=-1
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and not event.pressed and pointer==-2:pointer=-1

# Hand the pointer to the washer before the normal move/look split. A
# second finger or an emulated mouse event cannot steal a live touch.
func spray_input(event:InputEvent)->bool:
	if not holding:return false
	if event is InputEventScreenTouch:
		if event.pressed and pointer==-1:
			pointer=event.index
			cursor=event.position
		elif not event.pressed and event.index==pointer:pointer=-1
	elif event is InputEventScreenDrag:
		if pointer==event.index:cursor=event.position
	elif event is InputEventMouseButton:
		if event.button_index==MOUSE_BUTTON_LEFT:
			if event.pressed and pointer==-1:
				pointer=-2
				cursor=event.position
			elif not event.pressed and pointer==-2:pointer=-1
	elif event is InputEventMouseMotion:
		if pointer==-2:cursor=event.position
	else:return false
	return true

func aim(dt:float):
	pickup=minf(1.,pickup+dt*1.65)
	var point:Vector3=car.hit(cursor) if pointer!=-1 and pickup>=1. else Vector3.INF
	var wet:=point.is_finite() and point.z>.46
	if wet:towards=car.to_global(point)
	var body=w.avatar
	var aim_dir:Vector3=towards-body.global_position
	var yaw:=clampf(atan2(-aim_dir.x,-aim_dir.z),-1.15,-.17)
	body.rotation.y=rotate_toward(body.rotation.y,yaw,dt*5.)
	var hand:Vector3=body.global_position+body.global_basis*Vector3(.21,.37,-.373)
	var amount:=smoothstep(.2,1.,pickup)
	lance.direct(hand,towards,amount,wet)
	body.shake_hand(lance.nozzle.position,smoothstep(0.,.45,pickup))
	if body.grip:body.grip.rings[".R"]=lance.nozzle.position
	if not wet:return
	var index:int=car.zone(point)
	if index<0 or int(Order.read(g).clean)&(1<<index):return
	exposure[index]+=dt
	if exposure[index]<.15:return
	exposure[index]=0.
	if not Order.rinse(g,index):
		pointer=-1
		return
	car.coat(Order.read(g).clean)
	if Order.read(g).clean==Order.CLEAN:
		release()
		g.notify("Sauber! Hol deinen Lohn am blauen Punkt beim Schild ab.")

func camera(dt:float):
	if sign_cut>0.:
		sign_cut=maxf(0.,sign_cut-dt)
		if free_hands() and position2().distance_to(BOARD)<2.:
			var sign:Vector3=m.ground(Vector2(-15.6,-79.3),1.32)
			w.camera.position=sign+Vector3(2.37,.26,1.07+.18*sign_cut)
			w.camera.look_at(sign)
			return
	var nearby:=position2().distance_to(BOARD)<2.
	var watching:=intro>0. and free_hands() and nearby
	var talking:=at_counter() or (nearby and guest.actor!=null and exchange>0.)
	if not watching and not talking and not holding and focus<=0.:return
	if not free_hands():
		focus=0.
		return
	focus=move_toward(focus,float(watching or holding or talking),dt*1.95)
	var blend:=smoothstep(0.,1.,focus)
	var cam:Camera3D=w.camera
	var ratio:=get_viewport().get_visible_rect().size.aspect()
	var arm:=maxf(1.,1.78/ratio)
	var eye:Vector3=car.to_global(Vector3(-.25,2.56,4.57*arm))
	var target:Vector3=car.to_global(Vector3(-.42,.70,0.))
	if watching or holding or talking:
		tracking=watching
		meeting=talking
	if tracking:
		eye=car.position+Vector3(-2.9,2.01,4.19*arm)
		target=car.position+Vector3(.18,.82,0.)
	elif meeting:
		target=centre
		eye=target+Vector3(1.08,.32,2.07)*arm
	cam.global_transform=cam.global_transform.interpolate_with(Transform3D(Basis.looking_at(target-eye),eye),blend)
	cam.fov=lerpf(cam.fov,47.,blend)

func show_action(label:String):
	g.hud.outdoor_action(control)
	control.text=label+"   [V]"
	control.show()

func _process(_dt:float):
	control.hide()
	marker.hide()
	if not free_hands() or arriving or restoring:return
	if holding:
		show_action("Sprührohr ablegen")
		return
	var row:=Order.read(g)
	var pos:=position2()
	if (Order.due(g) or Order.assigned(g)) and pos.distance_to(goal())<13.:
		marker.position=m.ground(goal(),.2 if goal()==tool() else .16)
		marker.show()
	if Order.assigned(g) and row.clean!=Order.CLEAN and pos.distance_to(tool())<=.35:
		show_action("Sprührohr nehmen · %d/%d"%[progress(),Order.CELLS])
	elif pos.distance_to(BOARD)<.63:
		if Order.due(g):show_action("Autowäsche annehmen · %d QF"%Order.FEE)
		elif Order.assigned(g) and at_counter():
			show_action("Lohn abholen" if row.clean==Order.CLEAN else "Nachfragen")
		elif g.notice_time<=0.:g.hint.text=inventory()
