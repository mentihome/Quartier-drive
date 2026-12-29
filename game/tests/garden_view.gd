extends "res://tests/world_corridor.gd"
# Run the same approach at the shoulder view and two shallower tilts.
# Anchor only the M07 checkpoint. Move via the production touch vector.
var frame_mesh:TriangleMesh
var row_from_world:Transform3D
var joints:Array[int]=[]
var last_camera:Vector3
var peak:=0.
var blocked:=0
var samples:=0
var clip:=OS.get_environment("NEIGHBORS_FRAMES")
var frames:=0

func run():
	var user:=OS.get_environment("XDG_DATA_HOME")
	if user.is_empty() or not OS.get_user_data_dir().begins_with(user+"/"):
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60)
	if not clip.is_empty():
		assert(DisplayServer.get_name()!="headless")
		assert(not FileAccess.file_exists("user://atelier/bindings.json"))
		assert(not ResourceLoader.exists("res://audio/neighbors.ogg"))
		assert(not DirAccess.dir_exists_absolute("user://frescoflow"))
		RenderingServer.render_loop_enabled=false
	await start()
	summer.film.finish()
	w.ambience.stop()
	summer.state.step=21
	summer.state.minutes=1080
	summer.refresh()
	w.detail.weather.set_quality(0)
	if clip.is_empty():
		var pose:Transform3D=w.detail.seat_mount
		assert(pose.origin.length_squared()>1.)
		row_from_world=pose.affine_inverse()
		frame_mesh=w.detail.kit.meshes.SeatIron.generate_triangle_mesh()
		for bone in ["foot.L","foot.R","lowerleg01.L","lowerleg01.R","head"]:
			var index:int=w.avatar.skeleton.find_bone(bone)
			assert(index>=0,bone)
			joints.append(index)
	var views:=[Vector2(1.55*PI,-.28),Vector2(1.5*PI,-.22)]
	if clip.is_empty():
		views.append(Vector2(1.59*PI,-.15))
		if "--matrix" in OS.get_cmdline_user_args():
			views.clear()
			for yaw in [1.55*PI,1.50*PI,1.59*PI]:
				for tilt in [-.28,-.22,-.34,-.15]:
					views.append(Vector2(yaw,tilt))
	for view in views:await approach(view)
	if clip.is_empty():
		assert(samples>=4500 and blocked==0 and peak<.13,str([samples,blocked,peak]))
		print("GARDEN CAMERA PASS · rays ",samples," blocked ",blocked," peak ",peak)
	else:
		assert(frames>0)
		print("GARDEN REEL PASS ",frames)
	w.queue_free()
	await process_frame
	quit()

func approach(view:Vector2):
	w.player.position=w._ground_point(-36.9,-10,.9)
	w.player.velocity=Vector3.ZERO
	w.heading=view.x
	w.pitch=view.y
	for i in 55:await physics_frame
	last_camera=w.camera.global_position
	var tick:=0
	for point in [Vector2(-31.5,-12.2),Vector2(-27.7,-12.2),Vector2(-26.5,-10),Vector2(-26.5,-7),Vector2(-23,-7)]:
		for i in 220:
			var offset:Vector2=point-Vector2(w.player.position.x,w.player.position.z)
			if offset.length()<.54:break
			w.move_touch=offset.normalized().rotated(w.heading)
			await physics_frame
			tick+=1
			if clip.is_empty():
				measure()
			elif tick==104:
				RenderingServer.frame_post_draw.connect(record)
				RenderingServer.render_loop_enabled=true
			elif tick==296:
				RenderingServer.frame_post_draw.disconnect(record)
				RenderingServer.render_loop_enabled=false
		assert(point.distance_to(Vector2(w.player.position.x,w.player.position.z))<.54)
	w.move_touch=Vector2.ZERO
	assert(w.is_physics_processing() and w.camera.current and summer.current()[0]=="M07")
	assert(is_equal_approx(w.heading,view.x) and is_equal_approx(w.pitch,view.y))
	print("APPROACH ",view," ticks ",tick," end ",w.player.position," frames ",frames)

func measure():
	var eye:Vector3=w.camera.global_position
	var rig:Skeleton3D=w.avatar.skeleton
	for joint in joints:
		var at:=rig.to_global(rig.get_bone_global_pose(joint).origin)
		samples+=1
		if not frame_mesh.intersect_segment(row_from_world*eye,row_from_world*at).is_empty():
			blocked+=1
	peak=maxf(peak,last_camera.distance_to(eye))
	last_camera=eye

func record():
	assert(root.get_texture().get_image().save_jpg(clip.path_join("%04d.jpg"%frames),.96)==OK)
	frames+=1
