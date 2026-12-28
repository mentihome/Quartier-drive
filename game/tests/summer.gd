extends SceneTree
var w
var g
var s
func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		push_error("Tests benötigen ein leeres XDG_DATA_HOME.")
		quit(2)
		return
	call_deferred("run")
func start():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g=w.life
	s=g.summer
	await physics_frame
	await physics_frame
	w._start_play()
func press():
	assert(g.dialog_open)
	g.dialog_box.get_child(2).pressed.emit()
	if g.dialog_open: g.close_dialog()
func reload_game():
	g.save_progress()
	w.queue_free()
	await process_frame
	await start()
func run():
	await start()
	assert(w.npcs.size()==12 and w.profiles.size()==6 and w.npcs[6].node.chair)
	for i in 6:
		w._select(1)
		assert(w.selected==(i+1)%6)
	w._select(2)
	for j in 85:
		if s.film.scene_id!="": s.film.finish()
		var a=s.current()
		print(j," ",s.prompt()," ",g.zone)
		if a[1]=="free": break
		if a[1]=="bring" and g.zone!="outside":
			w.player.position=s.target()
			w._do_action()
			assert(g.zone=="outside")
		if a[1]=="find" and g.zone!="outside": g.leave_room()
		w.player.position=s.target()+Vector3.UP*.38
		if a[1]=="bring":
			g.drop_or_shoot()
		else:
			print(g.nearest().get("name"))
			w._do_action()
			if g.dialog_open: press()
			if g.activity.grill.running:
				var grill=g.activity.grill
				for turn in 750:
					for lane in 3:
						if grill.phase[lane]==grill.WAITING or grill.ready(lane):
							grill.pads[lane].pressed.emit()
					await physics_frame
					if not grill.running:break
				assert(s.current()[0]=="M12" and g.dialog_open)
				g.close_dialog()
			elif g.activity.rehearsal.running:
				var r=g.activity.rehearsal
				while r.running:
					if r.in_window() and not r.answered:r.pads[r.sequence[r.beat]].pressed.emit()
					await physics_frame
			elif g.activity.active:
				for hit in 4:
					g.activity.phase=.65
					w._do_action()
			if g.football.active and g.football.drill!="": await preload("res://tests/drill_input.gd").play(w,self)
			if g.football.active:
				for goal in 3:
					g.football.ball_pos=Vector2(0,11.1)
					g.football.ball_velocity=Vector2(0,2)
					g.football.tick(.016)
				g.close_dialog()
		if a[1]=="goals":
			assert(s.built and s.state.wallet[2]==135 and s.state.team.size()==3)
			await reload_game()
			assert(w.selected==2 and s.built and s.state.step==14)
			w.player.position=s.destination("shop")+Vector3.UP
			w._do_action()
			press()
			assert(s.state.wallet[2]==55 and g.held==s.grill_index)
			w.player.position=w._ground_point(-19,-9,1)
			g.drop_or_shoot()
			var p=g.items[s.grill_index].node.position
			s.purchase()
			assert(g.held==-1 and s.state.wallet[2]==55)
			s.time_jump()
			w.player.position=s.target()+Vector3.UP
			w._do_action()
			press()
			s.report()
			assert(s.state.night=="called")
			await reload_game()
			s.tick(4)
			g.close_dialog()
			await reload_game()
			assert(s.state.wallet[2]==100 and s.state.night=="done" and s.dark())
			assert(g.items[s.grill_index].node.position.is_equal_approx(p))
			s.time_jump()
		await physics_frame
	assert(s.current()[1]=="free")
	await reload_game()
	assert(s.current()[1]=="free" and s.state.rewarded.has("M27"))
	print("SUMMER PASS")
	w.queue_free()
	await process_frame
	quit()
