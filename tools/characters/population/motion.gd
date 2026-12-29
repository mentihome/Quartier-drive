extends "res://tests/chapter_one.gd"

var folder:=OS.get_environment("CAST_OUTPUT")
var frame:=0
var timer:=0
var observed:={}
var millis:=[]

func record():
	var usec:=Time.get_ticks_usec()
	var current:String=w.avatar.motion.current_animation
	observed[current]=1
	if frame>=4:millis.append((usec-timer)/1000.)
	timer=usec
	if not folder.is_empty():
		var image:=root.get_texture().get_image()
		assert(image.save_jpg(folder.path_join("%04d.jpg"%frame),.94)==OK)
	frame+=1

func run():
	await start()
	s.film.finish()
	w.detail.weather.set_quality(0)
	assert(w.avatar.model.has_meta("resident"))
	var start_pos:Vector3=w.player.position
	var touch:=InputEventScreenTouch.new()
	touch.position=Vector2(150,350)
	touch.pressed=true
	w._unhandled_input(touch)
	var drag:=InputEventScreenDrag.new()
	RenderingServer.frame_post_draw.connect(record)
	RenderingServer.render_loop_enabled=true
	while frame<54:
		var v:Vector3=w.player.position
		var to:=Vector2(-12.-v.x,-10.-v.z)
		drag.position=touch.position+to.normalized().rotated(w.heading)*(48 if frame<16 else 88)
		if frame==18:g.sprint=true
		if frame==42:
			g.sprint=false
			touch.pressed=false
			w._unhandled_input(touch)
		if frame<42:w._unhandled_input(drag)
		await physics_frame
	RenderingServer.frame_post_draw.disconnect(record)
	var distance:=start_pos.distance_to(w.player.position)
	print("MOTION ",frame," frames, ",distance," m, ",observed," ms ",millis)
	assert(distance>1. and observed.has("Walk") and observed.has("Run"))
	quit()
