extends "res://tests/linen_round.gd"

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

func choose(text:String):
	assert(g.dialog_open)
	for b in g.dialog_box.get_children():
		if b is Button and b.text==text:
			await touch(b)
			return
	assert(false,"Missing "+text)

# Stage only the outdoor starting positions. Direct OS touch events must
# reach the same buttons with letterboxing, wide and standard viewports.
func run():
	if not FileAccess.file_exists("user://linen-campaign"):
		quit(2)
		return
	RenderingServer.render_loop_enabled=false
	Input.emulate_mouse_from_touch=true
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._select(4)
	w._start_play()
	g=w.life
	practice=g.orchard
	service=g.linen
	if g.summer.film.scene_id!="":g.summer.film.finish()
	for home in [2,3]:
		var at:Vector3=g.doors[home].pos
		w.player.position=w._ground_point(at.x-.84,at.z,.99)
		w.player.velocity=Vector3.ZERO
		await wait_for(.61,-1.57)
		print("DOOR ",g.nearest().get("name"))
		await touch(w.action_button)
		assert(g.zone=="room"+str(home) and not g.cellar)
		await visit(STAIRS,-1.57)
		await wait_for(.51,-1.57)
		await touch(w.action_button)
		assert(g.cellar and g.room_index==home)
		await visit(SHELF,0.)
		await wait_for(.51,0.)
		await touch(w.action_button)
		await choose("Korb mitnehmen")
		await wait_for(.95,.1)
		assert(g.held==service.Order.SLOT and service.Order.current(g).home==home)
		await touch(w.action_button)
		await choose("Korb hierlassen")
		assert(g.held==-1 and service.Order.current(g).is_empty() and service.Order.ready(g,home))
		assert(g.tips.bond(g,home).is_empty() and g.summer.state.wallet[4]==100)
		for i in 2:
			await visit(EXIT,PI)
			await wait_for(.45,PI)
			await touch(w.action_button)
		assert(g.zone=="outside" and not g.cellar)
		print("TOUCH HOUSE PASS ",home)
	print("MOBILE BUTTONS PASS ",root.size)
	await finish_wash()
