extends "res://tests/chapter_one.gd"
const List=preload("res://scripts/setlist.gd")

func write_index(authorized:bool):
	var f:=FileAccess.open(List.ROOT+"index.json",FileAccess.WRITE)
	assert(f)
	var slots={"1":"silent1.mp3","2":"silent2.ogg","3":"missing.mp3","4":"silent2.ogg","5":"../neighbors.ogg","6":"empty.mp3","7":"https://example.invalid/test.ogg","8":"bad.wav","9":"nested/file.ogg"}
	f.store_string(JSON.stringify({"artist":"Frescoflow","authorized":authorized,"slots":slots}))
	f.close()

func run():
	if not FileAccess.file_exists("user://silent-test") or OS.get_environment("XDG_DATA_HOME")=="" or not OS.get_user_data_dir().begins_with(OS.get_environment("XDG_DATA_HOME")+"/"):
		quit(2)
		return
	await start()
	s.film.finish()
	var sound=g.activity.audio
	assert(w.music.stream!=null and w.music.playing and not w.music.stream_paused)
	write_index(false)
	assert(List.files().is_empty())
	write_index(true)
	var lib:=List.files()
	assert(lib.keys()==[1,2])
	print("ALLOWLIST PASS · missing, duplicate, traversal, empty, remote and bad extension rejected")
	sound.play(s,1)
	assert(not sound.player.playing and not w.music.stream_paused)
	assert(List.record(s,1,7))
	sound.play(s,1)
	print("MP3 ",sound.player.playing," ",w.music.stream_paused)
	assert(sound.player.playing and sound.player.stream is AudioStreamMP3 and w.music.stream_paused)
	sound.stop()
	assert(not sound.player.playing and not w.music.stream_paused and w.music.playing)
	assert(List.record(s,2,6))
	sound.play(s,2)
	assert(sound.player.playing and sound.player.stream is AudioStreamOggVorbis and w.music.stream_paused)
	sound.stop()
	sound.play(s,0)
	assert(sound.player.playing and sound.queue.size()==1 and w.music.stream_paused)
	sound.stop()
	assert(sound.queue.is_empty() and not sound.player.playing and not w.music.stream_paused)
	assert(List.record(s,3,7))
	sound.play(s,3)
	assert(not sound.player.playing and w.music.playing and not w.music.stream_paused)
	assert(g.save_progress())
	var serial=FileAccess.get_file_as_string(g.Saves.PATH)
	assert(not "silent1" in serial and not "silent2" in serial)
	print("SILENT TEST PASS · locked slot, MP3, Ogg Vorbis, pause on either, restore title, queue, missing file, no names in save")
	await check_markers()
	# The title has resumed. Allow the dummy mixer to release its Vorbis
	# playback before SceneTree shuts down, even on a loaded runner.
	w.music.stop()
	w.music.stream=null
	w.ambience.stop()
	w.queue_free()
	await create_timer(.35).timeout
	quit()

func check_markers():
	var cues:=[]
	for i in 8:cues.append({"at_ms":720+i*830,"side":"A" if i%3 else "D"})
	assert(List.markers(cues).size()==8)
	assert(List.markers(cues.slice(0,7)).is_empty())
	for bad in [{"at_ms":720,"side":"D"},{"at_ms":1500,"side":"Z"},{"at_ms":"bad","side":"D"},{"at_ms":1500.5,"side":"D"}]:
		var invalid:=cues.duplicate(true)
		invalid[1]=bad
		assert(List.markers(invalid).is_empty())
	var config:={"artist":"Frescoflow","authorized":true,"slots":{
		"1":{"file":"silent1.mp3","title":"Test A","album":"Lokal","cues":cues},
		"2":{"file":"silent2.ogg","title":"Test B","cues":[]},
		"3":{"file":"missing.mp3","title":"Test C"}}}
	var f:=FileAccess.open(List.ROOT+"index.json",FileAccess.WRITE)
	assert(f and f.store_string(JSON.stringify(config)))
	f.close()
	var library:=List.catalog()
	assert(library[1].album=="Lokal" and library[1].title=="Test A" and library[3].path=="")
	var a=g.activity
	s.state.step=33
	s.state.choices["M12-build"]="Grosse Bühne"
	s.refresh()
	w._open_menu()
	w.menu.open("songs")
	var panel=w.menu.panel
	panel.choose(1)
	panel.preview.pressed.emit()
	assert(a.audio.player.playing and w.music.stream_paused)
	panel.choose(3)
	assert(not a.audio.player.playing and not w.music.stream_paused and panel.preview.disabled)
	panel.choose(2)
	panel.preview.pressed.emit()
	assert(a.audio.player.playing)
	w.menu.close_panel()
	assert(not a.audio.player.playing and not w.music.stream_paused)
	w.menu.enter.pressed.emit()
	a.start("dance",2)
	var r=a.rehearsal
	assert(r.running and r.cues.is_empty() and not a.audio.player.playing and w.music.stream_paused)
	a.cancel()
	assert(not w.music.stream_paused)
	a.start("dance",1)
	assert(r.running and r.cues.size()==8 and a.audio.player.playing)
	var seen:=[]
	var started:=Time.get_ticks_msec()
	while r.running:
		if r.in_window() and not r.answered:
			assert(r.sequence[r.beat]==int(cues[r.beat].side=="D"))
			seen.append(snappedf(r.playhead,.001))
			r.press(r.sequence[r.beat])
		assert(Time.get_ticks_msec()-started<13000)
		await physics_frame
	assert(r.hits==8 and not a.audio.player.playing and not w.music.stream_paused)
	assert(not "Test A" in FileAccess.get_file_as_string(g.Saves.PATH))
	print("MARKERS PASS · silent MP3 playback clock ",seen," · fallback, preview, title, cancel")
