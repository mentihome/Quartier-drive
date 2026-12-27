extends SceneTree
# Run in a graphical Godot editor binary without --fixed-fps.
func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	if DisplayServer.get_name()=="headless":
		push_error("Real viewport required")
		quit(1)
		return
	var lib=load("res://scripts/characters.gd")
	var prev=lib.quality
	print("DEVICE ",RenderingServer.get_video_adapter_name()," ",root.size)
	print("quality,frames,seconds,fps,p95_ms")
	for index in 4:
		lib.quality=index
		var world=load("res://world/court.tscn").instantiate()
		root.add_child(world)
		world.get_child(-1)._accept()
		assert(world.life.actors.size()==11)
		for j in 12:await RenderingServer.frame_post_draw
		var durations:Array[float]=[]
		var begin:=Time.get_ticks_usec()
		var last:=begin
		while last-begin<5000000 or durations.size()<30:
			await RenderingServer.frame_post_draw
			var now:=Time.get_ticks_usec()
			durations.append((now-last)/1000.)
			last=now
		durations.sort()
		var elapsed:=(last-begin)/1e6
		print("%s,%d,%.3f,%.2f,%.2f"%[lib.LEVELS[index],durations.size(),elapsed,durations.size()/elapsed,durations[ceili(.95*durations.size())-1]])
		world.free()
		await process_frame
	lib.quality=prev
	quit()
