extends "world_corridor.gd"

# Test the actual garage bays, not just the road leading to them.
func run():
	await start()
	summer.film.finish()
	var ground = w.avatar.ground
	for z in [-82.425, -78.875, -75.325, -71.775, -73.]:
		for x in [-6.8, -6., -3., -1.3]:
			var p:Vector3 = w._ground_point(x,z)
			var lift:float = ground.lift(p,p.y)
			var surface:float = w.detail.arrival.surface_y(p)
			assert(absf(surface-p.y-.168)<.008)
			assert(p.y+lift>=surface-.001)
			if x>=-3.:assert(absf(lift-.168)<.008)
			assert(is_zero_approx(ground.lift(p,p.y+.24)))
			assert(w.sound.surface(p)=="asphalt")
	# Near the junction the older street crosses above the new mesh.
	var overlap:Vector3 = w._ground_point(-6.8,-78.875)
	assert(absf(ground.lift(overlap,overlap.y)-.20262)<.002)
	var lawn:Vector3 = w._ground_point(-4,-66.)
	assert(is_zero_approx(ground.lift(lawn,lawn.y)))
	assert(w.sound.surface(lawn)=="grass")
	# Use the same spot as the rear camera in the M15 comparison.
	w.player.position=w._ground_point(-6,-73,.91)
	for i in 36:await physics_frame
	assert(w.player.is_on_floor())
	var terrain:float=w._height(w.player.position.x,w.player.position.z)
	assert(absf(w.player.position.y-terrain-.85)<.012)
	var origin_height:float=w.avatar.model.global_position.y-terrain
	assert(absf(origin_height-.168)<.012)
	w.move_touch=Vector2.RIGHT.rotated(w.heading)
	for i in 55:
		await physics_frame
		var p:Vector3=w.player.position
		assert(w.player.is_on_floor() and absf(w.avatar.model.global_position.y-w._height(p.x,p.z)-.168)<.017)
	w.move_touch=Vector2.ZERO
	assert(w.player.position.x>-4.25)
	print("GARAGE FLOOR PASS · 20 samples, lawn, standing and walking")
	w.queue_free()
	for i in 4:await process_frame
	quit()
