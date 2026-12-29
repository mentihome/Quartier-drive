extends SceneTree

var w
var film
func _initialize():
	for path in ["summer_v2.json","summer_v2.json.bak","neighbors_story_v1.json"]:
		if FileAccess.file_exists("user://"+path):
			quit(2)
			return
	run.call_deferred()

func enter():
	for b in w.menu.find_children("*","Button",true,false):
		if b.pressed.is_connected(w._start_play):
			b.pressed.emit()
			return
	assert(false,"Entry button missing")

func spawn():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	film=w.life.summer.film
	for frame in 45: await physics_frame

func run():
	await spawn()
	w._select(4)
	var player=w.player
	var start=player.position
	var ball=film.ball.transform
	enter()
	assert(film.scene_id=="C00" and film.camera.current and not w.is_physics_processing())
	assert(film.camera.global_transform.is_equal_approx(w.detail.corridor.shot("C00",0)))
	# Both prints must be in front of the backing sheet during C00.
	var letter=w.life.summer.letter
	assert(letter.get_child_count()==2)
	for face in letter.get_children():
		var front:float=0.
		for panel in face.get_children():
			if panel is MeshInstance3D and panel.mesh is BoxMesh:
				front=maxf(front,panel.position.z+panel.mesh.size.z*.5)
		var heading=face.find_children("*","Label3D",false,false).filter(func(label): return label.text=="GRÜMPELTURNIER")
		assert(heading.size()==1 and heading[0].is_visible_in_tree())
		assert(front>0 and heading[0].position.z>front)
		assert(absf(heading[0].global_position.z-letter.global_position.z)>.46)
	var save=w.life.Saves.restore()
	film.pause_button.pressed.emit()
	var stamp=film.elapsed
	for frame in 8: await process_frame
	assert(film.elapsed==stamp and film.paused)
	film.pause_button.pressed.emit()
	while film.elapsed<15.5: await process_frame
	assert(film.ball.visible and film.ball.transform!=ball)
	assert(film.actors.child0.position.distance_to(w._ground_point(-21,0))<1.5)
	for wheel in film.actors.child0.wheel: assert(wheel.transform.is_finite())
	assert(w.player.position==start and not w.is_processing_unhandled_input())
	# The last C00 shot stays above the live camera and returns to its
	# exact transform without bringing the player back under control early.
	var last_y:=INF
	for i in 31:
		film.elapsed=25.+i/6.
		film._sample()
		var eye:Vector3=film.camera.global_position
		assert((eye-film.return_view.origin).slide(Vector3.UP).length()<.001)
		assert(eye.y<=last_y+.001 and eye.y>=film.return_view.origin.y-.001)
		assert(w.avatar.visible and film.camera.current and not w.is_physics_processing())
		last_y=eye.y
	assert(film.camera.global_transform.is_equal_approx(film.return_view))
	assert(is_equal_approx(film.camera.fov,w.camera.fov))
	film.elapsed=28.
	film._sample()
	var event:=InputEventKey.new()
	event.keycode=KEY_ESCAPE
	event.pressed=true
	Input.parse_input_event(event)
	await process_frame
	assert(film.scene_id=="" and w.camera.current and w.playing)
	assert(w.player==player and w.selected==4 and w.avatar.visible and not w.npcs[4].node.visible)
	assert(w.is_processing_unhandled_input() and w.is_physics_processing())
	assert(film.ball.transform==ball and w.life.Saves.restore()==save)
	assert(w.life.summer.current()[0]=="M01" and w.life.summer.state.ledger.is_empty())
	w._open_menu()
	enter()
	assert(film.scene_id=="")
	w.queue_free()
	await process_frame
	await spawn()
	enter()
	assert(film.scene_id=="" and w.selected==4 and w.life.summer.state.step==0)
	w.move_touch=Vector2(0,-1)
	for frame in 15: await physics_frame
	assert(w.player.position.distance_to(start)>.3)
	w.queue_free()
	await process_frame
	print("FILM PASS · C00 pause, ESC, input, menu, restore, no rewards")
	quit()
