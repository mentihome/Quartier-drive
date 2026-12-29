extends "res://tests/chapter_one.gd"

var placement_path:bool="--placement" in OS.get_cmdline_user_args()

# Follow the live objective from a fresh save. No mission, player position,
# clock, match result or inventory is set by the driver.
func run():
	await first_contact()
	await assemble_club()
	for i in 2: await action(int(placement_path))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-23.5,-2))
	await walk(Vector2(-28,-3))
	await walk(Vector2(-33,-6.6))
	await walk(Vector2(-36,-7))
	await action(int(placement_path))
	if placement_path:assert(s.state.strip=="Blau" and not s.state.help and s.state.badge=="◆ Raute")
	for i in 3: await action()
	assert(s.film.scene_id=="C03")
	while s.film.scene_id!="": await process_frame
	for i in 3: await action()
	assert(s.current()[0]=="M05")
	# Cross the checkpoint course and play the first derby.
	await walk(Vector2(-37,-6))
	await walk(Vector2(-30,-15))
	if placement_path:
		for i in 3: await action()
	else:
		await action(1)
		await ride_slalom()
	assert(s.current()[0]=="M06")
	await action()
	await play_derby()
	await follow_clues()
	await restart()
	assert(s.current()[0]=="M11" and s.state.step==28)
	print("M01-M10 PLAYTHROUGH PASS")
	await festival()
	await night_watch()
	w.queue_free()
	await process_frame
	quit()

func ride_slalom():
	assert(g.course.riding)
	var touch := InputEventScreenTouch.new()
	touch.position = Vector2(150,350)
	touch.pressed = true
	w._unhandled_input(touch)
	var drag := InputEventScreenDrag.new()
	var seen := {}
	for frame in 260:
		if not g.course.riding: break
		seen[g.course.index] = true
		var gap: Vector3 = s.target() - w.player.position
		drag.position = touch.position + Vector2(gap.x,gap.z).normalized().rotated(w.heading) * 90.
		w._unhandled_input(drag)
		await physics_frame
	touch.pressed = false
	w._unhandled_input(touch)
	assert(seen.size() == 4 and not g.course.riding and s.state.rewarded.has("M05-Garage-Cup"))
	print("TOUCH SLALOM PASS ",s.state.best)

func play_derby():
	var f=g.football
	assert(f.squad and f.CENTER==f.HOME)
	assert(s.film.ball.get_child(0).mesh==f.ball.mesh)
	if placement_path:
		await lose_to_cpu()
		assert(s.state.choices.derby_result=="Niederlage" and not s.state.rewarded.has("M06-Sieg"))
	else:
		await score_three()
		assert(s.state.rewarded.has("M06-Sieg"))
	assert(s.film.scene_id=="C04" and not f.active)
	assert(g.Saves.restore().summer.step==21)
	for i in 900:
		if s.film.scene_id=="": break
		await process_frame
	assert(w.camera.current and s.current()[0]=="M07")

func follow_clues():
	# Approach the notice from the path around the solid tree trunk.
	await walk(Vector2(-31.5,-12.2))
	await walk(Vector2(-27.7,-12.2))
	await walk(Vector2(-26.5,-10))
	await walk(Vector2(-26.5,-7))
	await walk(Vector2(-23,-7))
	await action()
	assert(s.film.scene_id=="C05")
	while s.film.scene_id!="": await process_frame
	await walk(Vector2(-12,-10))
	await action(1)
	assert(s.state.step==22)
	await action()
	assert(s.state.step==23)
	# Back from the washing line through the driveway opening, then along
	# the accessible path. The old diagonal crossed the continuous hedge.
	for point in [Vector2(-8,-10),Vector2(-12,-10),Vector2(-18,-10),Vector2(-21,-7),Vector2(-23.5,-1)]:
		await walk(point)
	for step in [24,25]:
		await action()
		assert(s.state.step==step)
	print("Locating shed ",s.target())
	for point in [Vector2(-23.5,-1),Vector2(-21,-7),Vector2(-18,-10),Vector2(-12,-10)]:
		await walk(point)
	await walk(Vector2(-12,-48))
	await action()
	assert(g.zone=="room5" and s.state.step==26)
	await walk(Vector2(-92,1.3))
	await walk(Vector2(-92,-1.5))
	await action()
	assert(s.state.step==27)
	await walk(Vector2(-92,-1.5))
	await walk(Vector2(-92,1.3))
	await action()
	assert(g.zone=="outside")
	await walk(Vector2(-12,-48))
	await walk(Vector2(-12,-10))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-23.5,-1))
	await walk(Vector2(-23.5,5.5))
	await action()
	assert(s.film.scene_id=="C06")
	while s.film.scene_id!="": await process_frame
	assert(s.state.step==28 and w.camera.current)

func score_three():
	var f=g.football
	for goal in 3:
		w.move_touch=Vector2.UP
		for i in 12: await physics_frame
		if f.squad and w.avatar.model and w.avatar.model.get_meta("slot")=="adult0":
			assert(w.avatar.uniform_on and f.squad.players[0].uniform_on and not f.opponent.uniform_on)
		if f.tournament:
			assert(f.squad and f.squad.players.size()==4 and f.CENTER==f.AWAY)
			var passer:int=w.selected
			w.move_touch=Vector2.ZERO
			g.pass_button.pressed.emit()
			for i in 24:
				await physics_frame
				if w.selected!=passer:break
			assert(w.selected!=passer and f.squad.receiver==-1)
			for i in 2:await physics_frame
			assert(not f.squad.trapping)
			print("CUP PASS ",passer," -> ",w.selected," · ",f.fixture.name)
			w.move_touch=Vector2(-.17*signf(f.ball_pos.x),-1.).normalized()
		else:
			w.move_touch=Vector2(.50 if goal%2 else -.50,-.866)
		await physics_frame
		w.move_touch=Vector2.ZERO
		w._do_action()
		for step in ceili(.4*Engine.physics_ticks_per_second):
			if not f.squad or f.squad.pending_shot.is_zero_approx():break
			await physics_frame
		assert(f.ball_velocity.length()>12.)
		for i in 45:
			await physics_frame
			if f.goals==goal+1: break
		assert(f.goals==goal+1)
		print("GOAL ",f.goals," ",f.cpu_goals)

func serve_gelato():
	await walk(Vector2(-12,10))
	# Serve at the counter, whose centre is inside the solid kiosk.
	await walk(Vector2(-1.81,10))
	var stand=g.nearest()
	assert(stand.kind=="destination" and g.destinations[stand.index].id=="gelato")
	key(KEY_E)
	assert(g.dialog_open)
	await read_dialog()
	g.dialog_box.get_child(2).pressed.emit()
	assert(g.activity.active and g.activity.kind=="gelato")
	while g.activity.active:
		await physics_frame
		if g.activity.phase>=.6:key(KEY_E)
	assert(s.current()[0]=="M17")
	await walk(Vector2(-12,10))

func festival():
	await walk(Vector2(-23.5,5.5))
	await walk(Vector2(-23.5,-1))
	await walk(Vector2(-27.8,-3))
	await walk(Vector2(-27.8,-7))
	await walk(Vector2(-27.75,-10))
	await action()
	assert(s.current()[0]=="M12")
	await walk(Vector2(-27.6,-8))
	await walk(Vector2(-27.6,-5))
	var size := "Kleine Bühne" if placement_path else "Grosse Bühne"
	await action(0 if placement_path else 1)
	await restart()
	assert(s.stage_size == size and s.current()[0] == "M13")
	# Walk directly to each live marker. Neither stage may require a detour
	# through the handrail or a wing between decoration, rehearsal and dance.
	for next in ["M14", "M15", "M16"]:
		await action()
		assert(s.current()[0] == next)
	print("STAGE APPROACH ", size, " M13-M16")
	await action()
	await walk(Vector2(-21,-7))
	await walk(Vector2(-18,-10))
	await walk(Vector2(-12,-10))
	await serve_gelato()
	await walk(Vector2(-12,-10))
	await walk(Vector2(-21,-7))
	await action()
	await action(1)
	assert(s.current()[0]=="M19")
	await walk(Vector2(-21,-7))
	await action()
	await walk(Vector2(-20,-10))
	await action()
	await walk(Vector2(-20,-10))
	assert(s.current()[0]=="M20" and not w.detail.dressing.till.visible)
	await action(int(placement_path))
	if not placement_path:
		await walk(Vector2(-20,-10))
		await action()
		assert(s.Case.count(s)==1)
		await restart()
		assert(s.Case.count(s)==1 and s.objective_id()=="stage")
		await walk(Vector2(-20,-10))
		await walk(Vector2(-21,-7))
		await action()
		await walk(Vector2(-21,-7))
		await action()
		assert(s.Case.count(s)==3)
		await action()
	assert(s.state.choices["M20-report"]==("Unterstützung" if placement_path else "Belege"))
	await action(0 if placement_path else 1)
	assert(s.current()[0]=="M21" and w.detail.dressing.till.visible)
	assert(s.state.rewarded.has("Festkasse zurück")!=placement_path)
	assert(s.state.rewarded.has("Benefizfest")!=placement_path)
	print("M20 PASS · ",s.state.choices["M20-report"]," · ",s.state.choices["M20-council"])
	await walk(Vector2(-21,-7))
	await walk(Vector2(-34,-6))
	await walk(Vector2(-37,-10))
	await action()
	assert(s.current()[0]=="M22")
	await action()
	await finish_match()
	await walk(Vector2(-34,-6))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-18,-10))
	await walk(Vector2(-12,-10))
	await walk(Vector2(-10,-62))
	await action()
	assert(s.state.rewarded.has("M22-Sieg"))
	var opening_balance:int=s.state.club
	for round_id in 4:
		await action()
		await finish_match()
		await restart()
		var fixture_id:String=s.Cup.FIXTURES[round_id]
		assert(s.state.choices[fixture_id+"-score"]==("0 : 3" if placement_path and round_id<3 else "3 : 0"))
		if round_id<3: assert(s.state.choices[s.Cup.CONTACTS[round_id]])
		print("TOURNAMENT ",round_id," ",s.state.get("wins",0)," ",s.state.get("champion",false))
	assert(s.current()[0]=="M26" and s.state.champion!=placement_path and g.trophies==int(not placement_path))
	var prize:=50 if placement_path else 120
	assert(s.state.choices["cup-prize"]==prize and s.state.club==opening_balance+prize+10)
	await walk(Vector2(-12,-10))
	await action()
	await walk(Vector2(-21,-7))
	await walk(Vector2(-23.5,-2.8))
	await walk(Vector2(-28,-3))
	await action()
	assert(s.film.scene_id=="C16" and g.Saves.restore().summer.step==47)
	assert(s.cup.visible!=placement_path and is_instance_valid(s.finale.medal)==placement_path)
	while s.film.scene_id!="":await process_frame
	assert(w.camera.current and w.is_physics_processing() and w.is_processing_unhandled_input())
	print("C16 FREE PLAY PASS ",s.state.choices["M27-duet"])
	await restart()
	assert(s.current()[1]=="free" and s.state.rewarded.has("M27"))
	for i in range(1,28):
		var id:="M%02d"%i
		assert(s.state.rewarded.has(id))
		assert(s.state.ledger.filter(func(line):return line.begins_with(id+" ")).size()==1)
	assert(s.state.champion!=placement_path and s.state.wins==(0 if placement_path else 3) and s.state.rounds==3)
	assert(s.state.ledger.filter(func(line):return line.begins_with("Turnierpreis ")).size()==1)
	print("M01-M27 PLAYTHROUGH PASS · 27 single payouts · ", "placement" if placement_path else "champion", " · +",prize," QF")

func finish_match():
	assert(g.football.tournament==(s.current()[1] in ["cup","final"]))
	assert(g.football.active)
	if placement_path and s.current()[1]=="cup":
		await lose_to_cpu()
	else:
		await score_three()
	assert(g.dialog_open)
	key(KEY_ESCAPE)

func night_watch():
	var wallet=s.state.wallet[w.selected]
	key(KEY_J)
	assert(g.dialog_open)
	g.dialog_box.get_child(4).pressed.emit()
	assert(s.dark() and s.state.night=="hint")
	await walk(Vector2(-23.5,-2.8))
	await walk(Vector2(-28,-3))
	await walk(Vector2(-21,-7))
	await walk(Vector2(-18,-10))
	await walk(Vector2(-12,-10))
	await walk(Vector2(-10,-69))
	await action()
	assert(s.state.night=="called")
	await restart()
	assert(s.state.night=="called")
	for i in 75:
		await physics_frame
		if s.state.night=="done":break
	assert(s.state.night=="done" and g.dialog_open)
	key(KEY_ESCAPE)
	await restart()
	assert(s.state.wallet[w.selected]==wallet+45 and s.state.rewarded.has("N03"))
	key(KEY_J)
	g.dialog_box.get_child(4).pressed.emit()
	await restart()
	assert(not s.dark() and s.state.day==2 and s.state.night=="done")
	assert(s.current()[1]=="free" and s.state.wallet[w.selected]==wallet+45)
	print("N03 PASS · actual journal, garage, report, reload during response, morning, +45 QF")

func lose_to_cpu():
	var f=g.football
	w.move_touch=Vector2.ZERO
	for i in 1500:
		await physics_frame
		if not f.active:break
	assert(not f.active and f.cpu_goals==3 and f.goals==0)
	print("CPU 0-3 · ",s.state.step)
