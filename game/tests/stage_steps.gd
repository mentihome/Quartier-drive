extends "res://tests/world_corridor.gd"

const Stride = preload("res://scripts/stride_contact.gd")

# Sample after the solver while the modified bone transforms still exist.
# Use the actual hard edges of the boards, independently of the blend.
class ShoeProbe extends SkeletonModifier3D:
	var stance: Stride
	var base: Vector3
	var minimum := INF
	var samples := 0
	var soles: Array[PackedVector3Array] = []
	var mesh_minimum := INF
	var contacts := 0
	var supported := 0

	# Both trainers are rigidly skinned. Convert the actual vertices to
	# ankle space once so the measurement is independent of the IK outline.
	func bind_trainers(rig: Skeleton3D, shoes: MeshInstance3D):
		var surface := shoes.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
		var weights: PackedFloat32Array = surface[Mesh.ARRAY_WEIGHTS]
		var joints: PackedInt32Array = surface[Mesh.ARRAY_BONES]
		assert(joints.size() == vertices.size() * 4)
		var skin := shoes.skin
		for leg in stance.legs:
			var points := PackedVector3Array()
			for i in skin.get_bind_count():
				var bone := skin.get_bind_bone(i)
				if bone < 0: bone = rig.find_bone(skin.get_bind_name(i))
				if bone != leg.ankle: continue
				var bind := skin.get_bind_pose(i)
				for j in vertices.size():
					if joints[j * 4] != i: continue
					assert(is_equal_approx(weights[j * 4], 1.))
					points.append(bind * vertices[j])
			assert(points.size() > 50)
			soles.append(points)

	func _process_modification():
		var rig := get_skeleton()
		var gap := INF
		for side in stance.legs.size():
			var leg := stance.legs[side]
			var foot := rig.get_bone_global_pose(leg.ankle)
			var ankle := rig.to_global(foot.origin) - base
			var axis := (rig.global_basis * foot.basis * leg.sole_axis).normalized()
			for length in [-.046, 0., .144]:
				var point: Vector3 = ankle + axis * length
				if absf(point.x) > 1. or point.z < -2.78 or point.z > -1.75: continue
				var level := clampi(floori((point.z + 2.78) / .34) + 1, 1, 3)
				minimum = minf(minimum, point.y - stance.clearance - level * .2)
				samples += 1
			var pose := rig.global_transform * foot
			pose.origin -= base
			for point in pose * soles[side]:
				if absf(point.x) > 1. or point.z < -2.78 or point.z > -1.75: continue
				var level := clampi(floori((point.z + 2.78) / .34) + 1, 1, 3)
				gap = minf(gap, point.y - level * .2)
		if is_finite(gap):
			contacts += 1
			if absf(gap) <= .03: supported += 1
			mesh_minimum = minf(mesh_minimum, gap)

# Walk straight up the centre of the steps, then reverse off the deck.
# 30 Hz, using the same controller and capsule as a normal walk.
func run():
	await start()
	summer.film.finish()
	w.heading = 0.
	w.detail.stage(-31, 1)
	var stage: Vector3 = w._ground_point(-31, 1)
	var stance: Stride
	for node in w.avatar.skeleton.get_children():
		if node is Stride: stance = node
	assert(stance)
	var levels := {}
	var planted := 0
	var peak := 0.
	# A full stride can skip a tread. Offset the initial footfall and
	# check all three support heights across both complete traversals.
	for start_z in [-3.34, -3.48]:
		w.player.position = w._ground_point(-31, start_z, .91)
		w.avatar.rotation.y = PI
		for i in 12: await process_frame
		for i in 192:
			w.move_touch = Vector2(0, .34 if i < 86 else (-.34 if i >= 96 and i < 182 else 0.))
			await process_frame
			var rise: float = w.player.position.y - .85 - stage.y
			peak = maxf(peak, rise)
			if i == 92:
				assert(w.player.is_on_floor() and w.player.position.z > stage.z - 1.65)
				assert(absf(rise - .60) < .01)
			for leg in stance.legs:
				if not leg.planted or leg.influence < .95: continue
				var z: float = leg.surface.z - stage.z
				if z < -2.76 or z > -1.76: continue
				var step := roundi((z + 2.6) / .34) + 1
				assert(absf(leg.surface.y - stage.y - step * .20) < .003)
				assert(leg.normal.dot(Vector3.UP) > .99)
				levels[step] = true
				planted += 1
		assert(w.player.is_on_floor() and w.player.position.z < -3.0)
		assert(absf(w.player.position.y - .85 - stage.y) < .02)
	assert(levels.has_all([1,2,3]) and peak < .65)
	var roles := 6 if "--all-roles" in OS.get_cmdline_user_args() else 1
	for role in roles:
		if role != w.selected:
			w._open_menu()
			w._select(role - w.selected)
			w.menu.enter.pressed.emit()
			for i in 4: await physics_frame
			summer.film.finish()
			w.heading = 0.
			stance = null
			for node in w.avatar.skeleton.get_children():
				if node is Stride: stance = node
		assert(stance and w.selected == role)
		var probe := ShoeProbe.new()
		probe.stance = stance
		probe.base = stage
		probe.bind_trainers(w.avatar.skeleton, w.avatar.model.find_child("Groom and trainers", true, false))
		w.avatar.skeleton.add_child(probe)
		for side in [1, -1]: await diagonal(stage, side)
		print("SOLE ", role, " samples ", probe.samples, " minimum ", probe.minimum)
		assert(probe.samples > 450 and probe.minimum >= -.025)
		print("TRAINERS ", role, " minimum ", probe.mesh_minimum, " supported ", probe.supported, "/", probe.contacts)
		assert(probe.contacts > 125 and probe.mesh_minimum >= -.020)
		# Exclude a false pass from lifting both legs well above the steps.
		assert(probe.supported >= probe.contacts * .90)
	print("STEPS PASS ", levels, " planted ", planted, " peak ", peak)
	w.queue_free()
	await process_frame
	quit()

# Approach both edges of the central steps. The left run is next to
# the existing ramp. Only set the spawn point before each round trip.
func diagonal(stage: Vector3, side: int):
	var start_point := Vector2(stage.x + side * .70, stage.z - 4.58)
	var direction := Vector2(-side * .30, 1).normalized()
	w.player.position = w._ground_point(start_point.x, start_point.y, .91)
	w.avatar.rotation.y = atan2(-direction.x, -direction.y)
	for i in 20: await process_frame
	# Push against the rail before turning uphill. Without a collider
	# the body catches the outside of the ramp, then drops onto the path.
	if side == -1:
		w.move_touch = Vector2(-.41, 0)
		for i in 15: await process_frame
		w.move_touch = Vector2.ZERO
		for i in 10: await process_frame
		assert(absf(w.player.position.x - start_point.x) < .02)
		assert(w.player.is_on_floor() and absf(w.player.position.y - .85 - stage.y) < .02)
	var previous: Vector3 = w.player.position
	var largest := 0.
	var airborne := 0
	# Brake earlier on the way down. Uphill travel loses speed on the slope.
	for i in 204:
		var input := .41 if i < 84 else (-.41 if i >= 102 and i < 178 else 0.)
		w.move_touch = direction.rotated(w.heading) * input
		await process_frame
		var point: Vector3 = w.player.position
		largest = maxf(largest, point.distance_to(previous))
		if not w.player.is_on_floor(): airborne += 1
		previous = point
		if i == 99:
			print("DIAGONAL landing ", side, " ", point - stage)
			assert(w.player.is_on_floor() and point.z >= stage.z - 1.40)
			assert(absf(point.y - .85 - stage.y - .6) < .01)
	var error := Vector2(previous.x, previous.z).distance_to(start_point)
	print("DIAGONAL return ", side, " error ", error, " frame ", largest, " airborne ", airborne)
	assert(w.player.is_on_floor() and absf(previous.y - .85 - stage.y) < .02)
	assert(airborne == 0 and error < .05 and largest < .07)
