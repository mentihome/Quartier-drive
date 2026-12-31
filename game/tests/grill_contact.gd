extends SceneTree
# Adapted from tests/grill.gd at 9ff3b9f (#4). Use only the six public adult slots.

# Evaluate the right hand with the skin matrices of the current pose.
# Measuring a virtual palm centre on the axis missed a handle inside the hand.
class Hand:
	var vertices: PackedVector3Array
	var weights: PackedFloat32Array
	var joints: PackedInt32Array
	var ids: Array[int] = []
	var bones: Array[int] = []
	var binds: Array[Transform3D] = []

	func _init(sk: Skeleton3D, body: MeshInstance3D):
		var surface := body.mesh.surface_get_arrays(0)
		vertices = surface[Mesh.ARRAY_VERTEX]
		weights = surface[Mesh.ARRAY_WEIGHTS]
		joints = surface[Mesh.ARRAY_BONES]
		assert(joints.size() == vertices.size() * 4)
		var selected := {}
		for i in body.skin.get_bind_count():
			var bone := body.skin.get_bind_bone(i)
			if bone < 0: bone = sk.find_bone(body.skin.get_bind_name(i))
			assert(bone >= 0)
			bones.append(bone)
			binds.append(body.skin.get_bind_pose(i))
			var joint := sk.get_bone_name(bone)
			if joint == "wrist.R" or (joint.begins_with("finger") and joint.ends_with(".R")):
				selected[i] = true
		for i in vertices.size():
			for k in 4:
				var j := i * 4 + k
				if joints[j] in selected and weights[j] > 0.:
					ids.append(i)
					break
		assert(ids.size() > 100)

	func sample_skin(sk: Skeleton3D, handle: Transform3D) -> PackedVector3Array:
		var to_tool := handle.affine_inverse() * sk.global_transform
		var poses: Array[Transform3D] = []
		for i in bones.size():
			poses.append(to_tool * sk.get_bone_global_pose(bones[i]) * binds[i])
		var points := PackedVector3Array()
		for i in ids:
			var p := Vector3.ZERO
			for k in 4:
				var j := i * 4 + k
				if weights[j] > 0.:
					p += (poses[joints[j]] * vertices[i]) * weights[j]
			points.append(p)
		return points

	func nearest_axis(sk: Skeleton3D, handle: Transform3D) -> float:
		var nearest := INF
		for p in sample_skin(sk, handle):
			if p.y < -.043 or p.y > .063: continue
			# Two flared hexagonal rails, 9 mm circumradius. Reflect to
			# the nearer side and interpolate its axis between the end caps.
			var x := absf(p.x) - lerpf(.010, .009, (p.y + .043) / .106)
			nearest = minf(nearest, x*x + p.z*p.z)
		return sqrt(nearest)

func _initialize():
	check.call_deferred()

func check():
	var lib=load("res://scripts/characters.gd")
	var residents:="--residents" in OS.get_cmdline_user_args()
	for tier in ([2,1,0] if residents else [lib.quality]):
		lib.quality=tier
		for i in 6:
			var actor=lib.public_actor("adult"+str(i))
			assert(actor)
			if residents:assert(actor.has_meta("resident"))
			var sk=actor.find_children("*","Skeleton3D",true,false)[0]
			assert(sk.find_bone("Tongs")>=0 and sk.find_bone("Wing")>=0)
			check_actor(actor)
	print("PASS sampled grill contact")
	quit()

func check_actor(actor:Node3D):
	root.add_child(actor)
	var player=actor.get_meta("motion_player")
	var sk=actor.find_children("*","Skeleton3D",true,false)[0]
	player.play("Grill")
	player.advance(0)
	var hand := Hand.new(sk, actor.find_child("Resident" if actor.has_meta("resident") else "Henley", true, false))
	var closest := INF
	var furthest := 0.
	var worst_angle := 0.
	var highest:=0.
	var lowest:=INF
	var min_outward:=INF
	var max_outward:=-INF
	var shoulder_id:int=sk.find_bone("upperarm01.R")
	var elbow_id:int=sk.find_bone("lowerarm01.R")
	assert(shoulder_id>=0 and elbow_id>=0)
	for frame in range(85):
		player.seek(frame/24.,true)
		for node in sk.get_children():
			if node is SkeletonModifier3D:node._process_modification()
		# Check the near-vertical reach and the lifted position across body
		# sizes. This measures lateral travel, not mesh intersections.
		var shoulder:Vector3=sk.get_bone_global_pose(shoulder_id).origin
		var elbow:Vector3=sk.get_bone_global_pose(elbow_id).origin
		var outward:=shoulder.direction_to(elbow).dot(Vector3.LEFT)
		min_outward=minf(min_outward,outward)
		max_outward=maxf(max_outward,outward)
		var finger:Vector3=sk.get_bone_global_pose(sk.find_bone("finger3-1.R")).origin
		var wrist:Vector3=sk.get_bone_global_pose(sk.find_bone("wrist.R")).origin
		worst_angle = maxf(worst_angle, rad_to_deg((wrist-elbow).angle_to(finger-wrist)))
		var handle:Transform3D=sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Tongs"))
		var distance := hand.nearest_axis(sk, handle)
		closest = minf(closest, distance)
		furthest = maxf(furthest, distance)
		var food:Vector3=sk.to_global(sk.get_bone_global_pose(sk.find_bone("Wing")).origin)
		var tip:Vector3=handle*Vector3(0,-.23,0)
		highest=maxf(highest,food.distance_to(tip))
		lowest=minf(lowest,food.y)
	print("Nearest skin vertex to a rail axis, metres ", closest, " to ", furthest)
	print("Maximum wrist angle in degrees ", worst_angle)
	print("Maximum wing-to-tip distance in metres ",highest)
	print("Minimum wing centre height in metres ",lowest)
	print("Outward elbow displacement in upper-arm lengths ",min_outward," to ",max_outward)
	assert(min_outward>.075 and max_outward<.65)
	# A vertex closer than the inradius is definitely inside the grip.
	# Also reject a floating hand and a sharp bend at the wrist.
	assert(closest > .00779 and furthest < .015)
	assert(worst_angle < 45.)
	assert(highest<.005)
	actor.free()
