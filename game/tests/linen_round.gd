extends "res://tests/wash_walk.gd"
## Walk the regular interiors and shared line. Each phase boots in its own
## process with the same disposable profile.
var stage_linen:=OS.get_environment("LINEN_STAGE")
var service
const HOME:=Vector2(-5.18,-54.1)
const STAIRS:=Vector2(-86.4,2.45)
const SHELF:=Vector2(-90.,-.94)
const EXIT:=Vector2(-90.,3.64)
const BASKET:=Vector2(-1.24,-12.91)

func use(kind:String):
	await wait_for(.26,w.heading)
	var c:Dictionary=g.nearest()
	print("NEAR ",pos()," ",g.zone," ",g.cellar," ",g.held," ",c.get("kind")," ",c.get("name"))
	assert(c.get("kind")==kind)
	press(KEY_E)
	await wait_for(.4,w.heading)

func downstairs(home:=0):
	await visit(HOME if home==0 else Vector2(-6.3,-32.1),-1.57)
	await use("door")
	assert(g.zone=="room"+str(home) and not g.cellar)
	await visit(STAIRS,-1.57)
	await show("stairs")
	await use("linen")
	assert(g.cellar and g.room_index==home and g.zone=="room"+str(home))
	await visit(SHELF,0.)
	await wait_for(.53,0.)
	await show(stage_linen+"-shelf")

func street(home:=0):
	await visit(EXIT,PI)
	await use("exit")
	assert(not g.cellar and g.zone=="room"+str(home))
	await visit(EXIT,1.69)
	await use("exit")
	assert(g.zone=="outside" and w.player.position.y<20.)

func peg(index:int,reverse:=false):
	var yaw:=0. if reverse else PI
	await visit(Vector2(-.1+index*.7,-11.34 if reverse else -12.64),yaw,.75)
	await wait_for(.3,yaw)
	assert(g.nearest().index==index)
	await use("linen")
	assert(service.moving==index)
	for step in 32:
		if service.elapsed>=.58:break
		await process_frame
	assert(service.facing and service.moving==index)
	await process_frame
	if index in [0,1]:await show(stage_linen+("-take-" if service.taking else "-peg-")+str(index))
	var hand=w.avatar.grip
	for id in [".R",".L"]:
		assert(hand and hand.contacts.has(id))
		var first:bool=(id==".R")!=reverse
		var clip=service.line.pins[index].get_child(0 if first else 2)
		var gap:float=hand.contacts[id].distance_to(clip.global_position)
		print("PEG GAP ",index," ",id," ",gap)
		assert(gap<.04)
	await wait_for(.72,yaw)
	assert(service.moving==-1)

func take_load():
	await use("linen")
	assert(g.dialog_open)
	for b in g.dialog_box.get_children():
		if b is Button and b.text=="Korb mitnehmen":
			tap(b)
			break
	await wait_for(1.15,0.)
	assert(g.held==service.Order.SLOT)
	await show(stage_linen+"-load")
	await process_frame
	var root_mesh=g.items[service.Order.SLOT].node.get_child(0)
	for id in [".L",".R"]:
		var centre:Vector3=root_mesh.to_global(Vector3(.225 if id==".R" else -.225,.14,0.))
		var gap:float=w.avatar.grip.contacts[id].distance_to(centre)
		print("BASKET GAP ",id," ",gap)
		assert(gap<.04)

func bad_saves():
	var saved:Dictionary=Saves.restore()
	assert(Saves.valid(saved))
	for field in ["selected","held","cellar","towels","home","day","objects","place"]:
		var bad:=saved.duplicate(true)
		var row:Dictionary=bad.summer.laundry.load
		match field:
			"selected":bad.selected=5
			"held":bad.held=-1
			"cellar":bad.location=["outside",0,1,0]
			"towels":row.towels=[0,0,0,1]
			"home":row.home=4
			"day":row.day=bad.summer.day+1
			"objects":bad.objects.erase("linen")
			"place":row.place="back"
		assert(not Saves.valid(bad))
	var legacy:=saved.duplicate(true)
	legacy.erase("cellar")
	legacy.objects.erase("linen")
	legacy.summer.erase("laundry")
	assert(not Saves.valid(legacy))
	legacy.held=-1
	assert(Saves.valid(legacy))
	print("LINEN VALIDATION PASS")

func second_home(s:Dictionary):
	w._open_menu()
	w._select(1)
	w._start_play()
	assert(w.selected==2)
	await visit(Vector2(-10.5,-54.9),1.7)
	await visit(Vector2(-11.5,-32.6),PI)
	await downstairs(1)
	await take_load()
	assert(service.Order.current(g).home==1)
	await street(1)
	await visit(Vector2(-11.5,-32.6),1.7)
	await visit(Vector2(-12.5,-10.6),PI)
	await visit(Vector2(-4.2,-13.04),-1.57)
	await visit(BASKET,-2.1)
	await use("linen")
	# A story boundary holds the clock at 19:59. Drying must still finish.
	s.minutes=1199
	await wait_for(.76,PI)
	await visit(Vector2(-1.36,-11.24),0.)
	await visit(Vector2(-.1,-11.34),0.)
	await use("linen")
	w._open_menu()
	assert(service.moving==-1 and service.Order.remaining(service.Order.current(g))==4)
	w._start_play()
	w.detail.weather.mode=2
	w.detail.weather.minute=-1
	await wait_for(.4,0.)
	assert(w.detail.weather.wet)
	for i in 4:await peg(i,true)
	assert(not service.Order.peg(g,3,service.base()))
	await wait_for(12.5,0.)
	assert(not service.Order.peg(g,3,service.base()))
	await wait_for(12.5,0.)
	assert(s.minutes==1199)
	for i in [3,2,1,0]:await peg(i,true)
	await visit(Vector2(-1.36,-11.24),0.)
	await visit(BASKET,1.57)
	await use("linen")
	assert(g.held==service.Order.SLOT)
	await visit(Vector2(-4.2,-13.04),1.57)
	await visit(Vector2(-12.5,-10.6),1.57)
	await visit(Vector2(-11.5,-32.6),0.)
	await downstairs(1)
	await use("linen")
	assert(g.held==-1 and service.Order.current(g).is_empty() and g.tips.bond(g,1).trust==1)
	print("SECOND HOUSE PASS")

# Additional isolated rig check. Only the approach and an empty load are
# staged. The same collision sweep, arm solver and input as in both rounds run.
func cast_grips():
	for role in 6:
		w._open_menu()
		w._select(role-w.selected)
		w._start_play()
		w.player.position=w._ground_point(-.1,-12.81,1.)
		w.player.velocity=Vector3.ZERO
		g.summer.state.laundry={"last":[0,0,0,0],"load":{"home":0,"role":role,"place":"line","day":1,"towels":[0,0,0,0]}}
		service.item.zone="outside"
		service.item.node.position=service.base()
		service.draw()
		await wait_for(.61,PI)
		print("CLIP ROLE ",role)
		await peg(0)
		assert(service.Order.remaining(service.Order.current(g))==3)
		g.summer.state.erase("laundry")
		service.draw()
	print("SIX RIGS PASS")

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	if stage_linen in ["accept","rigs"]:w._select(1)
	w._start_play()
	g=w.life
	practice=g.orchard
	service=g.linen
	if g.summer.film.scene_id!="":g.summer.film.finish()
	await wait_for(.36,0.)
	var s:Dictionary=g.summer.state
	var order=service.Order
	assert(w.selected==(2 if stage_linen=="verify" else 1) and s.wallet[1]==100 and s.step==0)
	match stage_linen:
		"rigs":
			await cast_grips()
		"accept":
			assert(order.current(g).is_empty() and order.ready(g,0))
			await visit(Vector2(-10.5,-54.9),-1.7)
			await downstairs()
			await take_load()
			assert(order.current(g).home==0 and order.current(g).place=="out")
			bad_saves()
			assert(g.Saves.restore().cellar and g.Saves.restore().held==order.SLOT)
			w._open_menu()
			w._select(1)
			assert(w.selected==1)
			print("CELLAR TAKE PASS")
		"hang":
			assert(g.cellar and g.held==order.SLOT)
			await street()
			await visit(Vector2(-10.5,-54.9),1.7)
			await visit(Vector2(-11.5,-32.6),PI)
			await visit(Vector2(-12.5,-10.6),PI)
			await visit(Vector2(-4.2,-13.04),-1.57)
			await visit(BASKET,-2.1)
			await use("linen")
			assert(g.held==-1 and order.current(g).place=="line")
			await wait_for(.76,PI)
			await peg(0)
			await peg(1)
			await show("half")
			assert(order.remaining(order.current(g))==2)
			w._open_menu()
			w._select(1)
			w._start_play()
			assert(not order.assigned(g))
			assert(not order.peg(g,3,service.base()))
			w._open_menu()
			w._select(-1)
			w._start_play()
			assert(order.assigned(g))
			print("HALF LINE PASS")
		"dry":
			assert(order.remaining(order.current(g))==2)
			await peg(2)
			await peg(3)
			assert(not order.peg(g,3,service.base()))
			await show("damp")
			await wait_for(12.3,PI)
			await show("dry")
			for i in [3,2,1,0]:await peg(i)
			assert(order.complete(order.current(g)) and g.held==-1)
			await visit(BASKET,1.57)
			await use("linen")
			assert(order.current(g).place=="back" and g.held==order.SLOT)
			await wait_for(1.,1.57)
			print("DRY AND FOLD PASS")
		"return":
			assert(g.held==order.SLOT and order.current(g).place=="back")
			await visit(Vector2(-4.2,-13.04),1.57)
			await visit(Vector2(-12.5,-10.6),1.57)
			await visit(Vector2(-11.5,-32.6),0.)
			await visit(Vector2(-10.5,-54.9),0.)
			await downstairs()
			var slot:int=w.session_slot
			w.session_slot=-1
			await use("linen")
			assert(g.held==order.SLOT and order.assigned(g) and g.tips.bond(g,0).is_empty())
			w.session_slot=slot
			await use("linen")
			assert(g.held==-1 and order.current(g).is_empty() and g.tips.bond(g,0).trust==1)
			assert(not order.deliver(g,0,service.LAUNDRY))
			print("LAUNDRY RETURN PASS")
		"restore":
			assert(g.cellar and g.held==-1 and g.tips.bond(g,0).trust==1)
			assert(order.current(g).is_empty() and not order.ready(g,0))
			for i in 6:assert(s.wallet[i]==100)
			await street()
			assert(g.mission==0 and not g.items[1].done and g.items[1].zone=="room0")
			for i in 4:g.summer.time_jump()
			assert(order.ready(g,0))
			print("LAUNDRY RESTORE PASS")
		"second":
			await second_home(s)
		"verify":
			assert(g.cellar and g.room_index==1 and g.held==-1)
			assert(g.tips.bond(g,1).trust==1 and not order.ready(g,1))
			assert(order.current(g).is_empty() and order.ready(g,0))
			for i in 6:assert(s.wallet[i]==100)
			print("SECOND RESTORE PASS")
		_:
			quit(2)
			return
	assert(s.wallet[1]==100)
	print("LINEN PASS ",stage_linen," ",s.get("laundry",{}))
	await finish_wash()
