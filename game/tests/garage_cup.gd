extends "res://tests/world_corridor.gd"

var worst_hand := 0.
var worst_foot := 0.
var samples := 0

func begin():
	summer.state.step = 17
	summer.state.minutes = 1020
	summer.refresh()
	game.course.start()
	assert(not game.course.riding)
	w.heading = atan2(11., -6.)
	w.pitch = -.42
	w.player.position = w._ground_point(-19.3, -20.3, .9)
	for i in 16: await physics_frame
	w._do_action()
	assert(game.dialog_open)
	game.dialog_box.get_child(3).pressed.emit()
	await physics_frame
	assert(game.course.riding and game.course.index == 1 and summer.state.step == 18)

func check_orientation():
	var c = game.course
	var heading: float = w.heading
	var yaw: float = c.yaw
	for i in 12:
		w.heading = heading + i * TAU / 12.
		assert(c.direction_hint() == "Zum goldenen Tor")
		c.velocity = 4.8
		assert(c.direction_hint() == "Kurs halten")
		c.velocity = 0.
		c.yaw = yaw + PI
		assert(c.direction_hint() == "Wenden")
		c.yaw = yaw + .62
		assert(c.direction_hint() == "Rechts lenken")
		c.yaw = yaw - .62
		assert(c.direction_hint() == "Links lenken")
		c.yaw = yaw
	w.heading = heading
	var centre: Vector2 = c.course[1]
	var side: Vector2 = c._gate_axis(1).orthogonal()
	for sign in [-1., 1.]:
		assert(c.in_gate(centre + side * sign * .98))
		assert(not c.in_gate(centre + side * sign * 1.08))

func check_finish():
	for id in ["gate1", "gate2", "gate3"]:
		for part in game.course.flags[id]:
			assert(part.visible == (id == "gate1"))
	for d in game.destinations:
		if d.id in ["gate2", "gate3"]: assert(not d.label.visible)
	assert(game.nearest().get("name") != "Ziel")

func measure():
	if not game.course.riding: return
	var grip = w.avatar.grip
	if grip.weight < .99 or grip.contacts.size() < 2: return
	for side in [".L", ".R"]:
		var diff: float = grip.contacts[side].distance_to(grip.targets[side])
		worst_hand = maxf(worst_hand, diff)
	var sk: Skeleton3D = w.avatar.skeleton
	for item in sk.get_children():
		if item.get_script() == preload("res://scripts/stride_contact.gd"):
			var leg = item.legs[1]
			var ankle := sk.to_global(sk.get_bone_global_pose(leg.ankle).origin)
			worst_foot = maxf(worst_foot, ankle.distance_to(leg.goal))
			samples += 1

func drive_to(next: int):
	var signal_hand = w.avatar.grip.modification_processed
	if not signal_hand.is_connected(measure): signal_hand.connect(measure)
	for frame in 240:
		var c = game.course
		if not c.riding or c.index == next: break
		var v: Vector3 = summer.target() - w.player.position
		w.move_touch = Vector2(v.x, v.z).normalized().rotated(w.heading)
		await physics_frame
	w.move_touch = Vector2.ZERO
	print("Leg ",next," ",w.player.position," time ",summer.state.clock," ",game.course.riding," ",game.course.index)
	assert((next == 5 and not game.course.riding) or game.course.index == next)

func run():
	await start()
	await begin()
	# Run out of room, release the input, dismount, then restore the
	# walking save. The separate full campaign plays that route to M06.
	w.move_touch = Vector2.RIGHT
	for tick in 110: await physics_frame
	w.move_touch = Vector2.ZERO
	var c = game.course
	assert(c.index == 1 and c.warning > 0. and c.velocity == 0.)
	assert(c._deviation(c._xz(w.player.position)) < 2.36)
	w._do_action()
	assert(not c.riding and not summer.state.choices.has(c.RIDE))
	w.queue_free()
	await process_frame
	await start()
	assert(not game.course.riding and summer.state.step == 18 and summer.state.clock > 0.)
	await begin()
	check_orientation()
	await drive_to(2)
	w._open_menu()
	assert(not game.course.riding)
	var elapsed: float = summer.state.clock
	w._select(1)
	for i in 4: await physics_frame
	assert(summer.state.clock == elapsed)
	w._start_play()
	assert(game.course.riding and game.course.index == 2)
	await drive_to(3)
	await drive_to(4)
	assert(summer.state.step == 19)
	elapsed = summer.state.clock
	w.queue_free()
	await process_frame
	await start()
	await process_frame
	await physics_frame
	assert(game.course.riding and game.course.index == 4 and summer.state.clock >= elapsed)
	for i in 260: await physics_frame
	var balance: int = summer.state.wallet[w.selected]
	await drive_to(5)
	check_finish()
	assert(summer.state.best > game.course.PAR and summer.state.step == 20)
	assert(summer.state.wallet[w.selected] == balance + 10)
	assert(not summer.state.choices.has(game.course.RIDE))
	summer.event("check",game.course.CHECK)
	assert(summer.state.wallet[w.selected] == balance + 10)
	assert(samples > 40 and worst_hand < .035 and worst_foot < .015)
	var board: String = summer.state.choices["M05-times"]
	w.queue_free()
	await process_frame
	await start()
	assert(summer.state.step == 20 and not game.course.riding)
	assert(summer.state.wallet[w.selected] == balance + 10)
	assert(summer.state.choices["M05-times"] == board)
	check_finish()
	print("GARAGE CUP PASS ",samples," hands ",worst_hand," deck ",worst_foot)
	w.queue_free()
	await process_frame
	quit()
