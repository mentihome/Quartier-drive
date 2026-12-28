extends "res://tests/chapter_one.gd"

func open_meal(reply:String,correct:bool,paid:bool):
	key(KEY_E)
	assert(g.dialog_open)
	var grill=g.activity.grill
	if reply=="Rätselduell":
		g.dialog_box.get_child(2+int(correct)).pressed.emit()
		assert(g.dialog_open and grill.bonus==correct)
	if s.state.club<grill.MENU:assert(g.dialog_box.get_child_count()==4)
	g.dialog_box.get_child(2+int(not paid and s.state.club>=grill.MENU)).pressed.emit()
	assert(grill.running and not g.ui.visible and grill.premium==paid)
	assert(not w.detail.dressing.resting_food.visible)

func run():
	await start()
	s.film.finish()
	s.state.step=27
	s.refresh()
	w.player.position=w._ground_point(-28,-11.9,.9)
	assert(g.save_progress())
	var before=g.Saves.restore()
	for trial in 4:
		if trial:
			assert(g.Saves.write(before))
			await restart()
		var reply:String=["Versöhnen","Gegenstreich","Rätselduell","Rätselduell"][trial]
		var correct:=trial==3
		var paid:=trial in [0,3]
		if trial==1:s.state.club=0
		s.event("find",reply)
		assert(s.film.scene_id=="C06")
		s.film.finish()
		await restart()
		assert(s.current()[0]=="M11" and s.state.choices["M10-find"]==reply)
		var balance:int=s.state.club
		var prior=g.Saves.restore()
		var view:Transform3D=w.camera.global_transform
		var grill=g.activity.grill
		open_meal(reply,correct,paid)
		key(KEY_A)
		key(KEY_A)
		assert(grill.phase[0]==grill.FIRST)
		key(KEY_ESCAPE)
		assert(not grill.running and g.ui.visible and w.avatar.visible and w.camera.global_transform==view)
		assert(w.detail.dressing.resting_food.visible)
		assert(prior==g.Saves.restore() and s.state.club==balance)
		open_meal(reply,correct,paid)
		for i in 3:grill.pads[i].pressed.emit()
		for i in 480:
			await physics_frame
			if not grill.running:break
			if i==8:
				for pad in grill.pads:
					assert(root.get_visible_rect().encloses(pad.get_global_rect()))
			for lane in 3:
				if trial==1 and lane==1 and not grill.charred[1]:continue
				if trial==0 and lane==0 and grill.phase[0]==grill.FIRST:continue
				if grill.ready(lane) or grill.phase[lane]==grill.WAITING:
					key(grill.KEYS[lane])
		assert(not grill.running and g.dialog_open and s.current()[0]=="M12")
		assert(grill.charred[1]==(trial==1))
		assert(grill.margin()==(4.25 if trial==1 else 2.5))
		var profit:int=[27,20,21,33][trial]
		assert(s.state.club==balance+profit+5)
		assert(s.state.choices["M11-invited"] and s.state.choices["M11-quiz"]==correct)
		assert(s.state.rewarded.has("Grillzutaten")==paid)
		var saved=g.Saves.restore()
		assert(saved.summer.step==29 and saved.summer.choices["M11-net"]==profit)
		grill.press(2)
		grill.begin(true)
		assert(not grill.running and g.Saves.restore()==saved)
		key(KEY_ESCAPE)
		await restart()
		assert(s.current()[0]=="M12" and g.skills.grill==1 and s.state.club==balance+profit+5)
		assert(s.state.ledger.filter(func(line):return line.begins_with("Grillverkauf ")).size()==1)
		print("FEAST PASS ",reply," quiz=",correct," net=",profit)
	w.queue_free()
	for i in 3:await process_frame
	quit()
