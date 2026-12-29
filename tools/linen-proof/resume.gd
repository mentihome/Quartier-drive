extends "res://tests/linen_round.gd"

## The same load must still be recoverable after the tournament and N03.
func run():
	if not FileAccess.file_exists("user://linen-campaign"):
		quit(2)
		return
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	w._start_play()
	g=w.life
	practice=g.orchard
	service=g.linen
	var s:Dictionary=g.summer.state
	assert(w.selected==1 and s.step==47 and s.day==2 and s.night=="done")
	var pockets:Array=s.wallet.duplicate(true)
	var club:int=s.club
	var rewards:Dictionary=s.rewarded.duplicate(true)
	assert(service.Order.assigned(g) and service.Order.remaining(service.Order.current(g))==2)
	var sympathy:int=g.tips.bond(g,0).get("trust",0)
	await wait_for(.5,1.57)
	await visit(Vector2(-10.4,-75.5),1.57)
	await visit(Vector2(-10.45,-54.9),PI)
	await visit(Vector2(-11.5,-32.6),PI)
	await visit(Vector2(-12.5,-10.6),PI)
	await visit(Vector2(-4.2,-13.04),-1.57)
	await visit(BASKET,-2.1)
	await peg(0)
	await peg(1)
	for i in [2,3]:await peg(i)
	await wait_for(24.3,PI)
	for i in [3,2]:await peg(i)
	assert(service.Order.complete(service.Order.current(g)))
	await visit(BASKET,1.57)
	await use("linen")
	assert(g.held==service.Order.SLOT)
	await visit(Vector2(-4.2,-13.04),1.57)
	await visit(Vector2(-12.5,-10.6),1.57)
	await visit(Vector2(-11.5,-32.6),0.)
	await visit(Vector2(-10.5,-54.9),0.)
	await downstairs()
	await use("linen")
	assert(service.Order.current(g).is_empty() and g.held==-1 and g.tips.bond(g,0).trust==sympathy+1)
	var restored:Dictionary=g.Saves.restore()
	assert(restored.cellar and restored.summer.step==47 and restored.summer.laundry.last[0]==2 and not restored.summer.laundry.has("load"))
	assert(restored.summer.wallet==pockets and restored.summer.club==club and restored.summer.rewarded==rewards)
	print("AFTER FINALE PASS · step ",s.step," wallet ",pockets," club ",club," trust ",sympathy," -> ",g.tips.bond(g,0).trust)
	await finish_wash()
