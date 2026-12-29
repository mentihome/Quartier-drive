extends SceneTree
# Drive the shared input vector throughout. Only the existing door actions move between zones.
var w
var game
var summer

func _initialize():
	for path in ["user://summer_v2.json","user://summer_v2.json.bak","user://neighbors_story_v1.json"]:
		if FileAccess.file_exists(path):
			push_error("Use an empty XDG_DATA_HOME")
			quit(2)
			return
	call_deferred("run")

func start():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	game=w.life
	summer=game.summer
	w._start_play()
	await physics_frame
	await physics_frame

# A queued kick can still be intercepted. Bound the wait, then let the
# caller check the actual score, velocity or cancellation.
func wait_for_shot(f):
	for i in ceili(Engine.physics_ticks_per_second*.40):
		if not f.squad or f.squad.pending_shot.is_zero_approx():return
		await physics_frame
	assert(false,"Shot approach timed out")

func walk(to:Vector2):
	for frame in 1900:
		var delta:Vector2=to-Vector2(w.player.position.x,w.player.position.z)
		if delta.length()<.23:
			w.move_touch=Vector2.ZERO
			print("reached ",to," in ",game.zone," held=",game.held)
			return
		w.move_touch=delta.normalized().rotated(w.heading)
		await physics_frame
	push_error("Blocked at %s heading for %s"%[w.player.position,to])
	quit(1)

# M02 pauses the resident at the landing. Follow the real speaker,
# complete the conversation at arm's length and continue past the chair.
func meet_at_landing():
	var resident=w.npcs[6].node
	assert(summer.approach_actor()==resident)
	for frame in 440:
		var direction:Vector3=(resident.position-w.player.position).slide(Vector3.UP)
		if direction.length()<1.26:break
		w.move_touch=Vector2(direction.x,direction.z).normalized().rotated(w.heading)
		await physics_frame
	w.move_touch=Vector2.ZERO
	var gap:float=(resident.position-w.player.position).slide(Vector3.UP).length()
	assert(gap>=1.10 and gap<1.26)
	assert(game.nearest().get("kind")=="npc" and game.nearest().index==6)
	w._do_action()
	assert(game.dialog_open and game.conversation.speaker==resident)
	game.dialog_box.get_child(2).pressed.emit()
	assert(not game.dialog_open and summer.state.step==7 and summer.approach_actor()==null)
	assert(game.Saves.restore().summer.step==7)
	print("LANDING TALK PASS · M02 ",gap," m · plan saved")

func clearance():
	var space=w.get_world_3d().direct_space_state
	var query:=PhysicsShapeQueryParameters3D.new()
	query.exclude=[w.player.get_rid()]
	var sphere:=SphereShape3D.new()
	sphere.radius=.28
	query.shape=sphere
	for id in ["C00","C03"]:
		var previous:Vector3=w.detail.corridor.shot(id,0).origin
		for i in 401:
			var pose:Transform3D=w.detail.corridor.shot(id,i/400.)
			query.transform=pose
			assert(space.intersect_shape(query,1).is_empty())
			assert(pose.origin.distance_to(previous)<.3)
			previous=pose.origin
	# Check the outside edge of the visible furniture as well as the physical footprint.
	var decor:=preload("res://world/summer/furniture.gd")
	for pos in [decor.CHAIR,decor.HEARTH]:
		var radius:=.86 if pos==decor.CHAIR else .54
		# Keep the entire adult walking circle clear, including shoulder width.
		assert(pos.distance_to(w.npcs[3].home)>1.3+radius+.42)
		for i in 64:
			assert(not w.detail.corridor.on_path(pos+Vector2.from_angle(i*TAU/64.)*radius))
	var chair=w.npcs[6]
	assert(chair.id=="child0" and chair.node.chair)
	sphere.radius=.48
	for side in [-1,1]:
		var bench:=Vector2(w.terrace.CENTER+w.detail.near_bench_offset(side))
		for x in [-1.27,0.,1.27]: assert(not w.detail.corridor.on_path(bench+Vector2(x,0)))
	for i in 96:
		var p:Vector2=chair.base+Vector2.from_angle(i*TAU/96.)*1.3
		query.transform=Transform3D(Basis.IDENTITY,w._ground_point(p.x,p.y,.8))
		assert(space.intersect_shape(query,1).is_empty())
		for table in w.detail.corridor.PICNIC:
			var offset:Vector2=(p-table).abs()
			assert(maxf(offset.x,offset.y)>1.48)
	if "route" in chair.node and chair.node.route:
		var trip=chair.node.route
		assert(trip.planned and trip.arrivals>0)
		for i in 25:
			var at:Vector2=trip.home.lerp(trip.end,i/24.)
			query.transform=Transform3D(Basis.IDENTITY,w._ground_point(at.x,at.y,.8))
			assert(space.intersect_shape(query,1).is_empty())
			for table in w.detail.corridor.PICNIC:
				var delta:Vector2=(at-table).abs()
				assert(maxf(delta.x,delta.y)>1.48)
		print("child0 route ",trip.home," to ",trip.end)
	print("Camera sweeps and child0 wheel clearance pass")

func collect_kit():
	var strips:=0
	var tiles:=get_nodes_in_group("road_tiles")
	for tile in tiles:
		strips+=tile.mesh.surface_get_array_len(0)/6
	var expected:=0
	for road in w.map_data.roads:
		if road.type=="footway" and absf(road.points[0][0]+9.86)<.1: continue
		expected+=road.points.size()-1
	print("Original road segments retained: ",strips," expected=",expected," batches=",tiles.size())
	assert(strips==expected and tiles.size()<100)
	var ids:Dictionary={}
	for d in game.destinations:
		assert(not ids.has(d.id))
		ids[d.id]=d.pos
	for id in ["fest","pitch","stage","garden","leaves","pass","grill","picnic"]:
		assert(ids.has(id))
	# Start at M01's garage objective. No item or actor is moved by the test.
	summer.state.step=4
	summer.refresh()
	await walk(Vector2(-9,-69))
	var door:Vector3=game.doors[summer.garage].pos
	await walk(Vector2(door.x,door.z))
	w._do_action()
	assert(game.zone=="room4")
	await walk(Vector2(-92,2))
	await walk(Vector2(-92,-1.7))
	await walk(Vector2(-90,-3))
	w._do_action()
	assert(game.held>=0 and game.items[game.held].id=="kit")
	await walk(Vector2(-92,-1.6))
	await walk(Vector2(-92,2))
	await walk(Vector2(-90,4))
	w._do_action()
	assert(game.zone=="outside" and game.held>=0)
	await walk(Vector2(-9,-69))

func check_paving():
	# Independent samples from the authored gravel height and court. The
	# underlying terrain collision and the higher original road do not move.
	var ground = w.avatar.ground
	for xz in [Vector2(-32.69,-5.3),Vector2(-32.69,-5.9),Vector2(-32.69,-6.2),Vector2(-28,-3)]:
		var p:Vector3 = w._ground_point(xz.x,xz.y)
		var raised:float = ground.lift(p,p.y)
		assert(raised > .035 and raised < .047)
		assert(is_zero_approx(ground.lift(p,p.y+.12)))
	var landing:Vector3 = w._ground_point(-23.5,-1)
	assert(absf(ground.lift(landing,landing.y)-.055)<.001)
	var garage:Vector3 = w._ground_point(-8,-66)
	assert(absf(ground.lift(garage,garage.y)-.13044)<.003)
	print("PAVING PASS · ramp approach, landing and garage road")

func run():
	await start()
	check_paving()
	if "film" in summer:
		summer.film.play("C00")
		await verify_shot("C00")
	await collect_kit()
	await walk(Vector2(-12.9,-10))
	await walk(Vector2(-23.7,-10))
	game.drop_or_shoot()
	assert(game.held==-1 and summer.state.step==6)
	await walk(Vector2(-18,-10))
	await walk(Vector2(-21,-7))
	await meet_at_landing()
	await walk(Vector2(-23.5,-1))
	await walk(Vector2(-28,-3))
	await walk(Vector2(-34,-6))
	await walk(Vector2(-37,-10))
	assert(not summer.built)
	# Trigger the real goal action at the last M03 step.
	summer.state.step=13
	summer.refresh()
	w._do_action()
	assert(game.dialog_open)
	game.dialog_box.get_child(2).pressed.emit()
	assert(summer.built and summer.state.step==14)
	if "film" in summer:
		assert(summer.film.scene_id=="C03")
		await verify_shot("C03")

	game.save_progress()
	w.queue_free()
	await process_frame
	await start()
	assert(summer.built and summer.stage_size=="" and summer.state.step==14)
	# Exercise the return route with goals present, then trigger M12 at its actual marker.
	await walk(Vector2(-34,-6))
	await walk(Vector2(-28,-3))
	await walk(Vector2(-30,-2))
	for i in summer.STEPS.size():
		if summer.STEPS[i][0]=="M12" and summer.STEPS[i][1]=="build":
			summer.state.step=i
			break
	summer.refresh()
	w._do_action()
	assert(game.dialog_open)
	game.dialog_box.get_child(2).pressed.emit()
	assert(summer.stage_size=="Kleine Bühne")
	game.save_progress()
	w.queue_free()
	await process_frame
	await start()
	assert(summer.stage_size=="Kleine Bühne" and summer.built)
	if "route" in w.npcs[6].node:
		for i in 225: await physics_frame
	clearance()
	print("WORLD CORRIDOR PASS")
	w.queue_free()
	await process_frame
	quit()


func verify_shot(id:String):
	var film=summer.film
	for time in [540,1280]:
		summer.state.minutes=time
		summer.refresh()
		w.detail.weather.last_clock=-1
		if film.scene_id=="": film.play(id)
		var span:float=w.detail.corridor.ESTABLISHING_SECONDS[id]
		for i in 5:
			film.elapsed=span*(i+.25)/5.
			await process_frame
			await process_frame
			assert(film.camera.current)
			assert(film.camera.global_transform.is_equal_approx(w.detail.corridor.shot(id,film.elapsed/span)))
		film.finish()
		var rider=w.npcs[6].node
		if "route" in rider and rider.route:
			assert(is_finite(rider.route.speed),"Zero-time film pose advanced child0")
			for wheel in rider.wheel: assert(wheel.transform.is_finite())
		assert(w.camera.current and w.is_physics_processing())
		print("StoryFilm ",id," at ",time," minutes, shared camera returned")
	summer.state.minutes=540
	summer.refresh()
	w.detail.weather.last_clock=-1
