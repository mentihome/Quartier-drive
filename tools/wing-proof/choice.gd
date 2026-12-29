extends "res://tests/match_input.gd"
# Start in the existing M06 fixture. A quick cut across the defender
# selects the far teammate but he still has to beat the interception.
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/"):
		quit(2)
		return
	await fixture()
	var f=game.football
	var original:int=w.selected
	var result:=[]
	for turn in [false,true]:
		if not f.active:f.start(false,0,"",true)
		await wait_ticks(26)
		w.move_touch=Vector2.UP
		await wait_ticks(58)
		w.move_touch=Vector2.RIGHT
		await wait_ticks(14)
		if turn:
			w.move_touch=Vector2.LEFT
			await wait_ticks(2)
		assert(f.squad.nearest()==1)
		keyboard(KEY_Q,true)
		keyboard(KEY_Q,false)
		assert(f.squad.receiver==(0 if turn else 1))
		var target:int=f.squad.roles[f.squad.receiver]
		print("CHOICE ",f.squad.receiver," nearest ",f.squad.nearest()," on turn ",turn)
		w.move_touch=Vector2.ZERO
		for tick in 100:
			await physics_frame
			if f.squad.receiver==-1:break
		var received:bool=w.selected==target
		assert(received!=turn)
		if turn:assert(w.selected==original and f.ai_cooldown>.5 and f.ball_velocity.y>4.)
		print("RECEIVED ",received," owner ",w.selected)
		result.append(received)
		await wait_ticks(32)
		f.abandon()
		await wait_ticks(3)
	assert(result==[true,false] and w.selected==original)
	w.queue_free()
	await wait_ticks(3)
	print("CHOICE REPLAY PASS")
	quit()
