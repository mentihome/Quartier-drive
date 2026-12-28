extends "res://tests/chapter_one.gd"
const Setlist=preload("res://scripts/setlist.gd")

func run():
	await start()
	s.film.finish()
	s.state.step=31
	s.state.choices["M12-build"]="Kleine Bühne"
	s.refresh()
	assert(Setlist.count(s)==0 and Setlist.files().is_empty())
	g.activity.program_dialog("dance")
	assert(not g.dialog_open)
	await practice("band",5)
	assert(s.current()[0]=="M14" and Setlist.count(s)==0)
	await practice("band",6)
	assert(s.current()[0]=="M15" and Setlist.count(s)==1)
	g.activity.program_dialog("dance")
	g.dialog_box.get_child(2).pressed.emit()
	key(KEY_ESCAPE)
	assert(w.avatar.visible and g.activity.rehearsal.actors.is_empty())
	for hint in w.movement_hints:assert(hint.visible)
	assert(not g.activity.active and not g.activity.rehearsal.running)
	w._start_play()
	await practice("dance",7)
	assert(s.film.scene_id=="C08" and s.current()[0]=="M16")
	var paid:int=g.reputation
	s.film.skip_button.pressed.emit()
	await restart()
	assert(Setlist.count(s)==2 and s.film.scene_id=="" and Setlist.best(s,2)==7)
	g.activity.program_dialog("dance")
	g.dialog_box.get_child(3).pressed.emit()
	g.dialog_box.get_child(2).pressed.emit()
	await play(8)
	assert(Setlist.best(s,2)==8 and g.reputation==paid and Setlist.count(s)==2)
	for slot in range(3,11):
		await practice("dance",6)
		assert(Setlist.count(s)==slot)
		if slot==3:assert("Kleines Fest" in Setlist.program(s))
		if slot==6:assert("Grosses Fest" in Setlist.program(s))
	await restart()
	assert("Volles Programm" in Setlist.program(s) and g.reputation==paid+24)
	await practice("dance",7)
	assert(Setlist.count(s)==10 and g.reputation==paid+24)
	assert(s.current()[0]=="M16" and not g.activity.audio.player.playing)
	print("SETLIST PASS · miss, cancel, C08 skip, better score, 3/6/10, reload, no duplicate rewards")
	w.queue_free()
	await process_frame
	quit()

func practice(id:String,hits:int):
	g.activity.program_dialog(id)
	assert(g.dialog_open)
	g.dialog_box.get_child(2).pressed.emit()
	await play(hits)

func play(hits:int):
	var r=g.activity.rehearsal
	assert(r.running and r.beat==0 and r.hits==0)
	for hint in w.movement_hints:assert(not hint.visible)
	while r.running:
		if r.in_window() and not r.answered:
			var side:int=r.sequence[r.beat]
			if r.beat>=hits:side=1-side
			key(KEY_A if side==0 else KEY_D)
			r.pads[1-side].pressed.emit() # A second tap cannot change the result.
			assert(("%d/8 Treffer"%r.hits) in r.label.text)
		await physics_frame
	assert(r.hits==hits)
