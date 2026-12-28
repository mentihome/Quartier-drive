extends SceneTree

# Exercise actual CharacterBody movement and action handlers without teleporting.
var w
var g
var s

func _initialize():
	if FileAccess.file_exists("user://summer_v2.json") or FileAccess.file_exists("user://summer_v2.json.bak") or FileAccess.file_exists("user://neighbors_story_v1.json"):
		quit(2)
		return
	Engine.physics_ticks_per_second = 15
	run.call_deferred()

func menu_ready():
	for i in 12: await physics_frame

func start():
	w = load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g = w.life
	s = g.summer
	await menu_ready()
	for b in w.menu.find_children("*","Button",true,false):
		if b.pressed.is_connected(w._start_play):
			b.pressed.emit()
			break
	assert(w.playing)
	await physics_frame

func restart():
	w.queue_free()
	await process_frame
	await start()

func key(code: Key):
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	w._unhandled_input(event)
	event.pressed = false
	w._unhandled_input(event)

func walk(via = null):
	# Follow the open aisles between the hedges and around the cake counter.
	var goal:Vector3=s.target()
	var next:Vector2=via if via!=null else Vector2(goal.x,goal.z)
	if g.zone=="outside" and w.player.position.x< -27.4 and next.x> -24.5 and maxf(next.y,w.player.position.z)> -6.7:
		await _walk_direct(Vector2(-28,-6.95))
		await _walk_direct(Vector2(-24,-7))
	if g.zone=="outside" and next.x< -27.4 and w.player.position.x> -24.5 and maxf(next.y,w.player.position.z)> -6.7:
		await _walk_direct(Vector2(-24,-7))
		await _walk_direct(Vector2(-28,-6.95))
	if via==null and g.zone=="outside" and goal.x> -15. and w.player.position.x < -17.:
		if w.player.position.z> -7.:await _walk_direct(Vector2(-21,-7))
		await _walk_direct(Vector2(-18,-10))
		await _walk_direct(Vector2(-13,-10))
	await _walk_direct(via)

func _walk_direct(via = null):
	var origin := InputEventScreenTouch.new()
	origin.position = Vector2(150,350)
	origin.pressed = true
	w._unhandled_input(origin)
	var drag := InputEventScreenDrag.new()
	for frame in 600:
		var p: Vector3 = s.target()
		var point: Vector2 = via if via != null else Vector2(p.x,p.z)
		var diff := point - Vector2(w.player.position.x,w.player.position.z)
		if via==null and s.current()[2] in ["adult","child0","child1"] and diff.length()<1.25:
			var nearby:Dictionary=g.nearest()
			if nearby.get("kind")=="npc" and w.npcs[nearby.index].node.position.is_equal_approx(p):
				origin.pressed=false
				w._unhandled_input(origin)
				return
		if diff.length() < 0.55:
			origin.pressed = false
			w._unhandled_input(origin)
			return
		drag.position = origin.position + diff.normalized().rotated(w.heading)*90
		w._unhandled_input(drag)
		await physics_frame
	push_error("Unreachable: %s -> %s / %s" % [w.player.position,s.target(),via])
	quit(1)
	await process_frame

func read_dialog():
	await process_frame
	if s.current()[1]=="plan":
		# The M02 approach stops just over half a metre from the wheelchair.
		# Facing heads may be closer, but should still read in profile.
		assert(g.conversation.speaker == w.npcs[6].node and g.conversation._framed)
		var eyes:PackedVector2Array=[]
		for person in [w.avatar, g.conversation.speaker]:
			var point:Vector3=g.conversation._eyes(person)
			var pixel:Vector2=w.camera.unproject_position(point)
			assert(root.get_visible_rect().grow(-48).has_point(pixel))
			assert(pixel.x<g.dialog.position.x-48)
			eyes.append(pixel)
		var gap:=absf(eyes[0].x-eyes[1].x)
		assert(gap>root.get_visible_rect().size.x*.1)
		var span:Vector3 = w.avatar.global_position - g.conversation.speaker.global_position
		if span.slide(Vector3.UP).length()<.85:
			assert(not g.conversation.speaking(true) and not g.conversation.speaking(false))
		print("M02 SIDE VIEW PASS · horizontal head separation ",gap)

func action(choice := 0):
	await walk()
	print(s.state.step," ",s.current()[1]," ",g.nearest().get("kind")," ",g.zone)
	key(KEY_E)
	if g.dialog_open:
		if s.current()[2] in ["child0","child1"]:
			var speaker=g.conversation.speaker
			assert(speaker and speaker.position.is_equal_approx(s.target()))
			var gap:float=(speaker.global_position-w.player.global_position).slide(Vector3.UP).length()
			assert(gap>=(.98 if speaker.chair else .86))
			print("CLUE APPROACH ",s.current()[2]," ",gap)
		await read_dialog()
		g.dialog_box.get_child(2+choice).pressed.emit()
		if g.dialog_open: key(KEY_ESCAPE)
	if g.football.active and g.football.drill!="": await preload("res://tests/drill_input.gd").play(w,self)
	while g.activity.active:
		await physics_frame
		if g.activity.grill.running:
			var grill=g.activity.grill
			for lane in 3:
				if grill.phase[lane]==grill.WAITING or grill.ready(lane):
					key(grill.KEYS[lane])
			continue
		var r=g.activity.rehearsal
		if r.running:
			if r.in_window() and not r.answered:key(KEY_A if r.sequence[r.beat]==0 else KEY_D)
		elif g.activity.phase >= 0.6: key(KEY_E)
	if g.dialog_open and s.current()[0]=="M12":
		key(KEY_ESCAPE)
	if s.film.scene_id in ["C08","C09","C10"]:
		assert(g.Saves.restore().summer.step=={"C08":33,"C09":36,"C10":37}[s.film.scene_id])
		while s.film.scene_id!="":await process_frame
		assert(w.camera.current and w.is_physics_processing())

func first_contact():
	await start()
	assert(s.film.scene_id=="C00")
	while s.film.scene_id!="": await process_frame
	assert(w.camera.current and w.is_physics_processing())
	await walk(Vector2(-12,-10))
	await action()
	await action()
	assert(s.state.seen.size()==1)

func assemble_club():
	await walk(Vector2(-12,-10))
	await action()
	await action()
	await walk(Vector2(-12,-10))
	await walk()
	key(KEY_F)
	assert(s.state.step==4)
	await walk(Vector2(-12,-10))
	await walk(Vector2(-10,-69))
	await action()
	assert(g.zone=="room4")
	await walk(Vector2(-92,1.3))
	await walk(Vector2(-92,-1.5))
	await action()
	assert(g.held>=0 and s.state.step==5)
	await restart()
	assert(g.zone=="room4" and g.items[g.held].id=="kit")
	await walk(Vector2(-92,-1.5))
	await walk(Vector2(-92,1.3))
	await action()
	assert(g.zone=="outside")
	await walk(Vector2(-10,-69))
	await walk(Vector2(-12,-10))
	await walk()
	key(KEY_F)
	assert(s.state.step==6)
	await action()
	for i in 3:
		if i in [1,2]: await walk(Vector2(-12,-10))
		if i==2:
			await walk(Vector2(-21,-7))
			await walk(Vector2(-26,-7))
		await action()
	assert(s.state.team.size()==3)
	await walk(Vector2(-26,-7))
	await walk(Vector2(-22,-7))

func run():
	await first_contact()
	var contact=s.state.seen.front()
	var score=s.state.friends[str(contact)]
	key(KEY_E)
	assert(g.dialog_open and g.dialog_box.get_child(1).text.contains("scho"))
	key(KEY_ESCAPE)
	assert(s.state.seen.size()==1 and s.state.friends[str(contact)]==score)
	key(KEY_ESCAPE)
	w._select(2)
	w._start_play()
	await restart()
	assert(w.selected==2 and s.state.seen.size()==1)
	await assemble_club()
	assert(g.save_progress())
	# Replay the same pre-choice save through both branches, with the real save service.
	var checkpoint: Dictionary = g.Saves.restore()
	assert(checkpoint.summer.step==8)
	for option in [1,0]:
		if option==0:
			assert(g.Saves.write(checkpoint))
			await restart()
		assert(s.state.club==255 and s.state.ledger.size()==1)
		await action(option)
		await action(option)
		assert(s.state.step==10 and s.state.club==260)
		s.event("help","invalid")
		assert(s.state.step==10 and s.state.unity==0)
		# Walk round the solid tree trunk before heading across the meadow.
		await walk(Vector2(-21,-7))
		await walk(Vector2(-24,-4))
		await action(option)
		await restart()
		assert(s.state.strip==["Gold","Blau"][option])
		assert(s.state.badge==["★ Stern","◆ Raute"][option])
		assert(s.state.help==(option==0))
		assert(s.state.unity==[2,0][option])
		assert(s.state.experience.get("2",{}).get("Handwerk",0)==option)
		assert(s.state.choices["M03-help"]==["Zusammen","Alleine"][option])
		for i in 3: await action()
		assert(s.film.scene_id=="C03")
		assert(s.film.camera.global_transform.is_equal_approx(w.detail.corridor.shot("C03",s.film.elapsed/5.5)))
		if option==0:
			s.film.skip_button.pressed.emit()
		else:
			while s.film.scene_id!="": await process_frame
		assert(w.camera.current and w.is_physics_processing())
		assert(s.current()[0]=="M04")
		await action()
		assert(s.current()[2]=="dribble")
		for i in 2:
			await restart()
			assert(s.current()[0]=="M04" and s.built)
			assert(s.state.club==265 and s.state.wallet[2]==135 and s.state.ledger.size()==4)
			assert(not s.book("M03",5,-1))
			assert(s.state.rewarded.has("Rasen · Tag 1"))
			assert(not s._pay_lawn_once())
		# Replay a 0.4.0 ledger with a float-formatted legacy key.
		s.state.rewarded.erase("Rasen · Tag 1")
		s.state.rewarded["Rasen · Tag 1.0"]=true
		g.save_progress()
		await restart()
		assert(not s._pay_lawn_once() and s.state.wallet[2]==135)
		s.time_jump()
		s.time_jump()
		assert(s.state.day==2 and s._pay_lawn_once())
		assert(not s._pay_lawn_once() and s.state.wallet[2]==170)
	w.queue_free()
	await process_frame
	print("CHAPTER ONE PASS · both paths, duplicate rewards blocked")
	quit()
