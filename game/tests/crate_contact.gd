extends "res://tests/world_corridor.gd"

# A controlled approach at the garage. Same camera, time, controls and
# positions on either build. Use --fixed-fps 15 with a fresh test profile.
class Clearance extends SkeletonModifier3D:
	var prop:MeshInstance3D
	var distance:=INF
	var nearest:=Vector3.ZERO
	var grip
	var across:=false
	var samples:=0
	var max_spread:=0.
	var highest_finger:=-INF
	var lowest_thumb:=INF
	var min_hook:=INF

	func _process_modification():
		var sk:=get_skeleton()
		for side in [".L",".R"]:
			var pivot:=sk.get_bone_global_pose(sk.find_bone("lowerleg01"+side)).origin
			var p:=prop.to_local(sk.to_global(pivot))
			var q:=p.abs()-Vector3(.31,.235,.215)
			var gap:=q.max(Vector3.ZERO).length()+minf(maxf(q.x,maxf(q.y,q.z)),0.)
			if gap<distance:
				distance=gap
				nearest=p
			# Read the corrected pose inside the modifier. Outside it Godot
			# restores the original authored pose at the end of the frame.
			if grip.weight < .999 or grip.squat > .01 or not grip.crate_transfer: continue
			var shoulder:=rig_point(sk, "upperarm01"+side)
			var elbow:=rig_point(sk, "lowerarm01"+side)
			var knuckle:=rig_point(sk, "finger3-3"+side)
			var thumb:=rig_point(sk, "finger1-3"+side)
			var lateral:=2 if across else 0
			var half_width:=.215 if across else .31
			max_spread=maxf(max_spread, absf(elbow[lateral]-shoulder[lateral]))
			highest_finger=maxf(highest_finger,knuckle.y)
			lowest_thumb=minf(lowest_thumb,thumb.y)
			min_hook=minf(min_hook,half_width-absf(knuckle[lateral]))
			samples+=1

	func rig_point(sk:Skeleton3D, bone:String) -> Vector3:
		return prop.to_local(sk.to_global(sk.get_bone_global_pose(sk.find_bone(bone)).origin))

func run():
	var close:="--close" in OS.get_cmdline_user_args()
	var out:=OS.get_environment("CRATE_FRAMES")
	if OS.get_environment("XDG_DATA_HOME").is_empty() or FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json"):
		quit(2)
		return
	await start()
	w.ambience.stop()
	summer.film.finish()
	summer.state.minutes=1080
	w.detail.weather.mode=1
	w.detail.weather.set_quality(0)
	summer.refresh()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--role="):
			var role:=int(arg.trim_prefix("--role="))
			if role!=w.selected:
				w._open_menu()
				w._select(role-w.selected)
				w.menu.enter.pressed.emit()
				for i in 4:await physics_frame
			assert(w.selected==role)
			summer.film.finish()
	var item:Dictionary=game.items[0]
	assert(item.id=="crate")
	var prop:MeshInstance3D=item.node.get_child(0)
	var bounds:=prop.mesh.get_aabb()
	assert(bounds.size.distance_to(item.size)<.001 and bounds.get_center().length()<.001)
	assert(prop.mesh.get_surface_count()==1 and prop.material_override.vertex_color_use_as_albedo)
	var probe:=Clearance.new()
	probe.prop=prop
	probe.grip=w.avatar.grip
	probe.across="--across" in OS.get_cmdline_user_args()
	if probe.across:
		item.angle=PI/2
		item.node.rotation.y=PI/2
	w.avatar.skeleton.add_child(probe)
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=39.
	for layer in w.find_children("*","CanvasLayer",true,false):layer.hide()
	w.player.position=w._ground_point(item.home.x,item.home.z+(.5 if close else .79),.91)
	w.heading=0.
	var angled:="--angled" in OS.get_cmdline_user_args()
	w.avatar.rotation.y=deg_to_rad(60.) if angled else 0.
	for i in 10:await process_frame
	var contact=w.get_node("WalkShade")
	assert(contact.used>=2 and contact.used<=4)
	var grasped:=0
	var reach:=0.
	var poses:={}
	var begin:Vector3=w.player.position
	for i in 120:
		if i==19:
			w._do_action()
		if i==(24 if angled else 20):assert(game.held==0)
		if i==45:w.move_touch=Vector2(0,-.38)
		if i==74:w.move_touch=Vector2.ZERO
		if i==87:game.drop_or_shoot()
		for label in w.find_children("*","Label3D",true,false):label.hide()
		var centre:Vector3=w.player.global_position
		var wide:=smoothstep(8.,24.,i)*(1.-smoothstep(98.,119.,i))
		var focus:=centre+Vector3(0,lerpf(-.58,.05,wide),lerpf(-.79,-.43,wide))
		if i>=98:focus=focus.lerp(item.node.global_position,smoothstep(98.,119.,i))
		var side:=smoothstep(36.,84.,i)
		var eye:=Vector3(-1.28,.82,-1.32).lerp(Vector3(-2.,.69,-.62),side)
		cam.position=focus+eye*lerpf(.82,1.70,wide)
		cam.look_at(focus)
		await process_frame
		var grip=w.avatar.grip
		game.ui.hide()
		poses[w.avatar.motion.current_animation]=true
		if grip and grip.weight>=.999:
			for hand in [".L",".R"]:
				assert(grip.contacts.has(hand))
				reach=maxf(reach,grip.targets[hand].distance_to(grip.contacts[hand]))
				grasped+=1
		if not out.is_empty():
			assert(out.is_absolute_path() and DisplayServer.get_name()!="headless")
			await RenderingServer.frame_post_draw
			var path:=out.path_join("%04d.jpg"%i)
			if FileAccess.file_exists(path) or root.get_texture().get_image().save_jpg(path,.97)!=OK:
				quit(2)
				return
	print("CRATE poses ",poses," samples ",grasped," peak ",reach," travel ",begin.distance_to(w.player.position)," item ",item.node.position)
	assert(poses.has_all(["Pickup","Carry","Walk","PutDown"]) and grasped>60)
	assert(begin.distance_to(w.player.position)>1.5 and game.held==-1 and prop.position.is_zero_approx())
	assert(reach<.005)
	print("KNEE GAP ",probe.distance," m at ",probe.nearest," role ",w.selected)
	assert(is_finite(probe.distance) and probe.distance>.06)
	w.detail.weather.set_quality(2)
	for i in 3:await process_frame
	assert(contact.used==0 and contact.multimesh.visible_instance_count==0)
	print("RAIL ",probe.samples," across ",probe.across," elbow ",probe.max_spread," finger ",probe.highest_finger," thumb ",probe.lowest_thumb," hook ",probe.min_hook)
	assert(probe.samples>50 and probe.max_spread<.19)
	assert(probe.highest_finger<.159 and probe.lowest_thumb>.207 and probe.min_hook>0.)
	print("CRATE PASS")
	w.queue_free()
	await process_frame
	quit()
