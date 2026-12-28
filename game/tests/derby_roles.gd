extends "res://tests/campaign_walk.gd"
func run():
	await start()
	s.film.skip_button.pressed.emit()
	s.state.step=20
	s.refresh()
	var all_roles=g.Saves.restore()
	for selected in 6:
		w._open_menu()
		w._select(selected-w.selected)
		w.menu.enter.pressed.emit()
		for i in 3: await physics_frame
		assert(w.selected==selected and w.avatar.role=="adult"+str(selected))
		var pos=w.player.global_position
		var f=g.football
		f.start(false,0,"",true)
		for i in 12:
			w.move_touch=Vector2.UP
			await physics_frame
		w.move_touch=Vector2.ZERO
		key(KEY_Q)
		for i in 22:await physics_frame
		assert(w.selected!=selected)
		key(KEY_TAB)
		for i in 3:await physics_frame
		assert(g.save_progress() and g.Saves.restore().selected==selected)
		f.abandon()
		for i in 3:await physics_frame
		assert(w.selected==selected and w.camera.current and pos.distance_to(w.player.global_position)<.3)
		f.start(false,0,"",true)
		await score_three()
		assert(s.film.scene_id=="C04")
		for i in 30:await process_frame
		s.film.skip_button.pressed.emit()
		await restart()
		assert(w.selected==selected and s.current()[0]=="M07" and s.state.wallet[selected]==125)
		assert(w.camera.current and w.avatar.role=="adult"+str(selected))
		print("ROLE PASS ",selected," · M07, wallet ",s.state.wallet[selected])
		if selected<5:
			assert(g.Saves.write(all_roles))
			await restart()
			s.state.step=20
			s.refresh()
	w.queue_free()
	await process_frame
	print("ALL SIX PASS")
	quit()
