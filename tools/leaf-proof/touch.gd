extends "res://tests/leaf_walk.gd"

func touch(control:Button):
	await process_frame
	var rect:=control.get_global_rect()
	assert(control.is_visible_in_tree() and not control.disabled and root.get_visible_rect().encloses(rect))
	print("TOUCH AT ",control.text," ",rect.get_center())
	for down in [true,false]:
		var ev:=InputEventScreenTouch.new()
		ev.index=0
		ev.position=root.get_final_transform()*rect.get_center()
		ev.pressed=down
		Input.parse_input_event(ev)
		Input.flush_buffered_events()
		await process_frame
	await wait_for(.28,w.heading)


func garden(person:int):
	var id:=Leaves.Orchard.garden_for(person)
	var actor:=(person+1)%6
	w._open_menu()
	w._select(actor-w.selected)
	w._start_play()
	w.heading=PI
	await wait_for(.5,PI)
	assert(w.selected==actor)
	g.talk(person,true)
	g.leaves.discuss(person,Callable())
	await touch(g.dialog_box.get_child(2))
	patch=service.patches[id]
	# Stage each start near its tool. Movement after this point uses
	# the regular capsule, virtual stick, action button and save slot.
	var point:Vector2=patch.park+Vector2(.48,-.22)
	w.player.position=w._ground_point(point.x,point.y,.99)
	w.player.velocity=Vector3.ZERO
	await wait_for(.9,PI)
	assert(service.near()==id)
	await touch(service.button)
	await wait_for(.62,PI)
	assert(g.blowing() and not service.running)
	var gap:float=w.avatar.grip.contacts[".R"].distance_to(patch.tool.position)
	print("GARDEN GRIP ",actor," ",id," ",gap)
	assert(gap<.025)
	await visit(patch.base+Vector2(-.19,-2.2),PI,.93)
	await touch(w.action_button)
	assert(service.running)
	await wait_for(1.85,PI)
	await touch(w.action_button)
	assert(not service.running)
	assert(Leaves.read(g,id).groups.count([]) in range(1,18))
	await touch(w.action_button)
	for x in [.2,.58,.93]:
		if not g.blowing():break
		await visit(patch.base+Vector2(x,-2.2),PI,.93)
		await wait_for(2.,PI)
		print("AREA ",id," ",Leaves.read(g,id).groups.count([]))
	assert(not g.blowing() and not service.running)
	assert(Leaves.read(g,id).groups.count([])==18)
	assert(g.greetings.score(g.summer,actor,person)==1)
	assert(not Leaves.ready(g,person))
	var state:Dictionary=Saves.restore().summer
	assert(state.day==1 and state.wallet[actor]==100 and state.club==250 and state.step==0)
	assert(state.leaves[id].done==1)
	print("GARDEN PASS ",id)

func run():
	if not FileAccess.file_exists("user://leaf-touch"):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	Input.emulate_mouse_from_touch=true
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	service=g.leaves
	if g.summer.film.scene_id!="":g.summer.film.finish()
	await wait_for(.5,PI)
	for person in 6:await garden(person)
	assert(g.summer.state.leaves.size()==6)
	print("SIX TOUCH PASS")
	await finish_wash()
