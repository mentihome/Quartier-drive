extends SceneTree

const Saves=preload("res://scripts/save_service.gd")
var w
var g
var s
var path:String
var bytes:PackedByteArray

func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home=="" or not OS.get_user_data_dir().begins_with(home+"/") or Saves.occupied(0) or Saves.benchmark:
		quit(2)
		return
	path=Saves.slot_path(Saves.active_slot())
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func wait_ticks(count:int):
	for i in count:await physics_frame

func load_route():
	if w:
		w.queue_free()
		await process_frame
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g=w.life
	s=g.summer
	await wait_ticks(12)
	w.menu.enter.pressed.emit()
	s.film.finish()
	await wait_ticks(4)

func block():
	bytes=FileAccess.get_file_as_bytes(path)
	assert(DirAccess.make_dir_absolute(path+".tmp")==OK)

func unblock():
	assert(DirAccess.remove_absolute(path+".tmp")==OK)
	assert(bytes==FileAccess.get_file_as_bytes(path))
	assert(g.notice=="Speichern fehlgeschlagen!")

func press(caption:String):
	assert(g.dialog_open)
	for button in g.dialog_box.get_children():
		if button is Button and button.text==caption:
			button.pressed.emit()
			return
	assert(false,caption)

func switch_role():
	w._open_menu()
	w._select(1)
	w.menu.enter.pressed.emit()
	await wait_ticks(5)

func run():
	await load_route()
	s.state.step=32
	w.player.position=w._ground_point(-8,-78,.91)
	s.refresh()
	var credit:int=g.reputation
	var caller:int=w.selected
	var club:int=s.state.club
	s.state.wallet[caller]=137
	var wallet:Array=s.state.wallet.duplicate()
	assert(g.save_progress())
	g.journal()
	block()
	press("Nachtwache starten")
	unblock()
	assert(not s.dark() and s.state.night=="off" and not s.patrol.guard)
	g.journal()
	press("Nachtwache starten")
	await wait_ticks(4)
	w._do_action()
	block()
	press(s.registry.report.choice)
	unblock()
	await wait_ticks(115)
	assert(s.state.night=="hint" and not s.officer.visible and s.patrol.guard)
	assert(not g.dialog_open and s.state.wallet==wallet and g.reputation==credit)
	w._do_action()
	press(s.registry.report.choice)
	assert(s.state.night=="called" and s.officer.visible and not s.patrol.guard)
	var entry:=Saves.restore()
	assert(entry.summer.reporter==caller)
	for invalid in [-1,1.5,6,"0",null]:
		entry.summer.reporter=invalid
		assert(not Saves.valid(entry))
	# V2 from before the reporter field. Recover the saved role before
	# opening the selection screen, even if a different adult continues.
	entry.summer.erase("reporter")
	assert(Saves.valid(entry) and Saves.write(entry))
	await load_route()
	assert(s.state.reporter==caller)
	wallet=JSON.parse_string(JSON.stringify(wallet))
	await switch_role()
	assert(w.selected!=caller and Saves.restore().summer.reporter==caller)
	await load_route()
	assert(w.selected!=caller and s.state.reporter==caller)
	block()
	for i in 114:
		await physics_frame
		assert(s.bag.visible and s.bag.carrier==s.officer)
		var hand:Vector3=s.officer.arms[1].to_global(Vector3.DOWN*.367)
		assert(s.bag.handle.global_position.distance_to(hand)<.001)
		assert(s.bag.global_position.y-w._height(s.bag.position.x,s.bag.position.z)>.143)
	assert(g.dialog_open and g.dialog_box.get_child(0).text=="N03 · Übergabe offen")
	assert(s.state.night=="called" and s.state.wallet==wallet and g.reputation==credit)
	assert(not s.state.rewarded.has("N03") and s.state.ledger.is_empty())
	press("Erneut speichern")
	assert(s.state.wallet==wallet and g.reputation==credit)
	press("Schliessen")
	await wait_ticks(155)
	assert(not g.dialog_open and s.state.night=="called" and s.state.wallet==wallet)
	# Deliberately no timer-driven write while the disk is unavailable.
	assert(g.notice_time<=0.)
	assert(DirAccess.remove_absolute(path+".tmp")==OK)
	assert(bytes==FileAccess.get_file_as_bytes(path))
	g.journal()
	press("Übergabe erneut speichern")
	assert(g.dialog_open and s.state.night=="done" and not s.state.has("reporter"))
	await wait_ticks(5)
	assert(g.conversation.detail==s.bag and g.conversation._framed and not g.map_view.visible)
	press("Schliessen")
	await wait_ticks(3)
	assert(not s.bag.visible and not g.conversation.detail)
	s.handover()
	g.journal()
	block()
	press("Bis morgen schlafen")
	unblock()
	assert(s.dark() and s.state.day==1)
	g.journal()
	press("Bis morgen schlafen")
	await load_route()
	wallet[caller]+=45
	assert(s.state.night=="done" and s.state.day==2 and not s.dark())
	assert(g.reputation==credit+5 and s.state.wallet==wallet and s.state.club==club)
	assert(s.state.ledger.size()==1 and s.state.rewarded.N03)
	entry=Saves.restore()
	entry.summer.reporter=caller
	assert(not Saves.valid(entry))
	print("GARAGE REPORT PASS · V2, role ",caller," -> ",w.selected,", retries, 45 QF once ",wallet)
	w.queue_free()
	await wait_ticks(5)
	quit()
