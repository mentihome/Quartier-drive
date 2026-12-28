extends RefCounted
# A tip follows a real, eligible resident. It never completes a meeting
# or changes the story's yellow objective.
const Greetings=preload("res://scripts/greetings.gd")
var guide:=-1
var target:=-1
var owner:=-1
var remaining:=0.
var step:=-1

func stop():
	target=-1
	guide=-1
	remaining=0.

func eligible(g,source:int,i:int)->bool:
	var s=g.summer
	if i<0 or i>=6 or i==source or i==g.world.selected:return false
	if not g.world.npcs[i].node.visible or s.dark() or g.zone!="outside":return false
	match s.current()[1]:
		"meet":return i not in s.state.seen
		"invite":return i not in s.state.team
	return false

func tick(g,dt:float):
	if target<0:return
	if g.world.selected!=owner or not g.world.playing or g.summer.state.step!=step or not eligible(g,guide,target):
		stop()
	elif g.can_move():
		remaining-=dt
		if remaining<=0.:stop()

func closest(g,source:int)->int:
	var best:=INF
	var result:=-1
	for i in 6:
		if eligible(g,source,i):
			var gap:float=g._distance(g.world.npcs[i].node.global_position)
			if gap<best:
				best=gap
				result=i
	return result

func bond(g,i:int)->Dictionary:
	var key:=Greetings.pair(g.world.selected,i)
	return g.summer.state.get("bonds",{}).get(key,{})

func open(g,i:int):
	var data:=bond(g,i)
	var back:=["Weitere Fragen",g.talk.bind(i,true)]
	if data.get("hurt",false):
		if data.get("apology",false):
			g._speak(i,"Merci. I bruuche no chli Zyt.",[back])
		else:
			g._speak(i,"Das vori het mi verletzt.",[
				["Entschuldige, das war unfair.",respond.bind(g,i,true)],back])
		return
	if data.get("trust",0)<=0 or closest(g,i)<0:
		g._answer("Gut, danke! Schön, dass du da bist. Treffen wir uns später beim grossen Baum?",i)
		return
	var question:="Söu i dir zeige, wär no nüt vom Brief weiss?" if g.summer.current()[1]=="meet" else "Suechsch no öpper fürs Team?"
	g._speak(i,"Mir geit's guet, merci! "+question,[
		["Ja, zeig mir den Weg.",point_out.bind(g,i)],
		["Danke, vielleicht später.",g.close_dialog],
		["Misch dich da nicht ein!",respond.bind(g,i,false)]])

func point_out(g,i:int):
	var next:=closest(g,i)
	if next<0 or bond(g,i).get("hurt",false) or g.conversation.speaker!=g.world.npcs[i].node:return
	owner=g.world.selected
	step=int(g.summer.state.step)
	guide=i
	target=next
	remaining=45.
	var npc:Dictionary=g.world.npcs[next]
	g.close_dialog()
	g.notify("Tipp von %s · %s, %d m · grüner Ring auf der Karte"%[g.world.npcs[i].name,npc.name,roundi(g._distance(npc.node.global_position))])

func respond(g,i:int,sorry:bool):
	var old:=bond(g,i)
	if old.is_empty() or g.conversation.speaker!=g.world.npcs[i].node:return
	if sorry!=old.get("hurt",false) or old.get("apology",false):return
	if not sorry and old.trust<1:return
	var next:=old.duplicate()
	if sorry:
		next.apology=true
	else:
		next.trust=int(old.trust)-1
		next.hurt=true
		next.hurt_day=int(g.summer.state.day)
	var key:=Greetings.pair(g.world.selected,i)
	if not g.greetings.store_bond(g,key,next):
		g._speak(i,"Speichern fehlgeschlagen. Die Beziehung ist unverändert.",[["Nochmals versuchen",open.bind(g,i)]])
		return
	if guide==i:stop()
	if sorry:
		g._speak(i,"Merci. Mir rede morn wieder mitenand.",[])
	else:
		g._speak(i,"I ha doch nume wöue hälfe. I la di itz i Rueh.\n−1 Sympathie · Stand %d"%next.trust,[
			["Entschuldige, das war unfair.",respond.bind(g,i,true)]])

func journal(g):
	var entries:=PackedStringArray()
	for i in g.world.npcs.size():
		var item:=bond(g,i)
		if item.is_empty():continue
		var status:="heute gegrüsst" if item.greeted==g.summer.state.day else "zuletzt an Tag %d"%item.greeted
		if item.get("hurt",false):status="braucht Zeit" if item.get("apology",false) else "verletzt"
		entries.append("%s   ·   %d   ·   %s"%[g.world.npcs[i].name,item.trust,status])
	var line:="Mit G oder «Grüssen» einen Nachbarn begrüssen." if entries.is_empty() else "\n".join(entries)
	g._open_dialog("Sympathie · "+g.world.profiles[g.world.selected].name,line,[["Zum Auftragsbuch",g.journal]])
