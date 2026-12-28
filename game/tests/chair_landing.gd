extends "res://tests/world_corridor.gd"

# Compare the rigidly skinned tyres to the plank tops, independently
# of the physics shapes. At the turn, include both front caster treads.
class Tread extends SkeletonModifier3D:
	var ramp: Transform3D
	var length: float
	var deck: Vector3
	var joints: Array[int] = []
	var patches: Array[PackedVector3Array] = []
	var worst := PackedFloat32Array([INF, INF, INF])
	var peak := PackedFloat32Array([-INF, -INF, -INF])
	var samples := 0

	func bind(rig: Skeleton3D, mesh: MeshInstance3D, start: Vector3, end: Vector3):
		deck = end + Vector3(1.69, .003, 1.79)
		ramp = Transform3D(Basis.looking_at((end - start).normalized()), start).affine_inverse()
		length = start.distance_to(end)
		var data := mesh.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var skin := mesh.skin
		for name in ["WheelL", "WheelR", "Frame"]:
			var points := PackedVector3Array()
			var bone := rig.find_bone(name)
			assert(bone >= 0)
			joints.append(bone)
			for i in skin.get_bind_count():
				if skin.get_bind_bone(i) != bone and skin.get_bind_name(i) != name: continue
				var bind_pose := skin.get_bind_pose(i)
				for j in vertices.size():
					if bones[j * 4] != i: continue
					var v := vertices[j]
					# The casters are part of the frame, ahead of the rear wheels.
					if name == "Frame" and (v.y > .125 or v.z < .25 or v.z > .45): continue
					assert(is_equal_approx(weights[j * 4], 1.))
					points.append(bind_pose * v)
			assert(points.size() > 15)
			patches.append(points)

	func _process_modification():
		var rig := get_skeleton()
		if absf(rig.global_position.x - deck.x + 1.69) > .6: return
		if absf(rig.global_position.z - deck.z + 1.8) > .50: return
		samples += 1
		for i in joints.size():
			var pose := rig.global_transform * rig.get_bone_global_pose(joints[i])
			var gap := INF
			for vertex in pose * patches[i]:
				var p := ramp * vertex
				var u := fposmod(-p.z, length / 24.)
				if absf(p.x) < .575 and p.z < 0. and p.z > -length and u > .003 and u < length / 24. - .003:
					gap = minf(gap, p.y - .0425)
				var local := vertex - deck
				if absf(local.z) < 1.8 and absf(local.x) < 2.5 and absf(local.z - .19 * roundf(local.z / .19)) <= .09:
					gap = minf(gap, local.y)
			worst[i] = minf(worst[i], gap)
			peak[i] = maxf(peak[i], gap)

func run():
	await start()
	summer.film.finish()
	w.detail.stage(-31, 1)
	var rider = w.npcs[6].node
	var trip = rider.route
	trip.home = Vector2(-32.69, -5.18)
	trip.point = trip.home
	trip.end = Vector2(-32.69, -.41)
	trip.planned = true
	trip.returning = false
	trip.arrivals = 0
	trip.yaw = PI
	trip.pause = .45
	var probe := Tread.new()
	var start_point: Vector3 = w._ground_point(-32.69, -4.45, .046)
	var end: Vector3 = w._ground_point(-31, 1) + Vector3(-1.69, .625, -1.79)
	probe.bind(rider.skeleton, rider.model.find_child("Mobility", true, false), start_point, end)
	rider.skeleton.add_child(probe)
	for tick in 1200:
		await process_frame
		if trip.arrivals == 2: break
	print("LANDING ", probe.samples, " minimum ", probe.worst, " peak ", probe.peak)
	assert(trip.arrivals == 2 and probe.samples > 40)
	for i in 3:
		assert(probe.worst[i] > -.020 and probe.peak[i] < .045)
	print("CHAIR LANDING PASS")
	w.queue_free()
	await process_frame
	quit()
