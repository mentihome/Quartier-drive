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
	# Load a crate dropped by a pre-fix build. Do not rewrite either slot file
	# on menu entry. Only a subsequent save may persist the repaired height.
	var old:Vector3=w._ground_point(-8.013,-69.066,.275)
	var box:Dictionary=game.items[0]
	box.node.position=old
	box.node.rotation.y=PI*.5
	assert(game.save_progress())
	var path:String=game.Saves.PATH
	var saved:=FileAccess.get_file_as_bytes(path)
	var backup:=FileAccess.get_file_as_bytes(path+".bak")
	assert(not saved.is_empty() and not backup.is_empty())
	w.queue_free()
	await process_frame
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 24:await physics_frame
	box=w.life.items[0]
	var p:Vector3=box.node.position
	assert(absf(p.x-old.x)<.001 and absf(p.z-old.z)<.001 and p.y>old.y+.12)
	assert(absf(p.y-box.size.y*.5-w.detail.arrival.surface_y(p))<.001)
	assert(absf(box.node.rotation.y-PI*.5)<.001 and w.life.held==-1)
	assert(saved==FileAccess.get_file_as_bytes(path) and backup==FileAccess.get_file_as_bytes(path+".bak"))
	print("GARAGE FLOOR PASS · 20 samples, lawn, standing, walking and saved crate")
	w.queue_free()
	for i in 4:await process_frame
	quit()
