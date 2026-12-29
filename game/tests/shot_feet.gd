extends "res://tests/match_input.gd"
# Sample the nearest vertex on either shoe when the ball first receives
# its impulse. Do not write ball coordinates, opponent position or timer.
const Stride = preload("res://scripts/stride_contact.gd")
class ShoeProbe extends "res://tests/trainer_probe.gd":
	var points: Array[PackedVector3Array] = []
	var watched: Node3D
	var minimum := INF
	var samples := 0

	func _process_modification():
		var rig := get_skeleton()
		points.clear()
		for i in stance.legs.size():
			var foot := rig.get_bone_global_pose(stance.legs[i].ankle)
			points.append((rig.global_transform * foot) * soles[i])

		if watched:
			minimum = minf(minimum, gap(watched.global_position))
			samples += 1

	func gap(ball: Vector3) -> float:
		var distance := INF
		for side in points:
			for point in side:
				distance = minf(distance, point.distance_squared_to(ball))
		return sqrt(distance) - .22

func run():
	var profile := OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile + "/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second == 60)
	await fixture()
	var f = game.football
	var worst := 0.
	var minimum := INF
	var observed := 0
	for role in 6:
		if role != w.selected:
			w._open_menu()
			w._select(role - w.selected)
			w.menu.enter.pressed.emit()
			await wait_ticks(5)
			summer.film.finish()
		assert(w.selected == role)
		var saved = game.Saves.restore()
		var probe := ShoeProbe.new()
		for node in w.avatar.skeleton.get_children():
			if node is Stride: probe.stance = node
		assert(probe.stance)
		probe.bind_trainers(w.avatar.skeleton, w.avatar.model.find_child("Groom and trainers", true, false))
		w.avatar.skeleton.add_child(probe)
		# Stationary, dribbled and a fast clearance coming towards the player.
		for steps in [42, 60, 66]:
			if not f.active: f.start(false, 0, "", true)
			await wait_ticks(26)
			w.move_touch = Vector2.UP
			# Start before the clearance. A clean impulse alone can miss the
			# shoe crossing the ball during the blend from running to kicking.
			await wait_ticks(steps - 8)
			probe.watched = f.ball
			probe.minimum = INF
			probe.samples = 0
			await wait_ticks(8)
			var initial: float = probe.gap(f.ball.global_position)
			assert(is_finite(initial))
			if steps == 42: assert(initial > .8 and f.ball_velocity.is_zero_approx())
			if steps == 60: assert(not f.squad.carry_direction.is_zero_approx())
			if steps == 66: assert(f.ball_velocity.y > 7.)
			keyboard(KEY_E, true)
			keyboard(KEY_E, false)
			w.move_touch = Vector2.ZERO
			assert(not f.struck and f.squad.approach_left > 0.)
			await wait_for_shot(f)
			assert(f.struck and is_equal_approx(f.ball_velocity.length(), 12.5))
			var gap := probe.gap(f.ball.global_position)
			print("INSTEEP ", role, " tick ", steps, " input ", initial, " launch ", gap)
			assert(absf(gap) < .03)
			worst = maxf(worst, absf(gap))
			await wait_ticks(6)
			probe.watched = null
			assert(not f.squad.cushioning)
			assert(probe.samples >= 14 and probe.minimum > -.03)
			minimum = minf(minimum, probe.minimum)
			observed += probe.samples
			f.abandon()
			await wait_ticks(4)
			assert(w.selected == role and saved == game.Saves.restore())
		probe.queue_free()
	w.queue_free()
	await wait_ticks(4)
	print("RECEPTION PASS · samples ",observed," · minimum ",minimum)
	print("SHOT FEET PASS · 18 strikes · max gap ", worst)
	quit()
