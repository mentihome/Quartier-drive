extends SceneTree
var step := -1
var observations := 0
var deviations: Array[float] = []
var widest_turn := 0.0

# Read the evaluated animation before Godot restores the pre-modifier pose.
func observe(sk: Skeleton3D, other: Skeleton3D, gaze: SkeletonModifier3D) -> void:
	if step < 24 or step > 77:
		return
	var target := sk.to_local(other.to_global(other.get_bone_global_pose(other.find_bone("head")).origin))
	for bone in ["Gaze.L","Gaze.R"]:
		var index := sk.find_bone(bone)
		var pose := sk.get_bone_global_pose(index)
		var axis := pose.basis * sk.get_bone_global_rest(index).basis.inverse() * Vector3.BACK
		deviations.append(rad_to_deg(axis.angle_to(target - pose.origin)))
	observations += 1
	widest_turn = maxf(widest_turn, gaze._eye_turns[0].length())

# Scripted inputs in the shared level. Record only the packaged fictional cast.
func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or OS.get_environment("XDG_DATA_HOME").is_empty() or not args[0].is_absolute_path():
		quit(2)
		return
	for path in ["user://atelier/bindings.json", "user://summer_v2.json", "user://neighbors_story_v1.json", "res://world/private_profiles.json"]:
		if FileAccess.file_exists(path):
			quit(2)
			return
	for file in DirAccess.get_files_at("res://world"):
		if file.begins_with("private_actor_"):
			quit(2)
			return
	if not DirAccess.dir_exists_absolute(args[0]) or DirAccess.get_files_at(args[0]).size() > 0:
		quit(2)
		return
	run.call_deferred(args[0], "--sample" in args)

func run(folder: String, sample: bool) -> void:
	var w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	for sound in [w.music,w.ambience]:
		sound.stop()
		sound.stream=null
	for i in 4:await process_frame
	w._start_play()
	w.life.summer.film.finish()
	w.detail.weather.set_quality(1)
	w.life.summer.state.minutes=973
	w.heading=0.
	var actor=w.avatar
	var guest=w.npcs[1].node
	var start:Vector3=w._ground_point(-32.69,-10.2,.91)
	w.player.position=start
	actor.rotation.y=PI
	for i in 12:await process_frame
	for model in [actor.model, guest.model]:
		if model == null or not model.has_meta("cast_source"):
			quit(2)
			return
	assert(actor.model.get_meta("slot")=="adult0")
	var gaze=actor.model.get_meta("gaze")
	var sk:Skeleton3D=actor.skeleton
	var cam:=Camera3D.new()
	root.add_child(cam)
	cam.current=true
	cam.near=.045
	var eye:=sk.find_bone("Gaze.L")
	var blink:=sk.find_bone("Blink")
	if eye>=0:
		gaze.modification_processed.connect(observe.bind(sk,guest.skeleton,gaze))
	print("SLOT adult0 eye ",eye," blink ",blink," head ",sk.find_bone("head"))
	# Place the second actor on a tangent facing the player for this test.
	var p:=Vector2(start.x+.67,start.z+1.25)
	var phase:=1.06
	w.npcs[1].base=p-1.3*Vector2(sin(phase),cos(phase))
	w.npcs[1].phase=phase-.55*10./20.
	for k in 124:
		step=k
		if k==10:w.life.talk(1)
		if k==78:w.life.close_dialog()
		if k==92:w.move_touch=Vector2(-.39,-.19)
		await process_frame
		if k==15:assert(gaze.partner==guest.skeleton and actor.motion.current_animation=="Talk")
		if k==24:assert(gaze.partner==guest.skeleton)
		if k==90:assert(gaze.partner==null and actor.motion.current_animation=="Idle")
		if k==122:assert(actor.motion.current_animation=="Walk" and w.player.position.distance_to(start)>1.8)
		var pivot:Vector3=actor.model.global_position+Vector3.UP*1.716
		cam.position=pivot+Vector3(.34,-.06,2.19)
		cam.fov=30.
		var focus:=pivot-Vector3.UP*.20
		if k>=23 and k<86:
			cam.position=pivot+Vector3(.32,.016,.825)
			focus=pivot+Vector3(0,.008,.065)
			cam.fov=27.
		elif k>=91:
			cam.position=pivot+Vector3(1.05,-.14,2.58)
			focus=pivot-Vector3.UP*.71
			cam.fov=44.
		cam.look_at(focus)
		print("STEP ",k," ",actor.motion.current_animation," ",snappedf(actor.motion.current_animation_position,.001)," ",w.player.position," ",gaze.angles," ",sk.get_bone_pose_position(blink))
		if DisplayServer.get_name()=="headless" or (sample and k not in [0,18,29,43,44,45,52,79,88,111]):continue
		for node in w.status.get_parent().get_children():
			if not (node is Label and node.text.begins_with("©")):node.hide()
		for node in w.find_children("*","CanvasLayer",true,false):
			if node!=w.status.get_parent():node.visible=false
		for label in w.find_children("*","Label3D",true,false):label.hide()
		RenderingServer.set_render_loop_enabled(true)
		await RenderingServer.frame_post_draw
		var path:=folder.path_join("%04d.png"%k)
		if FileAccess.file_exists(path) or root.get_texture().get_image().save_png(path)!=OK:
			quit(3)
			return
		RenderingServer.set_render_loop_enabled(false)
	if eye>=0:
		assert(observations>45 and widest_turn>.015)
		assert(gaze._eye_turns==[Vector2.ZERO,Vector2.ZERO])
		deviations.sort()
		print("TRACKING samples ",observations," median ",deviations[deviations.size() >> 1],"° peak ",deviations.back(),"° correction ",rad_to_deg(widest_turn),"°")
	print("DIALOGUE PASS")
	w.queue_free()
	for i in 4:await process_frame
	quit()
