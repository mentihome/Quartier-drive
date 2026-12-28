extends SceneTree
func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		push_error("Tests benötigen ein leeres XDG_DATA_HOME.")
		quit(2)
		return
	call_deferred("run")
func run():
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	w._start_play()
	await physics_frame
	for point in [Vector2(-12,-10),Vector2(-24,-10),Vector2(-12,-10),Vector2(-10,-69),Vector2(-2,-72)]:
		for i in 1600:
			var diff=point-Vector2(w.player.position.x,w.player.position.z)
			if diff.length()<1: break
			w.move_touch=diff.normalized().rotated(w.heading)
			await physics_frame
		assert(Vector2(w.player.position.x,w.player.position.z).distance_to(point)<1.1)
		print(point," ",w.player.position," ",w.player.is_on_floor())
		if point==Vector2(-24,-10):
			w._do_action()
			assert(w.life.dialog_open)
			w.life.close_dialog()
	w.queue_free()
	await process_frame
	quit()
