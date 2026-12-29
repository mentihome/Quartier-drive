extends "res://tests/shot_feet.gd"
# Use the same public M06 fixture and trainer vertices on both revisions.
# Capture only the clearance. The two earlier kicks set up the same gait.

func run():
	var profile := OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile + "/") or folder.is_empty():
		quit(2)
		return
	assert(Engine.physics_ticks_per_second == 60 and DisplayServer.get_name() != "headless")
	assert(not FileAccess.file_exists("user://atelier/bindings.json"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg"))
	assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
	RenderingServer.render_loop_enabled = false
	await fixture()
	w._open_menu()
	w._select(4 - w.selected)
	w.menu.enter.pressed.emit()
	await wait_ticks(5)
	summer.film.finish()
	assert(w.selected == 4)
	var saved = game.Saves.restore()
	var f = game.football
	var probe := ShoeProbe.new()
	for node in w.avatar.skeleton.get_children():
		if node is Stride: probe.stance = node
	assert(probe.stance)
	probe.bind_trainers(w.avatar.skeleton, w.avatar.model.find_child("Groom and trainers", true, false))
	w.avatar.skeleton.add_child(probe)
	for steps in [42, 60, 66]:
		if not f.active: f.start(false, 0, "", true)
		await wait_ticks(26)
		w.move_touch = Vector2.UP
		await wait_ticks(steps - 8)
		if steps == 66: begin_recording()
		await wait_ticks(8)
		if steps == 66: assert(f.ball_velocity.y > 7.)
		keyboard(KEY_E, true)
		keyboard(KEY_E, false)
		w.move_touch = Vector2.ZERO
		assert(not f.struck and f.squad.approach_left > 0.)
		await physics_frame
		if steps == 66:
			print("RETURN GAP ", probe.gap(f.ball.global_position), " ball ", f.ball_pos)
		await wait_for_shot(f)
		assert(f.struck and is_equal_approx(f.ball_velocity.length(), 12.5))
		assert(absf(probe.gap(f.ball.global_position)) < .03)
		await wait_ticks(6)
		if steps == 66:
			RenderingServer.frame_post_draw.disconnect(save_frame)
			RenderingServer.render_loop_enabled = false
		f.abandon()
		await wait_ticks(4)
		assert(w.selected == 4 and saved == game.Saves.restore())
	w.queue_free()
	await wait_ticks(4)
	assert(frame == 18)
	print("RETURN REEL PASS ", frame)
	quit()

func begin_recording():
	var camera := Camera3D.new()
	w.add_child(camera)
	camera.fov = 35.
	var focus: Vector3 = w.player.global_position + Vector3(0, -.56, -.81)
	var side := "--side" in OS.get_cmdline_user_args()
	camera.global_position = focus + (Vector3(1.36, .72, -.46) if side else Vector3(.03, 1.62, -.61))
	camera.look_at(focus, Vector3.UP)
	camera.make_current()
	for layer in w.find_children("*", "CanvasLayer", true, false): layer.visible = false
	for layer in w.find_children("*", "Control", true, false): layer.visible = false
	RenderingServer.frame_post_draw.connect(save_frame)
	RenderingServer.render_loop_enabled = true

func save_frame():
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg" % frame), .98) == OK)
	frame += 1
