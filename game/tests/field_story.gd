extends "res://tests/world_corridor.gd"

func run():
	await start()
	# Exercise loading an old outdoor checkpoint below the new playing surface.
	assert(game.save_progress())
	var old:Dictionary=game.Saves.restore()
	old.erase("ground_revision")
	old.location=["outside",-50,-7,-12]
	old.objects.snack=["outside",-50,-8,-14,0,0]
	old.summer.step=20
	assert(game.Saves.write(old))
	w.queue_free()
	await process_frame
	await start()
	assert(w.player.position.y>=w.terrace.LEVEL+.8)
	assert(game.Saves.restore().objects.snack[2]>w.terrace.LEVEL)
	var f=game.football
	var saved:Vector3=w.player.position
	f.start(false,0,"",true)
	# With no input the clock must stay frozen, then resume by itself.
	# Exercise the draw with the real kick-off complete.
	var initial:float=f.timer
	var opening:Vector2=f.cpu_pos
	var grace:=ceili(f.KICKOFF_WAIT*Engine.physics_ticks_per_second)
	for i in grace-2:await physics_frame
	assert(f.kickoff_left>0. and f.timer==initial and f.cpu_pos==opening)
	for i in 5:await physics_frame
	assert(f.kickoff_left==0. and f.timer<initial and f.cpu_pos!=opening)
	f.timer=.01
	f.tick(.02)
	assert(not f.active and summer.film.scene_id=="C04")
	assert(summer.state.wallet[0]==100 and summer.state.choices.derby_result=="Remis")
	assert(game.Saves.restore().summer.step==21)
	await film_check("C04")
	assert(w.player.position.distance_to(saved)<.2)
	assert(summer.interact("fest"))
	game.dialog_box.get_child(2).pressed.emit()
	await film_check("C05")
	assert(summer.state.step==22)
	assert(summer.interact("wash"))
	game.dialog_box.get_child(3).pressed.emit()
	assert(summer.state.step==22 and not game.dialog_open)
	assert(summer.interact("wash"))
	game.dialog_box.get_child(2).pressed.emit()
	assert(summer.state.step==23)
	for id in [7,6]:
		assert(summer.talk(id))
		game.dialog_box.get_child(2).pressed.emit()
	assert(summer.current()[0]=="M09")
	summer.event("knock")
	summer.event("pot")
	assert(summer.interact("tree2"))
	game.dialog_box.get_child(2).pressed.emit()
	await cup_handles()
	await film_check("C06")
	assert(game.Saves.restore().summer.step==28 and summer.state.rival==0)
	w.queue_free()
	await process_frame
	print("FIELD STORY PASS")
	quit()

func film_check(id:String):
	var film=summer.film
	assert(film.scene_id==id and not w.is_physics_processing())
	var step:int=summer.state.step
	var balance:int=summer.state.club
	for t in [1.,5.6,9.,11.]:
		film.elapsed=t
		await process_frame
		assert(film.camera.current and film.camera.global_transform.is_finite())
	film.skip_button.pressed.emit()
	assert(w.camera.current and w.is_physics_processing())
	assert(step==summer.state.step and balance==summer.state.club)

func cup_handles():
	var film=summer.film
	var actor=film.actors.captain
	var first:Vector3=summer.cup.global_position
	for i in 280:
		await process_frame
		if film.elapsed<1.65:assert(first.is_equal_approx(summer.cup.global_position))
		if film.elapsed>1.55 and actor.model:
			for side in [".R",".L"]:
				var ring:Vector3=summer.cup.handle(1 if side==".L" else -1)
				assert(actor.grip.contacts.has(side))
				var gap:float=actor.grip.contacts[side].distance_to(ring)
				assert(gap<.055,"Palm left the handle at %s s"%film.elapsed)
		if film.elapsed>4.5:break
	assert(summer.cup.position.y>first.y+.8)
	film.elapsed=9.
	await process_frame
	assert(film.caption.text==summer.captain_line("M10") and not film.caption.text.is_empty())
	print("C06 PASS · hands before lift, both handles, saved answer")
