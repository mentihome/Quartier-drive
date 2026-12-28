extends "res://tests/chapter_one.gd"

func run():
	await start()
	s.film.finish()
	w.player.position=s.destination("shop")+Vector3.UP*.91
	for i in 3:await physics_frame
	key(KEY_E)
	assert(g.dialog_open)
	g.dialog_box.get_child(3).pressed.emit()
	assert(s.state.wallet[0]==55 and s.wears_shoes() and g.held<0)
	s.buy_shoes(0)
	s.purchase()
	assert(s.state.owned==-1 and s.state.wallet[0]==55)
	await restart()
	assert(s.wears_shoes() and s.state.wallet[0]==55)
	await speed(6.1)
	key(KEY_J)
	g.dialog_box.get_child(4).pressed.emit()
	g.dialog_box.get_child(2).pressed.emit()
	key(KEY_ESCAPE)
	assert(s.owns_shoes() and not s.wears_shoes())
	await speed(5.5)
	w._select(1)
	assert(not s.owns_shoes() and s.state.wallet[1]==100)
	s.purchase()
	assert(s.state.wallet[1]==20 and g.held==s.grill_index)
	s.buy_shoes(1)
	assert(s.state.wallet[1]==20 and not s.owns_shoes())
	g.drop_or_shoot()
	w._select(-1)
	s.change_shoes(0)
	g.close_dialog()
	await restart()
	assert(s.wears_shoes() and s.state.wallet[0]==55 and s.state.owned==1)
	g.football.start(false,0,"",true)
	await speed(5.5)
	g.football.abandon()
	print("EQUIPMENT PASS · shop, two wallets, sprint, switch, reload, match balance")
	w.queue_free()
	await process_frame
	quit()

func speed(expected:float):
	g.sprint=true
	w.heading=0
	w.move_touch=Vector2.UP
	for i in 3:await physics_frame
	assert(is_equal_approx(absf(w.player.velocity.z),expected))
	w.move_touch=Vector2.ZERO
	g.sprint=false
