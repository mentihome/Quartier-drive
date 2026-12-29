extends "res://tests/world_corridor.gd"

# A controlled approach at the garage. Same camera, time, controls and
# positions on either build. Use --fixed-fps 15 with a fresh test profile.
class Clearance extends SkeletonModifier3D:
	var prop:MeshInstance3D
	var distance:=INF
	var arm_gap:=INF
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
			var elbow:=sk.get_bone_global_pose(sk.find_bone("lowerarm01"+side)).origin
			var wrist:=sk.get_bone_global_pose(sk.find_bone("wrist"+side)).origin
			var closest:=Geometry3D.get_closest_point_to_segment(pivot,elbow,wrist)
			arm_gap=minf(arm_gap,sk.to_global(pivot).distance_to(sk.to_global(closest)))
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
			var elbow_local:=prop.to_local(sk.to_global(elbow))
			var knuckle:=rig_point(sk, "finger3-3"+side)
			var thumb:=rig_point(sk, "finger1-3"+side)
			var lateral:=2 if across else 0
			var half_width:=.215 if across else .31
			max_spread=maxf(max_spread, absf(elbow_local[lateral]-shoulder[lateral]))
			highest_finger=maxf(highest_finger,knuckle.y)
			lowest_thumb=minf(lowest_thumb,thumb.y)
			min_hook=minf(min_hook,half_width-absf(knuckle[lateral]))
			samples+=1

	func rig_point(sk:Skeleton3D, bone:String) -> Vector3:
		return prop.to_local(sk.to_global(sk.get_bone_global_pose(sk.find_bone(bone)).origin))

# Sample after stride and grip, while Skeleton3D still has the rendered pose.
class Shoes extends SkeletonModifier3D:
	var ankles:Array[Vector3]=[]

	func _process_modification():
		var sk:=get_skeleton()
		ankles.clear()
		for side in ["foot.L","foot.R"]:
			ankles.append(sk.to_global(sk.get_bone_global_pose(sk.find_bone(side)).origin))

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
	var turn:="--turn" in OS.get_cmdline_user_args()
	if turn:w.avatar.rotation.y=deg_to_rad(-140. if "--left" in OS.get_cmdline_user_args() else 140.)
	for i in 10:await process_frame
	var contact=w.get_node("WalkShade")
	assert(contact.used>=2 and contact.used<=4)
	if turn:
		await turn_capture(cam,contact,out)
		w.queue_free()
		await process_frame
		quit()
		return
	var hands:="--hands" in OS.get_cmdline_user_args()
	var grasped:=0
	var reach:=0.
	var poses:={}
	var begin:Vector3=w.player.position
	# --dense samples the same input sequence at 60 Hz, including the
	# short interval between passing the knee and closing on the handle.
	var ticks:=4 if "--dense" in OS.get_cmdline_user_args() else 1
	for frame in 120*ticks:
		var i:=float(frame)/ticks
		if frame==19*ticks:
			w._do_action()
		if frame==(24 if angled else 20)*ticks:assert(game.held==0)
		if frame==45*ticks:w.move_touch=Vector2(0,-.38)
		if frame==74*ticks:w.move_touch=Vector2.ZERO
		if frame==87*ticks:game.drop_or_shoot()
		for label in w.find_children("*","Label3D",true,false):label.hide()
		var centre:Vector3=w.player.global_position
		var wide:=smoothstep(8.,24.,i)*(1.-smoothstep(98.,119.,i))
		var focus:=centre+Vector3(0,lerpf(-.58,.05,wide),lerpf(-.79,-.43,wide))
		if i>=98:focus=focus.lerp(item.node.global_position,smoothstep(98.,119.,i))
		var side:=smoothstep(36.,84.,i)
		var eye:=Vector3(-1.28,.82,-1.32).lerp(Vector3(-2.,.69,-.62),side)
		var position:=focus+eye*lerpf(.82,1.70,wide)
		if hands:
			# Keep the alignment, weight transfer and release in the wide
			# view. Inspect the near handle while walking with the load.
			var zoom:=smoothstep(24.,40.,i)*(1.-smoothstep(82.,99.,i))
			var close_up:=prop.global_position+Vector3(-.225,.115,.04)
			position=position.lerp(close_up+Vector3(-.79,.21,-.46+.33*side),zoom)
			focus=focus.lerp(close_up,zoom)
		cam.position=position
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
			if not save_frame(out,frame):
				quit(2)
				return
	print("CRATE poses ",poses," samples ",grasped," peak ",reach," travel ",begin.distance_to(w.player.position)," item ",item.node.position)
	assert(poses.has_all(["Pickup","Carry","Walk","PutDown"]) and grasped>60)
	assert(begin.distance_to(w.player.position)>1.5 and game.held==-1 and prop.position.is_zero_approx())
	assert(reach<.005)
	var pad:float=w.detail.arrival.surface_y(item.node.position)
	if is_finite(pad):
		assert(absf(item.node.position.y-item.size.y*.5-pad)<.002)
	print("KNEE GAP ",probe.distance," m at ",probe.nearest," role ",w.selected," arm ",probe.arm_gap)
	assert(is_finite(probe.distance) and probe.distance>.06)
	assert(is_finite(probe.arm_gap) and probe.arm_gap>.135)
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

func save_frame(out:String,i:int)->bool:
	var path:=out.path_join("%04d.jpg"%i)
	return not FileAccess.file_exists(path) and root.get_texture().get_image().save_jpg(path,.97)==OK

# Use --fixed-fps 60 with a real renderer for MultiMesh buffer readback.
func turn_capture(cam:Camera3D,contact:MultiMeshInstance3D,out:String):
	assert(DisplayServer.get_name()!="headless" and (out.is_empty() or out.is_absolute_path()))
	var shoes:=Shoes.new()
	w.avatar.skeleton.add_child(shoes)
	var start:Vector3=w.player.global_position
	var peak:=0.
	for label in w.find_children("*","Label3D",true,false):label.hide()
	for i in 90:
		if i==12:w._do_action()
		var focus:=start+Vector3(0,-.58,-.14)
		cam.position=focus+Vector3(-1.2,.38,1.13)
		cam.look_at(focus)
		await process_frame
		assert(start.distance_to(w.player.global_position)<.005)
		await RenderingServer.frame_post_draw
		assert(contact.multimesh.visible_instance_count==4 and shoes.ankles.size()==2)
		for side in 2:
			var p:=contact.multimesh.get_instance_transform(1+side).origin
			var gap:=shoes.ankles[side]-p
			peak=maxf(peak,Vector2(gap.x,gap.z).length())
		if not out.is_empty() and not save_frame(out,i):
			quit(2)
			return
	assert(game.held==0 and w.avatar.motion.current_animation=="Carry" and peak<.001)
	print("TURN MOVIE PASS · 180 shoe samples, max horizontal shadow offset ",peak)
