extends "world_corridor.gd"

func run():
	await start()
	summer.film.finish()
	summer.state.step=32
	summer.refresh()
	var g=w.detail.gardens
	var solids=w.detail.solids
	for center in [g.OVEN,g.SPA,g.PEN,g.SWING+Vector2(.72,0),g.SPA-Vector2(3.94,0),g.OVEN+Vector2(-3.55,1.22)]:
		assert(solids._overlaps(g.ground(center),.1))
	for i in g.TOUCH.size():
		var pos:Vector3=g.ground(g.TOUCH[i],.91)
		assert(not solids._overlaps(pos,.49),"Blocked garden approach %d"%i)
		w.player.position=pos
		for tick in 4:await physics_frame
		var c:Dictionary=game.nearest()
		assert(c.get("kind")=="garden" and c.index==i,str(c))
		w._do_action()
		await physics_frame
		match i:
			0:assert(g.baking>0. and g.pie.visible)
			1:
				assert(g.jets)
				w._do_action()
				assert(not g.jets)
			2:assert(g.eating>0.)
			3:assert(g.push>8.)
			4:assert(g.pouring>0.)
	for tick in 590:await physics_frame
	assert(g.push==0. and not g.feed.visible and g.bloom>0. and not g.spray.emitting)
	assert(g.baking==0. and g.pie.visible and summer.current()[0]=="M15")
	print("GARDEN ACTIONS PASS")
	w.queue_free()
	for tick in 4:await process_frame
	quit()
