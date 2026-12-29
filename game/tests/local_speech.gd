extends "res://tests/dialogue_reel.gd"
# Only synthetic silence is written to a fresh, isolated user profile.
const Speech=preload("res://scripts/speech.gd")

func fixture(id:String):
	var wav:=AudioStreamWAV.new()
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate=16000
	var bytes:=PackedByteArray()
	bytes.resize(32000)
	wav.data=bytes
	assert(wav.save_to_wav(Speech.ROOT+id+".wav")==OK)
	var raw:=FileAccess.get_file_as_bytes(Speech.ROOT+id+".wav")
	assert(Speech.pcm(raw).get_length()==1.)
	assert(Speech.pcm(raw.slice(0,128))==null)
	raw.encode_u32(16,0xffffffff)
	assert(Speech.pcm(raw)==null)
	assert(Speech.envelope(wav).size()==50 and Speech.envelope(wav)[2]==0.)
	# Test response to one non-silent sample window in memory only.
	bytes.fill(64)
	wav.data=bytes
	assert(Speech.envelope(wav)[2]>.8)

func validate():
	var data=JSON.parse_string(FileAccess.get_file_as_string(Speech.DATA))
	var rows=Speech.catalog(data)
	assert(rows.size()==36)
	for role in preload("res://scripts/characters.gd").IDS:
		assert(rows["hello."+role].role==role)
	for i in 6:
		var role:="adult"+str(i)
		var entry=s.registry.entries[1]
		assert(rows["M01.hello."+role].gsw==entry.dialog)
		assert(rows["M01.ask."+role].gsw==entry.question)
		assert(rows["M01.reply."+role].gsw==entry.speakers[role])
		for kind in ["hello","ask","reply"]:
			assert(rows["M01."+kind+"."+role].role==role)
	for key in ["C10.till","C10.witness","C10.caution","C10.smoke"]:
		assert(rows[key].role in ["adult1","adult4"])
	data.lines.append(data.lines[0].duplicate())
	assert(Speech.catalog(data).is_empty())
	data.lines.pop_back()
	for unsafe in ["", "../outside","M01..x","bad/name","bad:voice","bad\\voice"," bad "]:
		data.lines[0].id=unsafe
		assert(Speech.catalog(data).is_empty())

func jaw_travel():
	for i in 6:
		var actor=w.npcs[i].node
		if not actor.model:continue
		var sk:Skeleton3D=actor.skeleton
		var index:=sk.find_bone("Jaw")
		var head:=sk.find_bone("head")
		assert(index>=0 and head>=0 and sk.get_bone_parent(index)==head)
		var modifier=Speech.VoiceJaw.new()
		sk.add_child(modifier)
		var previous:=sk.get_bone_pose_position(index)
		var upper:=sk.get_bone_global_pose(head)
		modifier.opening=0
		modifier._process_modification()
		var neutral:=sk.get_bone_global_pose(index).origin
		modifier.opening=1
		modifier._process_modification()
		var shift:=sk.get_bone_global_pose(index).origin-neutral
		var motion:=sk.get_bone_pose_position(index)-sk.get_bone_rest(index).origin
		assert((sk.get_bone_global_rest(head).basis*motion).is_equal_approx(Vector3.DOWN*.010))
		assert(upper.is_equal_approx(sk.get_bone_global_pose(head)))
		modifier.opening=0
		modifier._process_modification()
		assert(neutral.is_equal_approx(sk.get_bone_global_pose(index).origin))
		sk.set_bone_pose_position(index,previous)
		modifier.active=false
		modifier.queue_free()
		print("JAW TRAVEL ",i," ",shift.length()," direction ",shift.normalized())

func run():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/") or DirAccess.dir_exists_absolute(Speech.ROOT):
		quit(2)
		return
	assert(DirAccess.make_dir_recursive_absolute(Speech.ROOT)==OK)
	await approach()
	validate()
	jaw_travel()
	var voice=w.speech
	assert(voice.enabled and voice.mode==Speech.Caption.DIALECT)
	var i:int=g.nearest().index
	var role:String=w.npcs[i].id
	var hello:="M01.hello."+role
	var ask:="M01.ask.adult"+str(w.selected)
	var reply:="M01.reply."+role
	key(KEY_E)
	assert(not voice.playing and voice.cue==hello)
	assert(g.dialog_box.get_child(1).text==voice.lines[hello].gsw)
	key(KEY_ESCAPE)
	var disk:Dictionary=g.Saves.restore()
	var local:Dictionary=s.registry.entries[1]
	var saved:String=local.dialog
	local.dialog="Neuer lokaler Dialog"
	fixture(hello)
	key(KEY_E)
	assert(not voice.playing and g.dialog_box.get_child(1).text==local.dialog)
	key(KEY_ESCAPE)
	local.dialog=saved
	fixture(ask)
	fixture(reply)
	w.menu.set_volume(2,0)
	voice.mode=Speech.Caption.OFF
	key(KEY_E)
	assert(not voice.playing and g.dialog_box.get_child(1).text==voice.lines[hello].gsw)
	key(KEY_ESCAPE)
	w.menu.set_volume(2,100)
	voice.mode=Speech.Caption.STANDARD
	key(KEY_E)
	assert(voice.cue==hello and voice.playing and voice.actor==g.conversation.speaker)
	assert(g.dialog_box.get_child(1).text==voice.lines[hello].de)
	if voice.actor.model:
		assert(voice._jaw and voice._jaw.get_skeleton()==voice.actor.skeleton)
	key(KEY_ESCAPE)
	assert(g.Saves.restore()==disk and not voice.playing and voice.actor==null)
	key(KEY_E)
	key(KEY_1)
	assert(voice.cue==ask and voice.playing and voice.actor==w.avatar)
	var stored:Array = g.Saves.restore().summer.seen
	assert(s.state.seen==[i] and stored.size()==1 and stored[0]==i)
	print("CONTACT ON CHOICE ",stored," before reply")
	assert(g.dialog_box.get_child(1).text==voice.lines[ask].de)
	await voice.finished
	assert(voice.cue==reply and voice.actor==w.npcs[i].node)
	assert(g.dialog_box.get_child(1).text==voice.lines[reply].de)
	key(KEY_ESCAPE)
	assert(not voice.playing and voice.cue.is_empty() and w.camera.current)
	var film=s.film
	fixture("C10.till")
	fixture("C10.caution")
	disk=g.Saves.restore()
	film.play("C10")
	assert(voice.playing and voice.actor==w.npcs[1].node)
	assert(film.caption.text==voice.lines["C10.till"].de)
	film.toggle_pause()
	await wait_frames(5)
	assert(voice.stream_paused and film.elapsed==0.)
	film.toggle_pause()
	await voice.finished
	await wait_frames(2)
	assert(not voice.playing and voice.cue=="C10.till")
	assert(film.caption.text==voice.lines["C10.till"].de)
	voice.mode=Speech.Caption.OFF
	film.elapsed=5.
	film._sample()
	assert(not voice.playing and not film.caption.text.is_empty())
	film.elapsed=10.
	film._sample()
	assert(voice.playing and voice.actor==w.npcs[4].node and film.caption.text=="")
	film.skip_button.pressed.emit()
	assert(not voice.playing and not voice.actor and w.camera.current)
	assert(g.Saves.restore()==disk)
	fixture("C16.space")
	fixture("C16.no")
	s.finale.play(s,0)
	film.elapsed=16.
	film._sample()
	assert(voice.playing and voice.actor==w.npcs[2].node and film.caption.text.is_empty())
	film.toggle_pause()
	await wait_frames(2)
	assert(voice.stream_paused and film.elapsed==16.)
	film.toggle_pause()
	voice.mode=Speech.Caption.STANDARD
	film.elapsed=19.
	film._sample()
	assert(voice.playing and voice.actor==w.npcs[4].node and film.caption.text=="Nein.")
	film.skip_button.pressed.emit()
	assert(not voice.playing and voice.cue.is_empty() and w.camera.current)
	var lines:Dictionary=s.registry.entries.back().replies
	lines.space="Wo stelle mir d Bühni hi?"
	s.finale.play(s,0)
	film.elapsed=16.
	film._sample()
	assert(not voice.playing and film.caption.text==lines.space)
	film.finish()
	assert(g.Saves.restore()==disk)
	voice.mode=Speech.Caption.DIALECT
	w._open_menu()
	w.menu.open("options")
	var panel=w.menu.panel
	click(panel.caption_button)
	click(panel.speech_button)
	assert(voice.mode==Speech.Caption.STANDARD and not voice.enabled)
	w.menu.close_panel()
	await restart()
	assert(w.speech.mode==Speech.Caption.STANDARD and not w.speech.enabled)
	assert(not w.speech.recording(hello) and s.state.seen==[i])
	w.ambience.stop()
	w.ambience.stream=null
	await create_timer(.4).timeout
	print("LOCAL SPEECH PASS · M01, C10, C16, two actors, skip, pause, Dot, captions, persisted settings")
	quit()
