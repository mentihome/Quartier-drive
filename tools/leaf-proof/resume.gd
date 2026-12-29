extends "res://tests/leaf_walk.gd"

func run():
	if not FileAccess.file_exists("user://leaf-campaign"):
		quit(2)
		return
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	service=g.leaves
	patch=service.patches[PLOT]
	var state:Dictionary=g.summer.state
	assert(w.selected==0 and state.step==47 and state.day==2 and state.night=="done")
	var balances:Array=state.wallet.duplicate()
	var club:int=state.club
	var rewards:Dictionary=state.rewarded.duplicate(true)
	var before:int=g.greetings.score(g.summer,0,1)
	assert(Leaves.active(g,PLOT))
	await wait_for(.5,1.57)
	await visit(Vector2(-10.4,-75.5),1.57)
	await visit(Vector2(-10.45,-54.9),PI)
	await visit(Vector2(-11.5,-32.6),PI)
	await visit(patch.park+Vector2(.48,-.22),PI)
	await second_pass()
	var v:Dictionary=Saves.restore().summer
	assert(v.wallet==balances and v.club==club and v.rewarded==rewards)
	assert(g.greetings.score(g.summer,0,1)==before+1)
	await finish_wash()

func verify():
	var v:Dictionary=Saves.restore().summer
	assert(v.step==47 and v.night=="done" and v.leaves[PLOT].done==2)
	assert(g.greetings.score(g.summer,0,1)==2)
	assert(not Leaves.ready(g,1) and not Leaves.store(g,PLOT,info()))
	print("LEAF RETURN PASS ",v.step," ",v.day," ",v.wallet," ",v.club)
