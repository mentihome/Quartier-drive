extends "res://tests/orchard_sales.gd"
## Uses the normal slot and the same touch movement as the market test.
var care
var g
var samples:=0
var max_gap:=0.
var started:=false

func check_hands():
	if not care.pushing or care.elapsed<.5:return
	var grip=w.avatar.grip
	if grip.weight<1.:return
	for side in [".L",".R"]:
		var end:Vector3=care.machine.to_global(Vector3(-.245 if side==".L" else .245,.99,.92))
		var palm:Vector3=grip.contacts[side]
		max_gap=maxf(max_gap,palm.distance_to(end))
		samples+=1

func _initialize():
	var dir:=OS.get_environment("XDG_DATA_HOME")
	if FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json") or dir.is_empty() or not OS.get_user_data_dir().begins_with(dir+"/") or Saves.benchmark or not FileAccess.file_exists("user://care-test"):
		quit(2)
		return
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func key(code:Key):
	keyboard(code,true)
	keyboard(code,false)

func visit_owner():
	await visit(Vector2(-10.5,-54.9),PI)
	await visit(Vector2(-11.5,-32.6),PI)
	await visit(Vector2(-12.5,-10.6),PI)
	await visit(Vector2(-18,-10),PI/2)
	await visit(Vector2(-21.,-7.),PI/2)
	for frame in 90:
		if g.greetings.candidate==0:break
		var npc:Vector3=w.npcs[0].node.position
		var point:=Vector2(npc.x,npc.z)
		var approach:Vector2=point.move_toward(pos(),1.22)
		await visit(approach,1.63,.7)
		await wait_for(.12,1.63)
	print("NEIGHBOUR ",g.greetings.candidate," ",pos()," ",w.npcs[0].node.position)
	assert(g.greetings.candidate==0)
	key(KEY_G)
	assert(g.greetings.score(s,1,0)==1)
	key(KEY_E)
	assert(g.conversation.speaker==w.npcs[0].node)
	key(KEY_2)
	print("RESPONSE ",g.dialog_box.get_child(1).text)
	assert(g.dialog_box.get_child(2).text.contains("Garten"))
	var slot:int=w.session_slot
	w.session_slot=-1
	key(KEY_1)
	assert(g.dialog_open and not s.state.has("care") and not Saves.restore().summer.has("care"))
	w.session_slot=slot
	key(KEY_1)
	await wait_for(.25,1.63)
	assert(care.Job.active(g) and not g.dialog_open)
	assert(Saves.restore().summer.care.cuts=="0".repeat(112))
	print("LAWN REQUEST PASS")
	await visit(Vector2(-21,-7),-.55)
	await visit(Vector2(-18,-10),-.92)
	await visit(Vector2(-12.5,-10.6),-1.52)
	await visit(Vector2(-11.5,-32.6),.04)
	await sell_own_fruit()
	await visit(Vector2(-8.6,-55.4),-1.44)
	await visit(Vector2(-5.93,-54.47),-2.,.75)
	await visit(Vector2(-5.95,-50.18),2.97,.67)
	await visit(care.approach(),3.46,.65)
	await wait_for(.53,PI)

func saved(qf:int,place:String,amount:int):
	var v:=Saves.restore()
	assert(Saves.valid(v) and v.summer.step==0 and v.summer.club==250)
	assert(v.summer.wallet[0]==100 and v.summer.wallet[1]==qf)
	var plot:Dictionary=v.summer.orchard["02a"]
	assert(plot.place==place and plot.count==amount)
	assert(market.baskets["02a"][0].multimesh.visible_instance_count==amount)

func sell_own_fruit():
	await visit(Vector2(-6.7,-31.54),-2.)
	await wait_for(.8,-2.65)
	for i in 6:
		confirm_layout()
		act()
		await wait_for(1.12,-2.65)
		saved(100,"home",i+1)
	act()
	await wait_for(1.4,-1.42)
	saved(100,"hands",6)
	await visit(Vector2(-11.5,-32.6),1.3)
	await visit(Vector2(-10.5,-54.9),.05)
	await transport()
	for i in 3:
		await sell_to(i)
	print("FROM GREETING TO MARKET PASS")
	await visit(Vector2(-13.1,-71.3),-2.2)
	await visit(Vector2(-11.5,-68.9),-2.4)
	await visit(Vector2(-9.6,-66),-3.)
	await visit(Vector2(-9.7,-59.5),-3.)

func steer_mower(vector:Vector2):
	var drag:=InputEventScreenDrag.new()
	drag.index=4
	drag.position=finger+vector.rotated(w.heading)*84
	root.push_input(drag,true)

func push_to(end_z:float):
	var sign_z:=signf(end_z-care.axle.y)
	touch_down(true)
	for step in 240:
		var remaining:float=sign_z*(end_z-care.axle.y)
		if remaining<.03 or not care.pushing:break
		if care.elapsed>.35:confirm_layout()
		if "--film" in args:
			var look:=PI+clampf((care.axle.x+7.)*1.4,-1.15,.88)
			w.heading=lerp_angle(w.heading,look,.045)
		steer_mower(Vector2(0,sign_z)*minf(.88,remaining*4))
		await physics_frame
	touch_down(false)
	await wait_for(.12,PI)
	print("ROW ",care.axle," ",s.state.care.cuts.count("1")," ",pos())
	assert(absf(care.axle.y-end_z)<.16 or not care.pushing)

func confirm_layout():
	var screen:=root.get_visible_rect()
	for button in [care.action,practice.button]:
		if not button.is_visible_in_tree():continue
		var box:Rect2=button.get_global_rect()
		assert(screen.encloses(box) and box.size.y>=58.)
		assert(box.end.y<=screen.end.y-g.hud.inset.w)
		assert(box.position.y>=g.hint.get_global_rect().end.y+8.)
		assert(not box.intersects(g.journal_button.get_global_rect()))
		if button==care.action and care.pushing:
			assert(not w.action_button.visible and not g.sprint_button.visible)
			assert(g.hint.text!="")

func touch_mower():
	confirm_layout()
	assert(root.get_visible_rect().encloses(care.action.get_global_rect()))
	for pressed in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.position=root.get_final_transform()*care.action.get_global_rect().get_center()
		event.pressed=pressed
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	assert(care.pushing)

func row(x:float):
	var aim:=Vector2(x,-50.05)
	if care.pushing:key(KEY_R)
	await visit(aim,PI,.5)
	touch_down(true)
	for i in 50:
		if pos().distance_to(aim)<.018:break
		steer_mower((aim-pos()).limit_length(.12)*3.5)
		await physics_frame
	touch_down(false)
	await wait_for(.21,PI)
	print("GRAB ",care.approach()," ",pos()," ",care.action.visible)
	if not started:
		touch_mower()
		started=true
	else:key(KEY_R)
	assert(care.pushing and not practice.available())
	if x> -6.3 and "--resume" in args:
		# Force the final save to fail. Neither the last two cells nor
		# the social benefit may be written until we retry that strip.
		await push_to(-45.95)
		var before:String=s.state.care.cuts
		assert(before.count("1")==110)
		var slot:int=w.session_slot
		w.session_slot=-1
		await push_to(-45.64)
		w.session_slot=slot
		assert(not care.pushing and s.state.care.cuts==before)
		assert(Saves.restore().summer.care.cuts==before and g.greetings.score(s,1,0)==1)
		touch_mower()
		await push_to(-46.35)
		assert(s.state.care.cuts==before)
		print("LAST STRIP ROLLBACK PASS")
	await push_to(-45.64)
	if not care.pushing:return
	var covered:int=s.state.care.cuts.count("1")
	await push_to(-48.73)
	assert(covered==s.state.care.cuts.count("1"))

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	g=w.life
	s=g.summer
	care=g.care
	practice=g.orchard
	market=w.detail.market
	if "--offer" in args or "--prepare" in args:w._select(1)
	w._start_play()
	if s.film.scene_id!="":s.film.finish()
	w.pitch=-.28
	await wait_for(.65,PI)
	assert(w.selected==1)
	# Compare transforms from the same pose. process_frame still has
	# the previous render's hand and the next physics step's handle.
	w.avatar.grip.modification_processed.connect(check_hands)
	if "--offer" in args or "--prepare" in args:
		await visit_owner()
		assert(g.save_progress())
	if "--offer" in args:
		await row(-7.43)
		assert(g.greetings.score(s,1,0)==1)
		assert(s.state.care.cuts.count("1")==28)
		w._open_menu()
		assert(Saves.restore().summer.care.cuts==s.state.care.cuts)
		assert(not care.pushing)
		w._select(-1)
		w._start_play()
		await wait_for(.25,PI)
		assert(w.selected==0 and not care.Job.active(g) and not care.action.visible)
		w._open_menu()
		w._select(1)
		w._start_play()
		await wait_for(.3,PI)
		assert(care.Job.active(g) and care.inventory().contains("25 %"))
		print("CARE PARTIAL PASS")
	if "--resume" in args or "--film" in args:
		assert(care.Job.active(g) and not care.pushing)
		assert(s.state.care.cuts.count("1")==(28 if "--resume" in args else 0))
		if "--film" in args:
			assert(w.music.stream==null)
			await wait_for(1.4,PI)
		for x in [-7.43,-7.01,-6.59,-6.17]:
			await row(x)
			if s.state.care.finished:break
		print("CUTS ",s.state.care.cuts)
		assert(s.state.care.finished==1 and g.greetings.score(s,1,0)==2)
		assert(not care.Job.ready(g))
		print("CARE FINISH PASS")
		if "--film" in args:await wait_for(2.15,PI-.65)
	if "--check" in args:
		assert(s.state.care.finished==1 and g.greetings.score(s,1,0)==2 and not care.Job.ready(g))
		assert(not care.Job.store(g,s.state.care.duplicate()))
		assert(g.greetings.score(s,1,0)==2)
		var v:=Saves.restore()
		v.summer.care.cuts="1"
		assert(not Saves.valid(v))
		for broken in [{"role":0},{"role":6},{"role":1.5},{"id":"cut/02b"},{"accepted":2},{"finished":0},{"cuts":"0".repeat(112)}]:
			v=Saves.restore()
			v.summer.care.merge(broken,true)
			assert(not Saves.valid(v))
		s.time_jump()
		s.time_jump()
		assert(not care.Job.ready(g))
		s.time_jump()
		s.time_jump()
		assert(care.Job.ready(g))
		print("CARE REGROWTH PASS")
	assert(s.state.step==0 and s.state.club==250 and s.state.ledger.size()==3)
	saved(112,"table",0)
	if "--check" not in args and "--prepare" not in args:
		print("PALM CONTACTS ",samples," max ",max_gap)
		assert(samples>100 and max_gap<.01)
	print("CARE END ",s.state.care.cuts.count("1")," · ",g.greetings.score(s,1,0)," trust · 112 QF · unchanged from sales")
	practice.sound.stop()
	practice.sound.stream=null
	if care.machine:
		care.sound.stop()
		care.sound.stream=null
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	for frame in 24:
		await process_frame
		OS.delay_msec(10)
	quit()
