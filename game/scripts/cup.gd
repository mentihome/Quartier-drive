extends RefCounted
# The campaign owns the schedule. One immutable fixture is captured at kickoff
# and discarded on abandonment. A mid-match save starts at the bus again.
const TEAMS:=["Tal-Kicker","Dorf-Elf","Emmental-Freunde"]
const CONTACTS:=["contact-tal-kicker","contact-dorf-elf","contact-emmental"]
const FIXTURES:=["M24-A","M24-B","M24-C","M25"]
const TACTICS:=["Sie drücken früh auf den Ball. Spiel über die Flügel.",
	"Sie decken die Aussenbahn. Nutze die Lücke in der Mitte.",
	"Sie stehen tief vor dem Tor. Zieh die Abwehr mit einem Pass auseinander."]
const WIN_PRIZE:=120
const PLAYOFF_PRIZE:=50
const FAIR_PLAY:=25

static func fixture(s)->Dictionary:
	var action:String=s.current()[1]
	if action not in ["cup","final"]:return {}
	var index:int=3 if action=="final" else clampi(int(s.state.get("rounds",0)),0,2)
	var qualified:bool=int(s.state.get("wins",0))>=2
	var rival:=index if index<3 else (2 if qualified else 1)
	return {"id":FIXTURES[index],"index":index,"rival":rival,"name":TEAMS[rival],
		"contact":CONTACTS[rival],"qualified":qualified,
		"title":("Gruppe %d/3"%(index+1)) if index<3 else ("Finale" if qualified else "Platzierung")}

static func preview(s,game:Dictionary)->String:
	var line:="Zwei Siege bringen euch ins Finale. Jeder Gegner wird ein Kontakt."
	if game.index==3:
		line="Für den Club · Sieg +%d QF · Fairplay bei Niederlage +%d QF"%[WIN_PRIZE if game.qualified else PLAYOFF_PRIZE,FAIR_PLAY]
	return "3 gegen 3 · %s · %d Gruppensiege\n%s\n%s\nE schiesst, Q passt und Tab wechselt die Figur."%[
		game.name,int(s.state.get("wins",0)),TACTICS[game.rival],line]

static func summary(s)->String:
	var contacts:=PackedStringArray()
	for i in TEAMS.size():
		if s.state.choices.get(CONTACTS[i])==true:contacts.append(TEAMS[i])
	var info:="Kontakte · "+", ".join(contacts) if not contacts.is_empty() else ""
	if s.state.has("rounds"):
		info+="\nTurnier · %d von %d gewonnen"%[s.state.get("wins",0),s.state.rounds]
	if s.state.has("champion"):info+=" · "+("Pokal" if s.state.champion else "Medaille")
	return info.strip_edges()

# Record a fixture only once. The story service writes progress, ledger and
# awards together, using the same V2 fields as the original campaign.
static func valid(s,game:Dictionary,won:bool,score:Vector2i)->bool:
	if game.is_empty() or game!=fixture(s) or s.dark(): return false
	if game.index<3 and s.state.get("rounds",0)>=3:return false
	if score.x not in range(4) or score.y not in range(4) or score.x==score.y:return false
	return won==(score.x>score.y) and not s.state.choices.has(game.id+"-score")

static func record(s,game:Dictionary,won:bool,score:Vector2i)->bool:
	if not valid(s,game,won,score):return false
	var state:Dictionary=s.state
	var id:String=game.id
	state.choices[id+"-score"]="%d : %d"%[score.x,score.y]
	state.choices[game.contact]=true
	s.practice("Teamspiel")
	if game.index<3:
		state.rounds=int(state.get("rounds",0))+1
		state.wins=int(state.get("wins",0))+int(won)
	else:
		state.champion=game.qualified and won
		var prize:=FAIR_PLAY
		if won:prize=WIN_PRIZE if game.qualified else PLAYOFF_PRIZE
		if s.book("Turnierpreis",prize,-1):
			state.choices["cup-prize"]=prize
			if state.champion:s.g.trophies+=1
	return true

static func result(s,game:Dictionary)->String:
	var line:="Quartier-FC  %s  %s\nKontakt · %s   ·   +1 Teamspiel"%[
		s.state.choices[game.id+"-score"],game.name,game.name]
	if game.index==3:
		line+="\n%s · +%s QF für die Clubkasse"%["Pokal" if s.state.champion else "Medaille",str(s.state.choices.get("cup-prize",0))]
	else:
		line+="\n%d Gruppensiege · Weiter im Spiel «%s»"%[s.state.wins,fixture(s).title]
	return line+"\n"+s.prompt()
