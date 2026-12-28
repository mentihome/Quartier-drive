extends "res://tests/chapter_one.gd"

# Follow the live objective from a fresh save. No mission, player position,
# clock, match result or inventory is set by the driver.
func run():
	await first_contact()
	await assemble_club()
	for i in 2: await action()
	await walk(Vector2(-21,-7))
	await walk(Vector2(-24,-4))
	await action()
	for i in 3: await action()
	assert(s.film.scene_id=="C03")
	while s.film.scene_id!="": await process_frame
	for i in 3: await action()
	assert(s.current()[0]=="M05")
	# Cross the checkpoint course and play the first derby.
	await walk(Vector2(-37,-6))
	await walk(Vector2(-30,-15))
	for i in 3: await action()
	assert(s.current()[0]=="M06")
	await action()
	await play_derby()
	await follow_clues()
	await restart()
	assert(s.current()[0]=="M11" and s.state.step==28)
	print("M01-M10 PLAYTHROUGH PASS")
	w.queue_free()
	await process_frame
	quit()

func play_derby():
	var f=g.football
	assert(f.squad and f.CENTER==f.HOME)
	assert(s.film.ball.get_child(0).mesh==f.ball.mesh)
	for goal in 3:
		w.move_touch=Vector2.UP
		for i in 12: await physics_frame
		if w.avatar.model and w.avatar.model.get_meta("slot")=="adult0":
			assert(w.avatar.uniform_on and f.squad.players[0].uniform_on and not f.opponent.uniform_on)
		w.move_touch=Vector2(.50 if goal%2 else -.50,-.866)
		await physics_frame
		w.move_touch=Vector2.ZERO
		w._do_action()
		assert(f.ball_velocity.length()>12.)
		for i in 45:
			await physics_frame
			if f.goals==goal+1: break
		assert(f.goals==goal+1)
		print("GOAL ",f.goals," ",f.cpu_goals)
	assert(s.film.scene_id=="C04" and not f.active)
	assert(g.Saves.restore().summer.step==21)
	for i in 900:
		if s.film.scene_id=="": break
		await process_frame
	assert(w.camera.current and s.current()[0]=="M07")

func follow_clues():
	# Approach the notice from the path around the solid tree trunk.
	await walk(Vector2(-26.5,-10))
	await walk(Vector2(-26.5,-7))
	await walk(Vector2(-23,-7))
	await action()
	assert(s.film.scene_id=="C05")
	while s.film.scene_id!="": await process_frame
	await walk(Vector2(-12,-10))
	await action(1)
	assert(s.state.step==22)
	await action()
	assert(s.state.step==23)
	for step in [24,25]:
		await action()
		assert(s.state.step==step)
	print("Locating shed ",s.target())
	await walk(Vector2(-12,-10))
	await walk(Vector2(-12,-48))
	await action()
	assert(g.zone=="room5" and s.state.step==26)
	await walk(Vector2(-92,1.3))
	await walk(Vector2(-92,-1.5))
	await action()
	assert(s.state.step==27)
	await walk(Vector2(-92,-1.5))
	await walk(Vector2(-92,1.3))
	await action()
	assert(g.zone=="outside")
	await walk(Vector2(-12,-48))
	await walk(Vector2(-12,-10))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-23.5,-1))
	await walk(Vector2(-23.5,5.5))
	await action()
	assert(s.film.scene_id=="C06")
	while s.film.scene_id!="": await process_frame
	assert(s.state.step==28 and w.camera.current)
