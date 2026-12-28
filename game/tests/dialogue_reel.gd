extends "res://tests/conversation.gd"
# Use the live M01 camera. No camera override, test doubles or pose changes.
var folder:=OS.get_environment("DIALOGUE_FOLDER")
var frames:=0

func capture():
	var file:=folder.path_join("%04d.jpg"%frames)
	if FileAccess.file_exists(file) or root.get_texture().get_image().save_jpg(file,.95)!=OK:
		push_error("Cannot record dialogue")
		quit(2)
		return
	frames+=1

func click(button:Button):
	assert(button.is_visible_in_tree())
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=button.get_global_rect().get_center()
		event.global_position=event.position
		event.pressed=down
		root.push_input(event,true)

func public_capture() -> bool:
	if DisplayServer.get_name()=="headless" or OS.get_environment("XDG_DATA_HOME").is_empty():return false
	if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder):return false
	for path in ["user://dot.json","user://atelier/bindings.json","res://world/private_profiles.json"]:
		if FileAccess.file_exists(path):return false
	for file in DirAccess.get_files_at("res://world"):
		if file.begins_with("private_actor_"):return false
	return true

func run():
	if not folder.is_empty():
		if not public_capture():
			quit(2)
			return
		RenderingServer.render_loop_enabled=false
	await approach()
	if not folder.is_empty():
		RenderingServer.render_loop_enabled=true
		RenderingServer.frame_post_draw.connect(capture)
	await wait_frames(12)
	var partner=w.npcs[g.nearest().index].node
	click(w.action_button)
	assert(g.conversation.speaker==partner)
	for length in [42,36]:
		await wait_frames(length)
		check_view(partner)
		click(g.dialog_box.get_child(2))
	assert(not g.dialog_open and s.state.seen.size()==1)
	await wait_frames(2)
	click(w.action_button)
	for index in [2,4]:
		await wait_frames(32)
		assert(g.conversation.speaker==partner)
		click(g.dialog_box.get_child(index))
	await wait_frames(36)
	assert(g.dialog_box.get_child(1).text.contains("Baum"))
	key(KEY_ESCAPE)
	await wait_frames(20)
	var start_at:Vector3=w.player.position
	w.move_touch=Vector2.DOWN.rotated(w.heading)
	await wait_frames(28)
	w.move_touch=Vector2.ZERO
	if not folder.is_empty():
		RenderingServer.frame_post_draw.disconnect(capture)
		assert(frames==240)
	assert(w.player.position.distance_to(start_at)>3. and w.camera.current and not g.dialog_open)
	if partner.model:assert(partner.model.get_meta("gaze").partner==null)
	assert(g.Saves.restore().summer.seen.size()==1)
	print("DIALOGUE REEL PASS · M01 · six clicks, escape and walk · frames ",frames)
	quit()
