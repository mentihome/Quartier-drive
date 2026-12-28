extends "res://tests/chapter_one.gd"

func run():
	Engine.physics_ticks_per_second=60
	await start()
	s.film.finish()
	w.player.position=w._ground_point(-12,-46,.9)
	w.heading=PI
	for i in 12:await physics_frame
	var first:Vector3=w.player.position
	w.move_touch=Vector2.UP*.45
	await physics_frame
	assert(w.player.velocity.z>0. and w.player.velocity.z<1.)
	for i in 9:await physics_frame
	assert(absf(w.player.velocity.z-1.575)<.02)
	w.move_touch=Vector2.UP
	g.sprint=true
	for i in 16:await physics_frame
	assert(absf(w.player.velocity.z-5.5)<.02)
	w.move_touch=Vector2.DOWN
	await physics_frame
	assert(w.player.velocity.z>4. and w.player.velocity.z<5.5)
	for i in 19:await physics_frame
	assert(w.player.velocity.z< -5.3)
	g.sprint=false
	w.move_touch=Vector2.ZERO
	var brake:Vector3=w.player.position
	for i in 15:await physics_frame
	var stopped:Vector3=w.player.position
	assert(brake.distance_to(stopped)>.15 and brake.distance_to(stopped)<.45)
	assert(absf(w.player.velocity.z)<.01 and w.avatar.pace<.05)
	w.move_touch=Vector2.UP
	for i in 15:await physics_frame
	g.journal()
	var pause:Vector3=w.player.position
	for i in 30:await physics_frame
	assert(pause.distance_to(w.player.position)<.01 and pause.distance_to(first)>.25)
	g.close_dialog()
	var wall:=StaticBody3D.new()
	w.add_child(wall)
	wall.position=pause+Vector3(0,0,1.1)
	var collider:=CollisionShape3D.new()
	collider.shape=BoxShape3D.new()
	collider.shape.size=Vector3(3,4,.2)
	wall.add_child(collider)
	w.move_touch=Vector2.UP
	for i in 40:await physics_frame
	assert(w.player.position.z<pause.z+.95 and w.avatar.pace<.05)
	assert(w.player.position.z>pause.z+.25)
	print("STRIDE PASS · analog, sprint, reversal, braking, dialogue, blocked feet")
	w.queue_free()
	for i in 3:await process_frame
	quit()
