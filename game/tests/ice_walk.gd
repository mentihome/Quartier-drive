extends "res://tests/market_walk.gd"

var cart
var ice
var g
var stage:=OS.get_environment("PART")
var palms:=0
var error:=0.
var travelling:=false

func _initialize():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if Saves.benchmark or not FileAccess.file_exists("user://ice-test") or FileAccess.file_exists("user://atelier/bindings.json") or profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or FileAccess.file_exists("res://world/private_profiles.json"):quit(2);return
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func grip():
	if not travelling or cart.steps<.55:return
	var hands=w.avatar.grip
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
	assert(ice.control.visible and ice.control.get_global_rect().encloses(Rect2(ice.control.get_global_rect().get_center(),Vector2.ONE)))
	press(KEY_T)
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
	if cart.stopped:
		var chassis:Node3D=w.get_node("GlaceChassis")
		assert(chassis.position.distance_to(market.anchors["market/ice/dock"].position+Vector3.UP*.55)<.01)
		print("TRAVEL PASS")

func book(qf:int,sold:int):
	var v:=Saves.restore()
	assert(Saves.valid(v) and v.summer.step==0 and v.summer.club==250)
	assert(v.summer.wallet[0]==qf and v.summer.wallet[1]==100 and v.summer.ice.sold==sold)
	assert(g.summer.state.wallet[0]==qf and g.summer.state.ice.sold==sold)
	print("ICE BOOK ",qf," QF ",v.summer.ice)

func counter():
	await visit(Vector2(-14.62,-77.42),-1.25,.54)
	await visit(ice.STALL,2.68,.45)
	await wait_for(.64,2.55)
	print("COUNTER ",pos()," ",ice.control.visible," ",g.hint.text)
	assert(ice.control.visible)
	var slot:int=w.session_slot
	w.session_slot=-1
	press(KEY_T)
	assert(g.summer.state.ledger.is_empty())
	book(100,0)
	w.session_slot=slot
	press(KEY_T)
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
	var index:int=guest.buyer
	var flavour:int=ice.Till.ORDERS[index]
	assert(g.hint.text.contains(ice.Till.MENU[flavour]))
	var ticket:String=guest.ticket
	press(KEY_1+(flavour+1)%3)
	assert(ice.remaining==0.)
	var slot:int=w.session_slot
	if failed:w.session_slot=-1
	press(KEY_1+flavour)
	assert(ice.remaining>0.)
	await wait_for(1.68,2.5)
	w.session_slot=slot
	if failed:
		book(97,index)
		print("ICE ROLLBACK PASS")
	else:
		book(101+index*4,index+1)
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
		"home":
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
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	for i in 10:await process_frame
	quit()
