extends SceneTree
const Saves=preload("res://scripts/save_service.gd")
func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		push_error("Tests benötigen ein leeres XDG_DATA_HOME.")
		quit(2)
		return
	call_deferred("run")
func run():
	var old="user://neighbors_story_v1.json"
	assert(not FileAccess.file_exists(old) and not FileAccess.file_exists(Saves.PATH))
	var file=FileAccess.open(old,FileAccess.WRITE)
	file.store_string('{"mission":5,"reputation":73,"trophies":2,"skills":{"wash":3}}')
	file.close()
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	await process_frame
	w._start_play()
	var g=w.life
	assert(g.mission==5 and g.reputation==73 and g.trophies==2 and g.skills.wash==3)
	var t=InputEventScreenTouch.new()
	t.index=0
	t.position=Vector2(100,360)
	t.pressed=true
	w._unhandled_input(t)
	var drag=InputEventScreenDrag.new()
	drag.position=Vector2(100,250)
	drag.index=0
	w._unhandled_input(drag)
	assert(w.move_touch.y<-.9)
	var p=w.player.position
	for i in 40: await physics_frame
	assert(w.player.position.distance_to(p)>1)
	t.pressed=false
	w._unhandled_input(t)
	assert(w.move_touch==Vector2.ZERO)
	t.index=1
	t.position=Vector2(900,360)
	t.pressed=true
	w._unhandled_input(t)
	drag.index=1
	drag.relative=Vector2(40,15)
	var yaw=w.heading
	w._unhandled_input(drag)
	assert(yaw!=w.heading)
	g.save_progress()
	g.reputation=78
	g.save_progress()
	file=FileAccess.open(Saves.PATH,FileAccess.WRITE)
	file.store_string("{")
	file.close()
	assert(Saves.restore().reputation==73)
	assert(JSON.parse_string(FileAccess.get_file_as_string(old)).reputation==73)
	g.summer.state.wallet[0]=20
	g.summer.purchase()
	assert(g.summer.state.wallet[0]==20 and g.held==-1)
	print("MIGRATION, BACKUP, INSUFFICIENT FUNDS, TOUCH PASS")
	w.queue_free()
	await process_frame
	quit()
