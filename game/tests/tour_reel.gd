extends SceneTree
# Record the same scripted controls as the exported --tour using a fresh
# profile. Capture never reports device frame times.
var folder:=OS.get_environment("TOUR_FOLDER")
var frames:=0

func _initialize():
	var args:=OS.get_cmdline_user_args()
	if not "--tour" in args or not "--tour-capture" in args or not folder.is_absolute_path() \
			or DisplayServer.get_name()=="headless" or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	call_deferred("start")

func start():
	var world=load("res://world/main.tscn").instantiate()
	root.add_child(world)
	for child in world.get_children():
		if child.has_signal("route_started"):
			child.route_started.connect(begin)
			return
	quit(2)

func begin():
	RenderingServer.frame_post_draw.connect(capture)

func capture():
	var path:=folder.path_join("%04d.jpg"%frames)
	if FileAccess.file_exists(path) or root.get_texture().get_image().save_jpg(path,.965)!=OK:
		push_error("Unable to create "+path)
		quit(2)
		return
	frames+=1
	if frames==1350:
		RenderingServer.frame_post_draw.disconnect(capture)
		print("TOUR REEL PASS · 1350 frames")
