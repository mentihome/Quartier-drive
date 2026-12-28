extends SceneTree
func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	run.call_deferred()

func run():
	Engine.physics_ticks_per_second=15
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await physics_frame
	w._start_play()
	var g=w.life
	var f=g.football
	var s=g.summer
	s.state.step=17
	for i in 3:
		s.event("check","Checkpoint bestätigen")
		await physics_frame
	assert(s.current()[0]=="M06" and s.state.wallet[0]==110)
	var checkpoint=g.Saves.restore()
	f.start(false,0,"",true)
	assert(f.squad.players.size()==4)
	w.move_touch=Vector2.UP
	for i in roundi(Engine.physics_ticks_per_second*.82): await physics_frame
	w.move_touch=Vector2.ZERO
	g.pass_button.pressed.emit()
	assert(f.squad.receiver>=0)
	for i in roundi(Engine.physics_ticks_per_second*1.1): await physics_frame
	assert(w.selected!=0 and f.squad.receiver==-1)
	g.swap_button.pressed.emit()
	assert(g.save_progress() and g.Saves.restore().selected==0)
	f.abandon()
	assert(w.selected==0 and s.state.step==20 and not f.squad)
	assert(s.interact("pitch"))
	g.dialog_box.get_child(2).pressed.emit()
	assert(f.squad!=null)
	f.finish(true)
	assert(g.Saves.restore().summer.wallet[0]==135 and s.state.choices["contact-tal-kicker"])
	assert(s.film.scene_id=="C04")
	s.film.skip_button.pressed.emit()
	assert(w.camera.current and w.is_physics_processing())
	g.close_dialog()
	f.start(false,0,"",true)
	f.finish(true)
	assert(s.state.wallet[0]==135 and s.state.step==21)
	w.queue_free()
	await process_frame
	assert(preload("res://scripts/save_service.gd").write(checkpoint))
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await physics_frame
	w._start_play()
	g=w.life
	g.football.start(false,0,"",true)
	g.football.finish(false)
	assert(g.summer.state.step==21 and g.summer.state.wallet[0]==110 and g.summer.state.choices["contact-tal-kicker"])
	w.queue_free()
	await process_frame
	print("DERBY PASS")

	quit()
