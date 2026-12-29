extends "res://tests/world_corridor.gd"

# One arrival in M15 with the standard shoulder camera and virtual joystick.
func run():
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	await start()
	summer.film.finish()
	summer.state.step=32
	summer.state.minutes=1140
	summer.state.choices["M12-build"]="Kleine Bühne"
	summer.state.choices["M14-game"]="band"
	summer.refresh()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(0)
	w.heading=PI/2
	w.pitch=-.17
	w.player.position=w._ground_point(-14.2,-10,.9)
	for tick in 50:await physics_frame
	for goal in [Vector2(-18,-10),Vector2(-21,-7),Vector2(-23.5,-4),Vector2(-23.55,-1.36),Vector2(-27.95,-3),Vector2(-30.67,-4.3),Vector2(-32.69,-5.3),Vector2(-32.69,-2),Vector2(-32.69,.38)]:
		for tick in 480:
			var d:Vector2=goal-Vector2(w.player.position.x,w.player.position.z)
			if d.length()<.12:break
			w.heading=lerp_angle(w.heading,atan2(-d.x,-d.y),.033)
			w.move_touch=d.normalized().rotated(w.heading)*.253
			await physics_frame
		print("WALK ",goal," ",w.player.position)
		assert(goal.distance_to(Vector2(w.player.position.x,w.player.position.z))<.18)
	w.move_touch=Vector2.ZERO
	for tick in 170:
		w.heading=lerp_angle(w.heading,-2.05,.015)
		await physics_frame
	assert(w.player.is_on_floor() and absf(w.player.position.y-.85-w.detail.stage_stairs.base.y-.6)<.05)
	print("DUSK WALK PASS ",Engine.get_process_frames())
	w.queue_free()
	for tick in 4:await process_frame
	quit()
