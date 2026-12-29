extends "res://tests/obstacles.gd"

# The same staged approaches, sprint and touch controls as the festival suite.
const Hill = preload("res://world/homes/hillside.gd")
const Garden = preload("res://world/homes/gardens.gd")

func passage(route: Array[Vector2], radius: float):
	var body: CollisionShape3D = w.player.get_child(0)
	body.shape = body.shape.duplicate()
	body.shape.radius = radius
	w.player.position = w._ground_point(route[0].x, route[0].y, .98)
	w.player.velocity = Vector3.ZERO
	w.heading = PI
	for tick in 10: await physics_frame
	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(158,453)
	touch.pressed = true
	root.push_input(touch, true)
	var drag := InputEventScreenDrag.new()
	for target in route.slice(1):
		for tick in 165:
			var gap: Vector2 = target - pos()
			if gap.length() < .25: break
			drag.position = touch.position + gap.normalized().rotated(w.heading) * 90.
			root.push_input(drag, true)
			await physics_frame
		if pos().distance_to(target) >= .25:
			print("Blocked ", radius, " at ", pos(), " going to ", target)
			failures += 1
			break
	touch.pressed = false
	root.push_input(touch, true)
	print("PATH ", radius, " ", route.front(), " to ", route.back(), " reached ", pos())

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	for tick in 18: await physics_frame
	assert(Saves.benchmark and not Saves.scripted() and w.playing)
	for touch in [false, true]:
		await trial("masonry",Vector2(Hill.trail(2.5)+1.36,2.5),Vector2.RIGHT,.23,touch)
		await trial("bank",Vector2(Hill.trail(-34.5)+1.36,-34.5),Vector2(1.,.16),.23,touch)
		await trial("wire",Vector2(17.9,18.6),Vector2.LEFT,.031,touch)
		await trial("fence",Vector2(16.8,9.),Vector2.LEFT,.06,touch)
		await trial("glass",Vector2(14.8,9.9),Vector2.DOWN,.625,touch)
		await trial("beds",Vector2(10.56,9.),Vector2.RIGHT,.47,touch)
		await trial("oven",Garden.OVEN,Vector2.UP,.915,touch)
		await trial("rabbits",Garden.PEN,Vector2.UP,1.095,touch)
		await trial("water",Garden.SPA,Vector2.LEFT,1.5,touch)
		await trial("swing",Garden.SWING+Vector2(.72,0),Vector2.UP,.305,touch)
	var path: Array[Vector2] = [
		Vector2(11.,-10.),Vector2(20.,-10.1),Vector2(19.28,-5.),Vector2(19.3,3.3),
		Vector2(19.3,10.),Vector2(19.3,18.),Vector2(19.3,25.)]
	for width in [.40, .49]:
		await passage(path, width)
		path.reverse()
		await passage(path, width)
		path.reverse()
	assert(not FileAccess.file_exists(Saves.PATH))
	print("HILL DRIVES ",results," failures ",failures)
	if failures or results!=20:
		quit(1)
		return
	print("HILL ACCESS PASS")
	quit()
