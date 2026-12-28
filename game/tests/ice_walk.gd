extends "res://tests/market_walk.gd"

var cart
var ice
var g
var stage:=OS.get_environment("ICE_STAGE")
var palms:=0
var error:=0.
var travelling:=false

func _initialize():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if Saves.benchmark or not FileAccess.file_exists("user://ice-test") or FileAccess.file_exists("user://atelier/bindings.json") or profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or FileAccess.file_exists("res://world/private_profiles.json"):quit(2);return
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func grip():
	if not travelling or not ice.rolling or cart.steps<.55:return
	var hands=w.avatar.grip
	assert(hands.weight>.99)
	for side in [".L",".R"]:
		if not side in hands.contacts:continue
		error=maxf(error,hands.contacts[side].distance_to(hands.targets[side]))
		palms+=1

func walk_home():
	await visit(Vector2(-10.5,-54.9),PI)
	await visit(Vector2(-11.5,-32.6),PI)
	await visit(Vector2(-12.,-10),PI)
	await visit(Vector2(-12.,10),PI)
	await visit(Vector2(-6.,10),-1.57)
	await visit(Vector2(-3.,11.53),-1.57)
	await visit(Vector2(.5,11.53),-1.57)
	await visit(Vector2(.5,10),1.57,.5)
	await wait_for(.5,PI/2.)

func tap(button:Control):
	var rect:=button.get_global_rect()
	assert(root.get_visible_rect().encloses(rect))
	assert(not rect.intersects(g.hint.get_global_rect()))
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.pressed=down
		event.position=rect.get_center()
		root.push_input(event,true)

func press(code:Key):
	keyboard(code,true)
	keyboard(code,false)

func thrust(touch:bool):
	var drag:=InputEventScreenDrag.new()
	drag.index=4
	drag.position=finger+Vector2.UP*(84. if touch else 0.)
	root.push_input(drag,true)

func push_to(destination:float):
	print("START CART ",pos()," target ",ice.map_goal()," button ",ice.control.visible)
	assert(ice.control.visible and root.get_visible_rect().encloses(ice.control.get_global_rect()))
	if stage=="market":tap(ice.control)
	else:press(KEY_T)
	assert(ice.rolling)
	travelling=true
	touch_down(true)
	thrust(true)
	var reset:=0.
	for i in 2550:
		if i==486:thrust(false)
		if i==504:reset=cart.progress
		if i==534:
			assert(absf(reset-cart.progress)<.02)
			thrust(true)
		if i%240==0:print("CART ",i," ",cart.progress," ",pos()," ",error)
		if not ice.rolling or cart.progress>=destination:break
		await physics_frame
	touch_down(false)
	travelling=false
	print("REACHED ",pos()," ",cart.code()," ",palms," hands ",error)
	assert(cart.progress>=destination and palms>700 and error<.0001)
	assert(cart.turns.x>80. and cart.turns.y>80. and absf(cart.turns.x-cart.turns.y)>1.)
	if cart.stopped:
		var chassis:Node3D=w.get_node("GlaceChassis")
		assert(chassis.position.distance_to(market.anchors["market/ice/dock"].position+Vector3.UP*.55)<.01)
		print("TRAVEL PASS")

func display(expected:Array):
	assert(ice.pans.size()==5)
	var result:=[]
	for j in 5:
		if ice.pans[j].visible:result.append(j)
	print("STOCK VISIBLE ",result," expected ",expected)
	assert(result==expected)

func book(qf:int,sold:int):
	var v:=Saves.restore()
	assert(Saves.valid(v) and v.summer.step==0 and v.summer.club==250)
	assert(v.summer.wallet[0]==qf and v.summer.wallet[1]==100 and v.summer.ice.sold==sold)
	assert(g.summer.state.wallet[0]==qf and g.summer.state.ice.sold==sold)
	if not cart.stopped:display([0,1,2,3,4])
	elif v.summer.ice.batch==0:display([])
	elif v.summer.ice.batch==1:display([[0,1,2],[0,2],[0],[]][sold])
	else:display([[0,3,4],[3,4],[4],[]][sold])
	print("ICE BOOK ",qf," QF ",v.summer.ice)

func counter():
	await visit(Vector2(-14.62,-77.42),-1.25,.54)
	await visit(ice.STALL,2.68,.45)
	await wait_for(.64,2.55)
	print("COUNTER ",pos()," ",ice.control.visible," ",g.hint.text)
	assert(ice.control.visible)
	if stage!="film":
		var slot:int=w.session_slot
		w.session_slot=-1
		press(KEY_T)
		assert(g.summer.state.ledger.is_empty())
		book(100,0)
		w.session_slot=slot
	tap(ice.control)
	press(KEY_T)
	book(97,0)
	print("STOCK PASS")

func order(failed:=false):
	for i in 280:
		if ice.trays.visible:break
		await physics_frame
	var guest=ice.guest
	print("WAIT ",ice.trays.visible," ",pos()," ",guest.buyer," ",guest.ticket," ",g.hint.text)
	assert(ice.trays.visible and guest.ready_to_serve())
	var gaze:Vector3=(guest.actor.global_position-w.avatar.global_position).slide(Vector3.UP).normalized()
	assert(gaze.dot(-w.avatar.global_basis.z)>.98)
	var index:int=guest.buyer
	var batch:=int(g.summer.state.ice.batch)
	var choice:int=[[1,2,0],[2,0,1]][batch-1][index]
	var flavour:int=[[1,2,0],[0,3,4]][batch-1][index]
	var button:Button=ice.trays.get_child(choice)
	assert(not button.disabled and button.text.contains(ice.Till.MENU[flavour]))
	assert(g.hint.text.contains(ice.Till.MENU[flavour]))
	var ticket:String=guest.ticket
	if stage!="film":
		press(KEY_1+(choice+1)%3)
		assert(ice.remaining==0.)
	await wait_for(1.22,2.5)
	if index<2:
		assert(ice.following.actor and ice.following.stop==1)
		assert(ice.following.actor.position.distance_to(guest.actor.position)>.9)
	var slot:int=w.session_slot
	if failed:w.session_slot=-1
	if index==1:tap(button)
	else:press(KEY_1+choice)
	assert(ice.remaining>0.)
	var overlaps:=0
	for i in 50:
		if ice.remaining>.39 and ice.remaining<.52:
			var cone:Vector3=ice.moving.position
			var first:=cone.distance_to(w.avatar.grip.contacts[".R"])
			var second:=cone.distance_to(guest.actor.grip.contacts[".R"])
			assert(first<.049 and second<.049)
			overlaps+=1
			print("CONTACT ",ice.remaining," ",first," ",second)
		await physics_frame
	assert(overlaps>=2)
	w.session_slot=slot
	if failed:
		book(97 if batch==1 else 106,index)
		print("ICE ROLLBACK PASS")
	else:
		book((101 if batch==1 else 110)+index*4,index+1)
		assert(g.summer.state.ledger[-1].contains(ice.Till.MENU[flavour]) and button.disabled)
		assert(guest.departing and guest.purchase and not ice.Till.sell(g,ticket,flavour))

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	if g.summer.film.scene_id!="":g.summer.film.finish()
	practice=g.orchard
	market=w.detail.market
	ice=g.ice
	cart=ice.road
	await wait_for(.6,PI)
	w.avatar.grip.modification_processed.connect(grip)
	match stage:
		"prepare":
			await walk_home()
			assert(g.save_progress())
		"film":
			await wait_for(1.,PI/2.)
			await push_to(cart.ends)
			await counter()
			for i in 3:await order()
			await wait_for(4.3,2.18)
			book(109,3)
		"home":
			check_lane()
			assert(not g.summer.state.has("ice") and not market.cart_at_market)
			await walk_home()
			await push_to(52.)
			w._open_menu()
			assert(not ice.rolling and Saves.restore().summer.ice.route==cart.code())
			book(100,0)
			print("ICE PARTIAL PASS")
		"market":
			assert(absf(cart.progress-52.)<.12)
			await push_to(cart.ends)
			book(100,0)
			await counter()
			await order(true)
			for i in 300:
				if ice.trays.visible:break
				await physics_frame
			assert(ice.trays.visible)
			press(KEY_2)
			await wait_for(.42,2.5)
			assert(ice.remaining>0.)
			display([0,2])
			w._open_menu()
			assert(not ice.busy() and not ice.guest.actor and not ice.following.actor)
			book(97,0)
			w._start_play()
			print("ICE CANCEL PASS")
			await order()
		"sell":
			book(101,1)
			assert(market.cart_at_market)
			w._open_menu()
			w._select(1)
			w._start_play()
			await wait_for(.6,2.53)
			assert(not ice.guest.actor and not ice.trays.visible and ice.Till.ticket(g).is_empty())
			w._open_menu()
			w._select(-1)
			w._start_play()
			await order()
			await order()
			await wait_for(3.6,2.62)
			assert(not ice.guest.actor and not ice.trays.visible and not ice.control.visible)
		"repeat":
			book(106,0)
			for i in 3:await order()
			book(118,3)
			assert(not ice.Till.may_open(g))
			print("ROTATING MENU PASS")
		"check":
			book(109,3)
			var data:=Saves.restore()
			data.summer.rewarded.erase("ice/1/2")
			assert(not Saves.valid(data))
			data=Saves.restore()
			data.summer.ice.route=9900
			assert(not Saves.valid(data))
			g.summer.time_jump()
			assert(not ice.Till.may_open(g))
			g.summer.time_jump()
			await wait_for(.4,2.44)
			assert(ice.control.visible)
			press(KEY_T)
			book(106,0)
			assert(not ice.Till.sell(g,"ice/1/1",1))
		_:quit(2);return
	print("ICE PASS ",stage)
	for sound in [ice.castors,ice.tap]:
		sound.stop()
		sound.stream=null
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	for i in 24:
		await process_frame
		OS.delay_msec(10)
	quit()

func check_lane():
	var space=w.get_world_3d().direct_space_state
	var person:=PhysicsShapeQueryParameters3D.new()
	var body:=PhysicsShapeQueryParameters3D.new()
	person.shape=w.player.get_child(0).shape
	body.shape=BoxShape3D.new()
	body.shape.size=Vector3(2.38,2.43,1.16)
	for probe in [person,body]:
		probe.exclude=[w.player.get_rid(),w.get_node("GlaceChassis").get_rid()]
	var route:Curve2D=cart.path
	var length:=route.get_baked_length()
	var seen:={}
	var hits:=0
	var waves:={}
	var tight:=INF
	var bad:=0
	var worst:=0.
	var cut:={}
	var route_steps:=0
	var last:=Vector2.ZERO
	var greatest:=0.
	var post_gap:=INF
	for i in ceili(length/.04)+1:
		var t:=minf(i*.04,length)
		var transform:=route.sample_baked_with_rotation(t,true)
		var centre:=transform.origin
		var helper:=centre-transform.x*1.5
		for k in w.detail.PATH_LIGHTS:
			var post:Vector2=w.detail.path_light(k)
			var local:Vector2=(post-centre).rotated(-transform.get_rotation()).abs()-Vector2(1.19,.58)
			post_gap=minf(post_gap,minf(local.max(Vector2.ZERO).length()-.1,post.distance_to(helper)-.43))
		if i>0:greatest=maxf(greatest,helper.distance_to(last))
		last=helper
		body.transform=Transform3D(Basis(Vector3.UP,PI-transform.get_rotation()),w._ground_point(centre.x,centre.y,1.42))
		person.transform=Transform3D(Basis.IDENTITY,w._ground_point(helper.x,helper.y,.99))
		for probe in [person,body]:
			var contacts=space.intersect_shape(probe,8)
			for row in contacts:
				hits+=1
				var id:=str(row.collider.get_path())+" "+str(row.shape)+" "+str(probe==person)
				if id not in seen:
					print("BLOCK ",t," ",centre," operator ",helper," ",id)
					seen[id]=1
		# Test each neighbour at 72 phases of their home circuit. The rectangle
		# includes the lamps, awning and tyres, plus the helper's shoulder radius.
		for n in w.npcs.size():
			var actor=w.npcs[n]
			var radius:float=actor.get("radius",1.3)
			if actor.home.distance_to(centre)>4.:continue
			for phase in 72:
				var point:Vector2=actor.home+radius*Vector2.from_angle(float(phase)*TAU/72.)
				point=ice.road.Route.pass_by(point,centre)
				var delta:Vector2=(point-centre).rotated(-transform.get_rotation())
				var box:Vector2=delta.abs()-Vector2(1.19,.58)
				var gap:float=minf(box.max(Vector2.ZERO).length()-.445,helper.distance_to(point)-.86)
				tight=minf(tight,gap)
				route_steps+=1
				if gap<waves.get(n,99.):waves[n]=gap
				if gap<0.:
					bad+=1
					if n not in cut:cut[n]=Vector2(t,t)
					else:cut[n].y=t
		if i==0 or i%500==0 or t==length:print("ROUTE ",t," ",centre," ",helper," ",body.transform.basis.get_euler())
	print("LAMP GAP ",post_gap)
	print("ENCOUNTERS ",route_steps," blocked ",bad," ",cut," closest margins ",waves)
	print("ROUTE SCAN ",length," m · points ",ceili(length/.04)+1," stride ",greatest," overlaps ",hits)
	assert(hits==0 and bad==0 and post_gap>.5 and tight>.1 and route_steps>50000)
