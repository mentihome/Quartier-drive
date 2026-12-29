extends "res://tests/ice_walk.gd"
## Stage the obstruction, then use the regular PC and touch driver against
## the actual parking space. No extra physics world or duplicated car.
func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	if g.summer.film.scene_id!="":g.summer.film.finish()
	var job=g.wash
	var car=job.car
	var bay:Vector3=w.detail.market.anchors["market/wash/car"].global_position
	var slot:int=w.session_slot
	w.player.position=w._ground_point(job.BOARD.x,job.BOARD.y,.92)
	await wait_for(.4,1.)
	w.session_slot=-1
	press(KEY_V)
	await wait_for(.2,1.)
	assert(car.visible and car.position.is_equal_approx(bay) and not job.arriving and job.Order.read(g).is_empty())
	w.session_slot=slot
	tap(job.control)
	await wait_for(.25,1.)
	assert(job.arriving and car.visible)
	w.player.position=w._ground_point(-8.,bay.z,.96)
	await wait_for(3.2,1.)
	var stopped:float=car.left
	assert(job.arriving and stopped>6.29 and absf(car.position.x-w.player.position.x)>2.43)
	await wait_for(.38,1.)
	assert(stopped==car.left and car.speed==0.)
	await visit(Vector2(-8.,-79.64),PI)
	await wait_for(5.,PI)
	assert(not job.arriving and car.position.is_equal_approx(bay))
	print("LANE PASS · stopped at ",stopped," m, resumed at ",car.position)
	for touch in [false,true]:
		await trial("wash-tail",Vector2(bay.x,bay.z),Vector2.RIGHT,2.12,touch)
		await trial("wash-door",Vector2(bay.x,bay.z),Vector2.UP,.93,touch)
	assert(results==4 and failures==0)
	# Pass the back of the car and the reel, then walk the second garage
	# approach and the location used by the police in N03.
	await visit(Vector2(-3.,-79.7),PI)
	await visit(Vector2(-1.34,-78.85),-1.58)
	await visit(Vector2(-8.,-78.),1.57)
	await visit(job.tool(),-.75)
	await wait_for(.45,0.)
	press(KEY_V)
	await wait_for(1.15,0.)
	assert(job.holding and w.avatar.grip.weight>.9)
	w._open_menu()
	w._select(1)
	w._start_play()
	await wait_for(.4,0.)
	assert(not job.control.visible and not job.holding)
	assert(not job.Order.rinse(g,2) and not job.Order.accept(g) and not job.Order.settle(g,1))
	w._open_menu()
	w._select(-1)
	w._start_play()
	await wait_for(.43,0.)
	assert(job.control.visible)
	var before:Dictionary=g.Saves.restore()
	w.session_slot=-1
	assert(not job.Order.rinse(g,2) and job.progress()==0)
	w.session_slot=slot
	assert(g.Saves.restore()==before)
	for key in ["clean","day","number","worker","paid"]:
		var corrupt:=before.duplicate(true)
		corrupt.summer.car_wash[key]=1 if key=="paid" else 1.25
		assert(not g.Saves.valid(corrupt))
	for id in ["car_wash/1","car_wash/01","car_wash/-1","car_wash/2","car_wash/1/b"]:
		var corrupt:=before.duplicate(true)
		corrupt.summer.rewarded[id]=true
		assert(not g.Saves.valid(corrupt))
	assert(g.Saves.valid(before))
	print("WASH TRAFFIC PASS · four impacts, sign, second garage, N03, switch, interrupted wash, invalid receipts")
	w.queue_free()
	for i in 8:await process_frame
	quit()
