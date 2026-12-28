extends "res://tests/world_corridor.gd"

# Load an afternoon after the M12 choice. Only normal resident updates may
# move the chair. No target, transform or route state is assigned by this test.
func run():
	for size in ["Kleine Bühne", "Grosse Bühne"]:
		await start()
		summer.film.finish()
		summer.state.step = 32
		summer.state.minutes = 975
		summer.state.choices["M12-build"] = size
		summer.state.choices["M14-game"] = "band"
		summer.refresh()
		assert(summer.stage_size == size)
		if not await round_trip():
			quit(1)
			return
		w.queue_free()
		await process_frame
	print("STAGE VISIT PASS")
	quit()

func round_trip():
	var actor = w.npcs[6].node
	var track = actor.route
	var home: Vector2 = w.terrace.LANDING
	var stage = w.detail.dressing
	var net: Vector2 = w.detail.TRAMPOLINE
	var box: Vector3 = w.detail.stage_stairs.base + w.detail.LEFT_SPEAKER
	var mic: Vector3 = stage.mic_base(w.detail.stage_stairs.base, -1)
	var previous: Vector2 = track.point
	var previous_y := 0.
	var min_net := INF
	var min_speaker := INF
	var min_mic := INF
	var max_step := 0.
	var max_rise := 0.
	var turn := 0.
	var reached := false
	var check_stop: bool = summer.stage_size == "Kleine Bühne"
	var blocked := false
	var base: Vector3 = w.player.global_position
	var left_rail: float = stage.ramp_entry.x - .56
	assert(left_rail - net.x - w.detail.NET_RADIUS - .07 - .034 > .06)
	var from_home := false
	var q := PhysicsShapeQueryParameters3D.new()
	var clearance := CylinderShape3D.new()
	clearance.radius = .345
	clearance.height = .93
	q.shape = clearance
	q.exclude = [w.player.get_rid()]
	var space = w.get_world_3d().direct_space_state
	assert(track.home.is_equal_approx(home) and previous.distance_to(home) < .04)
	for tick in 3720:
		await physics_frame
		var point: Vector2 = track.point
		assert(point.distance_to(previous) < .015)
		previous = point
		assert(point.distance_to(Vector2(actor.position.x, actor.position.z)) < .001)
		if track.visit.is_empty():
			if from_home: break
			continue
		var y: float = actor.model.global_position.y
		if not from_home:
			assert(point.distance_to(home) < .015)
			from_home = true
			previous_y = y
		# The path, loudspeaker, microphone and spring mat are rendered meshes.
		# Probe them separately from the colliders for the platform and rails.
		max_step = maxf(max_step, absf(previous_y - y))
		previous_y = y
		min_net = minf(min_net, point.distance_to(net) - w.detail.NET_RADIUS - .07)
		var edge := (point - Vector2(box.x, box.z)).abs() - Vector2(.28, .313)
		min_speaker = minf(min_speaker, edge.max(Vector2.ZERO).length())
		min_mic = minf(min_mic, point.distance_to(Vector2(mic.x, mic.z)) - .2)
		max_rise = maxf(max_rise, track.rise)
		q.transform = Transform3D(Basis.IDENTITY, actor.model.global_position + Vector3.UP * .63)
		var hits: Array = space.intersect_shape(q,1)
		if not hits.is_empty():
			print("Obstacle ",point, " ",hits[0].collider.position)
			assert(hits.is_empty())
		if track.on_ramp() and point.distance_to(stage.turning_point) < .01:
			assert(track.rise > .59 and track.rise < .65)
			reached = true
			turn += absf(track.angular_speed)/60.
		if check_stop and not blocked and track.rise > .22:
			# Stand beside the approach. The player may stop to talk.
			var saved: Vector3 = w.player.position
			var yaw: float = track.yaw
			w.player.position = w._ground_point(point.x + 1.2, point.y, .91)
			for frame in 12: await physics_frame
			game.talk(6)
			assert(game.dialog_open and game.dialog_box.get_child(0).text == w.npcs[6].name)
			for frame in 24: await physics_frame
			assert(actor.model.get_meta("gaze").partner == w.avatar.skeleton)
			assert(track.point == point and actor.pace == 0. and is_equal_approx(track.yaw, yaw))
			game.close_dialog()
			for frame in 3: await physics_frame
			assert(track.point == point and is_zero_approx(track.speed))
			assert(is_equal_approx(track.yaw, yaw))
			w.player.position = saved
			blocked = true
	print("VISIT ",summer.stage_size," turn ",turn," rise ",max_rise,
			" vertical ",max_step," net ",min_net," speaker ",min_speaker," mic ",min_mic)
	assert(from_home and reached and turn > 3.10)
	assert(blocked == check_stop)
	assert(Vector2(w.player.position.x, w.player.position.z).distance_to(Vector2(base.x, base.z)) < .04)
	assert(track.visit.is_empty() and track.point.is_equal_approx(home))
	assert(max_step < .038 and max_rise <= .65)
	assert(min_net > .52 and min_speaker > .52 and min_mic > .52)
	assert(summer.current()[0] == "M15" and summer.state.choices["M12-build"] == summer.stage_size)
	return true
