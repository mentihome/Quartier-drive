extends SceneTree
# Loaded by the CI checkout of the original shared version, outside the game.
func _initialize():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or FileAccess.file_exists("user://summer_v2.json"):
		quit(2)
		return
	run.call_deferred()

func run():
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for i in 3:await process_frame
	w._select(2)
	w.life.summer.state.step=6
	w.life.summer.state.wallet[2]=137
	w.life.summer.state.seen=[0,1]
	w._start_play()
	w.queue_free()
	await process_frame
	quit()
