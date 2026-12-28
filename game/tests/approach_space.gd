extends "res://tests/chapter_one.gd"

# Stage just the start of each approach. Keep steering into the
# speaker, open the real clue dialogue and back away after cancelling.
func run():
	await start()
	s.film.finish()
	w.ambience.stop()
	for phase in [0.,1.1,PI,4.7]:
		for step in [23,24]:
			var i:=7 if step==23 else 6
			s.state.step=step
			s.state.minutes=760
			s.refresh()
			w.npcs[i].phase=phase
			await physics_frame
			await physics_frame
			var actor=w.npcs[i].node
			var point:Vector3=actor.position
			w.player.position=w._ground_point(point.x,point.z-1.86,.9)
			w.player.velocity=Vector3.ZERO
			w.heading=PI
			var nearest:=100.
			var inward:=0.
			for j in 8:
				var before:Vector3=(actor.position-w.player.position).slide(Vector3.UP)
				var movement:=Vector2(before.x,before.z).normalized().rotated(w.heading)
				w.move_touch=movement
				await physics_frame
				var after:Vector3=(actor.position-w.player.position).slide(Vector3.UP)
				nearest=minf(nearest,after.length())
				if j==7:inward=w.player.velocity.slide(Vector3.UP).dot(before.normalized())
			w.move_touch=Vector2.ZERO
			print("DISTANCE ",i," phase ",phase," nearest ",nearest," speed ",inward)
			var selected:Dictionary=g.nearest()
			assert(selected.get("kind")=="npc" and selected.index==i)
			assert(nearest>(1.1 if actor.chair else .95) and nearest<1.34)
			key(KEY_E)
			assert(g.conversation.speaker==actor)
			key(KEY_ESCAPE)
			var axis:Vector3=(w.player.position-actor.position).slide(Vector3.UP).normalized()
			var initial:Vector3=w.player.position
			var across:=Vector3(-axis.z,0,axis.x)
			# Stay on the open side of the footpath beside the chair.
			if actor.chair:across=-across
			w.move_touch=Vector2(across.x,across.z).rotated(w.heading)
			await physics_frame
			await physics_frame
			assert((w.player.position-initial).dot(across)>.16)
			initial=w.player.position
			for j in 5:
				w.move_touch=Vector2(axis.x,axis.z).rotated(w.heading)
				await physics_frame
			w.move_touch=Vector2.ZERO
			assert((w.player.position-initial).dot(axis)>.35)
	print("PERSONAL SPACE PASS")
	w.queue_free()
	await process_frame
	quit()
