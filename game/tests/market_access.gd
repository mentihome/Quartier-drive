extends "res://tests/market_walk.gd"

func run():
	assert("--market-zone" in OS.get_cmdline_user_args())
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	await wait_for(.6,-1.8)
	practice=w.get_node("MarketPractice")
	market=w.detail.market
	var lane:=[Vector2(-10.5,-54.9),Vector2(-11.5,-32.6),Vector2(-12.5,-10.6),Vector2(-12.9,12.2)]
	# Follow the same four spur roads in both directions without resetting the player.
	for row in 4:
		var entry:Vector2=lane[row]
		await visit(entry,PI)
		for side in ["a","b"]:
			var id:="%02d%s"%[row+1,side]
			var prefix:="garden/"+id
			var point:Vector3=market.anchors[prefix+"/approach"].position
			var along:=entry+Vector2(1.,-.294)*minf(point.x-entry.x,16.)
			await visit(along,-PI/2)
			await visit(Vector2(point.x,point.z),PI)
			await wait_for(.18,PI)
			assert(practice.target==id and not practice.button.disabled)
			for j in 18:
				var apple:Marker3D=market.anchors[prefix+"/pick/"+str(j)]
				assert(apple.global_position.y>point.y+.4 and apple.global_position.y<point.y+2.)
			for state in ["picked","growing","ripe"]:
				market.set_fruit(id,0,state)
				assert(market.states[id][0]==state)
				if DisplayServer.get_name()=="headless":continue
				var radius:float=market.fruit[id][0].multimesh.get_instance_transform(0).basis.x.length()
				assert(is_equal_approx(radius,{"picked":0.,"growing":.42,"ripe":1.}[state]))
			for count in [18,6,0]:
				market.fill(id,count)
				assert(market.baskets[id][0].multimesh.visible_instance_count==count)
			print("GARDEN ",id," PASS")
			if id=="01a":
				act()
				await wait_for(.38,0.)
				assert(market.states[id][2]=="picked")
			elif id=="04b":
				for i in 6:
					act()
					await wait_for(1.08,PI)
				act()
				await wait_for(1.15,PI)
				assert(practice.phase=="carry")
			await visit(along,0.)
			if id=="01a":
				await wait_for(.2,0.)
				assert(market.states[id][2]=="ripe" and practice.count==0 and practice.garden=="")
				print("CANCEL PASS")
			await visit(entry,PI/2)
	for i in [2,1,0]: await visit(lane[i],0.)
	await visit(Vector2(-9.6,-65),0.)
	await visit(Vector2(-11.5,-68.9),.92)
	await visit(Vector2(-14.38,-72.46),1.45)
	await wait_for(.3,1.5)
	assert(practice.garden=="04b" and practice.phase=="carry")
	act()
	await wait_for(1.1,1.5)
	assert(practice.phase=="done" and practice.count==6)
	assert(practice.anchor("basket").position.is_equal_approx(market.anchors["market/apple/table"].position))
	print("LONG CARRY PASS")
	for key in ["apple","ice","wash"]:
		for p in market.ROUTES[key]: await visit(p,0.)
		print("QUEUE ",key," PASS")
	await visit(Vector2(-8.,-79.7),-PI/2)
	await visit(Vector2(-6.4,-80.6),-PI/2)
	var chassis:StaticBody3D=w.get_node("GlaceChassis")
	for dock in [false,true]:
		market.dock_cart(dock)
		await wait_for(.2,0.)
		var mark:String="dock" if dock else "home"
		assert(chassis.position.is_equal_approx(market.anchors["market/ice/"+mark].position+Vector3.UP*.55))
	for touch in [true,false]:
		await trial("apple",market.STAND,Vector2.LEFT,.56,touch)
		await trial("cart",market.CART,Vector2.LEFT,.4,touch)
		await trial("reel",market.REEL,Vector2.UP,.285,touch)
		await trial("trunk",market.GARDENS["01a"],Vector2.DOWN,.168,touch)
	assert(failures==0 and results==8)
	# The loading fallback must find space outside the new fixed fixtures.
	for site in [market.STAND,market.REEL,market.GARDENS["01a"],market.GARDENS["04b"]]:
		var saved:Vector3=market.ground(site,.95)
		var recovered:Vector3=w.detail.solids.restore_position(saved)
		assert(recovered.distance_to(saved)<2.4)
		assert(not w.detail.solids._overlaps(recovered,.39))
	# Existing parked cars are unchanged. Test all four bay centrelines against
	# the decoration collision layer, independent of the positions of the cars.
	for bay in 4:
		for step in 26:
			var p:=Vector3(-7.5+.25*step,0.,-82.425+3.55*bay)
			assert(not w.detail.solids._overlaps(p,.97))
	print("BAYS AND RESTORE PASS")
	print("MARKET ACCESS PASS")
	w.queue_free()
	for i in 4:await process_frame
	quit()
