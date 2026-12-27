extends "res://tests/chapter_one.gd"
# Record excerpts of the same input test. No test assets or save edits for the film.
var path := OS.get_environment("NEIGHBORS_FRAMES")
var frame := 0
var recording := false:
	set(value):
		recording=value
		RenderingServer.render_loop_enabled=value

func run():
	if path=="" or DisplayServer.get_name()=="headless" or not DirAccess.dir_exists_absolute(path):
		quit(2)
		return
	RenderingServer.frame_post_draw.connect(capture)
	await super.run()

func capture():
	if recording and is_instance_valid(w):
		var image:=root.get_texture().get_image()
		assert(image.save_jpg(path.path_join("%05d.jpg" % frame),.94)==OK)
		frame+=1

func menu_ready():
	if frame==0:
		recording=true
		for i in 18: await physics_frame
		assert(w.player.is_on_floor())
	else:
		await super.menu_ready()

func start():
	await super.start()
	if s.film.scene_id=="C00":
		recording=true
		print("C00 ",frame)

func action(choice:=0):
	var step:=int(s.state.step)
	recording=step in [0,1,5,13,14] and (step<2 or not s.state.help)
	if recording: print("step ",step," frame ",frame)
	await super.action(choice)
	if step==0:
		for i in 10: await physics_frame
	if step in [0,1,5]: recording=false
	if recording and step==14:
		for i in 15: await physics_frame
		print("end ",frame)
		recording=false

func read_dialog():
	if recording:
		for i in 36: await physics_frame
