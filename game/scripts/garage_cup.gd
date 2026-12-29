extends RefCounted

# The two original story legs keep their IDs, clock and reward. Each leg
# now also has an intermediate turn, persisted independently of the actor.
const RIDE := "M05-ride"
const TURN := "M05-turn"
const CHECK := "Checkpoint bestätigen"
const RADIUS := 1.12
const AXLE := .405
const PAR := 8.
var g
var w
var s
var riding := false
var flags := {}
var course: Array[Vector2] = []
var gates: Array[Node3D] = []
var rig: Node3D
var steering: Node3D
var bar: Node3D
var front: Node3D
var rear: Node3D
var rollers: AudioStreamPlayer3D
var yaw := 0.
var camera_turn := 0.
var last_heading := 0.
var velocity := 0.
var split_times: Array[float] = []
var phase := 0.
var push := 0.
var time := 0.
var warning := 0.
var index := 0
var ray := PhysicsRayQueryParameters3D.new()

func setup(game):
	g = game
	w = game.world
	s = game.summer

func _xz(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)

func goal() -> Vector3:
	var p := course[index]
	return w._ground_point(p.x, p.y)

# Keep the meeting point for M19. Retire the two walking markers after
# M05 so no post spawns through the rider at the finish or on reload.
func active_marker(id: String) -> bool:
	return (id != "gate2" and id != "gate3") or s.state.step < 20

func refresh_flags():
	for id in flags:
		for part in flags[id]:
			part.visible = not riding and active_marker(id)

func _ready_to_ride() -> bool:
	return w.playing and g.zone == "outside" and not s.dark() and g.held < 0 \
		and g.can_move() and not g.football.active and not g.basket_busy() \
		and not g.mowing() and not g.blowing() and not g.vending() and not g.washing() \
		and not g.greetings.partner and s.film.scene_id == "" and is_instance_valid(w.avatar.grip)

func start():
	g.close_dialog()
	if riding or s.current()[0] != "M05" or s.current()[2] != "gate1": return
	if not _ready_to_ride() or _xz(w.player.position).distance_to(_xz(s.destination("gate1"))) > 1.8:
		g.notify("Komm mit freien Händen zur Startfahne.")
		return
	s.state.choices[RIDE] = true
	s.state.choices.erase(TURN)
	s.event("check", CHECK)
	resume()

func resume():
	if not w.playing or riding or s.state.choices.get(RIDE) != true: return
	if s.current()[0] != "M05" or int(s.state.step) not in [18, 19] or not _ready_to_ride():
		_clear_ticket()
		return
	# Bypass the projection screen, grill table and garland mast on
	# the open strip between the festival and the football sideline.
	course = [_xz(s.destination("gate1")), Vector2(-26., -21.85),
		Vector2(-34., -19.65), Vector2(-35.1, -13.4), _xz(s.destination("gate3"))]
	index = 1 + 2 * (int(s.state.step) - 18) + int(s.state.choices.get(TURN) == true)
	split_times.clear()
	for i in range(1, index):
		var split = s.state.choices.get("M05-time-%d" % i)
		if split is float or split is int: split_times.append(split)
	var pos := _xz(w.player.position)
	if _deviation(pos) > 3.8:
		_clear_ticket()
		return
	var scene: PackedScene = load("res://world/cup/Garage.glb")
	if scene == null:
		_clear_ticket()
		return
	rig = scene.instantiate()
	w.add_child(rig)
	front = rig.get_node("Wheel")
	rear = front.duplicate()
	rig.add_child(rear)
	var finish := StandardMaterial3D.new()
	finish.vertex_color_use_as_albedo = true
	finish.vertex_color_is_srgb = true
	finish.roughness = .52
	finish.metallic = .19
	for part in rig.get_children():
		if part is MeshInstance3D: part.material_override = finish
	steering = Node3D.new()
	rig.add_child(steering)
	steering.position.z = -AXLE
	rig.get_node("Fork").reparent(steering, false)
	bar = rig.get_node("Bar")
	bar.reparent(steering, false)
	var sk: Skeleton3D = w.avatar.skeleton
	var shoulder := sk.find_bone("upperarm01.L")
	var height := 1.12
	if shoulder >= 0:
		var rest := sk.to_global(sk.get_bone_global_rest(shoulder).origin)
		height = clampf(rest.y - w.avatar.model.global_position.y - .29, 1.08, 1.15)
	bar.position = Vector3(0, height, .084)
	front.reparent(steering, false)
	front.position = Vector3(0, .11, 0)
	rear.position = Vector3(0, .11, AXLE)
	rollers = AudioStreamPlayer3D.new()
	rig.add_child(rollers)
	rollers.stream = load("res://audio/effects/rollers.wav")
	rollers.bus = &"Effekte"
	rollers.unit_size = 5.
	rollers.max_distance = 20.
	ray.collision_mask = 1
	ray.exclude = [w.player.get_rid()]
	for i in range(1, course.size()): _add_gate(i)
	_highlight()
	yaw = Vector2.UP.angle_to((course[index] - pos).normalized()) * -1.
	w.avatar.rotation.y = yaw
	w.heading = yaw
	last_heading = yaw
	camera_turn = 0.
	w.player.velocity = Vector3.ZERO
	phase = 0.
	velocity = 0.
	push = 0.
	time = 0.
	warning = 0.
	riding = true
	refresh_flags()
	rig.hide() # Place on the two contact rays during the next physics step.

func _clear_ticket():
	s.state.choices.erase(RIDE)
	s.state.choices.erase(TURN)

func park():
	if not riding: return
	riding = false
	if w.avatar.grip:
		w.avatar.grip.weight = 0.
		w.avatar.grip.rings.clear()
		w.avatar.grip.targets.clear()
	rollers.stop()
	rig.hide()
	rig.queue_free()
	for gate in gates: gate.queue_free()
	gates.clear()
	refresh_flags()
	w.player.velocity = Vector3.ZERO
	g.sprint = false

func leave():
	if not riding: return
	park()
	_clear_ticket()
	g.save_progress()
	g.notify("Abgestiegen · Weiter zu Fuss zur Fahne.")

func _deviation(p: Vector2) -> float:
	return p.distance_to(Geometry2D.get_closest_point_to_segment(p, course[index - 1], course[index]))

func drive(input: Vector2, dt: float, sprint: bool) -> Vector2:
	# Follow the bend of the track, never steer at the target. Manual
	# orbit input cancels the assist immediately for the current bend.
	if not is_equal_approx(last_heading, w.heading): camera_turn = 0.
	var pan := clampf(camera_turn, -dt * 1.65, dt * 1.65)
	w.heading += pan
	camera_turn -= pan
	last_heading = w.heading
	var turn := 0.
	var speed := 0.
	if input.length() > .07:
		var aim := atan2(-input.x, -input.y)
		turn = angle_difference(yaw, aim)
		yaw = rotate_toward(yaw, aim, dt * (5.4 - velocity * .34))
		speed = (6.3 if sprint else 4.8) * input.length() * maxf(0., cos(turn))
	steering.rotation.y = move_toward(steering.rotation.y, clampf(turn, -.56, .56), dt * 3.8)
	w.avatar.rotation.y = yaw
	velocity = move_toward(velocity, speed, (4.3 if speed > velocity else 7.2) * dt)
	var motion := Vector2(-sin(yaw), -cos(yaw)) * velocity
	var pos := _xz(w.player.position)
	var distance := _deviation(pos + motion * dt)
	var next := pos + motion * dt
	var screen := Rect2(-32.55, -18.65, 5.1, 1.9)
	var blocked := screen.has_point(next) and not screen.has_point(pos)
	if blocked or (distance > 2.35 and distance > _deviation(pos)):
		warning = 1.
		velocity = 0.
		return Vector2.ZERO
	return motion

func _ground(at: Vector3) -> Vector3:
	ray.from = at + Vector3.UP * .35
	ray.to = at - Vector3.UP * 1.7
	var hit: Dictionary = w.get_world_3d().direct_space_state.intersect_ray(ray)
	return hit.get("position", at - Vector3.UP * .85)

func _align(dt: float):
	var axis := Vector3.FORWARD.rotated(Vector3.UP, yaw) * AXLE
	var lead := _ground(w.player.position + axis)
	var trail := _ground(w.player.position - axis)
	var slope := atan2(lead.y - trail.y, AXLE * 2.)
	var frame := Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, slope)
	rig.global_transform = Transform3D(frame, (lead + trail) * .5)
	rig.show()
	var travel := _xz(w.player.get_position_delta()).length()
	var speed := travel / dt
	front.rotate_x(-travel / .11)
	rear.rotate_x(-travel / .11)
	phase = fposmod(phase + travel / 2.4, 1.)
	push = move_toward(push, smoothstep(.1, 1., speed), dt * 7.)
	var grip = w.avatar.grip
	grip.weight = smoothstep(.0, .25, time)
	grip.targets = {".L":bar.to_global(Vector3(-.233,0,0)), ".R":bar.to_global(Vector3(.233,0,0))}
	grip.rings = grip.targets.duplicate()
	if speed > .15 and w.sound.output:
		rollers.pitch_scale = clampf(.78 + speed * .082, .78, 1.32)
		rollers.volume_db = lerpf(-19., -5., clampf(speed / 6., 0., 1.))
		if not rollers.playing: rollers.play()
	elif rollers.playing: rollers.stop()

func ankle(left: bool, clearance: float) -> Vector3:
	if left: return rig.to_global(Vector3(-.023, clearance + .114, .045))
	# While pushing, foot travel relative to the deck cancels forward
	# motion on the ground. Fold the knee on the return stroke.
	var recovery := clampf((phase - .19) / .81, 0., 1.)
	var z := phase * 2.4 - .165 if phase < .19 else lerpf(.291, -.165, smoothstep(0., 1., recovery))
	return rig.to_global(Vector3(.185, clearance + .151 * sin(PI * recovery) * push, z * push))

func _gate_axis(i: int) -> Vector2:
	return (course[mini(i + 1, course.size() - 1)] - course[i - 1]).normalized()

func in_gate(point: Vector2) -> bool:
	var offset := point - course[index]
	var axis := _gate_axis(index)
	return absf(offset.dot(axis)) <= .34 and absf(offset.cross(axis)) <= RADIUS - .12

# Movement remains camera-relative. Advice refers to the direction of
# travel even when looking sideways. Project the front wheel's path
# onto the same line as the pennants and the scoring opening.
func direction_hint() -> String:
	var gap := course[index] - _xz(w.player.position)
	var forward := Vector2(-sin(yaw), -cos(yaw))
	var axis := _gate_axis(index)
	var along := forward.dot(axis)
	if absf(along) > .01:
		var distance := gap.dot(axis) / along
		if distance >= 0. and (forward * distance - gap).length() < RADIUS - .12:
			return "Kurs halten" if velocity > .1 else "Zum goldenen Tor"
	var turn := forward.angle_to(gap)
	if absf(turn) > 2.: return "Wenden"
	return "Links lenken" if turn < 0. else "Rechts lenken"

func advance(dt: float):
	time += dt
	warning = maxf(0., warning - dt)
	_align(dt)
	var incoming := (course[index] - course[index - 1]).normalized()
	if not in_gate(_xz(w.player.position)): return
	gates[index - 1].hide()
	split_times.append(s.state.clock)
	s.state.choices["M05-time-%d" % index] = s.state.clock
	if index == course.size() - 1:
		var elapsed: float = s.state.clock
		var paid: bool = s.state.rewarded.has("M05-Garage-Cup")
		if split_times.size() == 4:
			s.state.choices["M05-times"] = "%.1f · %.1f · %.1f · %.1f s" % split_times
		park()
		_clear_ticket()
		s.event("check", CHECK)
		if g.notice != "Speichern fehlgeschlagen!":
			var result := "Richtzeit erreicht" if elapsed <= PAR else "Im Ziel"
			g.notify("Garage-Cup · %.1f s · %s%s" % [elapsed, result, "" if paid else " · +10 QF"])
		return
	var outgoing := course[index + 1] - course[index]
	camera_turn = -incoming.angle_to(outgoing) * .87
	index += 1
	if index == 3:
		s.state.choices.erase(TURN)
		s.event("check", CHECK)
	else:
		s.state.choices[TURN] = true
		g.save_progress()
	_highlight()

func hud():
	g.objective.text = "M05 · Trottinett    Tor %d / 4    %.1f s    %d km/h" % [index, s.state.clock, roundi(velocity * 3.6)]
	if warning > 0.: g.objective.text = "Am Rand der Wiese · Zurück zum goldenen Tor"
	var gap := course[index] - _xz(w.player.position)
	g.hint.text = "%s  ·  %.1f m zum Tor  ·  Loslassen bremst" % [direction_hint(), gap.length()]
	if g.notice_time > 0.:
		g.hint.text = g.notice
	g.objective.show()
	w.action_button.show()
	w.action_button.text = "Absteigen"
	g.journal_button.hide()

func _add_gate(i: int):
	var gate := Node3D.new()
	w.add_child(gate)
	gates.append(gate)
	gate.visible = i >= index
	var side := _gate_axis(i).orthogonal()
	for sign in [-1, 1]:
		var pos: Vector2 = course[i] + side * sign * RADIUS
		var base: Vector3 = w._ground_point(pos.x, pos.y)
		for band in [[.21,.19,.075,.0375], [.17,.128,.16,.155], [.128,.10,.105,.2875],
				[.10,.06,.15,.415], [.033,.033,.86,.91]]:
			var pole := MeshInstance3D.new()
			var taper := CylinderMesh.new()
			taper.radial_segments = 12
			taper.rings = 1
			taper.bottom_radius = band[0]
			taper.top_radius = band[1]
			taper.height = band[2]
			pole.mesh = taper
			pole.position = base + Vector3.UP * float(band[3])
			gate.add_child(pole)
			pole.set_meta("stripe", band[3] == .2875)
		var pennant := MeshInstance3D.new()
		var panel := BoxMesh.new()
		panel.size = Vector3(.45,.34,.025)
		pennant.mesh = panel
		pennant.position = base + Vector3.UP * 1.11 + Vector3(side.x,0,side.y) * sign * .225
		pennant.rotation.y = atan2(-side.y, side.x)
		gate.add_child(pennant)
		if i == course.size() - 1:
			for cell in 12:
				if (cell + cell / 4) % 2: continue
				var square := MeshInstance3D.new()
				var tile := BoxMesh.new()
				tile.size = Vector3(.1125, .113, .03)
				square.mesh = tile
				square.material_override = w._material(Color("#212936"))
				square.position = Vector3((cell % 4 - 1.5) * .1125, (cell / 4 - 1) * .113, 0)
				pennant.add_child(square)

func _highlight():
	var active = w._material(Color("#ffb41b"))
	var future = w._material(Color("#167b79"))
	var white = w._material(Color.WHITE_SMOKE)
	for i in gates.size():
		var tint = active if i + 1 == index else future
		for pole in gates[i].get_children():
			pole.material_override = white if pole.get_meta("stripe",false) else tint
