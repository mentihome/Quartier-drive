extends "res://tests/match_input.gd"
# Sample an actual run in M06. Keep the same camera and pose for all
# four render passes. The extra passes are confined to this test.
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60 and DisplayServer.get_name()!="headless")
	var renderer:=RenderingServer.get_current_rendering_method()
	assert(renderer==OS.get_environment("METHOD"))
	await fixture()
	if renderer=="forward_plus":w.detail.weather.set_quality(2)
	print("RENDERER ",renderer)
	var f=game.football
	assert(f.ball.material_overlay is ShaderMaterial)
	for t in 141:
		if t<58:w.move_touch=Vector2.UP
		elif t<106:w.move_touch=Vector2.RIGHT
		else:w.move_touch=Vector2(.4,-1.).normalized()
		await physics_frame
		if t in [50,56,105,140]:
			await measure(f.ball,t)
	f.abandon()
	w.queue_free()
	await process_frame
	print("VISIBILITY PASS ",renderer)
	quit()

func different(a:Color,b:Color)->bool:
	return absf(a.r-b.r)+absf(a.g-b.g)+absf(a.b-b.b)>.08

func measure(ball:MeshInstance3D,t:int):
	var camera:Camera3D=w.camera
	var pos:=ball.global_position
	var pt:=camera.unproject_position(pos)
	var r:float=ball.mesh.radius
	var radius:=pt.distance_to(camera.unproject_position(pos+camera.global_basis.x*r))
	var viewport:=root.get_texture()
	assert(viewport.get_size()==Vector2(1280,720))
	assert(Rect2(Vector2.ZERO,viewport.get_size()).grow(-radius-1).has_point(pt))
	paused=true
	var overlay:=ball.material_overlay
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	var marked:=viewport.get_image()
	ball.material_overlay=null
	await RenderingServer.frame_post_draw
	var original:=viewport.get_image()
	ball.hide()
	await RenderingServer.frame_post_draw
	var base:=viewport.get_image()
	ball.show()
	ball.material_overlay=overlay
	await RenderingServer.frame_post_draw
	var check:=viewport.get_image()
	var samples:=0
	var delta:=0
	var prev:=0
	var now:=0
	var noise:=0
	for x in range(floori(pt.x-radius),ceili(pt.x+radius)+1):
		for y in range(floori(pt.y-radius),ceili(pt.y+radius)+1):
			if pt.distance_to(Vector2(x,y))>radius:continue
			var a:=marked.get_pixel(x,y)
			var b:=base.get_pixel(x,y)
			var o:=original.get_pixel(x,y)
			samples+=1
			if different(a,b):now+=1
			if different(o,b):prev+=1
			if different(a,o):delta+=1
			if different(a,check.get_pixel(x,y)):noise+=1
	print("MEASURE ",t," was ",prev," now ",now," samples ",samples," delta ",delta," noise ",noise)
	var path:=OS.get_environment("XDG_DATA_HOME")
	assert(marked.save_png(path+"/on%d.png"%t)==OK)
	assert(original.save_png(path+"/off%d.png"%t)==OK)
	assert(samples>200 and noise<=.02*samples and now>=.85*samples)
	if t==105: # Clear view. The front of the ball must keep its own panels.
		assert(prev>=.85*samples and delta<=.01*samples)
	else:
		assert(prev<samples*(.65 if t==140 else .30))
	paused=false
