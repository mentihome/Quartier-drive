extends "res://tests/campaign_walk.gd"

# An open match is separate from the M06 derby and the three cup fixtures.
# Use normal controls to win, and let the other team play through on a loss.
func run():
	await start()
	s.film.finish()
	s.state.step=32
	s.state.minutes=1080
	s.state.choices["M12-build"]="Grosse Bühne"
	s.state.choices["M14-game"]="band"
	s.refresh()
	for role in 6:
		w._open_menu()
		w._select(role-w.selected)
		w.menu.enter.pressed.emit()
		for i in 4:await physics_frame
		s.film.finish()
		w.player.position=w._ground_point(-36.9,-10,.9)
		w.heading=PI*.44
		for i in 8:await physics_frame
		var origin:Vector3=w.player.position
		var before:int=g.reputation
		var wallet=s.state.wallet.duplicate()
		var seen=s.state.seen.duplicate()
		var matches:int=g.matches
		w._do_action()
		assert(g.dialog_open)
		g.dialog_box.get_child(3).pressed.emit()
		var f=g.football
		assert(f.active and f.squad and not f.tournament)
		var win:=role%2==0
		if win:await score_three()
		else:await lose_to_cpu()
		assert(not f.active and s.film.scene_id==s.film.RESULT and s.film.camera.current)
		var text:String=s.film.result_label.text
		assert(("3   :   0" in text and "+5 Ruf" in text) if win else ("0   :   3" in text and "Niederlage" in text and "+5" not in text))
		assert("QF" not in text and s.current()[0]=="M15")
		var saved=g.Saves.restore()
		assert(saved.selected==role and saved.matches==matches+1 and saved.reputation==before+(5 if win else 0))
		assert(not w.is_physics_processing())
		for frame in 56:
			await process_frame
			if frame==12:
				s.film.pause_button.pressed.emit()
				var frozen:float=s.film.elapsed
				for n in 3:await process_frame
				assert(s.film.elapsed==frozen)
				s.film.pause_button.pressed.emit()
			assert(s.film.result_label.visible and not s.film.caption.text.is_empty())
			assert(not s.film.result_label.get_global_rect().intersects(s.film.pause_button.get_global_rect()))
			assert(not s.film.camera.is_position_in_frustum(w.detail.field_score.global_position))
			if s.film.elapsed>1.1 and s.film.elapsed<1.6 and w.avatar.model:
				var hand:Vector3=s.film.actors["adult"+str(role)].grip.contacts[".R"]
				var other:Vector3=s.film.actors.captain.grip.contacts[".R"]
				assert(hand.distance_to(other)<.09)
				for palm in [hand,other]:
					var xy:Vector2=s.film.camera.unproject_position(palm)/root.get_visible_rect().size
					assert(xy.x>.1 and xy.x<.9 and xy.y>.1 and xy.y<.84)
			for actor in [s.film.actors["adult"+str(role)],s.film.actors.captain]:
				assert(actor.visible and s.film.camera.is_position_in_frustum(actor.global_position))
				if actor.skeleton and actor.skeleton.find_bone("head")>=0:
					var sk:Skeleton3D=actor.skeleton
					var head:=sk.to_global(sk.get_bone_global_pose(sk.find_bone("head")).origin)+Vector3.UP*.11
					var point:Vector2=s.film.camera.unproject_position(head)/root.get_visible_rect().size
					assert(point.y>.14 and point.y<.8 and point.x>.1 and point.x<.9,str(point))
		assert(s.film.scene_id==s.film.RESULT)
		if role%3==0:s.film.skip_button.pressed.emit()
		else:
			var event:=InputEventKey.new()
			event.keycode=KEY_ESCAPE if role%3==1 else KEY_E
			event.pressed=true
			root.push_input(event)
		assert(not s.film.result_label.visible)
		assert(s.film.scene_id=="" and w.camera.current and w.is_physics_processing())
		assert(not w.avatar.uniform_on)
		assert(g.map_view.visible and g.journal_button.visible and not g.swap_button.visible and not g.pass_button.visible)
		assert(w.action_button.text=="Benutzen" and w.action_button.visible)
		assert(not g.dialog_open and g.Saves.restore()==saved and s.state.wallet==wallet and s.state.seen==seen)
		assert(w.selected==role and origin.distance_to(w.player.position)<.15)
		w.move_touch=Vector2.RIGHT
		for i in 10:await physics_frame
		w.move_touch=Vector2.ZERO
		assert(w.player.position.distance_to(origin)>1.)
		await restart()
		assert(w.camera.current and w.selected==role and s.current()[0]=="M15")
		assert(g.matches==matches+1 and g.reputation==before+(5 if win else 0))
		print("RESULT ROLE ",role," ",text)
	print("FRIENDLY PASS · six roles, win, loss, pause, button, Esc, E, reload")
	w.queue_free()
	await process_frame
	quit()
