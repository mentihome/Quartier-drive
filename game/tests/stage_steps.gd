extends "res://tests/world_corridor.gd"

const Stride = preload("res://scripts/stride_contact.gd")

# Walk straight up the centre of the steps, then reverse off the deck.
# 30 Hz, using the same controller and capsule as a normal walk.
func run():
	await start()
	summer.film.finish()
	w.heading = 0.
	w.detail.stage(-31, 1)
	var stage: Vector3 = w._ground_point(-31, 1)
	var stance: Stride
	for node in w.avatar.skeleton.get_children():
		if node is Stride: stance = node
	assert(stance)
	var levels := {}
	var planted := 0
	var peak := 0.
	# A full stride can skip a tread. Offset the initial footfall and
	# check all three support heights across both complete traversals.
	for start_z in [-3.34, -3.48]:
		w.player.position = w._ground_point(-31, start_z, .91)
		w.avatar.rotation.y = PI
		for i in 12: await process_frame
		for i in 192:
			w.move_touch = Vector2(0, .34 if i < 86 else (-.34 if i >= 96 and i < 182 else 0.))
			await process_frame
			var rise: float = w.player.position.y - .85 - stage.y
			peak = maxf(peak, rise)
			if i == 92:
				assert(w.player.is_on_floor() and w.player.position.z > stage.z - 1.65)
				assert(absf(rise - .60) < .01)
			for leg in stance.legs:
				if not leg.planted or leg.influence < .95: continue
				var z: float = leg.surface.z - stage.z
				if z < -2.76 or z > -1.76: continue
				var step := roundi((z + 2.6) / .34) + 1
				assert(absf(leg.surface.y - stage.y - step * .20) < .003)
				assert(leg.normal.dot(Vector3.UP) > .99)
				levels[step] = true
				planted += 1
		assert(w.player.is_on_floor() and w.player.position.z < -3.0)
		assert(absf(w.player.position.y - .85 - stage.y) < .02)
	assert(levels.has_all([1,2,3]) and peak < .65)
	print("STEPS PASS ", levels, " planted ", planted, " peak ", peak)
	w.queue_free()
	await process_frame
	quit()
