extends "res://tests/ice_walk.gd"
## Continue the campaign after the third sale, a reload and one new stock purchase.
var s
var path:=Saves.slot_path(0)


func snapshot()->Array:
	return [s.state.wallet.duplicate(),s.state.owned,s.state.choices.duplicate(),s.state.ledger.duplicate(),s.state.rewarded.duplicate(),g.held,g.items[s.grill_index].zone,g.items[s.grill_index].node.visible,s.state.ice.duplicate()]

func refuse(operation:Callable,tag:String):
	var before:=snapshot()
	var bytes:=FileAccess.get_file_as_bytes(path)
	var backup:=FileAccess.get_file_as_bytes(path+".bak")
	assert(DirAccess.make_dir_absolute(path+".tmp")==OK)
	operation.call()
	assert(DirAccess.remove_absolute(path+".tmp")==OK)
	assert(FileAccess.get_file_as_bytes(path)==bytes and FileAccess.get_file_as_bytes(path+".bak")==backup)
	print("BLOCKED ",tag," wallet ",s.state.wallet[0]," shoes ",s.owns_shoes()," owner ",s.state.owned," hand ",g.held," saved ",Saves.restore().summer.wallet[0]," ",g.notice)
	assert(snapshot()==before and g.notice.contains("fehlgeschlagen"))

func buy(index:int):
	press(KEY_E)
	assert(g.dialog_open)
	g.dialog_box.get_child(index+2).pressed.emit()

func visit_shop():
	await wait_for(.6,-2.4)
	await visit(Vector2(-13.0,-77.2),-1.4)
	await visit(Vector2(-10.,-74.),-2.3)
	await visit(Vector2(-9.7,-65.),PI)
	await visit(Vector2(-10.5,-54.9),PI)
	await visit(Vector2(-11.42,-34.22),PI)
	await visit(Vector2(-13.8,-34.22),1.6)
	await wait_for(.45,1.65)
	var loc:Dictionary=g.nearest()
	assert(loc.kind=="destination" and g.destinations[loc.index].id=="shop")

func follow_up():
	assert(w.selected==1 and s.state.owned==1 and g.held==s.grill_index)
	assert(s.state.wallet[0]==61 and s.state.wallet[1]==20 and s.state.club==250)
	assert(s.state.ledger.size()==7 and not s.owns_shoes())
	g.drop_or_shoot()
	w._open_menu()
	w._select(-1)
	w._start_play()
	assert(s.owns_shoes() and s.wears_shoes())
	assert(s.state.ice.seller==0 and s.state.ice.batch==2 and s.state.ice.sold==0)
	assert(s.state.ledger.size()==7 and s.state.step==0)
	print("SHOP RESTART PASS")

func test_purchase():
	assert(w.selected==0 and s.state.step==0 and s.state.day==2)
	assert(s.state.ice.batch==2 and s.state.wallet[0]==106)
	await visit_shop()
	refuse(buy.bind(0),"grill")
	refuse(buy.bind(1),"shoes")
	buy(1)
	assert(s.owns_shoes() and s.wears_shoes() and s.state.wallet[0]==61)
	assert(Saves.restore().summer.wallet[0]==61 and s.state.ledger.size()==6)
	refuse(s.change_shoes.bind(0),"unlace")
	assert(s.wears_shoes())
	s.change_shoes(0)
	g.close_dialog()
	assert(not s.wears_shoes())
	refuse(s.change_shoes.bind(0),"lace")
	assert(not s.wears_shoes())
	s.change_shoes(0)
	g.close_dialog()
	w._open_menu()
	w._select(1)
	w._start_play()
	await wait_for(.34,1.66)
	assert(not s.owns_shoes() and s.state.wallet[1]==100)
	buy(0)
	assert(g.held==s.grill_index and s.state.owned==1 and s.state.wallet[1]==20)
	s.purchase()
	assert(s.state.wallet[1]==20 and s.state.ledger.size()==7)
	assert(g.save_progress())
	print("SHOP RETRY PASS")

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	s=g.summer
	practice=g.orchard
	ice=g.ice
	if stage=="shop":await test_purchase()
	elif stage=="owned":follow_up()
	else:quit(2);return
	for player in [ice.castors,ice.tap,w.ambience]:
		player.stop()
		player.stream=null
	w.queue_free()
	for i in 24:
		await process_frame
		OS.delay_msec(10)
	quit()
