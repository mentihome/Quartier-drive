extends SceneTree
# Adapted from tests/grill.gd at 9ff3b9f (#4). Use only the six public adult slots.

func _initialize():
	check.call_deferred()

func check():
	var lib=load("res://scripts/characters.gd")
	for i in 6:
		var actor=lib.public_actor("adult"+str(i))
		assert(actor)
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
	var worst:=0.
	var highest:=0.
	var lowest:=INF
	for frame in range(85):
		player.seek(frame/24.,true)
		for node in sk.get_children():
			if node is SkeletonModifier3D:node._process_modification()
		var finger:Vector3=sk.get_bone_global_pose(sk.find_bone("finger3-1.R")).origin
		var wrist:Vector3=sk.get_bone_global_pose(sk.find_bone("wrist.R")).origin
		var palm:Vector3=sk.to_global(finger.lerp(wrist,.23))
		var handle:Transform3D=sk.global_transform*sk.get_bone_global_pose(sk.find_bone("Tongs"))
		var a=handle*Vector3(0,.063,0)
		var b=handle*Vector3(0,-.043,0)
		var distance:=palm.distance_to(Geometry3D.get_closest_point_to_segment(palm,a,b))
		worst=maxf(worst,distance)
		var food:Vector3=sk.to_global(sk.get_bone_global_pose(sk.find_bone("Wing")).origin)
		var tip:Vector3=handle*Vector3(0,-.23,0)
		highest=maxf(highest,food.distance_to(tip))
		lowest=minf(lowest,food.y)
	print("Maximum palm-to-handle-axis distance in metres ",worst)
	print("Maximum wing-to-tip distance in metres ",highest)
	print("Minimum wing centre height in metres ",lowest)
	assert(worst<.005)
	assert(highest<.005)
	actor.free()
