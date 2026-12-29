extends "res://tests/campaign_walk.gd"
## Replay M01 from the last sale and its backup. No player data or scene edits.
var sold:int
const Saves=preload("res://scripts/save_service.gd")

func _initialize():
	var dir:=OS.get_environment("XDG_DATA_HOME")
	if dir.is_empty() or Saves.benchmark or FileAccess.file_exists("user://atelier/bindings.json") or not OS.get_user_data_dir().begins_with(dir+"/") or not FileAccess.file_exists("user://ice-test") or FileAccess.file_exists("res://world/private_profiles.json"):
		quit(2)
		return
	Engine.physics_ticks_per_second=15
	run.call_deferred()

func first_contact():
	await start()
	sold=2 if placement_path else 3
	assert(s.state.step==0 and s.state.ice.sold==sold and s.state.wallet[0]==97+4*sold and s.state.ledger.size()==1+sold)
	assert(w.detail.market.cart_at_market)
	await walk(Vector2(-13.,-77.4))
	await walk(Vector2(-10.,-73.))
	await walk(Vector2(-10.,-62.))
	await walk(Vector2(-12.,-10.))
	await action()
	await action()
	assert(s.state.seen.size()==1)

func serve_gelato():
	assert(s.objective_id()=="gelato" and g.ice.road.stopped)
	print("MARKET IN M16 ",s.target()," · ",s.state.ice)
	await walk(Vector2(-10.5,-54.9))
	await walk(Vector2(-9.6,-66))
	await walk(Vector2(-10.4,-75.5))
	await walk(Vector2(-13.,-77.4))
	await walk(g.ice.STALL)
	assert(g.ice.close_to_cart() and g.ice.festival())
	var stand=g.nearest()
	assert(stand.kind=="destination" and g.destinations[stand.index].id=="gelato")
	key(KEY_E)
	assert(not g.dialog_open and not g.activity.active)
	var pockets:Array=s.state.wallet.duplicate()
	var tally:int=s.state.club
	var progress:int=s.state.step
	var reputation:int=g.reputation
	var prior:Dictionary=s.state.ice.duplicate()
	var player_id:=str(w.selected)
	var skills:=int(g.skills.get("gelato",0))
	var practice:=int(s.state.experience.get(player_id,{}).get("gelato",0))
	for attempt in 3:
		for i in 180:
			if g.ice.trays.visible:break
			await physics_frame
		assert(g.ice.trays.visible and g.ice.guest.ticket=="M16/gelato" and g.hint.text.contains("Einladung"))
		var gaze:Vector3=(g.ice.guest.actor.global_position-w.avatar.global_position).slide(Vector3.UP).normalized()
		assert(gaze.dot(-w.avatar.global_basis.z)>.98)
		g.ice.trays.get_child(0).pressed.emit()
		assert(not g.ice.busy())
		var slot:int=w.session_slot
		if attempt==1:w.session_slot=-1
		g.ice.trays.get_child(1).pressed.emit()
		assert(g.ice.busy())
		if attempt==0:
			for i in 8:await physics_frame
			w._open_menu()
			w._start_play()
			print("M16 CANCELLED")
		else:
			for i in 27:await physics_frame
		w.session_slot=slot
		assert(s.state.ice==prior and s.state.wallet==pockets)
		if attempt<2:
			assert(s.state.club==tally and s.state.step==progress and not s.state.rewarded.has("M16") and g.reputation==reputation)
			assert(g.Saves.restore().summer.step==progress)
			assert(int(g.skills.get("gelato",0))==skills and int(s.state.experience.get(player_id,{}).get("gelato",0))==practice)
			print("FEST UNPAID ",attempt)
	assert(g.reputation==reputation+13 and s.state.club==tally+5 and s.state.rewarded.has("M16"))
	assert(not s.festival_portion())
	assert(s.current()[0]=="M17")
	await restart()
	assert(s.current()[0]=="M17" and g.reputation==reputation+13)
	assert(s.state.ice==prior and s.state.wallet==pockets and s.state.club==tally+5)
	assert(g.skills.gelato==skills+1 and s.state.experience[player_id].gelato==practice+1)
	print("M16 FESTIVAL CONE PASS")
	await walk(Vector2(-13.,-77.4))
	await walk(Vector2(-10.4,-75.5))
	await walk(Vector2(-9.6,-66))
	await walk(Vector2(-10.5,-54.9))

func night_watch():
	await super()
	assert(s.state.ice.sold==sold and s.state.ice.batch==1)
	assert(s.state.ledger.filter(func(row):return row.begins_with("Glace")).size()==1+sold)
	print("MARKET STORY PASS ",placement_path)
