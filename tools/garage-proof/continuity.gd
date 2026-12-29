extends SceneTree

# Feed the exported build a synthetic M05 profile only. The Python runner
# uses a fresh data home for each route, with no installed user profile.
var w
var g
var s
var mode := OS.get_environment("CUP_MODE")
const RECEIPT := "M05-Garage-Cup"

func _initialize():
	var home := OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home + "/") or not FileAccess.file_exists(home.path_join("cup-only")):
		quit(2)
		return
	var tag := FileAccess.get_file_as_string("res://world/BUILD.txt").strip_edges()
	if tag != "NEIGHBORS@" + OS.get_environment("EXPECT_COMMIT"):
		quit(3)
		return
	run.call_deferred()

func wait_for_actor():
	for tick in 12: await physics_frame

func action(option: int):
	w._do_action()
	assert(g.dialog_open)
	g.dialog_box.get_child(2 + option).pressed.emit()
	assert(not g.dialog_open)

func follow():
	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(150, 350)
	touch.pressed = true
	w._unhandled_input(touch)
	var drag := InputEventScreenDrag.new()
	for frame in 460:
		if mode == "ride" and (s.state.step == 20 or g.course.index == 4): break
		if mode == "restore" and not g.course.riding: break
		var v: Vector3 = s.target() - w.player.position
		var aim := Vector2(v.x, v.z)
		if mode == "walk" and aim.length() < .46: break
		drag.position = touch.position + aim.normalized().rotated(w.heading) * 90.
		w._unhandled_input(drag)
		await physics_frame
	touch.pressed = false
	w._unhandled_input(touch)

func run():
	w = load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g = w.life
	s = g.summer
	await wait_for_actor()
	w._start_play()
	await wait_for_actor()
	if mode in ["old", "ride"]:
		s.state.step = 17
		s.state.minutes = 1020
		s.state.choices["cup-fixture"] = "Wiese"
		s.state.wallet[3] = 164
		s.refresh()
		w._open_menu()
		w._select(3)
		await wait_for_actor()
		w._start_play()
		w.player.position = w._ground_point(-19.3, -20.3, .90)
		await wait_for_actor()
		action(int(mode == "ride"))
		if mode == "ride":
			await follow()
			assert(g.course.index == 4 and s.state.step == 19)
			w._open_menu()
		else:
			await wait_for_actor()
			assert(s.state.step == 18 and s.state.clock > 0.)
			w._open_menu()
	elif mode in ["walk", "restore"]:
		assert(w.selected == 3 and s.state.wallet[3] == 164)
		assert(s.state.choices.get("cup-fixture") == "Wiese")
		assert(not s.state.rewarded.has(RECEIPT))
		if mode == "restore":
			assert(g.course.riding and g.course.index == 4)
			assert(s.state.choices.has("M05-time-3"))
			await follow()
			assert(s.state.choices.has("M05-times"))
		else:
			assert(not g.course.riding and s.state.step == 18)
			for gate in 2:
				await follow()
				action(0)
	else:
		assert(mode == "reopen")
	if mode in ["restore", "walk", "reopen"]:
		assert(not g.course.riding and s.state.step == 20)
		assert(s.state.rewarded[RECEIPT] and s.state.wallet[3] == 174)
		assert(w.selected == 3 and s.state.choices.get("cup-fixture") == "Wiese")
		assert(s.state.best > 0.)
	print("CONTINUITY PASS ",mode," ",s.state.step," ",s.state.wallet[3]," ",s.state.clock)
	w.queue_free()
	await process_frame
	quit()
