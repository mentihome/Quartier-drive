extends "res://tests/match_input.gd"
var launch_tick:=-1
var sim_tick:=-1
# Run at fixed 60 Hz from the M06 test checkpoint. Use the same driver
# on the pre-change build with --before. No writes to match state.

func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or folder.is_empty():
		quit(2)
		return
	var args:=OS.get_cmdline_user_args()
	var before:bool="--before" in args
	var step:=49 if "--close" in args else 31
	assert(not FileAccess.file_exists("user://atelier/bindings.json"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg"))
	assert(Engine.physics_ticks_per_second==60 and DisplayServer.get_name()!="headless")
	RenderingServer.render_loop_enabled=false
	await fixture()
	var f=game.football
	var checkpoint=game.Saves.restore()
	var camera:=Camera3D.new()
	w.add_child(camera)
	camera.fov=36.
	var focus:Vector3=f.CENTER+Vector3(0.,.95,.05)
	camera.global_position=focus+Vector3(3.67,.32,.50)
	camera.look_at(focus, Vector3.UP)
	camera.make_current()
	for layer in w.find_children("*","CanvasLayer",true,false):layer.visible=false
	await wait_ticks(26)
	w.move_touch=Vector2.UP
	await wait_ticks(step)
	RenderingServer.frame_post_draw.connect(capture)
	RenderingServer.render_loop_enabled=true
	for sample in 46:
		sim_tick=sample-11
		if sim_tick==0:
			keyboard(KEY_E,true)
			keyboard(KEY_E,false)
			w.move_touch=Vector2.ZERO
		if f.struck and launch_tick<0:
			launch_tick=sim_tick
			print("LAUNCH ",launch_tick," ball ",f.ball_pos," player ",w.player.global_position-f.CENTER," velocity ",f.ball_velocity)
		await physics_frame
	RenderingServer.frame_post_draw.disconnect(capture)
	assert(frame==46 and camera.current)
	assert((launch_tick==0 if before else launch_tick>0 and launch_tick<=22) and f.struck)
	print("SHOT REEL PASS · before ", before, " · frames ",frame," · launch ",launch_tick)
	RenderingServer.render_loop_enabled=false
	f.abandon()
	await wait_ticks(3)
	assert(checkpoint==game.Saves.restore())
	w.queue_free()
	await wait_ticks(4)
	quit()

func capture():
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg"%frame),.97)==OK)
	frame+=1
