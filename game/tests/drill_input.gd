extends RefCounted

# Use movement and the action handler. Do not assign goal, ball or player positions.
static func play(w,tree:SceneTree):
	var f=w.life.football
	assert(f.active and f.drill!="")
	var kicked:=false
	for frame in 600:
		if not f.active: break
		var p:Vector2=Vector2(w.player.position.x-f.CENTER.x,w.player.position.z-f.CENTER.z)
		if f.drill=="dribble":
			var target:Vector2=f.GATES[f.gate]
			w.move_touch=(target-p).normalized()
		elif not kicked and p.distance_to(f.ball_pos)<1.25:
			w.move_touch=Vector2.ZERO
			w._do_action()
			kicked=true
		elif not kicked:
			w.move_touch=Vector2.UP
		await tree.physics_frame
	w.move_touch=Vector2.ZERO
	assert(not f.active,"Training did not finish")
