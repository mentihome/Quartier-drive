extends "res://tests/chapter_one.gd"

const Saves=preload("res://scripts/save_service.gd")
var line:=false
var before:Dictionary

func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home=="" or not OS.get_user_data_dir().begins_with(home+"/") or Saves.occupied(0) or Saves.benchmark:
		quit(2)
		return
	line="--line" in OS.get_cmdline_user_args()
	Engine.physics_ticks_per_second=30
	run.call_deferred()

func wait_ticks(count:int):
	for i in count:await physics_frame

func press(index:int):
	assert(g.dialog_open)
	g.dialog_box.get_child(2+index).pressed.emit()

func jump():
	key(KEY_J)
	assert(g.dialog_box.get_child(4).text==("Bis morgen schlafen" if s.dark() else "Nachtwache starten"))
	press(2)

func guard_check():
	assert(s.patrol.volunteer<6 and s.patrol.volunteer!=w.selected)
	assert(s.patrol.guard==w.npcs[s.patrol.volunteer].node and s.patrol.guard.visible)
	assert(w.npcs.filter(func(n):return n.node.visible).size()==1)
	assert(w.npcs.slice(6).all(func(n):return not n.node.visible))

func change():
	var next:int=s.patrol.volunteer
	w._open_menu()
	w._select(next-w.selected)
	w.menu.enter.pressed.emit()
	await wait_ticks(4)
	assert(w.selected==next)
	guard_check()

func turn(yaw:float):
	var finger:=InputEventScreenTouch.new()
	finger.index=1
	finger.position=Vector2(940,360)
	finger.pressed=true
	w._unhandled_input(finger)
	var drag:=InputEventScreenDrag.new()
	drag.index=1
	drag.relative=Vector2(angle_difference(yaw,w.heading)/.004, (w.pitch+.17)/.004)
	w._unhandled_input(drag)
	finger.pressed=false
	w._unhandled_input(finger)
	await wait_ticks(20)

func validate():
	var original:=Saves.restore()
	assert(Saves.valid(original))
	var without:=original.duplicate(true)
	without.summer.erase("patrol")
	assert(Saves.valid(without))
	for bad in [42,{},{"phase":"seek","post":"gate","bands":0},{"phase":"done","post":"line","bands":1},
			{"phase":"unknown","post":"gate","bands":1},{"phase":"marked","post":"watch","bands":1},
			{"phase":"marked","post":"gate","bands":1.5},{"phase":"done","post":"line","bands":2,"finished":900}]:
		var copy:=original.duplicate(true)
		copy.summer.patrol=bad
		assert(not Saves.valid(copy))

func fail_save(button:int):
	var path:=Saves.slot_path(Saves.active_slot())
	var bytes:=FileAccess.get_file_as_bytes(path)
	var saved:Dictionary=s.state.duplicate(true)
	assert(DirAccess.make_dir_absolute(path+".tmp")==OK)
	press(button)
	assert(DirAccess.remove_absolute(path+".tmp")==OK)
	assert(saved==s.state and not g.dialog_open and g.notice=="Speichern fehlgeschlagen!")
	assert(FileAccess.get_file_as_bytes(path)==bytes)

func run():
	await start()
	s.film.finish()
	s.state.step=32
	if line:
		s.state.night="done"
		s.state.rewarded.N03=true
	# Only the initial placement and M15 are staged. The rest uses touch,
	# the real journal, keyboard and action button, also after a reload.
	w.player.position=w._ground_point(-18,-10,.91)
	s.refresh()
	before=JSON.parse_string(JSON.stringify(s.state))
	jump()
	await wait_ticks(10)
	guard_check()
	assert(s.target()==s.destination("watch") or line)
	await walk(Vector2(-20.95,-9.6))
	key(KEY_E)
	assert(g.conversation.speaker==s.patrol.guard)
	key(KEY_ESCAPE)
	assert(not s.state.has("patrol"))
	key(KEY_E)
	fail_save(int(line))
	key(KEY_E)
	press(int(line))
	assert(s.state.patrol.phase=="seek" and s.patrol.lamp.visible)
	assert(s.state.patrol.post==("line" if line else "gate"))
	validate()
	await restart()
	guard_check()
	assert(s.state.patrol.phase=="seek" and s.target()==s.patrol.anchor)
	await change()
	await walk(Vector2(-19.8,-10))
	if line:
		await walk(Vector2(-12,-10))
		await walk(Vector2(-8,-10))
		await walk(Vector2(-2.2,-10.2))
	else:
		await walk(Vector2(-19.2,-17.7))
	await wait_ticks(5)
	print("AT POST ",w.player.position," ",s.patrol.anchor," ",g.nearest())
	assert(g.nearest().kind=="watch")
	await turn(PI if not line else 1.9)
	assert(not s.patrol.in_view())
	key(KEY_E)
	assert(not g.dialog_open)
	await turn(-.82 if line else .48)
	assert(s.patrol.in_view())
	var count:int=s.patrol.lamp.stripes.filter(func(b):return b.visible).size()
	assert(count==s.state.patrol.bands)
	w.action_button.pressed.emit()
	await wait_ticks(6)
	assert(g.conversation.detail and g.dialog_open)
	var light:Vector3=s.patrol.lamp.light.global_position
	assert(w.camera.is_position_in_frustum(light))
	assert(w.camera.unproject_position(light).x<g.dialog.position.x-50)
	assert(root.get_visible_rect().encloses(g.dialog.get_global_rect()))
	assert(not g.map_view.visible and not g.objective.visible)
	var orbit:Transform3D=w.camera.global_transform
	key(KEY_1 if count==2 else KEY_2)
	assert(s.state.patrol.phase=="seek" and g.notice==s.registry.patrol.retry)
	assert(w.camera.global_transform!=orbit and not g.conversation.detail)
	assert(g.map_view.visible)
	key(KEY_E)
	fail_save(count-1)
	assert(not s.patrol.lamp.marked)
	key(KEY_E)
	press(count-1)
	assert(s.state.patrol.phase=="marked" and s.patrol.lamp.marked)
	await restart()
	guard_check()
	assert(s.state.patrol.phase=="marked" and s.target()==s.patrol.guard.position)
	jump()
	assert(not s.dark() and not s.patrol.guard and not s.patrol.lamp.visible)
	jump()
	guard_check()
	assert(s.patrol.lamp.visible and s.patrol.lamp.marked)
	if line:
		await walk(Vector2(-8,-10))
		await walk(Vector2(-12,-10))
	await walk(Vector2(-19.8,-10))
	await walk(Vector2(-20.95,-9.6))
	key(KEY_E)
	fail_save(0)
	assert(s.state.unity==before.unity)
	key(KEY_E)
	press(0)
	assert(s.state.unity==before.unity+1 and s.state.patrol.phase=="done")
	assert(s.patrol.lamp.visible)
	key(KEY_ESCAPE)
	await restart()
	assert(s.state.patrol.phase=="done" and not s.patrol.guard)
	assert(s.state.night==("done" if line else "hint"))
	validate()
	for field in ["wallet","club","step","ledger","rewarded","choices"]:
		assert(s.state[field]==before[field],"%s changed %s => %s"%[field,before[field],s.state[field]])
	# Re-entering the tree and a second night cannot award unity again.
	key(KEY_E)
	if g.dialog_open:key(KEY_ESCAPE)
	jump()
	jump()
	assert(not s.patrol.guard and not s.patrol.lamp.visible and s.state.unity==before.unity+1)
	assert(s.target()==s.destination("watch"))
	if not line:
		# Same game, same role and wallet. Complete the existing garage
		# incident after N02, including a restore while the officer responds.
		var account:int=w.selected
		var balance:int=s.state.wallet[account]
		for via in [Vector2(-18,-10),Vector2(-12,-10),Vector2(-10,-69)]:
			await walk(via)
		await action()
		assert(s.state.night=="called")
		await restart()
		await wait_ticks(115)
		assert(s.state.night=="done" and g.dialog_open)
		key(KEY_ESCAPE)
		await restart()
		assert(s.state.wallet[account]==balance+45 and s.state.rewarded.N03)
		assert(s.state.patrol.phase=="done" and s.state.unity==before.unity+1)
		assert(s.state.step==32)
		print("N02 TO N03 PASS · two scene restores after report, +45 QF")
	w.queue_free()
	await wait_ticks(5)
	print("N02 PASS ", "line" if line else "gate"," · watch, observation, role, 3 blocked writes, 3 N02 restores, +1 unity")
	quit()
