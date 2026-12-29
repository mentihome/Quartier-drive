extends "res://tests/menu_flow.gd"
const Saves=preload("res://scripts/save_service.gd")

func _initialize():
	var dir:=OS.get_environment("XDG_DATA_HOME")
	if dir.is_empty() or not OS.get_user_data_dir().begins_with(dir+"/") or not FileAccess.file_exists("user://greet-test"):
		quit(2)
		return
	Engine.physics_ticks_per_second=15
	run.call_deferred()

func touch(b:Button):
	assert(b.is_visible_in_tree())
	for down in [true,false]:
		var event:=InputEventScreenTouch.new()
		event.position=root.get_final_transform()*b.get_global_rect().get_center()
		event.pressed=down
		Input.parse_input_event(event)
		Input.flush_buffered_events()

func unchanged():
	assert(s.state.wallet.size()==6 and s.state.club==250)
	for amount in s.state.wallet:assert(amount==100)
	assert(s.state.step==1 and s.state.seen.is_empty() and s.state.friends.is_empty())
	assert(s.state.ledger.is_empty() and s.state.rewarded.is_empty())

func check_saved():
	unchanged()
	var v:=Saves.restore()
	assert(Saves.valid(v) and v.selected==2)
	assert(v.summer.bonds.size()==2)
	for role in [0,2]:
		assert(g.greetings.score(s,role,1)==1)
		var bond:Dictionary=v.summer.bonds["adult%d/adult1"%role]
		assert(int(bond.trust)==1 and int(bond.greeted)==1)
	assert(g.greetings.score(s,3,1)==0)
	for key in ["child1/adult1","adult1/adult1","adult1/adult8","adult2/wrong","adult1/child2/"]:
		var wrong:=v.duplicate(true)
		wrong.summer.bonds[key]={"trust":1,"greeted":1}
		assert(not Saves.valid(wrong))
	for bad in [{"trust":-1,"greeted":1},{"trust":101,"greeted":1},{"trust":.2,"greeted":1},{"trust":0,"greeted":2},null]:
		var wrong:=v.duplicate(true)
		wrong.summer.bonds["adult0/adult1"]=bad
		assert(not Saves.valid(wrong))

func approach_neighbor(index:int):
	for i in 6:
		if g.greetings.partner==w.npcs[index].node or g.greetings.candidate==index:return
		var target:Vector3=w.npcs[index].node.global_position
		await walk(Vector2(target.x,target.z))
		await wait_frames(2)
	assert(g.greetings.candidate==index)

func ask_for_tip():
	await approach_neighbor(1)
	send(KEY_E)
	assert(g.conversation.speaker==w.npcs[1].node)
	send(KEY_2)
	send(KEY_3)
	await wait_frames(2)

func decline():
	await ask_for_tip()
	send(KEY_2)
	assert(not g.dialog_open and g.greetings.score(s,2,1)==2)
	await ask_for_tip()
	var path:=Saves.slot_path(0)
	assert(DirAccess.make_dir_absolute(path+".tmp")==OK)
	send(KEY_3)
	assert(g.greetings.score(s,2,1)==2 and not g.tips.bond(g,1).has("hurt"))
	assert(DirAccess.remove_absolute(path+".tmp")==OK)
	send(KEY_1)
	send(KEY_3)
	assert(g.tips.bond(g,1).hurt and g.greetings.score(s,2,1)==1)
	assert(Saves.restore().summer.bonds["adult2/adult1"].hurt_day==2)
	assert(g.greetings.score(s,0,1)==1)
	unchanged()
	print("DECLINE PASS · neutral and harsh replies, failed write and retry")

func repair():
	assert(w.selected==2 and g.tips.bond(g,1).hurt)
	assert(g.greetings.score(s,2,1)==1)
	await ask_for_tip()
	assert(g.dialog_box.get_child(1).text.contains("verletzt"))
	send(KEY_1)
	var saved:=Saves.restore()
	assert(saved.summer.bonds["adult2/adult1"].apology)
	for bad in [{"hurt":false},{"hurt_day":3},{"hurt_day":1},{"apology":"yes"},{"apology":1},{"extra":2}]:
		var wrong:=saved.duplicate(true)
		wrong.summer.bonds["adult2/adult1"].merge(bad,true)
		assert(not Saves.valid(wrong))
	key(KEY_ESCAPE)
	await wait_frames(2)
	await approach_neighbor(1)
	send(KEY_G)
	assert(g.greetings.score(s,2,1)==1 and not g.notice.contains("+1"))
	await ask_for_tip()
	assert(g.dialog_box.get_child(1).text.contains("Zyt"))
	key(KEY_ESCAPE)
	send(KEY_J)
	await wait_frames(3)
	click(g.dialog_box.get_child(2))
	await wait_frames(3)
	click(g.dialog_box.get_child(4))
	await wait_frames(3)
	assert(g.dialog_box.get_child(0).text.contains("Sympathie"))
	assert(g.dialog_box.get_child(1).text.contains("braucht Zeit"))
	key(KEY_ESCAPE)
	s.time_jump()
	s.time_jump()
	await wait_frames(3)
	await approach_neighbor(1)
	send(KEY_G)
	assert(g.greetings.score(s,2,1)==2 and not g.tips.bond(g,1).has("hurt"))
	assert(not Saves.restore().summer.bonds["adult2/adult1"].has("hurt"))
	assert(g.greetings.score(s,0,1)==1)
	unchanged()
	print("REPAIR PASS · cold reload, apology, journal, no instant points, greeting the next day")

func follow_tip(index:int):
	var start_pos:Vector3=w.player.global_position
	# Follow the moving resident with the usual touch controller, without
	# replacing the default mission target or entering the story from code.
	var press:=InputEventScreenTouch.new()
	press.position=Vector2(160,470)
	press.pressed=true
	w._unhandled_input(press)
	var drag:=InputEventScreenDrag.new()
	for tick in 260:
		var delta:Vector3=w.npcs[index].node.global_position-w.player.global_position
		var towards:=Vector2(delta.x,delta.z)
		if towards.length()<1.8:break
		drag.position=press.position+towards.normalized().rotated(w.heading)*90.
		w._unhandled_input(drag)
		await physics_frame
	press.pressed=false
	w._unhandled_input(press)
	await wait_frames(5)
	var distance:float=start_pos.distance_to(w.player.global_position)
	print("FOLLOW ",distance," ",w.player.position," target ",w.npcs[index].node.position)
	assert(g.tips.target==index and distance>10. and g.nearest().get("index")==index)
	assert(s.state.seen.is_empty())
	send(KEY_E)
	assert(g.conversation.speaker==w.npcs[index].node)
	await wait_frames(22)
	send(KEY_1)
	await wait_frames(25)
	assert(g.tips.target<0 and s.state.seen==[index])
	var saved:=Saves.restore()
	assert(saved.summer.seen.size()==1 and saved.summer.seen[0]==index and saved.summer.step==1)
	assert(saved.summer.bonds["adult0/adult1"].trust==1)
	assert(saved.summer.ledger.is_empty() and saved.summer.club==250)
	for amount in saved.summer.wallet:assert(amount==100)
	print("FOLLOW PASS · moving tip, approach, conversation, single saved M01 contact")

func run():
	if "--reopen" in OS.get_cmdline_user_args() or "--repair" in OS.get_cmdline_user_args():
		assert(change_scene_to_file("res://world/main.tscn")==OK)
		await attach_world()
		assert(w.selected==2 and not w.started)
		click(w.menu.enter)
		await wait_frames(3)
		if "--repair" in OS.get_cmdline_user_args():
			await repair()
			quit()
			return
		check_saved()
		await approach_neighbor(1)
		await wait_frames(2)
		var midpoint:Vector3=w.player.global_position.lerp(w.npcs[1].node.global_position,.5)
		var wall=obstacle(midpoint+Vector3.UP*.33)
		await wait_frames(2)
		assert(g.greetings.find_neighbor(g)!=1)
		key(KEY_G)
		assert(not g.greetings.partner)
		wall.queue_free()
		await wait_frames(2)
		key(KEY_G)
		assert(g.greetings.partner==w.npcs[1].node)
		check_saved()
		s.time_jump()
		await wait_frames(2)
		assert(s.dark() and not g.greetings.partner and not g.greetings.button.visible)
		key(KEY_G)
		check_saved()
		s.time_jump()
		await wait_frames(3)
		assert(not s.dark() and int(s.state.day)==2)
		await approach_neighbor(1)
		key(KEY_G)
		assert(g.greetings.score(s,2,1)==2 and g.greetings.score(s,0,1)==1)
		var next_day=Saves.restore().summer.bonds["adult2/adult1"]
		assert(next_day.trust==2 and next_day.greeted==2)
		unchanged()
		print("GREETING DAY PASS · night disabled, one more point for this pair on day two")
		await decline()
		print("GREETING COLD PASS · two personal bonds, unchanged story contacts and balances, no repeated reward")
		quit()
		return
	assert(not Saves.occupied(0))
	if not folder.is_empty():
		assert(public_capture())
		RenderingServer.render_loop_enabled=false
	await approach()
	await wait_frames(3)
	if not folder.is_empty():
		RenderingServer.render_loop_enabled=true
		RenderingServer.frame_post_draw.connect(capture)
		await wait_frames(12)
	unchanged()
	var r=g.greetings
	print("FIRST ",w.selected," to ",r.candidate," ",g.nearest().get("kind"))
	assert(w.selected==0 and r.candidate==1 and r.button.visible)
	var actor=w.npcs[1].node
	var path:=Saves.slot_path(0)
	if folder.is_empty():
		assert(DirAccess.make_dir_absolute(path+".tmp")==OK)
		key(KEY_G)
		assert(not r.partner and r.score(s,0,1)==0 and not s.state.has("bonds"))
		assert(DirAccess.remove_absolute(path+".tmp")==OK)
	var sprint:Rect2=g.sprint_button.get_global_rect()
	assert(not sprint.intersects(r.button.get_global_rect()))
	assert(root.get_visible_rect().encloses(r.button.get_global_rect()))
	touch(r.button)
	assert(r.partner==actor and w.speech.cue=="hello.adult1")
	assert(r.score(s,0,1)==1 and g.notice.contains("+1 Sympathie") and not g.dialog_open)
	unchanged()
	for i in 6:key(KEY_G)
	var pos:Vector3=actor.position
	await wait_frames(14)
	assert(g.sprint_button.get_global_rect()==sprint and not g.sprint and w.npcs[1].label.scale.x<.01)
	assert(actor.motion.current_animation in ["Gesture","Talk"] and actor.position.is_equal_approx(pos))
	assert(actor.model.get_meta("gaze").partner==w.avatar.skeleton)
	await wait_frames(22)
	assert(not r.partner and not actor.position.is_equal_approx(pos))
	key(KEY_G)
	assert(r.partner==actor and r.score(s,0,1)==1 and not g.notice.contains("+1"))
	await wait_frames(6)
	send(KEY_E)
	assert(g.conversation.speaker==actor and not r.partner and w.speech.cue=="M01.hello.adult1")
	await wait_frames(17)
	send(KEY_2)
	assert(g.dialog_open and not r.partner and g.dialog_box.get_child(1).text.contains("wieder"))
	await wait_frames(24)
	send(KEY_3)
	await wait_frames(30)
	send(KEY_1)
	assert(not g.dialog_open and g.tips.target in [2,3,4,5] and g.tips.guide==1)
	var pointed:int=g.tips.target
	var from:Vector3=w.npcs[pointed].node.global_position
	await wait_frames(32)
	assert(g.map_view.visible and g.tips.target==pointed and w.npcs[pointed].node.global_position.distance_to(from)>.2)
	unchanged()
	print("TIP PASS · green ring on moving role ",pointed)
	if "--follow" in OS.get_cmdline_user_args():
		await follow_tip(pointed)
		if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
		print("FOLLOW END ",frames)
		quit()
		return
	if not folder.is_empty():
		RenderingServer.frame_post_draw.disconnect(capture)
		RenderingServer.render_loop_enabled=false
	print("GREETING PASS · gesture, gaze, response, cooldown, dialogue, frames ",frames)
	w._open_menu()
	w._select(2)
	w._start_play()
	await wait_frames(4)
	await approach_neighbor(1)
	await wait_frames(2)
	assert(g.tips.target<0)
	assert(w.selected==2 and r.candidate==1 and r.score(s,2,1)==0)
	key(KEY_G)
	assert(r.partner==actor)
	check_saved()
	print("BONDS PASS · actor pair isolation and validation")
	w.queue_free()
	await process_frame
	quit()
