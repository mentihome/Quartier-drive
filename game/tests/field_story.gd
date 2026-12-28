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
