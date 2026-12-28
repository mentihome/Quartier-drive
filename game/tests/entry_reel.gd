extends SceneTree
var w
var output:=OS.get_environment("NEIGHBORS_FRAMES")
func _initialize():
	if output.is_empty() or DisplayServer.get_name()=="headless" or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	run.call_deferred()

func run():
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	w.ambience.stop()
	w.ambience.stream=null
	for i in 10: await RenderingServer.frame_post_draw
	for frame in 136:
		if frame in [19,39]:
			w._select(1 if frame==19 else -1)
		if frame==54:
			for button in w.menu.find_children("*","Button",true,false):
				if button.pressed.is_connected(w._start_play):
					button.pressed.emit()
					break
			assert(w.life.summer.film.scene_id=="C00" and w.selected==0)
		await RenderingServer.frame_post_draw
		var file=output.path_join("%04d.jpg"%frame)
		assert(root.get_texture().get_image().save_jpg(file,.95)==OK)
	print("ENTRY PASS")
	w.queue_free()
	for i in 4: await process_frame
	quit()
