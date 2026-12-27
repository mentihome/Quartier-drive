extends "res://tests/training.gd"

var frame:=0
var folder:=OS.get_environment("NEIGHBORS_FRAMES")

func run():
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder) or DisplayServer.get_name()=="headless":
		quit(2)
		return
	Engine.physics_ticks_per_second=15
	RenderingServer.frame_post_draw.connect(record)
	await super.run()

func record():
	var view=root.get_texture().get_image()
	assert(view.save_jpg(folder.path_join("%05d.jpg"%frame),.94)==OK)
	frame+=1
