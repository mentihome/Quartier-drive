extends "res://tests/campaign_walk.gd"
func run():
	await start()
	s.film.skip_button.pressed.emit()
	s.state.step=20
	s.refresh()
	var all_roles=g.Saves.restore()
	for selected in 6:
		w._open_menu()
		w._select(selected-w.selected)
		w.menu.enter.pressed.emit()
		for i in 3: await physics_frame
		assert(w.selected==selected and w.avatar.role=="adult"+str(selected))
		var pos=w.player.global_position
		var f=g.football
		f.start(false,0,"",true)
		for i in 12:
			w.move_touch=Vector2.UP
			await physics_frame
		w.move_touch=Vector2.ZERO
		key(KEY_Q)
		for i in 22:await physics_frame
		assert(w.selected!=selected)
		key(KEY_TAB)
		for i in 3:await physics_frame
		assert(g.save_progress() and g.Saves.restore().selected==selected)
		f.abandon()
		for i in 3:await physics_frame
		assert(w.selected==selected and w.camera.current and pos.distance_to(w.player.global_position)<.3)
		f.start(false,0,"",true)
		await score_three()
		assert(s.film.scene_id=="C04")
		await check_derby_camera(selected)
		s.film.skip_button.pressed.emit()
		assert(not s.film.actors.captain.staged_partner)
		assert(not s.film.actors["adult"+str(selected)].staged_partner)
		await restart()
		assert(w.selected==selected and s.current()[0]=="M07" and s.state.wallet[selected]==125)
		assert(w.camera.current and w.avatar.role=="adult"+str(selected))
		print("ROLE PASS ",selected," · M07, wallet ",s.state.wallet[selected])
		if selected<5:
			assert(g.Saves.write(all_roles))
			await restart()
			s.state.step=20
			s.refresh()
	w.queue_free()
	await process_frame
	print("ALL SIX PASS")
	quit()

func framed(camera:Camera3D,point:Vector3)->Vector2:
	assert(not camera.is_position_behind(point))
	var xy:=camera.unproject_position(point)/root.get_visible_rect().size
	# Reserve space for the cinematic bars, including the subtitles.
	assert(xy.x>.05 and xy.x<.95 and xy.y>.14 and xy.y<.83,str(xy))
	return xy

func face(camera:Camera3D,actor:Node3D)->Vector2:
	var sk:Skeleton3D=actor.skeleton
	return framed(camera,sk.to_global(sk.get_bone_global_pose(sk.find_bone("head")).origin))

# Project the nearer, free forearm and fingers into the actual C04 shot.
# The clasp must be visible even when both grip targets are correct in 3D.
func free_arm_clearance(camera:Camera3D,sk:Skeleton3D,clasp:Vector3)->float:
	var centre:=camera.unproject_position(clasp)
	var previous:=Vector2.ZERO
	var shortest:=INF
	for joint in ["lowerarm01.L","wrist.L","finger3-1.L","finger3-2.L","finger3-3.L"]:
		var idx:=sk.find_bone(joint)
		assert(idx>=0,joint)
		var point:=camera.unproject_position(sk.to_global(sk.get_bone_global_pose(idx).origin))
		if joint!="lowerarm01.L":
			var closest:=Geometry2D.get_closest_point_to_segment(centre,previous,point)
			shortest=minf(shortest,closest.distance_to(centre))
		previous=point
	return shortest/root.get_visible_rect().size.y

func check_derby_camera(selected:int):
	var film=s.film
	var player=film.actors["adult"+str(selected)]
	var captain=film.actors.captain
	for moment in [2.4,3.4,3.55,4.7,6.6,8.5,11.4]:
		while film.elapsed<moment: await process_frame
		assert(film.camera.current and film.title.text.is_empty())
		if moment>11.:
			assert(w.avatar.visible and not player.visible and not captain.visible)
			assert(film.camera.global_transform.is_equal_approx(film.return_view))
			continue
		assert(player.visible and captain.visible and not w.avatar.visible)
		assert(player.staged_partner==captain.skeleton and captain.staged_partner==player.skeleton)
		if moment<3.:
			framed(film.camera,w.detail.field_score.global_position)
		elif moment<5.:
			var left:=face(film.camera,player)
			var right:=face(film.camera,captain)
			assert(right.x-left.x>.12)
			assert(not film.camera.is_position_in_frustum(w.detail.field_score.global_position))
			var a:Vector3=player.grip.contacts[".R"]
			var b:Vector3=captain.grip.contacts[".R"]
			framed(film.camera,a)
			framed(film.camera,b)
			assert(a.distance_to(b)<.09,str(a.distance_to(b)))
			var clear:=free_arm_clearance(film.camera,captain.skeleton,a.lerp(b,.5))
			assert(clear>.03,"Free arm covers the handshake at %s, gap %s"%[moment,clear])
			assert(player.staged_clip=="Talk" and captain.staged_clip=="Smile")
		else:
			var speaker=player if moment>7.7 else captain
			assert(speaker.staged_clip=="Talk")
			var pos:=face(film.camera,speaker)
			assert(absf(pos.x-.5)<.2)
