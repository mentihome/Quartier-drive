extends "res://tests/chapter_one.gd"

func press(n:int):
	assert(g.dialog_open)
	g.dialog_box.get_child(2+n).pressed.emit()

func run():
	await start()
	s.film.finish()
	w._select(2)
	await physics_frame
	assert(w.selected==2)
	s.state.step=46
	s.state.team=[1,2,4]
	s.state.friends={"1":2,"4":1}
	s.state.champion=false
	s.state.choices={"M12-build":"Kleine Bühne","M20-council":"Arbeitseinsatz","M20-cash":false}
	s.refresh()
	s.event("game","party")
	assert(s.current()[0]=="M27" and s.finale.shortlist(s)==[1,4,0])
	assert(g.save_progress())
	var before:Dictionary=s.state.duplicate(true)
	var skills:Dictionary=g.skills.duplicate()
	var rep:int=g.reputation
	var path:=ProjectSettings.globalize_path(g.Saves.slot_path(0)+".tmp")
	assert(DirAccess.make_dir_absolute(path)==OK)
	g.activity.program_dialog("party")
	press(1)
	assert(s.film.scene_id=="" and not g.dialog_open and s.state==before)
	assert(g.skills==skills and g.reputation==rep and g.Saves.restore().summer.step==46)
	assert(DirAccess.remove_absolute(path)==OK)
	g.activity.program_dialog("party")
	press(1)
	assert(s.film.scene_id=="C16" and s.finale.medal.visible and not s.cup.visible)
	var saved:Dictionary=g.Saves.restore()
	assert(saved.summer.step==47 and saved.summer.choices["M27-duet"]==4 and saved.summer.choices["M27-lead"]==2)
	assert(saved.reputation==rep+13 and saved.skills.party==int(skills.get("party",0))+1)
	assert(saved.summer.club==before.club+5 and saved.summer.rewarded.has("M27"))
	s.film.toggle_pause()
	var at:float=s.film.elapsed
	await process_frame
	assert(s.film.paused and s.film.elapsed==at)
	s.film.toggle_pause()
	s.film.elapsed=9.
	s.film._sample()
	assert("Ersatzkasse" in s.film.caption.text and "mitapackt" in s.film.caption.text)
	s.film.elapsed=12.
	s.film._sample()
	assert(s.film.actors.adult2.visible and s.film.actors.adult4.visible)
	s.film.skip_button.pressed.emit()
	assert(w.camera.current and w.is_physics_processing() and g.ui.visible and s.finale.medal==null)
	await restart()
	assert(s.current()[1]=="free" and w.selected==2)
	w._select(1)
	await physics_frame
	assert(w.selected==3)
	g.activity.program_dialog("party")
	press(1)
	assert(s.film.scene_id=="C16" and s.finale.lead==2 and s.finale.partner==4)
	s.film.elapsed=22.
	s.film._sample()
	for i in 6:
		assert(s.film.actors["adult"+str(i)].visible and s.film.actors["child"+str(i)].visible)
	s.film.finish()
	assert(s.state.club==saved.summer.club and g.reputation==saved.reputation and g.skills==saved.skills)
	assert(s.state.ledger==saved.summer.ledger and s.state.experience==saved.summer.experience)
	s.state.choices.erase("M27-lead")
	s.state.choices.erase("M27-duet")
	g.activity.program_dialog("party")
	press(1)
	assert(s.finale.lead==3 and s.finale.partner==4)
	s.film.finish()
	s.state.bonds={}
	for i in 6:
		if i!=3:s.state.bonds[g.greetings.pair(3,i)]={"trust":0,"greeted":1,"hurt":true,"hurt_day":1}
	assert(s.finale.shortlist(s)==[-1])
	s.state.step=46
	s.state.rewarded.erase("M27")
	s.state.choices.erase("M27-game")
	s.state.ledger.clear()
	s.state.champion=true
	g.activity.program_dialog("party")
	press(0)
	assert(s.film.scene_id=="C16" and s.cup.visible and s.finale.partner==-1)
	s.film.elapsed=12.
	s.film._sample()
	assert(s.film.actors.adult3.visible and not s.film.actors.adult4.visible)
	s.film.finish()
	assert(g.Saves.restore().summer.choices["M27-duet"]==-1)
	print("M27 FINALE PASS · rollback, save, pause, skip, role switch, replay, legacy, solo")
	w.queue_free()
	await process_frame
	quit()
