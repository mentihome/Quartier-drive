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

static func tier(s)->int:
	var n:=count(s)
	return 3 if n==10 else (2 if n>=6 else (1 if n>=3 else 0))

# Only a local, explicitly authorised index can name a track. A card can
# still carry metadata when a recording is absent. Nothing enters the save.
static func _caption(value:Variant,default_text:String)->String:
	if not value is String:return default_text
	var text:=str(value).strip_edges()
	if text.is_empty() or text.length()>70 or text.contains("://"):return default_text
	for i in text.length():
		if text.unicode_at(i)<32:return default_text
	return text

static func markers(raw:Variant)->Array:
	if not raw is Array or raw.size()!=CUES:return []
	var result:=[]
	var previous:=0
	for item in raw:
		if not item is Dictionary or item.get("side") not in ["A","D"]:return []
		var ms:Variant=item.get("at_ms")
		if not (ms is int or ms is float) or not is_finite(ms) or ms!=floor(ms):return []
		if ms<previous+550 or ms>600000:return []
		previous=int(ms)
		result.append([ms*.001,int(item.side=="D")])
	return result

static func catalog()->Dictionary:
	if preload("res://scripts/save_service.gd").benchmark:return {}
	var dir:=DirAccess.open(ROOT)
	if not dir or dir.is_link("index.json"):return {}
	var index:=FileAccess.open(ROOT+"index.json",FileAccess.READ)
	if not index or index.get_length()>32768:return {}
	var data=JSON.parse_string(index.get_as_text())
	if not data is Dictionary or data.get("artist")!="Frescoflow" or not data.get("authorized") is bool or not data.authorized:return {}
	if not data.get("slots") is Dictionary:return {}
	var found:={}
	var used:=[]
	for i in range(1,LIMIT+1):
		var entry:Variant=data.slots.get(str(i))
		if entry is String:entry={"file":entry}
		if not entry is Dictionary:continue
		var file:Variant=entry.get("file")
		if not file is String or not file.is_valid_filename() or file.get_extension().to_lower() not in ["mp3","ogg"]:continue
		if file.to_lower() in used or dir.is_link(file):continue
		used.append(file.to_lower())
		var card:={"title":_caption(entry.get("title"),"Probe %02d"%i),"album":_caption(entry.get("album"),"Frescoflow"),"cues":markers(entry.get("cues")),"path":""}
		var path:String=ROOT+file
		var audio:=FileAccess.open(path,FileAccess.READ)
		if audio and audio.get_length()>0 and audio.get_length()<=32*1024*1024:card.path=path
		found[i]=card
	return found

static func files()->Dictionary:
	var paths:={}
	var library:=catalog()
	for i in library:
		if library[i].path!="":paths[i]=library[i].path
	return paths

var player:=AudioStreamPlayer.new()
var paused_title:=false
var queue:Array[Dictionary]=[]
var world
var cues:Array=[]

func setup(w):
	world=w
	player.bus=&"Musik"
	w.add_child(player)
	player.volume_db=world.music.volume_db
	player.finished.connect(next_track)

enum Mode { LISTEN, PRACTICE, FILM }

func play(s,slot:int,mode:=Mode.LISTEN):
	stop()
	if world.music.stream_paused:return
	var library:=catalog()
	for i in range(1,count(s)+1):
		if (slot==0 or i==slot) and library.has(i) and library[i].path!="":
			queue.append(library[i])
	# The silent drill must not play over an unrelated title or recording.
	if queue.is_empty() and mode==Mode.LISTEN:return
	paused_title=world.music.playing
	if paused_title:world.music.stream_paused=true
	if mode==Mode.PRACTICE:
		if not queue.is_empty() and not queue[0].cues.is_empty():next_track(true)
		queue.clear()
	elif not queue.is_empty():next_track()

func next_track(practice:=false):
	while not queue.is_empty():
		var card:Dictionary=queue.pop_front()
		var path:String=card.path
		if path.get_extension().to_lower()=="mp3":player.stream=AudioStreamMP3.load_from_file(path)
		else:player.stream=AudioStreamOggVorbis.load_from_file(path)
		if player.stream:
			if practice:
				if player.stream.get_length()<card.cues.back()[0]+.45:
					player.stream=null
					return
				cues=card.cues
			player.stream.loop=false
			player.play()
			return
	if not practice:stop()

func stop():
	queue.clear()
	cues=[]
	player.stop()
	player.stream=null
	if paused_title:world.music.stream_paused=false
	paused_title=false
