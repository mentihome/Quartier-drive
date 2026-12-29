extends "res://tests/dialogue_reel.gd"

func send(code:Key):
	for pressed in [true,false]:
		var event:=InputEventKey.new()
		event.keycode=code
		event.pressed=pressed
		root.push_input(event,true)

func travel():
	var p:=Vector2(170,460)
	var before:Vector3=w.player.position
	for down in [true,false]:
		var touch:=InputEventScreenTouch.new()
		touch.position=p
		touch.pressed=down
		root.push_input(touch,true)
		if down:
			var motion:=InputEventScreenDrag.new()
			motion.position=p+Vector2(0,-76)
			root.push_input(motion,true)
			await wait_frames(18)
	await wait_frames(4)
	print("WALK ",before.distance_to(w.player.position)," ",frames)
	assert(before.distance_to(w.player.position)>.8)

func control(words:String)->Button:
	for b in w.menu.find_children("*","Button",true,false):
		if b.is_visible_in_tree() and b.text.begins_with(words):
			assert(root.get_visible_rect().encloses(b.get_global_rect()))
			return b
	assert(false,words)
	return null

func attach_world():
	await scene_changed
	w=current_scene
	g=w.life
	s=g.summer
	await menu_ready()

func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or FileAccess.file_exists("user://summer_active") or DirAccess.dir_exists_absolute("user://frescoflow"):
		quit(2)
		return
	assert(not ResourceLoader.exists("res://world/private_menu.png"))
	assert(not ResourceLoader.exists("res://audio/neighbors.ogg"))
	if not folder.is_empty():
		assert(public_capture())
		RenderingServer.render_loop_enabled=false
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	g=w.life
	s=g.summer
	w.detail.weather.set_quality(0)
	w.ambience.stop()
	await menu_ready()
	assert(w.music.stream==null and w.selected==0 and w.menu.visible and not w.playing)
	assert(w.menu.enter.text.begins_with("Quartier betreten"))
	# Before the first pause the cast viewport used to intercept this click.
	if folder.is_empty():
		assert(w.menu.has_node("CastPreview") and not w.menu.panel)
		click(w.menu.leave)
		await wait_frames(2)
		assert(w.menu.panel and w.menu.panel.confirm_exit.is_visible_in_tree() and not w.quitting)
		click(w.menu.panel.back)
		await wait_frames(2)
		assert(not w.menu.panel and not w.playing and not w.started)
		print("FIRST EXIT BUTTON PASS")
	assert(w.menu.identify("NEIGHBORS@"+"ab".repeat(20)+"\n").ends_with("abababab"))
	for invalid in ["", "NEIGHBORS@oops", "NEIGHBORS@-"+"a".repeat(39), "a".repeat(40), "NEIGHBORS@"+"p".repeat(40)]:
		assert(w.menu.identify(invalid).ends_with("lokal"))
	assert(root.get_visible_rect().encloses(w.menu.build.get_global_rect()))
	assert(not w.menu.build.get_global_rect().intersects(w.menu.selector.get_global_rect()))
	print("BUILD LABEL PASS ",w.menu.build.text)
	if not folder.is_empty():
		RenderingServer.render_loop_enabled=true
		RenderingServer.frame_post_draw.connect(capture)
	await wait_frames(14)
	send(KEY_RIGHT)
	await wait_frames(12)
	assert(w.selected==1 and not w.playing)
	send(KEY_LEFT)
	await wait_frames(12)
	assert(w.selected==0)
	send(KEY_ENTER)
	await wait_frames(23)
	assert(s.film.scene_id=="C00" and w.playing and not w.menu.visible)
	send(KEY_ESCAPE)
	await wait_frames(5)
	assert(s.film.scene_id=="" and w.playing and not w.menu.visible)
	await travel()
	send(KEY_ESCAPE)
	await wait_frames(4)
	print("MENU state ",w.playing," ",w.menu.visible," ",w.menu.enter.text," ",frames)
	assert(not w.playing and w.menu.visible and w.menu.enter.text.begins_with("Weiterspielen"))
	var point:Vector2=w.continue_point()
	var back_to_ui:=root.get_final_transform().affine_inverse()*point
	assert(w.menu.enter.get_global_rect().has_point(back_to_ui))
	print("CONTINUE CENTRE ",point)
	var old:Vector3=w.player.position
	var money=s.state.wallet.duplicate()
	var prev=s.state.step
	await wait_frames(10)
	click(control("Aufträge & Karte"))
	await wait_frames(24)
	assert(w.menu.panel and not w.playing)
	send(KEY_ESCAPE)
	await wait_frames(4)
	assert(not w.menu.panel and not w.playing)
	click(control("Musikbibliothek"))
	await wait_frames(12)
	var page=w.menu.panel
	assert(page.cards.size()==10 and page.preview.disabled and "Musik noch nicht bereitgestellt" in page.note.text)
	click(page.cards[7])
	await wait_frames(15)
	assert(page.chosen==7 and page.preview.disabled and not g.activity.audio.player.playing)
	click(page.back)
	await wait_frames(4)
	click(control("Einstellungen"))
	await wait_frames(8)
	click(control("Ausgewogen"))
	for slider in w.menu.panel.find_children("*","HSlider",true,false):slider.value=38
	await wait_frames(14)
	assert(w.detail.weather.preset==1 and w.menu.volumes==[38,38,38,38])
	send(KEY_ESCAPE)
	await wait_frames(4)
	click(control("Neues Spiel"))
	await wait_frames(12)
	click(control("Abbrechen"))
	await wait_frames(5)
	assert(not w.menu.panel and g.Saves.active_slot()==0)
	assert(w.player.position.is_equal_approx(old))
	click(w.menu.enter)
	await wait_frames(6)
	assert(w.playing and not w.menu.visible and s.film.scene_id=="")
	var disk=g.Saves.restore()
	print("RELOAD ",disk.summer.wallet," ",money," ",disk.summer.step," ",s.state.step," ",prev," selected ",w.selected)
	assert(disk.summer.wallet.size()==money.size() and s.state.step==prev and w.selected==0)
	assert(disk.summer.step==prev and disk.selected==w.selected)
	for i in money.size():assert(disk.summer.wallet[i]==money[i] and s.state.wallet[i]==money[i])
	await travel()
	await wait_frames(12)
	if not folder.is_empty():
		RenderingServer.frame_post_draw.disconnect(capture)
		assert(frames>205)
	print("MENU FLOW PASS · select, C00, skip, touch, map, cards, settings, cancel, resume · ",frames)
	w._open_menu()
	w._select(2)
	s.state.wallet[2]=137
	s.state.step=6
	assert(g.save_progress())
	var saves=g.Saves
	var before=[FileAccess.get_file_as_bytes(saves.PATH),FileAccess.get_file_as_bytes(saves.PATH+".bak")]
	assert(before[0]!=before[1] and not saves.select_slot(0,true))
	click(control("Neues Spiel"))
	await wait_frames(2)
	click(control("Neuen Sommer"))
	await attach_world()
	assert(saves.active_slot()==1 and w.selected==0 and w.menu.visible and s.state.step==0)
	assert(w.menu.volumes==[38,38,38,38] and w.detail.weather.preset==1)
	assert(w.menu.enter.text.begins_with("Quartier betreten"))
	click(w.menu.enter)
	await wait_frames(3)
	assert(s.film.scene_id=="C00")
	send(KEY_ESCAPE)
	await wait_frames(3)
	w._open_menu()
	assert(not saves.read_slot(1).is_empty() and not saves.select_slot(1,true))
	assert(not saves.select_slot(-1,true) and not saves.select_slot(6,true))
	click(control("Proberunde spielen"))
	await attach_world()
	assert(saves.benchmark and not saves.select_slot(0,false) and saves.restore().is_empty())
	w._open_menu()
	await attach_world()
	assert(saves.active_slot()==1)
	click(control("Spielstände"))
	await wait_frames(3)
	click(control("01  "))
	await attach_world()
	assert(saves.active_slot()==0 and w.selected==2 and s.state.wallet[2]==137 and s.state.step==6)
	assert(before[0]==FileAccess.get_file_as_bytes(saves.PATH) and before[1]==FileAccess.get_file_as_bytes(saves.PATH+".bak"))
	print("SAVE SLOTS PASS · backup, confirmation, C00, options, tour, restore, no overwrite")
	quit()
