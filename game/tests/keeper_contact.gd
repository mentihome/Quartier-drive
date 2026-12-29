extends "res://tests/shot_feet.gd"

# Kick through the shared M06 controls without placing the ball or keeper.
# At each rate measure the deformed trainers in the first rebound frame.
func run():
	var home := OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home + "/"):
		quit(2)
		return
	var hz := int(OS.get_cmdline_user_args()[0])
	assert(hz in [15, 30, 60])
	Engine.physics_ticks_per_second = hz
	await fixture()
	var f = game.football
	await wait_ticks(3)
	var keeper = f.squad.players[3]
	var probe := ShoeProbe.new()
	# Field actors have no player floor solver. Supply just the ankle IDs.
	probe.stance = Stride.new()
	for side in [".R", ".L"]:
		var leg := Stride.Leg.new()
		leg.ankle = keeper.skeleton.find_bone("foot" + side)
		assert(leg.ankle >= 0)
		probe.stance.legs.append(leg)
	probe.bind_trainers(keeper.skeleton, keeper.model.find_child("Groom and trainers", true, false))
	keeper.skeleton.add_child(probe)
	probe.watched = f.ball
	await wait_ticks(9)
	assert((keeper.global_basis * Vector3.FORWARD).dot(Vector3.BACK) > .99)
	w.move_touch = Vector2.UP
	await wait_ticks(int(.8 * hz))
	w.move_touch = Vector2.ZERO
	w._do_action()
	await wait_for_shot(f)
	assert(f.ball_velocity.y < -12.)
	var previous: Vector2 = f.ball_pos
	for i in hz:
		await physics_frame
		if f.ball_velocity.y > 3.: break
		previous = f.ball_pos
	assert(f.goals == 0 and f.ball_velocity.y > 6. and f.ball_pos.y < previous.y)
	var gap := probe.gap(f.ball.global_position)
	assert(absf(gap) < .01 and probe.minimum > -.01)
	# A ball passing beyond both feet should not be parried by empty space.
	var centre: Vector2 = f.squad.slots[3]
	for x in [-.55, .55]:
		var start := centre + Vector2(x, 1.)
		assert(not f.squad.block_point(start, start + Vector2.UP * 2.).is_finite())
	# A segment that passes completely through a toe hits its front edge.
	var point: Vector2 = f.squad.block_point(centre + Vector2.DOWN, centre + Vector2.UP)
	assert(point.y > centre.y + .27 and point.y < centre.y + .30)
	probe.watched = null
	probe.stance.free()
	f.abandon()
	w.queue_free()
	for i in 3: await process_frame
	print("KEEPER PASS ", hz, " gap mm ", gap * 1000.)
	quit()
