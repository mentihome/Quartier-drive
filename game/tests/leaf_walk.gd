extends "res://tests/wash_walk.gd"
## Walk from M01 to the neighbour. Resume from an interrupted pass in
## another process and use the same ordinary slot for the reward check.
const Leaves=preload("res://scripts/leaf_orders.gd")
const PLOT:="02a"
var service
var patch
var part:=OS.get_environment("LEAF_STAGE")

func info()->Dictionary:
	return Leaves.read(g,PLOT)

func saved_groups()->String:
	# Compare decoded V2 data. JSON represents stored integers as floats.
	return JSON.stringify(Saves.restore().summer.leaves[PLOT].groups)

func check_wallet():
	var save:=Saves.restore()
	assert(Saves.valid(save) and save.summer.step==0)
	assert(save.summer.wallet[0]==100 and save.summer.club==250)
	assert(save.summer.leaves[PLOT]==JSON.parse_string(JSON.stringify(info())))

func check_data():
	var v:=Saves.restore()
	assert(Saves.valid(v))
	var old:=v.duplicate(true)
	old.summer.erase("leaves")
	assert(Saves.valid(old))
	for field in ["owner","day","groups","count","bound","fraction","done","private"]:
		var bad:=v.duplicate(true)
		var row:Dictionary=bad.summer.leaves[PLOT]
		match field:
			"owner":row.role=1
			"day":row.day=2
			"groups":row.groups[0]=[9]
			"count":row.groups.pop_back()
			"bound":row.groups[0]=[700,-40]
			"fraction":row.groups[0]=[10,-.1]
			"done":row.done=1
			"private":bad.summer.leaves["03b"]=row
		assert(not Saves.valid(bad),field)
	var still:Array=info().groups.duplicate()
	for tip in [Vector2(.0,.3),Vector2(.0,-3.1),Vector2(1.8,-1.2)]:
		assert(Leaves.gust(still,tip,Vector2.DOWN,.03)==0)
	assert(still==info().groups)

func sign_up():
	await visit(Vector2(-10.5,-54.9),PI)
	await visit(Vector2(-11.5,-32.6),PI)
	await visit(Vector2(-11.5,-26.),PI)
	for frame in 8:
		if g.greetings.candidate==1:break
		var npc:Vector3=w.npcs[1].node.position
		var point:=Vector2(npc.x,npc.z)
		await visit(point.move_toward(pos(),1.1),1.63,.7)
		await wait_for(.13,1.63)
	assert(g.greetings.candidate==1)
	press(KEY_G)
	press(KEY_E)
	press(KEY_2)
	assert(g.dialog_box.get_child(2).text.contains("Laub"))
	assert(not Leaves.ready(g,0))
	var slot:int=w.session_slot
	w.session_slot=-1
	press(KEY_1)
	assert(g.dialog_open and not g.summer.state.has("leaves"))
	w.session_slot=slot
	press(KEY_1)
	await wait_for(.5,PI)
	patch=service.patches[PLOT]
	check_data()
	assert(g.greetings.score(g.summer,0,1)==1)
	await visit(Vector2(-11.5,-32.6),.2)
	await visit(patch.park+Vector2(.48,-.22),PI)
	await wait_for(1.65,PI)
	await show("tool")

func take():
	assert(service.near()==PLOT and service.button.visible)
	if part=="start":press(KEY_R)
	else:tap(service.button)
	await wait_for(.86,PI)
	assert(g.blowing() and not g.sprint_button.visible)
	# Walks in 01a, 04a and both back gardens leave the normal action radius.
	g.hud.field(0.,{})
	assert(w.action_button.is_visible_in_tree())
	var gap:float=w.avatar.grip.contacts[".R"].distance_to(patch.tool.position)
	print("TOOL GAP ",gap)
	assert(gap<.025)
	await show("blower-"+part)

func first_pass():
	await take()
	var before:Array=info().groups.duplicate()
	await visit(patch.base+Vector2(-.19,-2.2),PI,.93)
	await wait_for(.5,PI)
	assert(before==info().groups)
	press(KEY_E)
	await wait_for(.83,PI)
	assert(service.running and patch.sound.playing and patch.air.emitting)
	await show("wind")
	await wait_for(1.4,PI)
	press(KEY_E)
	assert(not service.running and not patch.sound.playing)
	var count:int=info().groups.count([])
	assert(count>0 and count<Leaves.TOTAL and info().groups[17]==before[17])
	check_wallet()
	assert(g.greetings.score(g.summer,0,1)==1)
	print("PARTIAL ",count," ",saved_groups())
	await show("half")
	press(KEY_R)
	assert(not g.blowing())
	w._open_menu()
	w._select(1)
	w._start_play()
	await wait_for(.4,PI)
	assert(not Leaves.active(g,PLOT) and service.near()=="")
	w._open_menu()
	w._select(-1)
	w._start_play()
	await wait_for(.55,PI)
	assert(Leaves.active(g,PLOT))
	check_wallet()

func second_pass():
	assert(info().groups.count([]) in range(1,Leaves.TOTAL))
	print("RESTORED ",info().groups.count([])," ",saved_groups())
	await wait_for(1.7,PI)
	await take()
	tap(w.action_button)
	assert(service.running)
	for x in [.2,.58,.93]:
		if not g.blowing():break
		await visit(patch.base+Vector2(x,-2.2),PI,.93)
		await wait_for(2.,PI)
		print("COLLECTED ",info().groups.count([]))
	assert(not g.blowing() and not patch.sound.playing)
	await show("done")
	await wait_for(.48,PI)
	await verify()

func verify():
	check_wallet()
	assert(g.greetings.score(g.summer,0,1)==2)
	assert(info().groups.count([])==Leaves.TOTAL and info().done==1)
	assert(not Leaves.ready(g,1) and not Leaves.store(g,PLOT,info()))
	assert(service.near()=="" and not service.button.visible)
	check_wallet()

func retry():
	await wait_for(1.55,PI)
	await take()
	var slot:int=w.session_slot
	var before:Array=info().groups.duplicate()
	w.session_slot=-1
	press(KEY_E)
	await visit(patch.base+Vector2(.48,-2.2),PI)
	await wait_for(1.3,PI)
	assert(not service.running and before==info().groups)
	var final:=info().duplicate(true)
	for i in Leaves.TOTAL:final.groups[i]=[]
	final.done=1
	assert(not Leaves.store(g,PLOT,final))
	assert(g.greetings.score(g.summer,0,1)==1 and before==info().groups)
	w.session_slot=slot
	check_wallet()
	press(KEY_R)

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	service=g.leaves
	if g.summer.film.scene_id!="":g.summer.film.finish()
	await wait_for(.5,0.)
	patch=service.patches.get(PLOT)
	match part:
		"start":
			await sign_up()
			await first_pass()
		"retry":await retry()
		"finish":await second_pass()
		"check":
			await verify()
			var state:Dictionary=g.summer.state
			state.day=2
			assert(not Leaves.ready(g,1))
			state.day=3
			assert(Leaves.ready(g,1))
			state.day=1
		_:
			quit(2)
			return
	print("LEAF PASS ",part)
	await finish_wash()
