extends "res://tests/campaign_walk.gd"

# Exercise restore from the bus, switching players and abandoning a live match.
func run():
	await start()
	s.film.finish()
	s.state.step=43
	s.state.team=[3,5,4]
	s.refresh()
	w.player.position=w._ground_point(-10,-62,.9)
	for i in 4:await physics_frame
	var origin:Vector3=w.player.position
	var balance:int=s.state.club
	var played:int=g.matches
	var before:Transform3D=w.npcs[6].node.transform
	var status:String=w.status.text
	var first:Dictionary=s.Cup.fixture(s)
	w._do_action()
	g.dialog_box.get_child(2).pressed.emit()
	var f=g.football
	assert(f.squad.roles==[3,5] and f.squad.supporters.size()==9)
	assert(w.npcs[6].node.position.distance_to(f.CENTER)<11 and not w.npcs[6].label.visible)
	assert("Trubschachen" in w.status.text)
	# Changing control during the approach must never kick remotely.
	w.move_touch=Vector2.UP
	for i in 12:await physics_frame
	w.move_touch=Vector2.ZERO
	key(KEY_Q)
	assert(f.squad.approach_left>0.)
	key(KEY_TAB)
	assert(w.selected in [3,5] and f.squad.approach_left==0. and f.squad.receiver==-1)
	for i in 3:await physics_frame
	assert(f.ball_velocity.is_zero_approx())
	f.abandon()
	w._do_action()
	g.dialog_box.get_child(2).pressed.emit()
	w.move_touch=Vector2.UP
	for i in 12:await physics_frame
	w.move_touch=Vector2.ZERO
	key(KEY_Q)
	for i in 16:await physics_frame
	assert(w.selected in [3,5] and f.active)
	assert(g.save_progress())
	f.abandon()
	assert(w.npcs[6].node.transform.is_equal_approx(before) and w.status.text==status)
	assert(w.selected==0 and w.camera.current and origin.distance_to(w.player.position)<.3)
	await restart()
	assert(w.selected==0 and origin.distance_to(w.player.position)<.3 and not g.football.active)
	assert(s.Cup.fixture(s)==first and s.state.club==balance and g.matches==played)
	assert(not s.state.choices.has(first.id+"-score"))
	for score in [Vector2i(2,2),Vector2i(-1,2),Vector2i(4,1),Vector2i(0,3)]:
		s.event("cup",true,first,score)
	assert(not s.state.has("rounds"))
	# Resume an old three-round save which has no per-rival scores.
	s.state.step=44
	s.state.rounds=3
	s.state.wins=2
	s.refresh()
	var final:Dictionary=s.Cup.fixture(s)
	g.match_finished(true,true,false,first)
	g.match_finished(true,true)
	assert(g.matches==played and s.state.club==balance)
	w._do_action()
	g.dialog_box.get_child(2).pressed.emit()
	await lose_to_cpu()
	var after:int=s.state.club
	assert(after==balance+25+5 and not s.state.champion and g.trophies==0)
	assert(s.state.choices["M25-score"]=="0 : 3")
	g.match_finished(false,true,false,final)
	assert(g.matches==played+1 and s.state.club==after)
	await restart()
	assert(s.state.club==after and s.state.choices["cup-prize"]==25 and s.current()[0]=="M26")
	print("CUP RECOVERY PASS · pass, restore, invalid scores, final loss, duplicate result")
	w.queue_free()
	await process_frame
	quit()
