extends "res://tests/cup_reel.gd"

# Rehearse from an old save that has finished M14. Input goes through the
# two button centres in viewport coordinates. The cutscene runs to completion at game speed.
# Include the outside of the visible net in the test even with a solid base. Check the sight line from the lens to the performer's torso.
func duet_view(camera,actor):
	assert(actor.visible and camera.is_position_in_frustum(actor.position))
	var eye:=Vector2(camera.global_position.x,camera.global_position.z)
	var torso:=Vector2(actor.global_position.x,actor.global_position.z)
	var nearest:=Geometry2D.get_closest_point_to_segment(w.detail.TRAMPOLINE,eye,torso)
	var clearance:float=nearest.distance_to(w.detail.TRAMPOLINE)-w.detail.NET_RADIUS
	assert(clearance>.24,"Trampoline in front of singer, clearance %.2f m"%clearance)

func mic_contact(actor, side:int):
	if not actor.model or actor.skeleton.find_bone("finger3-1.R")<0:return
	var post:Vector3=w.detail.dressing.mic_base(w._ground_point(-31,1),side)+Vector3.UP*1.22
	assert(actor.grip.contacts.has(".R") and actor.grip.contacts[".R"].distance_to(post)<.045)

# Compare the two microphone capsules with the projected face centres.
# The panel and unproject_position both use logical canvas coordinates.
var face_margin:=INF
var foot_margin:=INF
var poses:=0

func check_performers(r):
	var camera:Camera3D=w.camera
	var centre:Vector3=w._ground_point(-31,1)
	for side in [-1,1]:
		var idx:int=w.selected if side<0 else (w.selected+1)%6
		var actor=w.npcs[idx].node
		mic_contact(actor,side)
		var sk:Skeleton3D=actor.skeleton
		if not sk or sk.find_bone("head")<0:continue
		var head:=sk.to_global(sk.get_bone_global_pose(sk.find_bone("head")).origin)
		var face:=camera.unproject_position(head+Vector3.UP*.09+actor.global_basis*Vector3.FORWARD*.08)
		var radius:=camera.unproject_position(head).distance_to(camera.unproject_position(head+camera.global_basis.x*.105))
		var post:Vector3=w.detail.dressing.mic_base(centre,side)
		var base:=camera.unproject_position(post)
		var top:=camera.unproject_position(post+Vector3.UP*1.5)
		var mic:=camera.unproject_position(post+Vector3(0,1.56,.23))
		var distance:=minf(face.distance_to(Geometry2D.get_closest_point_to_segment(face,base,top)),
				face.distance_to(Geometry2D.get_closest_point_to_segment(face,top,mic)))
		face_margin=minf(face_margin,distance/radius)
		for bone in ["foot.L","foot.R"]:
			var ankle:=sk.find_bone(bone)
			if ankle<0:continue
			var foot:=sk.to_global(sk.get_bone_global_pose(ankle).origin)
			foot_margin=minf(foot_margin,r.get_global_rect().position.y-camera.unproject_position(foot).y)
		poses+=1

# Let Godot route the pointer through all overlapping Controls. Emitting
# Button.pressed directly would silently pass even with a blocking overlay.
func tap_pad(pad:Button):
	for down in [true,false]:
		var event:=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT
		event.position=pad.get_global_rect().get_center()
		event.global_position=event.position
		event.pressed=down
		root.push_input(event,true)

func run():
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	s.film.finish()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--role="):
			var role:=int(arg.trim_prefix("--role="))
			assert(role>=0 and role<6)
			w._open_menu()
			w._select(role-w.selected)
			assert(w.selected==role)
			w.menu.enter.pressed.emit()
			for i in 4:await physics_frame
			s.film.finish()
	s.state.step=32
	s.state.minutes=1110
	s.state.choices["M12-build"]="Grosse Bühne"
	s.state.choices["M14-game"]="band"
	s.refresh()
	w.player.position=w._ground_point(-34,-6,.9)
	w.heading=PI
	w.pitch=-.25
	for i in 15:await physics_frame
	assert(s.current()[0]=="M15" and g.activity.Setlist.count(s)==1)
	if not folder.is_empty():
		assert(DisplayServer.get_name()!="headless" and folder.is_absolute_path())
		RenderingServer.frame_post_draw.connect(record)
	w._do_action()
	assert(g.dialog_open)
	for i in 18:await physics_frame
	g.dialog_box.get_child(2).pressed.emit()
	var r=g.activity.rehearsal
	assert(r.running and r.slot==2 and not w.avatar.visible)
	var public_duet:=true
	for actor in r.actors:
		if not actor.model or not actor.model.has_meta("cast_source"):public_duet=false
		duet_view(w.camera,actor)
		assert(absf(actor.position.y-.76*actor.scale.y-w._ground_point(-31,1).y-.63)<.001)
	for control in w.movement_hints:assert(not control.visible)
	var tick:=0
	while r.running:
		tick+=1
		if tick>3:
			check_performers(r)
			for pad in r.pads:
				assert(pad.size.x>=150. and pad.size.y>=96.)
				assert(root.get_visible_rect().encloses(pad.get_global_rect()))
		for actor in r.actors:duet_view(w.camera,actor)
		if r.in_window() and r.elapsed>.67 and not r.answered:
			tap_pad(r.pads[r.sequence[r.beat]])
			assert(r.answered and r.hits==r.beat+1)
		await physics_frame
	assert(s.film.scene_id=="C08" and s.film.camera.current)
	print("PROBE VIEW ",w.selected," poses ",poses," face ",face_margin," ankle ",foot_margin)
	if public_duet:
		assert(poses>=240 and face_margin>=1.3 and is_finite(face_margin))
		assert(foot_margin>=20. and is_finite(foot_margin))
	assert(r.hits==8 and g.activity.Setlist.count(s)==2)
	var save=g.Saves.restore()
	assert(save.summer.step==33)
	while s.film.scene_id!="":
		await process_frame
		if s.film.scene_id=="C08" and s.film.elapsed>1. and s.film.elapsed<12.:
			duet_view(s.film.camera,s.film.actors["adult"+str(w.selected)])
			mic_contact(s.film.actors["adult"+str(w.selected)],-1)
			mic_contact(s.film.actors["adult"+str((w.selected+1)%6)],1)
			if s.film.elapsed<4.8 or s.film.elapsed>=9.:
				duet_view(s.film.camera,s.film.actors["adult"+str((w.selected+1)%6)])
	assert(w.camera.current and w.is_physics_processing() and g.Saves.restore()==save)
	for control in w.movement_hints:assert(control.visible)
	var pos:Vector3=w.player.position
	w.move_touch=Vector2.RIGHT
	for i in 12:await physics_frame
	assert(w.player.position.distance_to(pos)>1.4)
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(record)
	print("STAGE REEL PASS ",frame)
	w.queue_free()
	for i in 3:await process_frame
	quit()
