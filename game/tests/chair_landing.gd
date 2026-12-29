extends "res://tests/stage_visit.gd"

# Compare the rigidly skinned tyres to the plank tops, independently
# of the physics shapes. At the turn, include both front caster treads.
class Tread extends SkeletonModifier3D:
	var ramp: Transform3D
	var length: float
	var deck: Vector3
	var joints: Array[int] = []
	var patches: Array[PackedVector3Array] = []
	var worst := PackedFloat32Array()
	var peak := PackedFloat32Array()
	var samples := 0

	func bind(rig: Skeleton3D, mesh: MeshInstance3D, start: Vector3, end: Vector3):
		deck = end + Vector3(1.69, .045, 1.79)
		ramp = Transform3D(Basis.looking_at((end - start).normalized()), start).affine_inverse()
		length = start.distance_to(end)
		var data := mesh.mesh.surface_get_arrays(0)
		var vertices: PackedVector3Array = data[Mesh.ARRAY_VERTEX]
		var weights: PackedFloat32Array = data[Mesh.ARRAY_WEIGHTS]
		var bones: PackedInt32Array = data[Mesh.ARRAY_BONES]
		var skin := mesh.skin
		var hubs := ["WheelL", "WheelR"]
		if rig.find_bone("CasterL") >= 0:
			hubs.append_array(["CasterL", "CasterR"])
		else:
			hubs.append("Frame")
		for name in hubs:
			worst.append(INF)
			peak.append(-INF)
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
					# On the legacy rig the casters are part of the frame, ahead of the rear wheels.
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

# Exercise the existing M12 visit, including the interruption for dialogue.
# The trip and both stage choices are owned by the shared scenario.
func round_trip():
	var rider = w.npcs[6].node
	var probe := Tread.new()
	var base: Vector3 = w.detail.stage_stairs.base
	var start_point: Vector3 = w._ground_point(base.x - 1.69, base.z - 5.45)
	var end := base + Vector3(-1.69, .583, -1.79)
	probe.bind(rider.skeleton, rider.model.find_child("Mobility", true, false), start_point, end)
	rider.skeleton.add_child(probe)
	if not await super.round_trip(): return false
	print("LANDING ", probe.samples, " minimum ", probe.worst, " peak ", probe.peak)
	assert(probe.samples > 20)
	for i in probe.joints.size():
		assert(probe.worst[i] > -.020 and probe.peak[i] < .045)
	print("CHAIR LANDING PASS")
	return true
