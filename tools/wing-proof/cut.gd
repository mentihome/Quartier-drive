extends "res://tests/match_input.gd"
# Identical steering in both checkouts. Keep time and the ball under
# normal simulation, including the CPU shot after the stop.
func run():
	var profile:=OS.get_environment("XDG_DATA_HOME")
	if profile.is_empty() or not OS.get_user_data_dir().begins_with(profile+"/") or OS.get_environment("SIDE")!="1":
		quit(2)
		return
	assert(Engine.physics_ticks_per_second==60)
	await fixture()
	var f=game.football
	var side:=float(OS.get_environment("SIDE"))
	var dist:=INF
	var aim:=Vector2(side,0.)
	for t in 205:
		if t<58:w.move_touch=Vector2.UP
		elif t<106:w.move_touch=aim
		elif t<147:w.move_touch=Vector2(0.4*side,-1.).normalized()
		elif t<165:w.move_touch=Vector2.ZERO
		else:w.move_touch=Vector2(0.8*side,1.).normalized()
		await physics_frame
		var r:Vector3=w.player.position-f.CENTER
		var p:=Vector2(r.x,r.z)
		var d:Vector2=f.ball_pos-p
		for k in 2:dist=minf(dist,p.distance_to(f.squad.slots[k]))
		if t>=50 and (t%5==0 or t in [57,58,59,105,106,146,147]):
			print(t," p ",p," b ",f.ball_pos," d %.2f lead %.2f cpu %.2f vel "%[d.length(),d.dot(w.move_touch),f.cpu_pos.distance_to(f.ball_pos)],f.ball_velocity)
	print("MIN SUPPORT ",dist)
	f.abandon()
	w.queue_free()
	await process_frame
	print("CUT REPLAY PASS")
	quit()
