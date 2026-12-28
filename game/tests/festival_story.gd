extends "res://tests/dialogue_reel.gd"
# Isolated M17 entry, then real inputs on the route through the council.
# The full campaign separately reaches this point from the letter at the tree.
func run():
	if OS.get_environment("XDG_DATA_HOME")=="" or DirAccess.dir_exists_absolute("user://frescoflow"):
		quit(2)
		return
	if not folder.is_empty():
		assert(public_capture() and not ResourceLoader.exists("res://audio/neighbors.ogg"))
		RenderingServer.render_loop_enabled=false
	await start()
	w.ambience.stop()
	s.film.finish()
	s.state.step=35
	s.state.minutes=1110
	s.state.choices["M12-build"]="Grosse Bühne"
	s.state.choices["M14-game"]="band"
	s.state.choices["M15-game"]="dance"
	s.refresh()
	w.player.position=w._ground_point(-34,-6,.9)
	w.heading=PI
	w.pitch=-.26
	w.detail.weather.set_quality(0)
	await wait_frames(12)
	assert(s.current()[0]=="M17" and w.detail.dressing.till.visible)
	if not folder.is_empty():
		RenderingServer.render_loop_enabled=true
		RenderingServer.frame_post_draw.connect(capture)
	await wait_frames(9)
	w._do_action()
	assert(g.dialog_open)
	await wait_frames(20)
	click(g.dialog_box.get_child(2))
	var r=g.activity.rehearsal
	assert(r.running)
	while r.running:
		if r.in_window() and not r.answered:click(r.pads[r.sequence[r.beat]])
		await physics_frame
	assert(s.film.scene_id=="C09" and r.hits==8)
	await watch("C09",36)
	assert(g.activity.Setlist.count(s)==3)
	await walk()
	key(KEY_E)
	await wait_frames(23)
	click(g.dialog_box.get_child(3))
	assert(s.state.choices["M18-lights"]=="Türkis" and not w.detail.dressing.till.visible)
	assert(s.smoke.visible and s.smoke.multimesh.instance_count==12)
	assert(s.smoke.position.distance_to(w._ground_point(-28,-13,.86))<.01)
	await watch("C10",37)
	assert(s.smoke.is_processing() and s.smoke.seconds>0.)
	await walk(Vector2(-21,-7))
	await answer(0)
	await walk(Vector2(-20,-10))
	await answer(0)
	await walk(Vector2(-20,-10))
	await walk()
	assert(s.current()[0]=="M20" and s.Case.pending(s))
	assert(not s.smoke.visible and not s.smoke.is_processing())
	assert(s.beacon.position.distance_to(w._ground_point(-31,1,3))<.01)
	var checkpoint=g.Saves.restore()
	var balance:int=s.state.club
	await answer(0)
	await walk(Vector2(-20,-10))
	await answer(0)
	assert(s.Case.count(s)==1 and s.objective_id()=="stage")
	if folder.is_empty():
		await restart()
		assert(s.Case.count(s)==1 and s.objective_id()=="stage")
	await walk(Vector2(-20,-10))
	await walk(Vector2(-21,-7))
	await answer(0)
	await walk(Vector2(-21,-7))
	await answer(0)
	assert(s.Case.count(s)==3)
	await answer(0)
	await answer(1)
	assert(s.current()[0]=="M21" and s.state.club==balance+51)
	assert(w.detail.dressing.till.visible)
	await wait_frames(15)
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
	await restart()
	assert(s.current()[0]=="M21" and s.state.club==balance+51 and s.film.scene_id=="")
	assert(s.state.choices["M20-cash"] and s.state.choices["M20-council"]=="Benefizfest")
	assert(not s.book("Festkasse zurück",30,-1) and not s.book("Benefizfest",16,-1))
	assert(g.Saves.write(checkpoint))
	await restart()
	await walk(Vector2(-20,-10))
	await answer(1)
	await answer(0)
	await restart()
	assert(s.current()[0]=="M21" and s.state.club==balance+5)
	assert(not s.state.choices["M20-cash"] and s.state.choices["M20-council"]=="Arbeitseinsatz")
	assert(s.state.unity==2 and s.state.rival==0 and w.detail.dressing.till.visible)
	var before=g.Saves.restore()
	for scene in ["C09","C10"]:
		s.film.play(scene)
		s.film.toggle_pause()
		s.film.skip_button.pressed.emit()
		assert(w.camera.current and s.film.scene_id=="" and not g.activity.audio.player.playing)
		assert(g.Saves.restore()==before)
	print("FESTIVAL STORY PASS · C09/C10, 3 clues or assistance, 2 settlements, saves, controls · ",frames)
	quit()

func watch(id:String,step:int):
	var film=s.film
	var disk=g.Saves.restore()
	assert(disk.summer.step==step and film.scene_id==id and film.camera.current)
	if folder.is_empty():
		film.pause_button.pressed.emit()
		var t:float=film.elapsed
		var frozen:float=s.smoke.seconds
		await wait_frames(5)
		assert(film.elapsed==t and s.smoke.seconds==frozen)
		film.pause_button.pressed.emit()
	var limit:=330
	while film.scene_id!="":
		await process_frame
		if id=="C10" and film.elapsed>1. and film.elapsed<4.5:
			var view:=root.get_visible_rect()
			for role in ["adult1","adult4"]:
				var face:Vector3=g.conversation._eyes(film.actors[role])
				var pixel:Vector2=film.camera.unproject_position(face)
				assert(not film.camera.is_position_behind(face))
				assert(pixel.y>view.size.y*.16 and pixel.y<view.size.y*.68)
				assert(pixel.x>view.size.x*.12 and pixel.x<view.size.x*.88)
		if id=="C10" and film.elapsed>16. and film.elapsed<18.:
			var source:Vector3=s.smoke.position+Vector3.UP*.21
			var pos:Vector2=film.camera.unproject_position(source)
			assert(not film.camera.is_position_behind(source))
			assert(root.get_visible_rect().grow(-66.).has_point(pos))
		limit-=1
		assert(limit>0)
	assert(w.camera.current and w.is_processing_unhandled_input() and w.is_physics_processing())
	assert(disk==g.Saves.restore())
	print(id," RETURN ",frames)

func answer(index:int):
	await walk()
	key(KEY_E)
	assert(g.dialog_open)
	await wait_frames(4 if folder.is_empty() else 34)
	var b:Button=g.dialog_box.get_child(2+index)
	assert(root.get_visible_rect().encloses(b.get_global_rect()))
	print(s.state.step," ",b.text)
	click(b)
	assert(not g.dialog_open)
	await wait_frames(2)
