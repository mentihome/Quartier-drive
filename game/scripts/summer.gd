extends Node
var g:Node
var w:Node3D
var state:Dictionary={
	"step":0,"seen":[],"team":[],"ledger":[],"wallet":[100,100,100,100,100,100],"club":250,
	"day":1,"minutes":510,"night":"off","rewarded":{},"experience":{},"friends":{},
	"strip":"","badge":"","help":false,"unity":0,"rival":0,"choices":{},"owned":-1
}
# Mission, interaction, target, prompt. Only the next valid event can advance.
const STEPS=[
	["M01","read","fest","Lies den Turnierbrief am grossen Baum."],
	["M01","meet","adult","Sprich mit zwei verschiedenen Erwachsenen über den Brief."],
	["M01","pick","ball","Hol den Trainingsball bei der Quartierstrasse."],
	["M01","bring","fest","Bring den Ball zum Baum und lege ihn ab."],
	["M01","pick","kit","Öffne die Garage und hol die Trikotkiste."],
	["M01","bring","fest","Stell die Trikotkiste beim Baum ab."],
	["M02","plan","child0","Frag {npc} nach einer Spielidee."],
	["M02","invite","adult","Gewinne drei Erwachsene für den Quartier-FC."],
	["M02","strip","fest","Wähle beim Baum eure Trikots."],
	["M02","badge","fest","Gib dem Verein beim Baum ein Wappen."],
	["M03","help","garden","Entscheide auf der Wiese, wer mit anpackt."],
	["M03","game","garden","Mähe auf der Wiese vier Bahnen."],
	["M03","game","leaves","Räum das Laub am Spielfeldrand weg."],
	["M03","goals","pitch","Stell die Tore am Platz auf."],
	["M04","game","pass","Trainiere gezielte Pässe."],
	["M04","game","dribble","Übe den Richtungswechsel am Kegel."],
	["M04","game","shoot","Triff das Zeitfenster beim Torschuss."],
	["M05","check","gate1","Garage-Cup · Starte den Lauf auf der Wiese."],
	["M05","check","gate2","Garage-Cup · Erreiche die zweite Fahne."],
	["M05","check","gate3","Garage-Cup · Durchs Ziel!"],
	["M06","match","pitch","Spiele dein erstes Derby. Jede Teilnahme zählt."],
	["M07","missing","fest","Untersuche den leeren Pokalsockel."],
	["M08","game","wash","Sortiere die Wäsche und suche den Festwimpel."],
	["M08","colour","child1","Frag {npc} nach dem Stoffstreifen."],
	["M08","clue","child0","Vergleiche den Wimpel mit dem Hinweis von {npc}."],
	["M09","knock","shed","Klopf am Schuppen an und bitte um Einlass."],
	["M09","pot","pot","Untersuche den vermeintlichen Pokal im Schuppen."],
	["M10","find","tree2","Folge dem Pfeil zum Versteck der Rivalin."],
	["M11","game","grill","Lade beide Teams zum Grillabend ein."],
	["M12","build","stage","Bestimme die Grösse der Bühne."],
	["M13","game","party","Bring die Lichter an."],
	["M14","game","band","Probiert die Einsätze der Band."],
	["M15","game","dance","Karaoke-Duell · Triff die Rhythmusmarken."],
	["M16","game","cake","Bereite das Festbuffet vor."],
	["M16","game","gelato","Bediene den Glacestand."],
	["M17","game","dance","Bring das Quartier zum Tanzen."],
	["M18","lights","stage","Wähle die Lichtshow."],
	["M19","alert","fest","Rauch am Festplatz! Ruf die Spiel-Feuerwehr."],
	["M19","clear","gate1","Halte den Sammelplatz frei und bestätige die Ankunft."],
	["M20","council","fest","Entscheidet beim Baum, wie es weitergeht."],
	["M21","game","leaves","Räumt gemeinsam den Festplatz auf."],
	["M22","match","pitch","Spiele die letzte Trainingspartie."],
	["M23","depart","bus","Bestätige die Mannschaft beim Treffpunkt."],
	["M24","cup","bus","Spiele drei Turnierpartien in Trubschachen."],
	["M25","final","bus","Spiele das Finale oder das Platzierungsspiel."],
	["M26","home","fest","Zeige dem Quartier eure Auszeichnung."],
	["M27","game","party","Eröffne das Sommerfest für alle."]
]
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
var stage_size:=""
var cup:Node3D
var police_timer:=0.0

func setup(life:Node) -> void:
	g=life
	w=g.world
	sun=w.find_children("*","DirectionalLight3D",false,false)[0]
	env=w.find_children("*","WorldEnvironment",false,false)[0].environment
	var names=JSON.parse_string(FileAccess.get_file_as_string("res://world/private_profiles.json")) if FileAccess.file_exists("res://world/private_profiles.json") else []
	for i in 12:
		var n:Dictionary=w.npcs[i]
		n.id=("adult"+str(i)) if i<6 else ("child"+str(i-6))
		if i<names.size(): n.name=names[i]
		n.label.text="• "+n.name
		n.home=n.base
	w.npcs[8].home=Vector2(-21,9.7)
	w.npcs[10].home=Vector2(-12,-7)
	w.npcs[11].home=Vector2(-11,-7)
	garage=g.doors.size()
	for entry in [["Garage · Trikots",-2,-72],["Schuppen",-9,-48]]:
		var p:Vector3=w._ground_point(entry[1],entry[2])
		g.doors.append({"pos":p,"name":entry[0],"label":g._label3(entry[0],p+Vector3.UP*2.3)})
	for a in [["shop","Quartierladen",-14,-34],["leaves","Laub sammeln",-43,23],["pass","Pass",-33,30],["dribble","Dribbling",-38,30],["shoot","Schuss",-40,26],["gate1","Start",-20,-20],["gate2","Slalom",-31,-14],["gate3","Ziel",-38,-5],["tree2","Schatzsuche",-46,3],["band","Bandprobe",-34,14],["dance","Tanzfläche",-34,9],["watch","Nachtwache",-8,-78]]:
		var p:Vector3=w._ground_point(a[2],a[3])
		g.destinations.append({"pos":p,"name":a[1],"id":a[0],"label":g._label3(a[1],p+Vector3.UP*1.7)})
		if a[0] in ["leaves","pass","dribble","shoot","band","dance"]:
			g.activity.names[a[0]]=a[1]
			g.activity.instructions[a[0]]="Vier Einsätze treffen · Drücke bei 55 bis 80 Prozent."
		if a[0].begins_with("gate"):
			w._box(p+Vector3.UP,Vector3(.08,2,.08),Color.WHITE)
			w._box(p+Vector3(.38,1.8,0),Vector3(.75,.4,.05),Color.CORAL)
	g._make_item("ball","Trainingsball",w._ground_point(-12,-28,.24),Vector3.ONE*.45,Color.WHITE,"outside")
	var ball:=SphereMesh.new()
	ball.radius=.23
	ball.height=.46
	g.items.back().node.get_child(0).mesh=ball
	g._make_item("kit","Trikotkiste",Vector3(-90,180.3,-3),Vector3(.7,.55,.48),Color.TEAL,"room4")
	g._make_item("pot","Blumentopf",Vector3(-90,180.3,-3),Vector3(.5,.54,.5),Color.PERU,"room5")
	grill_index=g.items.size()
	g._make_item("bowl","Kleine Grillschale",Vector3.ZERO,Vector3(.86,.55,.86),Color("#41414b"),"stock")
	var bowl:=CylinderMesh.new()
	bowl.top_radius=.48
	bowl.bottom_radius=.24
	bowl.height=.5
	g.items.back().node.get_child(0).mesh=bowl
	letter=Node3D.new()
	w.add_child(letter)
	letter.position=w._ground_point(-25,4,1.4)
	for side in [-1,1]:
		w.detail.shape(letter,Vector3(0,0,side*.3),Vector3(.44,.57,.02),Color.CORNSILK,false)
		for j in 4:
			w.detail.shape(letter,Vector3(0,.14-j*.08,side*.32),Vector3(.31,.015,.01),Color.DARK_SLATE_GRAY,false)
	for i in 4:
		var row:=Node3D.new()
		w.add_child(row)
		lawn.append(row)
		for j in 12:
			w.detail.shape(row,w._ground_point(-40.5+j,23+i*2,.04),Vector3(1.02,.05,1.94),Color("#8da956") if i%2 else Color("#638b42"),false)
		var pile:=Node3D.new()
		w.add_child(pile)
		leaves.append(pile)
		for j in 12:
			w.detail.shape(pile,w._ground_point(-42+cos(j)*.7,22+i*1.3+sin(j)*.48,.11),Vector3(.36,.13,.23),Color("#b36e30") if j%2 else Color.GOLDENROD,true)
	officer=g.Avatar.new()
	officer.setup({"shirt":"#1f3676","pants":"#132548"})
	w.add_child(officer)
	var badge:=Label3D.new()
	badge.text="POLIZEI"
	badge.position.y=1.2
	badge.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	officer.add_child(badge)
	cup=Node3D.new()
	w.add_child(cup)
	cup.position=w._ground_point(-22,1,1)
	w.detail.shape(cup,Vector3.ZERO,Vector3(.42,.13,.42),Color.DARK_SLATE_GRAY,false)
	w.detail.shape(cup,Vector3.UP*.2,Vector3(.12,.38,.12),Color.GOLD,false)
	w.detail.shape(cup,Vector3.UP*.5,Vector3(.48,.48,.48),Color.GOLD,true)
	signboard=g._label3("",w._ground_point(-36,26,2.6))
	for v in [Vector2(-10,-70),Vector2(-12,-32),Vector2(-13,-5),Vector2(-24,4),Vector2(-35,26)]:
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
	smoke=Node3D.new()
	w.add_child(smoke)
	smoke.position=w._ground_point(-31,15)
	for i in 5:
		var puff:=MeshInstance3D.new()
		puff.mesh=SphereMesh.new()
		puff.material_override=w._material(Color.DIM_GRAY)
		puff.position=Vector3(sin(i),2+i,0)
		puff.scale=Vector3.ONE*(1+i*.45)
		smoke.add_child(puff)
	beacon=OmniLight3D.new()
	w.add_child(beacon)
	beacon.position=smoke.position+Vector3.UP*3
	beacon.omni_range=12

func current() -> Array:
	return STEPS[int(state.step)] if state.step<STEPS.size() else ["Frei","free","fest","Sommerfest · Freies Spiel und weitere Turniere"]

func dark() -> bool:
	return state.minutes>=1200

func prompt() -> String:
	if dark() and state.night=="called": return "N03 · Die Spiel-Polizei ist unterwegs."
	if dark(): return "N03 · "+("Melde die offene Garage beim Eingang." if state.night=="hint" else "Nachtwache · Im Auftragsbuch bis morgen schlafen.")
	var a:=current()
	var extra:=""
	if a[1]=="meet": extra=" %d/2"%state.seen.size()
	if a[1]=="invite": extra=" %d/3"%state.team.size()
	if a[1]=="cup": extra=" %d/3"%state.get("rounds",0)
	var message:String=a[3]
	if a[2].begins_with("child"): message=message.replace("{npc}",w.npcs[6+int(a[2].right(1))].name)
	return a[0]+" · "+message+extra

func destination(id:String) -> Vector3:
	for d in g.destinations:
		if d.id==id: return d.pos
	return Vector3.ZERO

func target() -> Vector3:
	if dark(): return destination("watch")
	if current()[1]=="bring" and g.held<0:
		for it in g.items:
			if it.id==STEPS[int(state.step)-1][2]:
				if it.zone==g.zone: return it.node.position
				if g.zone=="outside": return g.doors[int(it.zone.right(1))].pos
	var a:=current()
	var key:String=a[2]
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

func book(id:String,amount:int,account:int) -> bool:
	if state.rewarded.has(id): return false
	var balance:int=state.club if account<0 else state.wallet[account]
	if balance+amount<0: return false
	if account<0: state.club=balance+amount
	else: state.wallet[account]=balance+amount
	state.rewarded[id]=true
	state.ledger.append("%s  %+d QF · %s"%[id,amount,"FC" if account<0 else w.profiles[account].name])
	return true

func event(action:String,value:Variant=null) -> void:
	var a:=current()
	if dark() or action!=a[1] or action=="free": return
	if action in ["game","pick"] and value!=a[2]: return
	if action=="bring" and value!=STEPS[int(state.step)-1][2]: return
	if action in ["invite","meet"]:
		var group:Array=state.team if action=="invite" else state.seen
		if value>=6 or value==w.selected or value in group: return
		group.append(value)
		state.friends[str(value)]=1+int(state.friends.get(str(value),0))
		if group.size()<(3 if action=="invite" else 2):
			g.save_progress()
			return
	if action=="cup":
		state.rounds=int(state.get("rounds",0))+1
		state.wins=int(state.get("wins",0))+int(value)
		if state.rounds<3:
			g.save_progress()
			return
	if action=="final":
		state.champion=state.wins>=2 and value
		if state.champion: g.trophies+=1
	if action=="check":
		if a[2]=="gate1": state.clock=0.0
		if a[2]=="gate3": state.best=state.clock
	if action=="bring":
		for it in g.items:
			if it.id==value: it.done=true
	if action=="strip": state.strip=value
	if action=="badge": state.badge=value
	if action=="help":
		state.help=value=="Zusammen"
		if state.help: state.unity+=2
		else: practice("Handwerk")
	if action=="find": state.rival=0 if value=="Versöhnen" else 1
	state.choices[a[0]+"-"+action]=value
	state.step+=1
	if current()[0]!=a[0] and book(a[0],5,-1):
		g.reputation+=10
		g.notify(a[0]+" geschafft · +10 Ruf · +5 QF Clubkasse")
	refresh()
	g.save_progress()

func practice(key:String) -> void:
	var id:String=str(w.selected)
	if not state.experience.has(id): state.experience[id]={}
	state.experience[id][key]=int(state.experience[id].get(key,0))+1

func skill(key:String) -> void:
	practice(key)
	if key=="garden" and book("Rasen · Tag "+str(state.day),35,w.selected): g.notify("Rasen gemäht · +35 QF")
	event("game",key)

func refresh() -> void:
	letter.visible=state.step==0
	cup.visible=(state.step>=10 and state.step<21) or (state.step>=28 and state.get("champion",true))
	officer.visible=dark() and state.night in ["called","done"]
	officer.position=w._ground_point(-7,-77,.76)
	if stage_size=="" and state.choices.has("M12-build"):
		stage_size=state.choices["M12-build"]
		w.detail.stage(-31,15)
		if stage_size=="Grosse Bühne":
			for x in [-35,-27]: w._box(w._ground_point(x,15,.4),Vector3(3,.8,3.6),Color.SADDLE_BROWN)
	for i in 4:
		lawn[i].visible=state.step>=12
		leaves[i].visible=state.step<13
	var ready_pitch:bool=state.step>=14 or g.mission>=4
	if ready_pitch and not built:
		w.detail.pitch(-35,26)
		built=true
	var display:String="NEIGBOURS FC  ·  "+str(state.badge)+"  "+str(state.strip)
	if state.has("champion"): display+="  ·  "+("Pokal" if state.champion else "Medaille")
	signboard.text=display if state.badge!="" else ""
	signboard.modulate=Color.GOLD if state.strip=="Gold" else Color.SKY_BLUE
	smoke.visible=current()[0]=="M19"
	beacon.visible=smoke.visible or state.choices.has("M18-lights")
	beacon.light_color=Color.ORANGE_RED if smoke.visible else (Color.PURPLE if state.choices.get("M18-lights")=="Violett" else Color.TEAL)
	beacon.light_energy=6
	var night:=dark()
	old_dark=int(night)
	sun.light_energy=.13 if night else 1.1
	env.ambient_light_energy=.29 if night else .72
	env.background_color=Color("#152641") if night else Color("#b6c3cb")
	for l in lamps: l.visible=night
	night_actor.visible=night and state.night=="hint"
	for i in 12:
		var n:Dictionary=w.npcs[i]
		n.node.visible=not night and i!=w.selected and (i<6 or not smoke.visible)
		n.base=n.home
		if state.help and current()[0]=="M03" and i in [2,4,5]: n.base=Vector2(-42+i,20)
		if i in state.team: n.label.text="FC · "+n.name
	g._refresh_visibility()

func tick(dt:float) -> void:
	if g.activity.active and current()[1]=="game" and current()[2]==g.activity.kind:
		for i in 4:
			if g.activity.kind=="garden": lawn[i].visible=i<g.activity.hit_count
			if g.activity.kind=="leaves": leaves[i].visible=i>=g.activity.hit_count
	if g.dialog_open or g.football.active or g.activity.active: return
	if dark() and state.night=="called":
		police_timer+=dt
		officer.position=w._ground_point(-7,-87+minf(10,police_timer*3),.76)
		officer.animate(dt,3)
		if police_timer>=3.4: handover()
	if current()[0]=="M05" and state.has("clock"): state.clock+=dt
	seconds+=dt
	if seconds>=6:
		seconds=0
		state.minutes=mini(1199,int(state.minutes)+1) if not dark() else mini(1439,int(state.minutes)+1)
	if old_dark!=int(dark()): refresh()

func clock_text() -> String:
	return "%02d:%02d   ·   %s   %d QF   ·   FC %d QF"%[int(state.minutes/60),int(state.minutes)%60,w.profiles[w.selected].name,state.wallet[w.selected],state.club]

func time_jump() -> void:
	if dark():
		state.day+=1
		state.minutes=480
	else:
		state.minutes=1260
		if state.night=="off": state.night="hint"
	refresh()
	g.close_dialog()
	g.save_progress()

func talk(i:int) -> bool:
	var a:=current()
	var lines=["Die Flügeli übernehme ich. Aber wer bringt die Trikots?","Die Trikots liegen in der Garage am Eingang.","Ich wollte nur kurz mähen. Jetzt bauen wir einen Club!","Ich bringe die Wimpel zum Baum.","Wir fangen zu dritt an. Der Rest kommt von selbst.","Laub weg, Tore hin. Und danach gibt es Torte."]
	var n:Dictionary=w.npcs[i]
	if i<6 and a[1] in ["meet","invite"]:
		var invite:bool=a[1]=="invite"
		g._open_dialog(n.name,lines[i],[["Spielst du für unseren FC?" if invite else "Hast du den Turnierbrief gesehen?",func():
			event(a[1],i)
			g._open_dialog(n.name,"Ich bin dabei! "+lines[i] if invite else lines[i],[["Weiter",g.close_dialog]])
		],["Weitere Fragen",func(): g.talk(i,true)]])
		return true
	if n.id==a[2]:
		var answer:String={"plan":"Spielt über die Seiten! Ich markiere euch die freien Räume. Frag drei Erwachsene, wer mitmacht.","colour":"Das ist derselbe blaue Stoff wie am Pfeil!","clue":"Vom Pokal aus zeigte der Pfeil zum Schuppen bei den Garagen."}[a[1]]
		g._open_dialog(n.name,answer,[["Hinweis merken",func(): event(a[1]); g.close_dialog()]])
		return true
	return false

func choose(a:Array,value:String) -> void:
	g.close_dialog()
	if current()!=a: return
	event(a[1],value)

func interact(id:String) -> bool:
	if id=="shop":
		g._open_dialog("Quartierladen · %d QF"%state.wallet[w.selected],"Kleine Grillschale · 80 QF\nDraussen abstellen und direkt daran grillieren.",[["Für 80 QF kaufen",purchase]] if state.owned<0 else [])
		return true
	if dark():
		if id=="watch" and state.night=="hint":
			g._open_dialog("N03 · Schatten bei den Garagen","Eine fremde Spielfigur trägt die Clubtasche weg. Die Garage steht offen.",[["Standort der Spiel-Polizei melden",report]])
		else: g.notify(prompt())
		return true
	var a:=current()
	if a[2]!=id: return false
	var options:Dictionary={"read":["Brief einstecken"],"strip":["Gold","Blau"],"badge":["★ Stern","◆ Raute"],"help":["Zusammen","Alleine"],"goals":["Tore aufstellen"],"check":["Checkpoint bestätigen"],"missing":["Pfeil untersuchen"],"find":["Versöhnen","Rätselduell","Gegenstreich"],"build":["Kleine Bühne","Grosse Bühne"],"lights":["Violett","Türkis"],"alert":["Feuerwehr rufen"],"clear":["Sammelplatz freigeben"],"council":["Arbeitseinsatz","Benefizfest","Entschuldigung"],"depart":["Mannschaft bestätigen"],"home":["Auszeichnung zeigen"]}
	if a[1] in ["cup","final","match"]:
		if g.held>=0: g.notify("Zuerst ablegen."); return true
		var title:String="Derby" if id=="pitch" else "Gruppenphase"
		if a[1]=="final": title="Finale" if state.wins>=2 else "Platzierungsspiel"
		g._open_dialog(title,prompt(),[["Anpfiff",func(): g.close_dialog(); g.football.start(id=="bus",mini(2,int(state.get("rounds",0))))]])
		return true
	if not options.has(a[1]): return false
	var buttons:Array=[]
	for opt in options[a[1]]: buttons.append([opt,choose.bind(a,opt)])
	var body:String={"read":"In einer Woche steigt das Grümpelturnier in Trubschachen! Ihr habt eine Wiese, aber noch keinen Verein. Wer macht mit?","missing":"Der Wanderpokal ist weg. Am Sockel hängt ein blauer Pfeil aus Stoff.","find":"Die Kapitänin der Tal-Kicker grinst. «Es war eine Schatzsuche. Da ist euer Pokal!»","clear":"Die Spiel-Feuerwehr ist eingetroffen. Alle sind am Sammelplatz."}.get(a[1],prompt())
	g._open_dialog(a[0]+" · "+("Der Brief unter dem Baum" if a[1]=="read" else "Quartier-FC"),body,buttons)
	return true

func purchase() -> void:
	g.close_dialog()
	if g.held>=0 or state.owned>=0 or not book("Grillschale",-80,w.selected):
		g.notify("Kauf nicht möglich · Hände oder Guthaben prüfen.")
		return
	state.owned=w.selected
	g.items[grill_index].zone=g.zone
	g.pick(grill_index)
	g._refresh_visibility()
	g.save_progress()

func report() -> void:
	if state.night!="hint": return
	state.night="called"
	g.close_dialog()
	refresh()
	g.save_progress()

func handover() -> void:
	if state.night!="called": return
	state.night="done"
	book("N03",45,w.selected)
	g.reputation+=5
	refresh()
	g.save_progress()
	g._open_dialog("N03 · Clubtasche zurück","Die Spiel-Polizei hat die Tasche zurückgebracht. +45 QF · +5 Ruf",[])
