extends "res://tests/wash_walk.gd"
## Stage the obstruction, then use the regular PC and touch driver against
## the actual parking space. No extra physics world or duplicated car.
func road(car,bay:Vector3):
	# Sweep the full-size body on the regular map with the player at
	# the sign. At the turn the tyres must stay inside the kerb and
	# the front inner wheel must turn more sharply than the outer one.
	var entry:Transform3D=car.pose_at(car.LANE)
	var street:=Vector2(-11.58,-89.).direction_to(Vector2(-12.59,-84.86))
	assert(Vector2(entry.basis.x.x,entry.basis.x.z).normalized().dot(street)>.999)
	var peak:=0.
	var kerb:=INF
	var previous:Vector3=entry.origin
	for i in range(501):
		var remaining:float=car.LANE*(1.-i/500.)
		car.place(remaining)
		assert(car.position.distance_to(previous)<.03 and car.clear_at(car.transform))
		previous=car.position
		var steer:=[0.,0.]
		for wheel:Node3D in car.wheels:
			var p:=wheel.global_position
			# Outside edge of the 5 m residential bend from arrival.gd.
			var offset:=Vector2(p.x,p.z)-Vector2(-12.59,-84.86)
			var outward:=Vector2(-1.02,2.55).normalized()
			var space:=2.5-offset.dot(outward)
			kerb=minf(kerb,space)
			assert(space>.16)
			var floor_y:float=w._height(p.x,p.z)+lerpf(.18,.15,smoothstep(3.,5.,remaining))
			peak=maxf(peak,absf(p.y-car.WHEEL-floor_y))
			assert(absf(wheel.position.y-car.WHEEL)<.11)
			if wheel.position.x>0.:
				steer[int(wheel.position.z>0.)]=wheel.basis.z.x
			else:
				assert(wheel.basis.z.x<=.001)
				if i==250:assert(wheel.basis.z.x<-.15)
		if i==250:assert(steer[0]>steer[1] and steer[1]>.29)
		if i==0 or i==500:assert(steer==[0.,0.])
	assert(peak<.001 and car.position.is_equal_approx(bay))
	print("WASH ROAD PASS · 501 poses, four hubs, inner steering, peak ",peak," kerb ",kerb)

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	if g.summer.film.scene_id!="":g.summer.film.finish()
	job=g.wash
	var car=job.car
	var bay:Vector3=w.detail.market.anchors["market/wash/car"].global_position
	var slot:int=w.session_slot
	w.player.position=w._ground_point(job.BOARD.x,job.BOARD.y,.92)
	await wait_for(.4,1.)
	road(car,bay)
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
	await finish_wash()
