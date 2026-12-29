extends "res://tests/campaign_walk.gd"
## Keep the ordinary campaign driver. Only the point of entry changes.
var half:=OS.get_environment("LEAF_POINT")=="start"
var before:Dictionary

func _initialize():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or not FileAccess.file_exists("user://leaf-campaign") or FileAccess.file_exists("res://world/private_profiles.json"):
		quit(2)
		return
	Engine.physics_ticks_per_second=15
	run.call_deferred()

func first_contact():
	await start()
	assert(g.held==-1 and w.selected==0 and s.state.step==0)
	before=s.state.leaves.duplicate(true)
	while s.film.scene_id!="":await process_frame
	assert(g.leaves.Job.active(g,"02a")==half)
	assert((before["02a"].done==0)==half)
	assert(g.greetings.score(s,0,1)==(1 if half else 2))
	await walk(Vector2(-11.5,-32.6))
	await walk(Vector2(-12,-10))
	await action()
	await action()
	assert(s.state.seen.size()==1)

func night_watch():
	await super.night_watch()
	assert(s.state.leaves==before)
	assert(g.Saves.restore().summer.leaves==before)
	assert(g.leaves.Job.active(g,"02a")==half)
	assert(not g.leaves.Job.ready(g,1))
	print("LEAF CAMPAIGN PASS half=",half," step=",s.state.step," day=",s.state.day)
