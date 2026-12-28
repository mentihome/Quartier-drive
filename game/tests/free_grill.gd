extends "res://tests/world_corridor.gd"

# Test the public rig in the neighbourhood, including the shared station
# and the old portable clip. The M11 three-skewer exercise has separate tests.
class Sample extends SkeletonModifier3D:
	var grate:Vector3
	var count:=0
	var min_height:=INF
	var nearest:=INF
	var scale_max:=0.
	var max_reach:=0.
	var hand_control:SkeletonModifier3D

	func _process_modification():
		if not hand_control or hand_control.weight<.999:return
		var rig:=get_skeleton()
		var pose:=rig.get_bone_global_pose(rig.find_bone("Barbecue"))
		scale_max=maxf(scale_max,pose.basis.get_scale().length())
		var food:=rig.to_global(rig.get_bone_global_pose(rig.find_bone("Wing")).origin)
		min_height=minf(min_height,food.y-grate.y)
		nearest=minf(nearest,Vector2(food.x-grate.x,food.z-grate.z).length())
		var reach:float=hand_control.contacts[".R"].distance_to(hand_control.targets[".R"])
		max_reach=maxf(max_reach,reach)
		count+=1

func run():
	await start()
	var activity=game.activity
	var skewers=w.detail.dressing.resting_food
	var centre:Vector3=summer.destination("grill")
	var station:=-1
	for i in game.destinations.size():
		if game.destinations[i].id=="grill":station=i
	assert(station>=0)
	summer.film.finish()
	for role in 6:
		if role!=w.selected:
			w._open_menu()
			w._select(role-w.selected)
			w.menu.enter.pressed.emit()
			for tick in 4:await physics_frame
			summer.film.finish()
		w.player.position=w._ground_point(-28.82,-12.35,.91)
		w.avatar.rotation.y=0.
		for tick in 14:await physics_frame
		var pos:Vector3=w.player.position
		game.destination(station)
		assert(game.dialog_open)
		game.dialog_box.get_child(2).pressed.emit()
		assert(activity.active and activity.at_kettle and not skewers.visible)
		var sample:=Sample.new()
		sample.grate=centre
		sample.hand_control=activity.kettle_grip
		w.avatar.skeleton.add_child(sample)
		for tick in 63:await process_frame
		print("FREE GRILL ",role," poses ",sample.count," bowl ",sample.scale_max," wing ",sample.min_height," nearest ",sample.nearest," grip ",sample.max_reach)
		assert(sample.count>40 and sample.scale_max<.001)
		assert(sample.min_height>.948 and sample.nearest<.5)
		assert(sample.max_reach<.005 and w.player.position.distance_to(pos)<.02)
		var grip=activity.kettle_grip
		if role%2==0:activity.cancel()
		else:
			for portion in 4:
				while activity.phase<.6:await physics_frame
				activity.action()
		assert(not activity.active and not activity.at_kettle and skewers.visible)
		assert(not is_finite(grip.grate_y))
		sample.queue_free()
		for tick in 4:await process_frame
	# The same interaction also works from the edge of the action radius.
	w.player.position=w._ground_point(centre.x,centre.z+2.4,.91)
	for tick in 8:await physics_frame
	activity.practice_at_kettle()
	assert(activity.kettle_walk>0. and not activity.at_kettle)
	activity.cancel()
	assert(activity.kettle_walk==0. and not activity.active)
	activity.practice_at_kettle()
	activity.action()
	for tick in 145:
		var before:Vector3=w.player.position
		await physics_frame
		assert(w.player.position.distance_to(before)<.045)
		if activity.at_kettle:break
	assert(activity.at_kettle and not skewers.visible and activity.hit_count==0)
	activity.cancel()
	activity.start("grill")
	assert(activity.active and not activity.at_kettle and skewers.visible)
	activity.cancel()
	w.queue_free()
	await process_frame
	print("FREE GRILL PASS")
	quit()
