extends "res://tests/chapter_one.gd"

const Cast=preload("res://scripts/characters.gd")
var folder:=OS.get_environment("CAST_OUTPUT")
var camera:Camera3D

func shoot(label:String):
	RenderingServer.render_loop_enabled=true
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_jpg(folder.path_join(label+".jpg"),.97)==OK)
	RenderingServer.render_loop_enabled=false
	print("SHOT ",label)

func run():
	await start()
	s.film.finish()
	await walk(Vector2(-12,-10))
	for frame in 4:await physics_frame
	await shoot('world')
	var pivot:Vector3=w.avatar.model.global_position
	print("STAGE ",pivot)
	w.process_mode=Node.PROCESS_MODE_DISABLED
	w.avatar.hide()
	for npc in w.npcs:
		if npc.node.global_position.distance_to(pivot)<5.:npc.node.hide()
	for layer in w.find_children("*","CanvasLayer",true,false):layer.hide()
	for control in w.get_children():
		if control is Control:control.hide()
	camera=Camera3D.new()
	camera.physics_interpolation_mode=Node.PHYSICS_INTERPOLATION_MODE_OFF
	root.add_child(camera)
	camera.make_current()
	camera.fov=26
	for i in 6:
		var id:="adult"+str(i)
		var model=Cast.public_actor(id)
		root.add_child(model)
		model.global_position=pivot
		model.rotation.y=.36
		var k=model.find_child("Kitchen",true,false)
		if k:k.hide()
		var motion:AnimationPlayer=model.get_meta("motion_player")
		motion.play("Idle")
		motion.advance(.28)
		motion.pause()
		model.reset_physics_interpolation()
		await physics_frame
		var sk:Skeleton3D=model.find_children("*","Skeleton3D",true,false)[0]
		var eyes:Vector3=sk.to_global(sk.get_bone_global_pose(sk.find_bone("head")).origin)
		print("ACTOR ",model.get_meta("cast_source").resource_path," ",eyes)
		for detail in [false,true]:
			var target:Vector3=(eyes+Vector3.UP*.012) if detail else (pivot+Vector3.UP*.94)
			camera.global_position=target+Vector3(.18,.06,1.08) if detail else target+Vector3(.76,.20,4.48)
			camera.look_at(target)
			camera.force_update_transform()
			await shoot(id+("_face" if detail else "_full"))
		model.free()
	quit()
