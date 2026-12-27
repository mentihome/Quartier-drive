extends SceneTree

# Exercise actual CharacterBody movement and action handlers without teleporting.
var w
var g
var s

func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://summer_v2.json.bak") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	Engine.physics_ticks_per_second = 15
	run.call_deferred()

func start():
	w = load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g = w.life
	s = g.summer
	w._start_play()
	await physics_frame

func restart():
	w.queue_free()
	await process_frame
	await start()

func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	w._unhandled_input(event)

func walk(via = null):
	var origin := InputEventScreenTouch.new()
	origin.position = Vector2(150,350)
	origin.pressed = true
	w._unhandled_input(origin)
	var drag := InputEventScreenDrag.new()
	for frame in 600:
		var p: Vector3 = s.target()
		var point: Vector2 = via if via != null else Vector2(p.x,p.z)
		var diff := point - Vector2(w.player.position.x,w.player.position.z)
		if diff.length() < 0.55:
			origin.pressed = false
			w._unhandled_input(origin)
			return
		drag.position = origin.position + diff.normalized().rotated(w.heading)*90
		w._unhandled_input(drag)
		await physics_frame
	push_error("Unreachable: %s -> %s / %s" % [w.player.position,s.target(),via])
	quit(1)
	await process_frame

func action(choice := 0):
	await walk()
	print(s.state.step," ",s.current()[1]," ",g.nearest().get("kind")," ",g.zone)
	key(KEY_E)
	if g.dialog_open:
		g.dialog_box.get_child(2+choice).pressed.emit()
		if g.dialog_open: key(KEY_ESCAPE)
	while g.activity.active:
		await physics_frame
		if g.activity.phase >= 0.6: key(KEY_E)

func run():
	await start()
	await walk(Vector2(-12,1))
	await action()
	await action()
	assert(s.state.seen.size()==1)
	key(KEY_ESCAPE)
	w._select(2)
	w._start_play()
	await restart()
	assert(w.selected==2 and s.state.seen.size()==1)
	await walk(Vector2(-12,1))
	await action()
	await action()
	await walk(Vector2(-12,1))
	await walk()
	key(KEY_F)
	assert(s.state.step==4)
	await walk(Vector2(-12,1))
	await walk(Vector2(-10,-69))
	await action()
	assert(g.zone=="room4")
	await walk(Vector2(-92,1.3))
	await walk(Vector2(-92,-1.5))
	await action()
	assert(g.held>=0 and s.state.step==5)
	await restart()
	assert(g.zone=="room4" and g.items[g.held].id=="kit")
	await walk(Vector2(-92,-1.5))
	await walk(Vector2(-92,1.3))
	await action()
	assert(g.zone=="outside")
	await walk(Vector2(-10,-69))
	await walk(Vector2(-12,1))
	await walk()
	key(KEY_F)
	assert(s.state.step==6)
	await action()
	for i in 3:
		if i in [1,2]: await walk(Vector2(-12,1))
		await action()
	assert(s.state.team.size()==3)
	await action(1)
	await action(1)
	await action(1)
	await restart()
	assert(s.state.strip=="Blau" and s.state.badge=="◆ Raute")
	assert(not s.state.help and s.state.experience["2"].Handwerk==1)
	for i in 3: await action()
	await restart()
	assert(s.current()[0]=="M04" and s.built)
	assert(s.state.club==265 and s.state.wallet[2]==135 and s.state.ledger.size()==4)
	print("CHAPTER ONE PASS")
	quit()
