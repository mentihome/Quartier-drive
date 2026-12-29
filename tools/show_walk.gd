extends "res://tests/world_corridor.gd"

# Empty profile only. Start on the centre line and climb using the virtual stick.
func run():
	assert(not FileAccess.file_exists("res://world/private_profiles.json"))
	await start()
	summer.film.finish()
	summer.state.step=32
	summer.state.minutes=1130
	summer.state.choices["M12-build"]="Grosse Bühne"
	summer.state.choices["M14-game"]="band"
	summer.refresh()
	w.detail.weather.mode=1
	w.detail.weather.set_quality(0)
	w.heading=PI
	w.pitch=-.18
	w.player.position=w._ground_point(-32.69,-8.3,.9)
	for tick in 540:
		w.move_touch=Vector2(0,-.34) if tick>=42 and w.player.position.z<.34 else Vector2.ZERO
		if tick>460:w.heading-=.008
		await physics_frame
	print("STAGE ARRIVAL ",w.player.position," ",w.player.is_on_floor())
	assert(w.player.position.z>.2 and w.player.is_on_floor())
	assert(absf(w.player.position.y-.85-w.detail.stage_stairs.base.y-.6)<.05)
	print("RAMP WALK PASS")
	w.queue_free()
	for tick in 4:await process_frame
	quit()
