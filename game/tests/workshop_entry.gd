extends "res://tests/world_corridor.gd"

func run():
	await start()
	await walk(Vector2(-12.9,-10))
	var threshold:Vector3=w.detail.workshop_threshold
	assert(threshold.is_finite())
	var original:Vector3=game.doors[2].pos
	assert(Vector2(original.x,original.z)==Vector2(-8,-10))
	assert(original.distance_to(threshold)>3.2)
	for point:Vector3 in [original,threshold.lerp(original,.11)]:
		await walk(Vector2(point.x,point.z))
		var action:Dictionary=game.nearest()
		assert(action.kind=="door" and action.index==2)
		var before:Vector3=w.player.position
		game.interact()
		assert(game.zone=="room2")
		await physics_frame
		game.interact()
		assert(game.zone=="outside")
		assert(before.slide(Vector3.UP).distance_to(w.player.position.slide(Vector3.UP))<.1)
		await physics_frame
	print("WORKSHOP PASS · both entrances and returns")
	w.queue_free()
	await process_frame
	quit()
