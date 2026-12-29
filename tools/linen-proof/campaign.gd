extends "res://tests/campaign_walk.gd"
## Keep the ordinary campaign driver. Only the point of entry changes.
var half:=OS.get_environment("LOAD_POINT")=="hang"
var before:Dictionary

func _initialize():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or not FileAccess.file_exists("user://linen-campaign") or FileAccess.file_exists("res://world/private_profiles.json"):
		quit(2)
		return
	Engine.physics_ticks_per_second=15
	run.call_deferred()

func first_contact():
	await start()
	assert(g.held==-1 and w.selected==1 and s.state.step==0)
	before=s.state.laundry.duplicate(true)
	while s.film.scene_id!="":await process_frame
	if half:
		assert(not g.cellar and g.linen.Order.remaining(g.linen.Order.current(g))==2)
		await walk(Vector2(-4.2,-13.04))
		await walk(Vector2(-12.5,-10.6))
	else:
		assert(g.cellar and g.tips.bond(g,0).trust==1)
		for level in 2:
			await walk(Vector2(-90.,3.78))
			key(KEY_E)
			await menu_ready()
		assert(g.zone=="outside")
		await walk(Vector2(-10.5,-54.9))
	w._open_menu()
	w._select(-1)
	w._start_play()
	assert(w.selected==0 and s.state.day==1)
	await walk(Vector2(-12,-10))
	await action()
	await action()
	assert(s.state.seen.size()==1)
	print("CONTINUE LAUNDRY ",before," half=",half)

func night_watch():
	await super.night_watch()
	assert(s.state.laundry==before)
	if half:
		assert(not g.linen.Order.assigned(g))
		w._open_menu()
		w._select(1)
		w._start_play()
		assert(g.linen.Order.assigned(g) and g.linen.Order.remaining(g.linen.Order.current(g))==2)
	else:
		assert(not g.linen.Order.ready(g,0))
	assert(g.Saves.restore().summer.laundry==before)
	print("LINEN CAMPAIGN PASS half=",half," step=",s.state.step," day=",s.state.day)
