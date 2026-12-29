extends "res://tests/market_walk.gd"
## A real save slot, exclusively in an explicitly marked disposable profile.
const Orders=preload("res://scripts/orchard_orders.gd")
var s
var args:=OS.get_cmdline_user_args()
var movie:=OS.get_environment("MARKET_FRAMES")

func _initialize():
	var dir:=OS.get_environment("XDG_DATA_HOME")
	if Saves.benchmark or dir.is_empty() or not OS.get_user_data_dir().begins_with(dir+"/") or not FileAccess.file_exists("user://orchard-test"):
		quit(2)
		return
	if FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json"):
		quit(2)
		return
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func capture():
	var file:=movie.path_join("%04d.jpg"%frames)
	if FileAccess.file_exists(file) or root.get_texture().get_image().save_jpg(file,.94)!=OK:
		push_error("Cannot record market")
		quit(2)
		return
	frames+=1

func saved(qf:int,place:String,amount:int):
	var v:=Saves.restore()
	assert(Saves.valid(v) and v.summer.step==0 and v.summer.club==250)
	assert(v.summer.wallet[0]==qf and v.summer.wallet[1]==100)
	var plot:Dictionary=v.summer.orchard["01a"]
	assert(plot.place==place and plot.count==amount)
	assert(market.baskets["01a"][0].multimesh.visible_instance_count==amount)
	print("STOCK ",place," ",amount," · ",qf," QF · ",v.summer.ledger)

func tree():
	await visit(Vector2(-9.7,-59.5),-3.)
	await visit(Vector2(-8.6,-55.4),-2.2)
	await visit(Vector2(-4.6,-53.74),-2.44,.57)
	await wait_for(1.1,-2.68)

func touch_button():
	var button:Button=practice.button
	assert(button.is_visible_in_tree() and not button.disabled)
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.position=root.get_final_transform()*button.get_global_rect().get_center()
		event.pressed=down
		Input.parse_input_event(event)
		Input.flush_buffered_events()
	assert(practice.handling)

func pick_basket():
	for i in 6:
		print("REACH ",practice.chosen," ",practice.button.text)
		if i==2:touch_button()
		else:act()
		await wait_for(1.13,-2.72+.18*i)
		assert(practice.count==i+1)
		saved(100,"home",i+1)
	act()
	await wait_for(1.4,-1.42)
	assert(practice.phase=="carry")
	saved(100,"hands",6)
	assert(market.states["01a"].count("picked")==6)
	assert(practice.anchor("basket").global_position.distance_to(w.avatar.global_position)<.6)

func transport():
	await visit(Vector2(-8.6,-55.4),.66)
	await visit(Vector2(-9.7,-59.5),.07)
	await visit(Vector2(-9.6,-66),.06)
	await visit(Vector2(-11.5,-68.9),.92)
	await visit(Vector2(-13.1,-71.3),1.26)
	await visit(Vector2(-14.39,-72.46),1.52,.56)
	await wait_for(.6,1.12)
	act()
	await wait_for(1.5,.82)
	assert(practice.phase=="shop" and not practice.can_serve())
	assert(practice.anchor("basket").global_position.is_equal_approx(practice.stand))
	saved(100,"table",6)
	assert(not Orders.sell(w.life,"01a",practice.guest.ticket,0))

func wait_for_customer(n:int):
	for i in 120:
		if practice.can_serve() and practice.button.visible and not practice.button.disabled:break
		await wait_for(.1,1.48)
	print("BUYER ",n," ",practice.guest.stop," ",practice.button.text," ",pos())
	assert(practice.can_serve() and not practice.button.disabled and practice.guest.buyer==n)
	assert(practice.guest.actor.model!=null)
	await wait_for(.6,1.48)

func sell_to(n:int,failed_write:=false):
	await wait_for_customer(n)
	var ticket:String=practice.guest.ticket
	if failed_write:
		act()
		await wait_for(.45,1.48)
		w._open_menu()
		saved(100,"table",6)
		assert(not practice.handling and not s.state.rewarded.has(ticket))
		w._start_play()
		await wait_for_customer(n)
		print("ORDER CANCEL PASS")
		var slot:int=w.session_slot
		w.session_slot=-1
		act()
		await wait_for(1.1,1.48)
		assert(not s.state.rewarded.has(ticket) and s.state.ledger.is_empty() and s.state.wallet[0]==100)
		saved(100,"table",6)
		w.session_slot=slot
		print("MARKET ROLLBACK PASS")
	if n==1:touch_button()
	else:act()
	practice.activate()
	await wait_for(1.1,1.48)
	var remaining:int=[5,3,0][n]
	assert(not Orders.sell(w.life,"01a",ticket,n))
	assert(practice.guest.departing and practice.guest.purchase.get_parent()==practice.guest.actor)
	assert(practice.guest.purchase.multimesh.instance_count==n+1)
	assert(s.state.ledger.size()==n+1 and s.state.rewarded[ticket])
	saved(100+2*(6-remaining),"table",remaining)
	print("ORDER PASS ",ticket," ",frames)

func next_role():
	# Walk the empty basket back, then switch in the real pause menu.
	act()
	await wait_for(1.15,.6)
	saved(112,"hands",0)
	await visit(Vector2(-13.1,-71.3),-2.2)
	await visit(Vector2(-11.5,-68.9),-2.4)
	await visit(Vector2(-9.6,-66),-3.)
	await tree()
	act()
	await wait_for(1.2,-2.1)
	saved(112,"home",0)
	w._open_menu()
	w._select(1)
	w._start_play()
	await wait_for(.6,-2.5)
	assert(w.selected==1 and practice.garden=="02a" and practice.button.disabled)
	assert(not Orders.harvest(w.life,"01a",0))
	await visit(Vector2(-8.6,-55.4),.66)
	await visit(Vector2(-10.5,-54.9),1.5)
	await visit(Vector2(-11.5,-32.6),PI)
	await visit(Vector2(-6.7,-31.54),-2.)
	await wait_for(1.,-2.65)
	act()
	await wait_for(1.1,-2.65)
	var v:=Saves.restore()
	assert(v.selected==1 and v.summer.orchard["02a"].count==1)
	saved(112,"home",0)
	print("SECOND GARDEN PASS")

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	if w.life.summer.film.scene_id!="":w.life.summer.film.finish()
	w.pitch=-.18
	await wait_for(.65,-3.)
	practice=w.life.orchard
	market=w.detail.market
	s=w.life.summer
	assert(not market.cart_at_market and not w.has_node("MarketPractice"))
	if not movie.is_empty():
		assert(DisplayServer.get_name()!="headless" and "--continuous" in args)
		RenderingServer.frame_post_draw.connect(capture)
	if "--harvest" in args or "--continuous" in args:
		assert(not s.state.has("orchard"))
		await tree()
		if "--harvest" in args:
			act()
			await wait_for(.4,0.)
			await visit(Vector2(-8.6,-55.4),.66)
			assert(not s.state.has("orchard") and market.states["01a"].count("ripe")==18)
			await tree()
		await pick_basket()
		if "--harvest" in args:
			w._open_menu()
			w._select(1)
			assert(w.selected==0)
			print("HARVEST PASS")
	if "--market" in args or "--continuous" in args:
		saved(100,"hands",6)
		await transport()
		await sell_to(0,"--market" in args)
		print("MARKET FIRST PASS")
	if "--finish" in args or "--continuous" in args:
		saved(102,"table",5)
		await sell_to(1)
		await sell_to(2)
		await wait_for(2.9,1.48)
		assert(not practice.guest.actor)
		print("MARKET LAST PASS")
	if "--second" in args:
		saved(112,"table",0)
		await next_role()
	if "--restore" in args:
		saved(112,"home",0)
		assert(w.selected==1 and practice.count==1 and market.states["02a"].count("picked")==1)
		var file:=Saves.restore()
		file.summer.rewarded.erase("apple/01a/1/2")
		assert(not Saves.valid(file))
		file=Saves.restore()
		file.summer.orchard["02a"].place="hands"
		assert(not Saves.valid(file))
		file=Saves.restore()
		file.summer.orchard["01a"].picked["18"]=1
		assert(not Saves.valid(file))
		for expected in ["growing","ripe"]:
			s.time_jump()
			s.time_jump()
			await wait_for(.3,PI)
			assert(market.states["02a"].count(expected)==(18 if expected=="ripe" else 1))
		print("ORCHARD RESTORE PASS")
	if not movie.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
	print("ORCHARD END ",frames)
	practice.sound.stop()
	practice.sound.stream=null
	w.ambience.stop()
	w.ambience.stream=null
	w.queue_free()
	# The audio mixer runs on wall time even with --fixed-fps. Allow it to
	# drain the 159 ms contact sample after the last input and scene teardown.
	for frame in 24:
		await process_frame
		OS.delay_msec(10)
	quit()
