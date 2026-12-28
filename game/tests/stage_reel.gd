extends "res://tests/cup_reel.gd"

# Rehearse from an old save that has finished M14. Input goes through the
# actual two touch buttons. The cutscene runs to completion at game speed.
# The trampoline is decorative geometry with no physics body. A raycast alone
# will miss its net. Check the sight line from the lens to the performer's torso.
func duet_view(camera,actor):
	assert(actor.visible and camera.is_position_in_frustum(actor.position))
	var eye:=Vector2(camera.global_position.x,camera.global_position.z)
	var torso:=Vector2(actor.global_position.x,actor.global_position.z)
	var nearest:=Geometry2D.get_closest_point_to_segment(w.detail.TRAMPOLINE,eye,torso)
	var clearance:float=nearest.distance_to(w.detail.TRAMPOLINE)-w.detail.NET_RADIUS
	assert(clearance>.24,"Trampoline in front of singer, clearance %.2f m"%clearance)

func mic_contact(actor):
	if not actor.model or actor.skeleton.find_bone("finger3-1.R")<0:return
	var post:Vector3=w.detail.dressing.mic_base(w._ground_point(-31,1),-1)+Vector3.UP*1.22
	assert(actor.grip.contacts.has(".R") and actor.grip.contacts[".R"].distance_to(post)<.045)

func run():
	await start()
	w.ambience.stop()
	w.ambience.stream=null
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
	for actor in r.actors:
		duet_view(w.camera,actor)
		assert(absf(actor.position.y-.76*actor.scale.y-w._ground_point(-31,1).y-.63)<.001)
	while r.running:
		for actor in r.actors:duet_view(w.camera,actor)
		if r.in_window() and r.elapsed>.67 and not r.answered:
			r.pads[r.sequence[r.beat]].pressed.emit()
		await physics_frame
	assert(s.film.scene_id=="C08" and s.film.camera.current)
	assert(r.hits==8 and g.activity.Setlist.count(s)==2)
	var save=g.Saves.restore()
	assert(save.summer.step==33)
	while s.film.scene_id!="":
		await process_frame
		if s.film.scene_id=="C08" and s.film.elapsed>1. and s.film.elapsed<12.:
			duet_view(s.film.camera,s.film.actors.adult0)
			mic_contact(s.film.actors.adult0)
			if s.film.elapsed<4.8 or s.film.elapsed>=9.:
				duet_view(s.film.camera,s.film.actors.adult1)
	assert(w.camera.current and w.is_physics_processing() and g.Saves.restore()==save)
	var pos:Vector3=w.player.position
	w.move_touch=Vector2.RIGHT
	for i in 12:await physics_frame
	assert(w.player.position.distance_to(pos)>1.4)
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(record)
	print("STAGE REEL PASS ",frame)
	w.queue_free()
	for i in 3:await process_frame
	quit()
