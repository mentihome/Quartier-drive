extends SceneTree

# Reproduce the same N03 call on both revisions. The result and the
# account owner are read from the play session and its persisted ledger.
var w
var g
var s
var folder:String

func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	folder=OS.get_environment("REPORT_VIEWS")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or not DirAccess.get_files_at(folder).is_empty():
		quit(2)
		return
	if FileAccess.file_exists("res://world/private_profiles.json") or FileAccess.file_exists("user://atelier/bindings.json") or DirAccess.dir_exists_absolute("user://frescoflow") or ResourceLoader.exists("res://audio/neighbors.ogg") or preload("res://scripts/save_service.gd").occupied(0):
		quit(2)
		return
	run.call_deferred()

func ticks(count:int):
	for i in count:await physics_frame

func view(label:String):
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		assert(root.get_texture().get_image().save_jpg(folder.path_join(label+".jpg"),.95)==OK)

func run():
	RenderingServer.render_loop_enabled=false
	w=load("res://world/main.tscn").instantiate()
	root.add_child(w)
	g=w.life
	s=g.summer
	await ticks(12)
	w.menu.enter.pressed.emit()
	s.film.finish()
	w.music.stop()
	s.state.step=32
	s.state.night="hint"
	s.state.minutes=1260
	w.detail.weather.set_quality(2)
	s.refresh()
	w.player.position=w._ground_point(-8.1,-76.6,.91)
	w.heading=-.36
	w.avatar.rotation.y=w.heading
	w.pitch=-.13
	await ticks(18)
	assert(w.selected==0 and s.state.wallet[0]==100)
	RenderingServer.render_loop_enabled=true
	await ticks(58)
	w._do_action()
	assert(g.dialog_open and g.dialog_box.get_child(2).text==s.registry.report.choice)
	await ticks(68)
	await view("call")
	await ticks(60)
	g.dialog_box.get_child(2).pressed.emit()
	assert(s.state.night=="called")
	await ticks(30)
	w._open_menu()
	await ticks(26)
	for option in w.menu.find_children("*","Button",true,false):
		if option.text=="›" and option.visible:
			option.pressed.emit()
			break
	assert(w.selected==1)
	await ticks(43)
	w.menu.enter.pressed.emit()
	await ticks(95)
	assert(s.state.night=="called")
	await view("approach")
	await ticks(102)
	assert(g.dialog_open and s.state.night=="done")
	await view("return")
	await ticks(132)
	g.dialog_box.get_child(g.dialog_box.get_child_count()-1).pressed.emit()
	g.journal()
	await ticks(34)
	g.dialog_box.get_child(2).pressed.emit()
	await ticks(40)
	assert(g.dialog_box.get_child(0).text=="Buchungen")
	await view("ledger")
	var recipient:=1 if "--before" in OS.get_cmdline_user_args() else 0
	var save:Dictionary=g.Saves.restore()
	assert(save.selected==1 and save.summer.wallet[recipient]==145 and save.summer.wallet[1-recipient]==100)
	assert(save.summer.ledger.size()==1 and save.summer.step==32)
	print("N03 REEL PASS ",recipient," ",save.summer.wallet," ",save.summer.ledger)
	await ticks(91)
	g.dialog_box.get_child(2).pressed.emit()
	g.dialog_box.get_child(g.dialog_box.get_child_count()-1).pressed.emit()
	assert(g.can_move())
	await ticks(34)
	w.queue_free()
	await ticks(4)
	quit()
