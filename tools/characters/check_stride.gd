extends SceneTree
# Fixed 30 Hz. Compare the two passes in the real world with fictional assets.
const Stride = preload("res://scripts/stride_contact.gd")
const Cast = preload("res://scripts/characters.gd")

class Sample extends SkeletonModifier3D:
	var ankles: Array[Vector3] = []
	var spine: Array[Vector3] = []
	var forearm_gap := INF
	var measure_crouch := false

	func _process_modification():
		var rig := get_skeleton()
		spine.clear()
		for bone in ["spine05", "spine03", "spine01"]:
			var joint := rig.find_bone(bone)
			if joint >= 0: spine.append(rig.to_global(rig.get_bone_global_pose(joint).origin))
		ankles.clear()
		for side in [".R", ".L"]:
			var index := rig.find_bone("foot" + side)
			ankles.append(rig.to_global(rig.get_bone_global_pose(index).origin))
			if measure_crouch:
				var elbow := rig.get_bone_global_pose(rig.find_bone("lowerarm01" + side)).origin
				var wrist := rig.get_bone_global_pose(rig.find_bone("wrist" + side)).origin
				var knee := rig.get_bone_global_pose(rig.find_bone("lowerleg01" + side)).origin
				var nearest := Geometry3D.get_closest_point_to_segment(knee, elbow, wrist)
				forearm_gap = minf(forearm_gap, rig.to_global(knee).distance_to(rig.to_global(nearest)))

func _initialize():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or FileAccess.file_exists(Cast.BINDINGS) \
			or FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json") \
			or FileAccess.file_exists("res://world/private_profiles.json"):
		quit(2)
		return
	run.call_deferred()

func run():
	var before: Dictionary = await traverse(false)
	var after: Dictionary = await traverse(true)
	if before.is_empty() or after.is_empty() or before.end.distance_to(after.end) > .002 \
			or after.height >= .003 or after.height >= before.height * .6 \
			or after.slide >= before.slide or before.samples != after.samples:
		push_error("Contact regression or route mismatch")
		quit(1)
		return
	print("STRIDE PASS")
	quit()

func traverse(enabled: bool) -> Dictionary:
	var world = load("res://world/main.tscn").instantiate()
	root.add_child(world)
	for i in 4: await process_frame
	world._start_play()
	world.heading = 0.
	world.detail.stage(-31, 1)
	var actor = world.avatar
	var rig: Skeleton3D = actor.skeleton
	var stance: Stride
	for node in rig.get_children():
		if node is Stride: stance = node
	if not stance or not actor.model.has_meta("cast_source"): return {}
	stance.active = false
	stance.set_physics_process(enabled)
	var sample := Sample.new()
	rig.add_child(sample)
	world.player.position = world._ground_point(-32.69, -6.3, .91)
	actor.rotation.y = PI
	var camera := Camera3D.new()
	root.add_child(camera)
	camera.current = true
	camera.fov = 39.
	var side_movie := "--side-movie" in OS.get_cmdline_user_args()
	var pictures := side_movie or "--pictures" in OS.get_cmdline_user_args()
	if pictures:
		for label in world.find_children("*", "Label3D", true, false): label.hide()
		for control in world.status.get_parent().get_children():
			if not (control is Label and control.text.begins_with("©")): control.hide()
		world.life.ui.hide()
		world.action_label.get_parent().hide()
	var report := "on" if enabled else "off"
	for i in 18: await process_frame
	# Measure the uncorrected idle height even in the enabled pass.
	var clearance: float = sample.ankles[0].y - actor.model.global_position.y
	stance.active = enabled
	await process_frame
	if clearance < .05 or clearance > .17: return {}
	var height := 0.
	var slide := 0.
	var count := 0
	var pairs := 0
	var planted := {}
	var space := rig.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	query.exclude = [world.player.get_rid()]
	query.collision_mask = 1
	# Climb the existing ramp, turn on the landing, descend and stop.
	var summit := -INF
	for frame in 264:
		var speed := 1.4 if frame < 122 else (-1.4 if frame < 244 else 0.)
		world.move_touch = Vector2(0, speed / 3.5)
		var pivot: Vector3 = world.player.position
		if side_movie:
			pivot.y -= .61
			camera.position = pivot + Vector3(1.14, .075, -.45)
			camera.fov = 43.
		elif frame < 92:
			pivot.y -= .53
			camera.position = pivot + Vector3(.47, .05, -1.24)
			camera.fov = 42.
		else:
			camera.position = pivot + Vector3(2.94, .62, -2.27)
			camera.fov = 39.
		camera.look_at(pivot)
		await process_frame
		if side_movie:
			if enabled and frame % 2 == 0:
				RenderingServer.force_draw()
				var name := "user://shoe-%04d.jpg" % int(frame / 2)
				if FileAccess.file_exists(name) or root.get_texture().get_image().save_jpg(name,.978) != OK: return {}
		elif pictures and frame in [48, 71, 83, 122, 175, 192]:
			RenderingServer.force_draw()
			var path := "user://stride-%s-%03d.png" % [report, frame]
			if root.get_texture().get_image().save_png(path) != OK: return {}
		await physics_frame
		summit = maxf(summit, world.player.position.y)
		if frame < 6 or frame >= 244 or actor.motion.current_animation != "Walk": continue
		var phase: float = actor.motion.current_animation_position / actor.motion.current_animation_length
		for foot in 2:
			if absf(wrapf(phase - foot * .5, -.5, .5)) >= .225:
				planted.erase(foot)
				continue
			var ankle := sample.ankles[foot]
			query.from = ankle + .35 * Vector3.UP
			query.to = ankle - .55 * Vector3.UP
			var ground := space.intersect_ray(query)
			if ground.is_empty() or not ankle.is_finite(): return {}
			var surface: float = ground.position.y + actor.ground.lift(ankle, ground.position.y)

			height += absf(ankle.y - surface - clearance)
			count += 1
			var point := Vector2(ankle.x, ankle.z)
			if planted.has(foot):
				slide += point.distance_to(planted[foot])
				pairs += 1
			planted[foot] = point
	var end: Vector3 = world.player.position
	var climb := summit - end.y
	if enabled:
		if not await check_turn(world, sample, clearance): return {}
		if not await check_box(world, sample, clearance): return {}
		if not await check_ramp(world): return {}
	world.queue_free()
	camera.queue_free()
	await process_frame
	if count < 150 or pairs < 100 or climb < .54: return {}
	var result := {"samples": count, "pairs": pairs, "height": height/count, "slide": slide/pairs, "end": end}
	print("STRIDE ", report, " ", result)
	return result

# Both directions, using the game's own yaw controller. Interrupt before
# the pickup so the box remains available for the independent grip test.
func check_turn(world, sample: Sample, clearance: float) -> bool:
	var item = world.life.items[0]
	var saved: Vector3 = world.player.position
	var actor = world.avatar
	world.player.position = world._ground_point(item.home.x, item.home.z + .79, .91)
	for i in 15: await process_frame
	var player: Vector3 = world.player.position
	for angle in [140., -140.]:
		actor.rotation.y = deg_to_rad(angle)
		for i in 8: await process_frame
		var last := sample.ankles.duplicate()
		var peaks := Vector2.ZERO
		var skid := 0.
		var swings := 0
		var pairs := 0
		var active := -1
		var previous := -1
		world.life.crate_approach.start(0)
		for i in 11:
			await process_frame
			var height := Vector2.ZERO
			for j in 2:
				var p := sample.ankles[j]
				var ray := PhysicsRayQueryParameters3D.create(p + Vector3.UP * .32,
						p - Vector3.UP * .55, 1, [world.player.get_rid()])
				var hit := root.world_3d.direct_space_state.intersect_ray(ray)
				if hit.is_empty(): return false
				height[j] = p.y - hit.position.y - actor.ground.lift(p, hit.position.y) - clearance
			if height[height.max_axis_index()] > .02:
				var moving := height.max_axis_index()
				if moving != active:
					active = moving
					swings += 1
				var foot := 1 - moving
				if previous == moving:
					var drift: Vector3 = sample.ankles[foot] - last[foot]
					skid = maxf(skid, Vector2(drift.x, drift.z).length())
					pairs += 1
				previous = moving
			else:
				previous = -1
			peaks = peaks.max(height)
			last = sample.ankles.duplicate()
		world.life.crate_approach.cancel()
		print("TURN ", angle, " swings ", swings, " peaks ", peaks, " support ", skid)
		if swings != 4 or pairs < 3 or minf(peaks.x, peaks.y) < .03 or skid > .004: return false
		if world.life.held >= 0 or player.distance_to(world.player.position) > .003: return false
	actor.rotation.y = PI
	world.player.position = saved
	for i in 8: await process_frame
	return true

# Reuse the game's route update and solid stage. Only the two endpoints are
# supplied by the test. The normal resident loop stays by the story anchor.
func check_ramp(world) -> bool:
	var rider = world.npcs[6].node
	var track = rider.route
	if not track or not rider.rim_grip or not rider.model.has_meta("cast_source"): return false
	track.home = Vector2(-32.69, -5.18)
	track.point = track.home
	track.end = Vector2(-32.69, -.41)
	track.returning = false
	track.arrivals = 0
	track.yaw = PI
	track.planned = true
	track.pause = .45
	world.player.position = world._ground_point(-29, -6, .91)
	var space := root.world_3d.direct_space_state
	var query := PhysicsRayQueryParameters3D.new()
	query.exclude = [world.player.get_rid()]
	query.collision_mask = 1
	var largest := 0.
	var rim_error := 0.
	var turns := 0
	var pushes := 0
	var slope := 0.
	var recoveries := 0
	var recovery_error := 0.
	for frame in 430:
		await process_frame
		await physics_frame
		if frame < 5: continue
		var base: Vector3 = rider.model.global_position
		query.from = base + .85 * Vector3.UP
		query.to = base - .8 * Vector3.UP
		var hit := space.intersect_ray(query)
		if hit.is_empty() or not base.is_finite(): return false
		largest = maxf(largest, absf(base.y - hit.position.y))
		slope = maxf(slope, absf(rider.model.rotation.x))
		var grip = rider.rim_grip
		if grip.weight >= .999:
			var motion: AnimationPlayer = rider.motion
			var phase := motion.current_animation_position / motion.current_animation_length
			var recovering := motion.current_animation == "Walk" and phase > .5
			if recovering: recoveries += 1
			elif absf(track.angular_speed) > .1: turns += 1
			elif track.speed > .1: pushes += 1
			for side in [".R", ".L"]:
				if not grip.contacts.has(side): return false
				if recovering:
					# During release the hand follows an arc clear of the rim.
					recovery_error = maxf(recovery_error, grip.contacts[side].distance_to(grip.targets[side]))
					continue
				var palm: Vector3 = rider.skeleton.to_local(grip.contacts[side])
				var radius := Vector2(palm.y - .325, palm.z + .016).length()
				var distance := Vector2(absf(palm.x) - .342, radius - .266).length()
				rim_error = maxf(rim_error, distance * rider.skeleton.global_basis.get_scale().x)
		if track.arrivals >= 2: break
	print("RAMP ", track.arrivals, " height ", largest, " slope ", slope, " turns ", turns,
			" pushes ", pushes, " rim ", rim_error, " recoveries ", recoveries, " path ", recovery_error)
	return track.arrivals == 2 and largest < .08 and slope > .1 and turns > 10 and pushes > 40 and rim_error < .025 \
			and recoveries > 40 and recovery_error < .025


func check_box(world, sample: Sample, clearance: float) -> bool:
	var item = world.life.items[0]
	var player: Vector3 = world.player.position
	var offset := Vector3.FORWARD.rotated(Vector3.UP, world.avatar.rotation.y) * .49
	item.node.position = world._ground_point(player.x + offset.x, player.z + offset.z, .28)
	for i in 4: await process_frame
	var maximum := 0.
	var reach := 0.
	var grips := 0
	var passes := {}
	var closest := INF
	var gap := INF
	var mesh: MeshInstance3D = item.node.get_child(0)
	var clips := {}
	var query := PhysicsRayQueryParameters3D.new()
	query.exclude = [world.player.get_rid()]
	query.collision_mask = 1
	sample.measure_crouch = true
	for frame in 75:
		if frame == 0: world.life.pick(0)
		if frame >= 25 and frame < 38: world.avatar.rotation.y += .055
		if frame == 42: world.life.drop_or_shoot()
		await process_frame
		await physics_frame
		var grip = world.avatar.grip
		clips[world.avatar.motion.current_animation] = true
		if sample.spine.is_empty(): return false
		for point in sample.spine:
			var distance: Vector3 = mesh.to_local(point).abs() - item.size * .5
			gap = minf(gap, distance[distance.max_axis_index()])
		if grip.weight > .25 and grip.weight < .75:
			var rig: Skeleton3D = world.avatar.skeleton
			var clip: String = world.avatar.motion.current_animation
			for side in [".L", ".R"]:
				if not grip.contacts.has(side): return false
				var sign_x := 1. if side == ".L" else -1.
				var outside := sign_x * rig.to_local(grip.contacts[side]).x
				closest = minf(closest, outside)
				passes[clip + side] = true
		if grip.weight >= .999:
			for side in [".L", ".R"]:
				if not grip.contacts.has(side): return false
				var palm := mesh.to_local(grip.contacts[side])
				if not palm.is_finite() or absf(absf(palm.x) - item.size.x * .5) > .05: return false
				reach = maxf(reach, grip.contacts[side].distance_to(grip.targets[side]))
				grips += 1
		for ankle in sample.ankles:
			query.from = ankle + .35 * Vector3.UP
			query.to = ankle - .55 * Vector3.UP
			var ground := root.world_3d.direct_space_state.intersect_ray(query)
			if ground.is_empty() or not ankle.is_finite(): return false
			# The lift starts on gravel. Use the same visible surface as on the walk.
			var surface: float = ground.position.y + world.avatar.ground.lift(ankle, ground.position.y)
			maximum = maxf(maximum, absf(ankle.y - surface - clearance))
	sample.measure_crouch = false
	print("FOREARM GAP ", sample.forearm_gap)
	if not is_finite(sample.forearm_gap) or sample.forearm_gap < .135: return false
	print("BOX ", maximum, " hands ", grips, " error ", reach, " approach ", closest, " spine ", gap)
	if gap < .10 or closest < .30 or not passes.has_all(["Pickup.L", "Pickup.R", "PutDown.L", "PutDown.R"]): return false
	if world.avatar.grip.crate_transfer or not mesh.transform.is_equal_approx(Transform3D.IDENTITY): return false
	return maximum < .025 and reach < .025 and grips > 40 and world.life.held == -1 \
			and clips.has_all(["Pickup", "Carry", "PutDown"])
