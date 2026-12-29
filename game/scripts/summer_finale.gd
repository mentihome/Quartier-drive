extends RefCounted

# Final concert. Roles are public indices, independent of profiles and files.
const Songs=preload("res://scripts/setlist.gd")
var medal:Node3D
var lead:=0
var partner:=1
var paused_title:=false
var spoken:=""

func shortlist(s)->Array:
	var cast:=[]
	var ranks:={}
	for i in 6:
		if i==s.w.selected or s.g.tips.bond(s.g,i).get("hurt",false):continue
		ranks[i]=s.g.greetings.score(s,s.w.selected,i)+int(s.state.friends.get(str(i),0))+(2 if i in s.state.team else 0)
		cast.append(i)
	cast.sort_custom(func(a,b):return ranks[a]>ranks[b] if ranks[a]!=ranks[b] else a<b)
	# Never gate the ending on repairing a friendship.
	return [-1] if cast.is_empty() else cast.slice(0,3)

func offer(s,slot:int,select_song:bool):
	var step:Dictionary=s.registry.entries[int(s.state.step)]
	var body:String=step.dialog+"\n"+s.stage_size+" · "+Songs.program(s)
	if slot>0:body+=" · Nr. %02d"%slot
	var buttons:=[]
	for i in shortlist(s):
		var label:String="Solo auftreten" if i<0 else "Mit "+s.w.profiles[i].name+" auftreten"
		buttons.append([label,start.bind(s,s.w.selected,i,slot)])
	if select_song:buttons.append(["Song auswählen",s.g.activity.playlist.bind(1)])
	s.g._open_dialog("Eine Bühne für alle",body,buttons)

func start(s,role:int,other:int,slot:int):
	var g=s.g
	if not g.dialog_open or s.current()[0]!="M27" or s.dark() or s.film.scene_id!="":return
	if role!=s.w.selected or other not in shortlist(s) or s.state.rewarded.has("M27"):return
	g.close_dialog()
	var prior:Dictionary=s.state
	var skills:Dictionary=g.skills
	var reputation:int=g.reputation
	s.state=prior.duplicate(true)
	g.skills=skills.duplicate()
	g.skills["party"]=int(skills.get("party",0))+1
	g.reputation+=3
	s.practice("party")
	s.state.choices["M27-lead"]=role
	s.state.choices["M27-duet"]=other
	s.record_step(s.current(),"game","party")
	if not g.save_progress():
		s.state=prior
		g.skills=skills
		g.reputation=reputation
		return
	s.refresh()
	play(s,slot)

func replay(s):
	if not s.g.dialog_open or s.current()[1]!="free" or s.film.scene_id!="":return
	s.g.close_dialog()
	play(s,0)

# V2 JSON loads integral role indices as floats.
func _role(value:Variant,minimum:int,fallback:int)->int:
	if (value is int or value is float) and value>=minimum and value<=5 and value==floor(value):
		return int(value)
	return fallback

func play(s,slot:int):
	var choices:Dictionary=s.state.choices
	lead=_role(choices.get("M27-lead"),0,s.w.selected)
	partner=_role(choices.get("M27-duet"),-1,(lead+1)%6)
	if partner==lead:partner=(lead+1)%6
	# The local title may continue if the setlist has no authorised recordings.
	s.g.activity.audio.play(s,slot,Songs.Mode.LISTEN)
	s.film.play("C16")

func pause_title(f,pause:bool):
	var music=f.world.music
	if pause and music.playing and not music.stream_paused:
		music.stream_paused=true
		paused_title=true
	elif not pause and paused_title:
		music.stream_paused=false
		paused_title=false

func clear():
	spoken=""
	if is_instance_valid(medal):
		medal.hide()
		medal.queue_free()
		medal=null

func _award(f,won:bool):
	var table:Vector3=f._p(-32,8)
	var base:=table+Vector3(-.56,.865,0)
	var t:float=f._beat(0,4.4)
	if won:
		f.story.cup.position=base
		f.story.cup.show()
		f._shot(base+Vector3(-.4+.56*t,.51-.18*t,1.4-.14*t),base+Vector3.UP*.24,35)
	else:
		if not is_instance_valid(medal):
			medal=preload("res://world/summer/medal.gd").new()
			f.world.add_child(medal)
		medal.show()
		medal.position=base+Vector3(0,0,.11)
		f._shot(base+Vector3(-.22+.28*t,.58,.48-.11*t),base+Vector3(0,0,.051),40)

# Keep the same speaker on the same side of the cut. The two voice
# roles can be performing together, split between stage and lawn, or both
# in the audience. Never replace a local recording with a different actor.
const SPEAKERS := [2, 4]
const LAWN := [Vector2(-31.09, -4), Vector2(-29.61, -4)]

func _on_stage(role:int) -> bool:
	return role == lead or role == partner

func _aside(f, reply:bool):
	var centre:Vector3 = f._p(-31, 1)
	var pair:Vector3 = f._p(-30.35, -4)
	var split := _on_stage(2) != _on_stage(4)
	f.stage_duet(lead, partner)
	for i in SPEAKERS.size():
		var role:int = SPEAKERS[i]
		var clip := "Talk" if i == int(reply) else "Idle"
		if _on_stage(role):
			# Preserve the microphone grip and mark set by stage_duet.
			f.actors["adult"+str(role)].staged_clip = clip
		else:
			f._pose("adult"+str(role), LAWN[i].x, LAWN[i].y, centre if split else pair, .35, clip)
	var host = f.actors.adult2
	var guest = f.actors.adult4
	host.staged_partner = guest.skeleton
	guest.staged_partner = host.skeleton
	var speaker = guest if reply else host
	if _on_stage(SPEAKERS[int(reply)]):
		# Approach from the open side of the stand, clear of the capsule.
		var focus:Vector3 = speaker.position + Vector3.UP * .58
		f._shot(focus + Vector3(-.66, .22, -1.65), focus, 36)
	elif split:
		var focus:Vector3 = speaker.position + Vector3.UP * .61
		f._shot(focus + Vector3(.47, .31, 1.55), focus, 36)
	elif reply:
		f._shot(pair+Vector3(-.82,1.56,1.04),pair+Vector3(.64,1.43,0),35)
	else:
		f._shot(pair+Vector3(1.52,1.51,1.82),pair+Vector3(-.59,1.37,0),37)
	return speaker

func _dance(f):
	var centre:Vector3=f._p(-31,1)
	f.stage_duet(lead,partner)
	# Keep the west lane clear for the stage ramp and the trampoline.
	var marks:=[Vector2(-31.31,-3.42),Vector2(-30.25,-2.85),Vector2(-28.41,-3.04),
		Vector2(-29.39,-2.54),Vector2(-27.59,-2.68),Vector2(-26.72,-3.15)]
	for i in marks.size():
		var p:Vector2=marks[i]
		var seated:=i in [0,2]
		f._pose("child"+str(i),p.x,p.y,centre,0. if seated else .8,"Gesture" if i==0 else ("Idle" if seated else "Dance"))
	var n:=0
	for i in 6:
		if _on_stage(i):continue
		if i in SPEAKERS:
			var mark:Vector2 = LAWN[SPEAKERS.find(i)]
			f._pose("adult"+str(i),mark.x,mark.y,centre,.8,"Dance")
			continue
		f._pose("adult"+str(i),-30.82+n*1.16,-4.96+.21*(n%2),centre,.8,"Dance" if n%2==0 else "Gesture")
		n+=1

func sample(f):
	var s=f.story
	var lines:Dictionary=s.registry.entries.back().replies
	var choices:Dictionary=s.state.choices
	var at:float=f.elapsed
	var centre:Vector3=f._p(-31,1)
	s.cup.hide()
	if is_instance_valid(medal):medal.hide()
	if at<4.4:
		var won:bool=s.state.get("champion",true)
		_award(f,won)
		f.caption.text=lines.champion if won else lines.medal
	elif at<7.7:
		var grill:Vector3=f._p(-28,-13)
		f._pose("adult3",-28.9,-13,grill,.65,"Talk")
		f._pose("adult5",-27.1,-13.45,grill,.3,"Gesture")
		f._shot(grill+Vector3(.68-.83*f._beat(4.4,3.3),1.76,3.1),grill+Vector3.UP,46)
		f.caption.text=lines.help if s.state.help else lines.grill
	elif at<11.5:
		var table:Vector3=f._p(-32,8)
		f._pose("adult1",-32,7.18,table,.45,"Talk")
		f._shot(table+Vector3(.95-.69*f._beat(7.7,3.8),1.38,2.18),table+Vector3.UP*1.16,39)
		var reply:String={"Benefizfest":lines.benefit,"Arbeitseinsatz":lines.work,"Entschuldigung":lines.peace}.get(choices.get("M20-council",""),"")
		f.caption.text=(lines.cash if choices.get("M20-cash")==true else lines.spare)+" "+reply
	elif at<15.7:
		f.stage_duet(lead,partner)
		var t:float=f._beat(11.5,4.2)
		f._shot(centre+Vector3(-1.18+1.58*t,2.23,-3.4+.25*t),centre+Vector3(-.14,1.78,0),41)
		f.caption.text=s.stage_size+" · "+Songs.program(s)
	elif at<20.3:
		var reply:=at>=18.9
		var speaker = _aside(f,reply)
		var key:="C16.no" if reply else "C16.space"
		var line:String=lines.no if reply else lines.space
		var voice=f.world.speech
		if spoken!=key:
			spoken=key
			voice.show_line(key,speaker,f.caption,line)
		else:
			f.caption.text=voice.subtitle if voice.cue==key else line
	else:
		if spoken!="":
			f.world.speech.cancel()
			spoken=""
		_dance(f)
		if at<22.55:
			var t:float=f._beat(20.3,2.25)
			f._shot(centre+Vector3(.41+t,1.78,-1.47),centre+Vector3(.76,.83,-4.9),56)
		elif at<24.3:
			var t:float=f._beat(22.55,1.75)
			f._shot(centre+Vector3(1.25-.68*t,3.55+.52*t,-9.35-.66*t),centre+Vector3(1.18,1.02,-2.4),56)
		else:
			# Return to the local theme for the credits, if installed.
			if s.g.activity.audio.paused_title:s.g.activity.audio.stop()
			var tree:Vector3=f._p(-24,-10)
			var t:float=f._beat(24.3,3.2)
			f._shot(tree+Vector3(-4.6+t,4.38+t,-9),tree+Vector3.UP*(4.48+t),49)
			f.title.text="N E I G H B O R S"
			f.caption.text="United by the Fence   ·   Geschichte von Dot   ·   Danke fürs Spielen!"
