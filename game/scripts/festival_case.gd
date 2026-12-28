extends RefCounted
# M20 stays on the original V2 step until the council actually decides.
# Save the clues separately so a player can leave mid-investigation.
const CLUES:=[
	["gate1","Zeugin am Sammelplatz","«D Kapitänin isch bi üs gsi. I ha gseh, wie si mit de Chind zum Sammelplatz gloffe isch.»","Aussage aufnehmen"],
	["stage","Band an der Bühnenkante","Das orange Band trägt die Nummer 17. Die Tal-Kicker tragen blaue Bänder. Auf der Rückseite steht ‹Lieferdienst›.","Nummer 17 notieren"],
	["fest","Lieferschein beim Baum","Der gleiche Fuchs wie auf dem Band steht neben der 17. Er gehört zu einer fremden Liefercrew. Die Kapitänin hatte keinen Zugang.","Fuchs mit Lieferschein abgleichen"]
]

static func count(s)->int:
	for i in CLUES.size():
		if s.state.choices.get("M20-clue-%d"%i)!=true:return i
	return CLUES.size()

static func pending(s)->bool:
	return s.current()[1]=="council" and s.state.choices.get("M20-report") not in ["Belege","Unterstützung"]

static func searching(s)->bool:
	return s.state.choices.get("M20-search")==true and count(s)<CLUES.size()

static func goal(s)->String:
	if pending(s) and searching(s):return CLUES[count(s)][0]
	return "fest"

static func prompt(s)->String:
	if not searching(s):return "M20 · Melde den Verlust der Festkasse beim Baum."
	return "M20 · %s    %d/3"%[CLUES[count(s)][1],count(s)]

static func interact(s,id:String)->bool:
	if not pending(s) or (id!=goal(s) and id!="fest"):return false
	var state=s.state.choices
	var n:=count(s)
	if searching(s) and id==goal(s):
		var clue:Array=CLUES[n]
		s.g._open_dialog("Spur %d von 3   ·   "%(n+1)+clue[1],clue[2],[[clue[3],collect.bind(s,n)]])
		return true
	if n==CLUES.size():
		s.g._open_dialog("Spiel-Polizei","Aussage, Lieferband und Zeichen passen zusammen. Wir überprüfen die Crew und informieren die Kapitänin.",[["Alle drei Hinweise übergeben",report.bind(s,true)]])
		return true
	var text:="«D Kapitänin het doch es blaues Band gha! Aber isch si überhaupt am Tisch gsi?»"
	if state.get("contact-tal-kicker")==true:text+="\nDie Tal-Kicker vermitteln dir eine Zeugin am Sammelplatz."
	s.g._open_dialog("Wo ist die Festkasse?",text,[
		["Hinweisen folgen   ·   %d/3"%n,investigate.bind(s)],
		["Spiel-Polizei um Hilfe bitten",report.bind(s,false)]])
	return true

static func investigate(s):
	s.g.close_dialog()
	if not pending(s):return
	s.state.choices["M20-search"]=true
	s.g.save_progress()

static func collect(s,index:int):
	s.g.close_dialog()
	if not pending(s) or not searching(s) or index!=count(s):return
	s.state.choices["M20-clue-%d"%index]=true
	s.practice("Spurensuche")
	s.g.save_progress()
	s.g.notify("Spur gesichert   ·   %d/3"%(index+1))

static func report(s,complete:bool):
	s.g.close_dialog()
	if not pending(s) or (complete and count(s)!=CLUES.size()):return
	s.state.choices["M20-report"]="Belege" if complete else "Unterstützung"
	s.state.rival=0
	s.state.choices["contact-tal-kicker"]=true
	if complete:
		s.state.unity+=2
		s.g.reputation+=4
	s.g.save_progress()
	s.g.notify("Die Spiel-Polizei übernimmt. Die Kapitänin ist entlastet.")

static func council(s,decision:String):
	var found:bool=s.state.choices.get("M20-report")=="Belege"
	s.state.choices["M20-cash"]=found
	if found:s.book("Festkasse zurück",30,-1)
	if decision=="Benefizfest":
		var songs:=preload("res://scripts/setlist.gd").count(s)
		s.book("Benefizfest",10+2*songs,-1)
	elif decision=="Arbeitseinsatz":
		s.state.unity+=2
		s.practice("Handwerk")
	else:
		s.state.unity+=1
		s.g.reputation+=5

static func summary(s)->String:
	var result:="Festkasse    ·    %d/3 Hinweise"%count(s)
	if pending(s):return result
	if s.state.choices.has("M20-report"):
		result+="    ·    Kapitänin entlastet"
		if s.state.choices.has("M20-council"):result+="\n"+str(s.state.choices["M20-council"])+("   ·   Kasse zurück" if s.state.choices.get("M20-cash")==true else "   ·   Ersatzkasse")
	return result
