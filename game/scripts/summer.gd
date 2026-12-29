extends Node
const Case=preload("res://scripts/festival_case.gd")
const Cup=preload("res://scripts/cup.gd")
var g:Node
var w:Node3D
var state:Dictionary={
	"step":0,"seen":[],"team":[],"ledger":[],"wallet":[100,100,100,100,100,100],"club":250,
	"day":1,"minutes":510,"night":"off","rewarded":{},"experience":{},"friends":{},
	"strip":"","badge":"","help":false,"unity":0,"rival":0,"choices":{},"owned":-1
}
var patrol := preload("res://scripts/night_watch.gd").new()
var finale := preload("res://scripts/summer_finale.gd").new()
var film := preload("res://scripts/story_film.gd").new()
var registry := preload("res://scripts/story_registry.gd").new()
# Existing item handling also reads STEPS when a carried object has been put down.
var STEPS: Array = []
var lamps:Array=[]
var sun:DirectionalLight3D
var env:Environment
var built:=false
var signboard:Label3D
var smoke:Node3D
var beacon:OmniLight3D
var night_actor:Node3D
var seconds:=0.0
var grill_index:int
var garage:int
var old_dark:=-1
var letter:Node3D
var lawn:Array=[]
var leaves:Array=[]
var officer:Node3D
var bag:Node3D
var stage_size:=""
var cup:Node3D
var stand:Node3D
var police_timer:=0.0
var handover_pending:=false

func setup(life:Node) -> void:
	g=life
	registry.load_data()
	STEPS=registry.steps
	w=g.world
	sun=w.find_children("*","DirectionalLight3D",false,false)[0]
	env=w.find_children("*","WorldEnvironment",false,false)[0].environment
	var names:Array=[]
	if not g.Saves.benchmark and FileAccess.file_exists("res://world/private_profiles.json"):
		var data=JSON.parse_string(FileAccess.get_file_as_string("res://world/private_profiles.json"))
		if data is Array:names=data
	for i in 12:
		var n:Dictionary=w.npcs[i]
		n.id=("adult"+str(i)) if i<6 else ("child"+str(i-6))
		if i<names.size(): n.name=str(names[i])
		n.label.text="• "+n.name
		n.home=n.base
	# Keep the two walking circles clear of the picnic benches and of each other.
	w.npcs[0].home=Vector2(-22.5,-5.85)
	w.npcs[8].home=Vector2(-20.25,-4.85)
	# The east wing is built in M12. Leave room for it from day one so
	# the child can finish the same walk after the stage choice.
	w.npcs[7].home=Vector2(-24.14,2.72)
	w.npcs[7].radius=.8
	# Use separate sections along the 2.70 m footway at the workshop.
	# Their phases can diverge when one adult is rehearsing on stage.
	w.npcs[4].radius=.85
	w.npcs[8].radius=.19
	w.npcs[10].radius=.65
	w.npcs[11].radius=.65
	w.npcs[10].home=Vector2(-12.92,-5.48)
	w.npcs[11].home=Vector2(-12.41,-3.23)
	garage=g.doors.size()
	for entry in [["Garage · Trikots",-2,-72],["Schuppen",-9,-48]]:
		var p:Vector3=w._ground_point(entry[1],entry[2])
		g.doors.append({"pos":p,"name":entry[0],"label":g._label3(entry[0],p+Vector3.UP*2.3)})
	# Meet in front of the stairs. The old band marker was under the left wing, behind the handrail.
	for a in [["shop","Quartierladen",-14,-34],["leaves","Laub sammeln",-40,-14],["pass","Pass",-41,0],["dribble","Dribbling",-45,0],["shoot","Schuss",-49,0],["gate1","Start",-20,-20],["gate2","Slalom",-31,-14],["gate3","Ziel",-38,-5],["tree2","Schatzsuche",-28.5,5.5],["band","Bandprobe",-31,-4.7],["dance","Tanzfläche",-34,-6],["watch","Nachtwache",-8,-78]]:
		var p:Vector3=w._ground_point(a[2],a[3])
		g.destinations.append({"pos":p,"name":a[1],"id":a[0],"label":g._label3(a[1],p+Vector3.UP*1.7)})
		if a[0] in ["leaves","pass","dribble","shoot","band","dance"]:
			g.activity.names[a[0]]=a[1]
			g.activity.instructions[a[0]]=g.football.INSTRUCTIONS.get(a[0],"Vier Einsätze treffen · Drücke bei 55 bis 80 Prozent.")
		if a[0].begins_with("gate"):
			g.course.flags[a[0]]=[
				w._box(p+Vector3.UP,Vector3(.08,2,.08),Color.WHITE),
				w._box(p+Vector3(.38,1.8,0),Vector3(.75,.4,.05),Color.CORAL)]
	g._make_item("ball","Trainingsball",w._ground_point(-12,-28,.135),Vector3.ONE*.25,Color.WHITE,"outside")
	g._make_item("kit","Trikotkiste",Vector3(-90,180.3,-3),Vector3(.7,.55,.48),Color.TEAL,"room4")
	g._make_item("pot","Blumentopf",Vector3(-90,180.3,-3),Vector3(.5,.54,.5),Color.PERU,"room5")
	grill_index=g.items.size()
	g._make_item("bowl","Kleine Grillschale",Vector3.ZERO,Vector3(.86,.55,.86),Color("#41414b"),"stock")
	var bowl:=CylinderMesh.new()
	bowl.top_radius=.48
	bowl.bottom_radius=.24
	bowl.height=.5
	g.items.back().node.get_child(0).mesh=bowl
	letter=preload("res://world/summer/invitation.gd").new()
	w.add_child(letter)
	letter.position=w._ground_point(-25,-10,1.4)
	for i in 4:
		var row:=Node3D.new()
		w.add_child(row)
		lawn.append(row)
		for j in 14:
			w.detail.shape(row,w._ground_point(-51.5+j,-18.25+i*5.5,.04),Vector3(1.02,.05,5.5),Color("#8da956") if i%2 else Color("#638b42"),false)
		var pile:=Node3D.new()
		w.add_child(pile)
		leaves.append(pile)
		for j in 12:
			w.detail.shape(pile,w._ground_point(-40+cos(j)*.7,-17+i*1.3+sin(j)*.48,.11),Vector3(.36,.13,.23),Color("#b36e30") if j%2 else Color.GOLDENROD,true)
	officer=g.Avatar.new()
	officer.setup({"shirt":"#1f3676","pants":"#132548"})
	w.add_child(officer)
	var badge:=Label3D.new()
	badge.text="POLIZEI"
	badge.position.y=1.2
	badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	officer.add_child(badge)
	cup=preload("res://world/summer/trophy.gd").new()
	w.add_child(cup)
	cup.position=w._ground_point(-22,-13,1)
	stand=Node3D.new()
	w.add_child(stand)
	stand.position=w._ground_point(-24,-10.65)
	w.detail.shape(stand,Vector3.UP*.43,Vector3(.51,.86,.51),Color("#855e40"),false)
	w.detail.shape(stand,Vector3.UP*.89,Vector3(.64,.07,.64),Color("#462e1c"),false)
	var blue:=Color("#1876e6")
	w.detail.shape(stand,Vector3(.26,.64,0),Vector3(.025,.075,.34),blue,false)
	for side in [-1,1]:
		w.detail.shape(stand,Vector3(.265,.64+side*.055,-.155),Vector3(.025,.065,.19),blue,false)
		stand.get_child(-1).rotation.x=-side*.73
	signboard=g._label3("",w._ground_point(-54,-10,3.8))
	for v in [Vector2(-10,-70),Vector2(-12,-32),Vector2(-13,-5),Vector2(-24,-10),w.terrace.CENTER]:
		var lamp:=OmniLight3D.new()
		w.add_child(lamp)
		lamp.position=w._ground_point(v.x,v.y,3)
		lamp.light_color=Color("#ffd19b")
		lamp.omni_range=16
		lamp.light_energy=3
		lamps.append(lamp)
	night_actor=g.Avatar.new()
	night_actor.setup({"shirt":"#496984","hair":"#233141"})
	w.add_child(night_actor)
	night_actor.position=w._ground_point(-6,-80,.76)
	smoke=preload("res://scripts/festival_smoke.gd").new()
	w.add_child(smoke)
	smoke.setup(self)
	beacon=OmniLight3D.new()
	w.add_child(beacon)
	add_child(film)
	film.setup(self)
	beacon.omni_range=12

func current() -> Array:
	return STEPS[int(state.step)] if state.step<STEPS.size() else ["Frei","free","fest","Sommerfest · Freies Spiel und weitere Turniere"]

func dark() -> bool:
	return state.minutes>=1200

func prompt() -> String:
	if handover_pending:return "N03 · In Aufträge die Übergabe erneut speichern."
	if dark() and state.night=="called": return "N03 · Die Spiel-Polizei ist unterwegs."
	if dark():
		var clue:=patrol.prompt()
		if not clue.is_empty():return clue
		return "N03 · "+(registry.report.prompt if state.night=="hint" else "Nachtwache · Im Auftragsbuch bis morgen schlafen.")
	var a:=current()
	if Case.pending(self):return Case.prompt(self)
	var extra:=""
	if a[1]=="meet": extra=" %d/2"%state.seen.size()
	if a[1]=="invite": extra=" %d/3"%state.team.size()
	if a[1]=="cup": extra=" %d/3"%state.get("rounds",0)
	var message:String=a[3]
	if a[2].begins_with("child"): message=message.replace("{npc}",w.npcs[6+int(a[2].right(1))].name)
	return a[0]+" · "+message+extra

func captain_line(mission:String) -> String:
	var decision=state.choices.get("M10-find")
	for i in STEPS.size():
		if STEPS[i][0]==mission:
			return registry.entries[i].get("replies",{}).get(decision,"")
	return ""

func destination(id:String) -> Vector3:
	for d in g.destinations:
		if d.id==id: return d.pos
	return Vector3.ZERO

# Keep the last step of a conversation approach clear of feet and
# wheelchair footrests. Only limit motion into the current speaker.
# A sidestep or a step away remains fully controlled by the player.
func approach_actor():
	if g.zone!="outside":return null
	if dark():return patrol.guard
	var id:String=current()[2]
	if id not in ["child0","child1"]:return null
	var actor=w.npcs[preload("res://scripts/characters.gd").IDS.find(id)].node
	return actor if actor.visible else null

func approach_speaker(velocity:Vector2,dt:float)->Vector2:
	if velocity.is_zero_approx():return velocity
	var actor=approach_actor()
	if not actor:return velocity
	var to:Vector3=actor.global_position-w.player.global_position
	var offset:=Vector2(to.x,to.z)
	var distance:=offset.length()
	if distance>2. or distance<.001:return velocity
	var axis:=offset/distance
	var room:=1.16 if actor.chair else 1.
	var speed:=maxf(0.,distance-room)/maxf(.001,dt)
	return velocity-axis*maxf(0.,velocity.dot(axis)-speed)

func objective_id()->String:
	if Case.pending(self) and not dark():return Case.goal(self)
	return current()[2]

func target() -> Vector3:
	if g.course.riding:return g.course.goal()
	if dark():
		if g.zone!="outside":return Vector3(-90,180.7,4.5)
		var place:=patrol.target()
		return place if place.is_finite() else destination("watch")
	if current()[1]=="bring" and g.held<0:
		for it in g.items:
			if it.id==STEPS[int(state.step)-1][2]:
				if it.zone==g.zone: return it.node.position
				if g.zone=="outside": return g.doors[int(it.zone.right(1))].pos
	var a:=current()
	var key:String=objective_id()
	if g.zone!="outside":
		for it in g.items:
			if it.id==key and it.zone==g.zone and g.held<0: return it.node.position
		return Vector3(-90,180.7,4.5)
	if key=="adult":
		var used:Array=state.seen if a[1]=="meet" else state.team
		for i in 6:
			if i!=w.selected and i not in used: return w.npcs[i].node.position
	if key.begins_with("child"): return w.npcs[6+int(key.right(1))].node.position
	if key=="shed": return g.doors[5].pos
	for it in g.items:
		if it.id==key:
			if it.zone.begins_with("room"): return g.doors[int(it.zone.right(1))].pos
			return it.node.position
	return destination(key)

func book(id:String,amount:int,account:int,label:="") -> bool:
	if state.rewarded.has(id): return false
	var balance:int=state.club if account<0 else state.wallet[account]
	if balance+amount<0: return false
	if account<0: state.club=balance+amount
	else: state.wallet[account]=balance+amount
	state.rewarded[id]=true
	state.ledger.append("%s  %+d QF · %s"%[id if label.is_empty() else label,amount,"FC" if account<0 else w.profiles[account].name])
	return true

func event(action:String,value:Variant=null,fixture:Dictionary={},score:=Vector2i.ZERO) -> void:
	var a:=current()
	if dark() or action!=a[1] or action=="free" or a[0]=="M27": return
	var entry:Dictionary=registry.entries[int(state.step)]
	if entry.has("choices") and not entry.choices.has(value): return
	if action in ["game","pick"] and value!=a[2]: return
	if action=="bring" and value!=STEPS[int(state.step)-1][2]: return
	if action in ["invite","meet"]:
		var group:Array=state.team if action=="invite" else state.seen
		if not value is int or value<0 or value>=6 or value==w.selected or value in group: return
		group.append(value)
		state.friends[str(value)]=1+int(state.friends.get(str(value),0))
		if group.size()<(3 if action=="invite" else 2):
			g.save_progress()
			return
	if action in ["cup","final"]:
		if not value is bool or not Cup.record(self,fixture,value,score):return
		if action=="cup" and state.rounds<3:
			g.save_progress()
			return
	if action=="check":
		if a[2]=="gate1": state.clock=0.0
		if a[2]=="gate3":
			state.best=minf(state.clock,state.get("best",state.clock))
			book("M05-Garage-Cup",10,w.selected)
			g.notify("Garage-Cup · %.1f s · +10 QF" % state.best)
	if action=="game" and value in ["pass","dribble","shoot"]:
		practice({"pass":"Teamspiel","dribble":"Ausdauer","shoot":"Technik"}[value])
	if action=="match":
		state.choices["contact-tal-kicker"]=true
		if value: book(a[0]+"-Sieg",25,w.selected)
	if action=="bring":
		for it in g.items:
			if it.id==value: it.done=true
	if action=="strip": state.strip=value
	if action=="badge": state.badge=value
	if action=="help":
		state.help=value=="Zusammen"
		if state.help: state.unity+=2
		else: practice("Handwerk")
	if action=="council":
		if Case.pending(self):return
		Case.council(self,value)
	if action=="clue": practice("Spurensuche")
	if action=="find": state.rival=0 if value=="Versöhnen" else 1
	record_step(a,action,value)
	refresh()
	g.save_progress()
	if action=="goals": film.play("C03")
	if action=="missing": film.play("C05")
	if action=="find": film.play("C06")
	if a[0]=="M17":film.play("C09")
	if action=="lights":film.play("C10")

func record_step(a:Array,action:String,value:Variant):
	state.choices[a[0]+"-"+action]=value
	state.step+=1
	if current()[0]!=a[0] and book(a[0],5,-1):
		g.reputation+=10
		g.notify(a[0]+" geschafft · +10 Ruf · +5 QF Clubkasse")

# The festival provides this portion. Use the same practice, reputation
# and mission receipt as the house activity, in a single recoverable write.
func festival_portion()->bool:
	var a:=current()
	if not g.ice or not g.ice.festival() or not g.ice.guest.ready_to_serve():return false
	if dark() or a[0]!="M16" or a[1]!="game" or a[2]!="gelato" or state.rewarded.has("M16"):return false
	var prior:=state
	var skills:Dictionary=g.skills
	var reputation:int=g.reputation
	state=state.duplicate(true)
	g.skills=skills.duplicate()
	g.skills["gelato"]=int(skills.get("gelato",0))+1
	g.reputation+=3
	practice("gelato")
	record_step(a,"game","gelato")
	if not g.save_progress():
		state=prior
		g.skills=skills
		g.reputation=reputation
		return false
	refresh()
	return true

func practice(key:String) -> void:
	var id:String=str(w.selected)
	if not state.experience.has(id): state.experience[id]={}
	state.experience[id][key]=int(state.experience[id].get(key,0))+1

func _pay_lawn_once() -> bool:
	# Godot restores JSON numbers as floats. Older saves may already have paid
	# under either "Tag 1" or "Tag 1.0". Keep the ledger intact.
	var payment_id := "Rasen · Tag %d" % int(state.day)
	if state.rewarded.has(payment_id+".0"):
		return false
	return book(payment_id,35,w.selected)

func skill(key:String) -> void:
	practice(key)
	if key=="garden" and _pay_lawn_once(): g.notify("Rasen gemäht · +35 QF")
	event("game",key)

func refresh() -> void:
	letter.visible=state.step==0
	stand.visible=state.step>=21 and state.step<28
	cup.visible=(state.step>=10 and state.step<21) or (state.step>=27 and state.get("champion",true))
	cup.position=w._ground_point(-28.5,5.5,.015) if current()[0]=="M10" else w._ground_point(-22,-13,1)
	officer.visible=dark() and state.night in ["called","done"]
	officer.position=w._ground_point(-7,-87+minf(10,police_timer*3) if state.night=="called" else -77.,.76)
	if stage_size=="" and state.choices.has("M12-build"):
		stage_size=state.choices["M12-build"]
		w.detail.stage(-31,1)
		# M12 keeps its delivery point. Once the rails exist, operate the
		# lights from the audience side, in direct reach of the dance floor.
		for spot in g.destinations:
			if spot.id != "stage": continue
			spot.pos = w._ground_point(-29.35, -4.15)
			spot.name = "Bühne · Lichtshow"
			spot.label.text = spot.name
			spot.label.position = spot.pos + Vector3.UP * 2
		if stage_size=="Grosse Bühne":
			for x in [-35,-27]: w._box(w._ground_point(x,1,.4),Vector3(3,.8,3.6),Color.SADDLE_BROWN,true)
	if stage_size!="":
		w.detail.dressing.dress_show(w._ground_point(-31,1),g.activity.Setlist.tier(self))
		var till=w.detail.dressing.till
		till.visible=current()[0] not in ["M19","M20"]
	for i in 4:
		lawn[i].visible=state.step>=12
		leaves[i].visible=state.step<13
	var ready_pitch:bool=state.step>=14
	if ready_pitch and not built:
		w.detail.pitch()
		built=true
	var display:String="NEIGBOURS FC  ·  "+str(state.badge)+"  "+str(state.strip)
	if state.has("champion"): display+="  ·  "+("Pokal" if state.champion else "Medaille")
	signboard.text=display if state.badge!="" else ""
	signboard.modulate=Color.GOLD if state.strip=="Gold" else Color.SKY_BLUE
	smoke.alert(current()[0]=="M19")
	beacon.position=smoke.position+Vector3.UP*.43 if smoke.visible else w._ground_point(-31,1,3)
	beacon.omni_range=4.5 if smoke.visible else 12.
	beacon.visible=smoke.visible or state.choices.has("M18-lights")
	beacon.light_color=Color.ORANGE_RED if smoke.visible else (Color.PURPLE if state.choices.get("M18-lights")=="Violett" else Color.TEAL)
	beacon.light_energy=1.55 if smoke.visible else 6.
	var night:=dark()
	old_dark=int(night)
	sun.light_energy=.13 if night else 1.1
	env.ambient_light_energy=.29 if night else .72
	env.background_color=Color("#152641") if night else Color("#b6c3cb")
	for l in lamps: l.visible=night
	night_actor.visible=night and state.night=="hint"
	if dark() and state.night in ["hint","called"]:
		if not bag:
			bag=preload("res://world/summer/club_bag.gd").new()
			w.add_child(bag)
		bag.carry(night_actor if night_actor.visible else officer)
	elif bag:bag.release()
	for i in 12:
		var n:Dictionary=w.npcs[i]
		n.node.visible=not night and i!=w.selected and (i<6 or not smoke.visible)
		n.base=n.home
		if state.help and current()[0]=="M03" and i in [2,4,5]: n.base=Vector2(-45+i,-6)
		if i in state.team: n.label.text="FC · "+n.name
	patrol.refresh(self)
	g._refresh_visibility()

func tick(dt:float) -> void:
	if g.activity.active and current()[1]=="game" and current()[2]==g.activity.kind:
		for i in 4:
			if g.activity.kind=="garden": lawn[i].visible=i<g.activity.hit_count
			if g.activity.kind=="leaves": leaves[i].visible=i>=g.activity.hit_count
	if g.dialog_open or g.football.active or g.activity.active: return
	if bag and bag.visible and state.night=="done":bag.release()
	if dark() and patrol.lamp and patrol.lamp.visible:patrol.lamp.advance(dt)
	if dark() and state.night=="called" and not handover_pending:
		police_timer+=dt
		officer.position=w._ground_point(-7,-87+minf(10,police_timer*3),.76)
		officer.animate(dt,3)
		bag.carry(officer,true)
		if police_timer>=3.4: handover()
	if current()[0]=="M05" and state.has("clock"): state.clock+=dt
	seconds+=dt
	if seconds>=6:
		seconds=0
		var limit:=1439 if dark() else 1199
		if state.minutes<limit:
			state.minutes+=1
		elif g.linen:
			g.linen.Order.capped_minute(state)
			g.linen.drawn=-1
	if old_dark!=int(dark()): refresh()

func clock_text() -> String:
	return "%02d:%02d   ·   %s   %d QF   ·   FC %d QF"%[int(state.minutes/60),int(state.minutes)%60,w.profiles[w.selected].name,state.wallet[w.selected],state.club]

func time_jump() -> void:
	if state.night=="called":return
	var day:int=state.day
	var minutes:int=state.minutes
	var night:String=state.night
	if dark():
		state.day+=1
		state.minutes=480
	else:
		state.minutes=1260
		if state.night=="off": state.night="hint"
	g.close_dialog()
	if not g.save_progress():
		state.day=day
		state.minutes=minutes
		state.night=night
		return
	refresh()
	if dark() and not state.has("patrol") and state.night=="hint":
		g.notify("N02 · "+registry.patrol.prompt)

# The choice stays immediate even if the player skips the exchange or
# a recording is absent. Only the next line waits for playback.
func _ask_about_letter(i:int, entry:Dictionary) -> void:
	var npc:Dictionary = w.npcs[i]
	var reply:String = entry.reply.replace("{line}",entry.speakers[npc.id])
	var role := "adult"+str(w.selected)
	event("meet",i)
	g._speak(i,reply,[["Weiter",g.close_dialog]])
	var title:Label = g.dialog_box.get_child(0)
	var text:Label = g.dialog_box.get_child(1)
	var respond := func():
		title.text = npc.name
		w.speech.show_line("M01.reply."+npc.id,npc.node,text,reply)
	if w.speech.show_line("M01.ask."+role,w.avatar,text,entry.question,respond):
		title.text = w.profiles[w.selected].name
	else:
		respond.call()

func talk(i:int) -> bool:
	var a:=current()
	if dark() or a[1]=="free": return false
	var entry:Dictionary=registry.entries[int(state.step)]
	var n:Dictionary=w.npcs[i]
	if i<6 and a[1] in ["meet","invite"]:
		var group: Array=state.seen if a[1]=="meet" else state.team
		if i in group:
			var reminder := "Dr Brief? Dä hesch mir scho zeigt." if a[1]=="meet" else "I bi scho im Team!"
			g._speak(i,reminder+" Frag no öpper angers.",[["Witeri Frage",func(): g.talk(i,true)]])
			return true
		if a[1]=="meet":
			g._speak(i,entry.get("dialog","Hoi!"),[[entry.question,_ask_about_letter.bind(i,entry)],
				["Witeri Frage",func(): g.talk(i,true)]])
			w.speech.show_line("M01.hello."+n.id,n.node,g.dialog_box.get_child(1),entry.get("dialog","Hoi!"))
			return true
		var line:String=entry.speakers[n.id]
		g._speak(i,entry.get("dialog","Hoi!"),[[entry.question,func():
			event(a[1],i)
			g._speak(i,entry.reply.replace("{line}",line),[["Weiter",g.close_dialog]])
		],["Witeri Frage",func(): g.talk(i,true)]])
		return true
	if n.id==a[2] and a[1] in ["plan","colour","clue"]:
		var answer:String=entry.dialog
		g._speak(i,answer,[["I merke mir das",func(): event(a[1]); g.close_dialog()]])
		return true
	return false

func choose(a:Array,value:String) -> void:
	g.close_dialog()
	if current()!=a: return
	event(a[1],value)

func interact(id:String) -> bool:
	if id=="shop":
		var stock:Array=[]
		if state.owned<0:stock.append(["Grillschale kaufen · 80 QF",purchase])
		if not owns_shoes():stock.append(["Laufschuhe kaufen · 45 QF",buy_shoes.bind(w.selected)])
		stock.append(["Mein Inventar",inventory])
		g._open_dialog("Quartierladen · %d QF"%state.wallet[w.selected],
			"Die Grillschale kannst du draussen aufstellen. Laufschuhe erhöhen dein Sprinttempo im Quartier. Beim Fussball gelten für alle dieselben Regeln.",stock)
		return true
	if dark():
		if id=="watch" and state.night=="hint":
			g._open_dialog("N03 · "+registry.report.title,registry.report.dialog,[[registry.report.choice,report]])
		else: g.notify(prompt())
		return true
	if Case.interact(self,id):return true
	var a:=current()
	if id=="gelato" and g.ice and g.ice.festival():
		g.notify("Lege zuerst den Gegenstand ab." if g.held>=0 else "M16 · Zum rosa Ring und die gewünschte Sorte wählen. Das Fest spendiert die Glace.")
		return true
	if id=="wash" and a[1]=="game" and a[2]==id:
		g._open_dialog("Die Wäscheleine","Ein dreieckiges Stück Stoff flattert zwischen zwei Tüchern. Was passt zum Pfeil am Sockel?",[
			["Blauen Festwimpel abnehmen",func(): g.close_dialog(); skill("wash")],
			["Rotes Handtuch prüfen",func(): g.close_dialog(); g.notify("Der Pfeil war blau. Schau noch einmal hin.")]])
		return true
	if a[2]!=id: return false
	if a[1]=="free": return false
	var entry:Dictionary=registry.entries[int(state.step)]
	if a[1] in ["cup","final","match"]:
		if g.held>=0: g.notify("Zuerst ablegen."); return true
		if id=="bus":
			var game:=Cup.fixture(self)
			g._open_dialog("Trubschachen · "+game.title,Cup.preview(self,game),[
				["Anpfiff · 3 gegen 3",func():
					g.close_dialog()
					if not dark() and game==Cup.fixture(self):
						g.football.start(true,game.rival,"",true)]])
		else:
			g._open_dialog("Derby",prompt(),[["Anpfiff",func(): g.close_dialog(); g.football.start(false,0,"",true)]])
		return true
	if not entry.has("choices"): return false
	var buttons:Array=[]
	for opt in entry.choices: buttons.append([entry.choices[opt],choose.bind(a,opt)])
	var body:String=entry.get("dialog",prompt())
	if a[0]=="M05" and id=="gate1":
		buttons[0][0]="Zu Fuss starten"
		buttons.append(["Trottinett starten",g.course.start])
		g._open_dialog("M05 · Garage-Cup","Zu Fuss den Fahnen folgen oder mit dem Trottinett durch vier goldene Tore fahren. Lenken mit WASD oder links ziehen. Loslassen bremst. Richtzeit 8 Sekunden.",buttons)
		return true
	if a[1]=="council":
		body+="\n"+("Die Spiel-Polizei hat die Kasse gefunden. +30 QF für den FC." if state.choices.get("M20-report")=="Belege" else "Wir starten mit einer Ersatzkasse.")
		body+="\nArbeit stärkt den Zusammenhalt. Das Benefizfest bringt %d QF. Eine Entschuldigung gibt 5 Ruf."%(10+2*g.activity.Setlist.count(self))
	if a[1]=="build" and state.choices.get("M11-invited")==true:
		body+="\nDie Tal-Kicker sind eingeladen und helfen beim Aufbau."
	g._open_dialog(a[0]+" · "+("Der Brief unter dem Baum" if a[1]=="read" else "Quartier-FC"),body,buttons)
	return true

func owns_shoes()->bool:
	return state.rewarded.get("Laufschuhe-%d"%w.selected,false)==true

func wears_shoes()->bool:
	return owns_shoes() and state.choices.get("shoes-%d"%w.selected)==true

# book() records a unique receipt only after a successful debit. Keep its
# undo local to the synchronous write, before another activity can book.
func undo_debit(receipt:String,buyer:int,before:Variant):
	state.wallet[buyer]=before
	state.rewarded.erase(receipt)
	state.ledger.pop_back()

func buy_shoes(buyer:int):
	g.close_dialog()
	if buyer!=w.selected:return
	var receipt:="Laufschuhe-%d"%buyer
	var balance=state.wallet[buyer]
	if not book(receipt,-45,buyer):
		g.notify("Kein Kauf · Guthaben und Inventar prüfen.")
		return
	if not store_shoes(buyer,true):
		undo_debit(receipt,buyer,balance)
		return
	g.notify("Laufschuhe angezogen · Sprint mit Umschalt oder Sprint")

func store_shoes(buyer:int,wear:bool)->bool:
	var key:="shoes-%d"%buyer
	var previous=state.choices.get(key)
	state.choices[key]=wear
	if g.save_progress():return true
	if previous==null:state.choices.erase(key)
	else:state.choices[key]=previous
	return false

func change_shoes(buyer:int):
	if buyer!=w.selected or not owns_shoes():return
	if not store_shoes(buyer,not wears_shoes()):
		g.close_dialog()
		return
	inventory()

func inventory():
	var list:Array=[]
	var body:="In der Hand · "+(str(g.items[g.held].name) if g.held>=0 else "nichts")
	if g.orchard:
		if g.orchard.carrying():body="In der Hand · Apfelkorb"
		body+="\n"+g.orchard.inventory()
	if g.ice:body+="\n"+g.ice.inventory()
	if g.wash:body+="\n"+g.wash.inventory()
	if g.linen:body+="\n"+g.linen.inventory()
	if g.care and g.care.Job.active(g):
		body+="\n"+g.care.inventory()
	if g.leaves and not g.leaves.inventory().is_empty():body+="\n"+g.leaves.inventory()
	if state.owned>=0:
		var pos:Vector3=g.items[grill_index].node.position
		body+="\nGrillschale · %s · %d m entfernt"%[w.profiles[int(state.owned)].name,roundi(g._distance(pos))]
	if owns_shoes():
		body+="\nLaufschuhe · "+("angezogen" if wears_shoes() else "im Inventar")
		list.append(["Laufschuhe ausziehen" if wears_shoes() else "Laufschuhe anziehen",change_shoes.bind(w.selected)])
	else:body+="\nLaufschuhe gibt es im Quartierladen."
	list.append(["Zum Auftragsbuch",g.journal])
	g._open_dialog("Inventar · %s · %d QF"%[w.profiles[w.selected].name,state.wallet[w.selected]],body,list)

func purchase() -> void:
	g.close_dialog()
	var buyer:int=w.selected
	var balance=state.wallet[buyer]
	if g.held>=0 or g.basket_busy() or state.owned>=0 or not book("Grillschale",-80,buyer):
		g.notify("Kauf nicht möglich · Hände oder Guthaben prüfen.")
		return
	# The bowl is a shop item and never a pick objective. Persist the new
	# owner, zone and hands together before changing the visible model.
	var bowl:Dictionary=g.items[grill_index]
	var previous:String=bowl.zone
	var owner=state.owned
	state.owned=buyer
	bowl.zone=g.zone
	g.held=grill_index
	if not g.save_progress():
		undo_debit("Grillschale",buyer,balance)
		g.held=-1
		bowl.zone=previous
		state.owned=owner
		return
	bowl.node.get_child(1).hide()
	g._refresh_visibility()
	g.notify(str(bowl.name)+" aufgenommen.")

func report() -> void:
	if state.night!="hint": return
	state.night="called"
	state.reporter=w.selected
	g.close_dialog()
	if not g.save_progress():
		state.night="hint"
		state.erase("reporter")
		return
	police_timer=0.
	refresh()

func handover() -> void:
	if state.night!="called":return
	# Keep the caller across a role switch. A failed write must never show a
	# receipt or reissue the payment on each subsequent physics tick.
	var prior:=state
	var reputation:int=g.reputation
	var caller:int=state.reporter
	state=state.duplicate(true)
	state.night="done"
	state.erase("reporter")
	if book("N03",45,caller):g.reputation+=5
	if not g.save_progress():
		state=prior
		g.reputation=reputation
		handover_pending=true
		g._open_dialog("N03 · Übergabe offen","Speichern fehlgeschlagen. Prüfe den Speicherplatz. Du kannst die Übergabe auch unter Aufträge wiederholen.",[
			["Erneut speichern",handover]])
		return
	handover_pending=false
	refresh()
	var receipt:String=registry.report.outro
	if caller!=w.selected:receipt+="\nGutschrift für "+w.profiles[caller].name+"."
	officer.animate(0.,0.)
	bag.carry(officer)
	g._open_dialog("N03 · Clubtasche zurück",receipt,[],null,bag)
