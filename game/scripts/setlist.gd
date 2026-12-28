extends RefCounted

# Public game data stores only scores for ten numbered slots. No track
# identifiers, paths or recordings are copied into the campaign save.
const ROOT:="user://frescoflow/"
const LIMIT:=10
const HITS:=6
const CUES:=8

static func best(s,slot:int)->int:
	var score=s.state.choices.get("probe-%02d"%slot)
	if score is int or score is float:
		if score>=HITS and score<=CUES and score==int(score):return int(score)
	# Respect successful rehearsals already saved by the previous version.
	if slot==1 and s.state.choices.get("M14-game")=="band":return HITS
	if slot==2 and s.state.choices.get("M15-game")=="dance":return HITS
	return 0

static func count(s)->int:
	for slot in range(1,LIMIT+1):
		if best(s,slot)==0:return slot-1
	return LIMIT

static func program(s)->String:
	var n:=count(s)
	var size:="Eröffnung"
	if n>=3:size="Kleines Fest"
	if n>=6:size="Grosses Fest"
	if n==LIMIT:size="Volles Programm"
	return "%s · Setlist %d/%d"%[size,n,LIMIT]

static func record(s,slot:int,hits:int)->bool:
	if slot<1 or slot>mini(count(s)+1,LIMIT) or hits<HITS or hits>CUES:return false
	var previous:=best(s,slot)
	if hits>previous:s.state.choices["probe-%02d"%slot]=hits
	return previous==0

# Explicit local allowlist. Decline subdirectories, URLs and alternate path
# separators. A missing file leaves the corresponding visual exercise intact.
static func files()->Dictionary:
	if preload("res://scripts/save_service.gd").benchmark:return {}
	var index:=FileAccess.open(ROOT+"index.json",FileAccess.READ)
	if not index or index.get_length()>8192:return {}
	var data=JSON.parse_string(index.get_as_text())
	if not data is Dictionary or data.get("artist")!="Frescoflow" or not data.get("authorized") is bool or not data.authorized:return {}
	if not data.get("slots") is Dictionary:return {}
	var found:={}
	for i in range(1,LIMIT+1):
		var file=data.slots.get(str(i))
		if not file is String or not file.is_valid_filename() or file.get_extension().to_lower() not in ["mp3","ogg"]:continue
		var path:String=ROOT+file
		var audio:=FileAccess.open(path,FileAccess.READ)
		if audio and audio.get_length()>0 and audio.get_length()<=32*1024*1024 and not path in found.values():found[i]=path
	return found

var player:=AudioStreamPlayer.new()
var paused_title:=false
var queue:Array[String]=[]
var world

func setup(w):
	world=w
	w.add_child(player)
	player.volume_db=-15
	player.finished.connect(next_track)

func play(s,slot:int):
	stop()
	if world.music.stream_paused:return
	var library:=files()
	for i in range(1,count(s)+1):
		if (slot==0 or i==slot) and library.has(i):queue.append(library[i])
	if queue.is_empty():return
	paused_title=world.music.playing
	if paused_title:world.music.stream_paused=true
	next_track()

func next_track():
	while not queue.is_empty():
		var path:String=queue.pop_front()
		if path.get_extension().to_lower()=="mp3":player.stream=AudioStreamMP3.load_from_file(path)
		else:player.stream=AudioStreamOggVorbis.load_from_file(path)
		if player.stream:
			player.stream.loop=false
			player.play()
			return
	stop()

func stop():
	queue.clear()
	player.stop()
	player.stream=null
	if paused_title:world.music.stream_paused=false
	paused_title=false
