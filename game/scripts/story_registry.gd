extends RefCounted

const SOURCE := "res://world/MISSION_REGISTRY.json"
const LOCAL := "user://dot.json"
# summer_v2 stores an absolute step index. Changing this contract needs a migration.
const V2_ORDER := [
	"M01.read.fest M01.meet.adult M01.pick.ball M01.bring.fest M01.pick.kit M01.bring.fest",
	"M02.plan.child0 M02.invite.adult M02.strip.fest M02.badge.fest",
	"M03.help.garden M03.game.garden M03.game.leaves M03.goals.pitch",
	"M04.game.pass M04.game.dribble M04.game.shoot",
	"M05.check.gate1 M05.check.gate2 M05.check.gate3",
	"M06.match.pitch",
	"M07.missing.fest",
	"M08.game.wash M08.colour.child1 M08.clue.child0",
	"M09.knock.shed M09.pot.pot",
	"M10.find.tree2",
	"M11.game.grill",
	"M12.build.stage",
	"M13.game.party",
	"M14.game.band",
	"M15.game.dance",
	"M16.game.cake M16.game.gelato",
	"M17.game.dance",
	"M18.lights.stage",
	"M19.alert.fest M19.clear.gate1",
	"M20.council.fest",
	"M21.game.leaves",
	"M22.match.pitch",
	"M23.depart.bus",
	"M24.cup.bus",
	"M25.final.bus",
	"M26.home.fest",
	"M27.game.party",
]
const CHOICES := {
	"read": [
		"Brief einstecken"
	],
	"strip": [
		"Gold",
		"Blau"
	],
	"badge": [
		"★ Stern",
		"◆ Raute"
	],
	"help": [
		"Zusammen",
		"Alleine"
	],
	"goals": [
		"Tore aufstellen"
	],
	"check": [
		"Checkpoint bestätigen"
	],
	"missing": [
		"Pfeil untersuchen"
	],
	"find": [
		"Versöhnen",
		"Rätselduell",
		"Gegenstreich"
	],
	"build": [
		"Kleine Bühne",
		"Grosse Bühne"
	],
	"lights": [
		"Violett",
		"Türkis"
	],
	"alert": [
		"Feuerwehr rufen"
	],
	"clear": [
		"Sammelplatz freigeben"
	],
	"council": [
		"Arbeitseinsatz",
		"Benefizfest",
		"Entschuldigung"
	],
	"depart": [
		"Mannschaft bestätigen"
	],
	"home": [
		"Auszeichnung zeigen"
	]
}

var steps: Array = []
var entries: Array = []
var report: Dictionary
var patrol: Dictionary
var error := ""

func _text(value: Variant) -> bool:
	return value is String and not value.strip_edges().is_empty()

func _labels(labels: Variant, keys: Array) -> bool:
	if not labels is Dictionary or labels.size() != keys.size():
		return false
	var seen := {}
	for key in keys:
		var label = labels.get(key)
		if not _text(label) or seen.has(label):
			return false
		seen[label] = true
	return true

func validate(data: Variant) -> String:
	if not data is Dictionary or data.get("schema") != 1:
		return "Unbekanntes Storyformat"
	if not data.get("missions") is Array or data.missions.size() != V2_ORDER.size():
		return "M01–M27 erwartet"
	for i in V2_ORDER.size():
		var m = data.missions[i]
		var id := "M%02d" % (i+1)
		var expected := [] if i == 0 else ["M%02d" % i]
		var order: PackedStringArray = V2_ORDER[i].split(" ")
		if not m is Dictionary or m.get("id") != id or m.get("requires") != expected:
			return id+" · ID oder Voraussetzung"
		if m.get("status") != ("playable" if i < 3 else "simplified"):
			return id+" · Status"
		if not m.get("steps") is Array or m.steps.size() != order.size():
			return id+" · Anzahl Ziele"
		for j in order.size():
			var step = m.steps[j]
			var where := "%s/%d" % [id,j+1]
			if not step is Dictionary or not _text(step.get("prompt")):
				return where+" · Zieltext"
			var binding := order[j].split(".")
			if step.get("action") != binding[1] or step.get("target") != binding[2]:
				return where+" · Auslöser oder Ziel passt nicht zu summer_v2"
			if CHOICES.has(step.action):
				if not _labels(step.get("choices"),CHOICES[step.action]):
					return where+" · Antwortschlüssel oder Beschriftung"
			elif step.has("choices"):
				return where+" · unerwartete Antworten"
			if step.has("dialog") or step.action in ["plan","colour","clue","read","help"]:
				if not _text(step.get("dialog")):
					return where+" · Dialog"
			if id=="M27" and (not _text(step.get("dialog")) or not _labels(step.get("replies"),
					["champion","medal","grill","help","cash","spare","benefit","work","peace","space","no"])):
				return where+" · Schlussfilm"
			if id in ["M10","M11"] and not _labels(step.get("replies"),CHOICES["find"]):
				return where+" · Reaktion auf die Pokalsuche"
			if step.action in ["meet","invite"]:
				if not _text(step.get("question")) or not _text(step.get("reply")) or not step.get("speakers") is Dictionary or step.speakers.size() != 6:
					return where+" · Gespräch"
				for n in 6:
					if not _text(step.speakers.get("adult"+str(n))):
						return where+" · Figur fehlt"
	if not data.get("night") is Array or data.night.size() != 6:
		return "N01–N06 erwartet"
	for i in 6:
		var n = data.night[i]
		if not n is Dictionary or n.get("id") != "N%02d" % (i+1):
			return "Nacht-ID"
		if i == 1:
			if n.get("target") != "fest" or n.get("status") != "patrol": return "N02 · Auslöser"
			for field in ["title","prompt","dialog","question","retry","reply","return","choice","outro","debrief"]:
				if not _text(n.get(field)): return "N02 · "+field
			for field in ["choices","replies"]:
				if not _labels(n.get(field),["gate","line"]):return "N02 · "+field
			if not _labels(n.get("answers"),["one","two"]):return "N02 · Antworten"
			continue
		if i != 2:
			if n.get("status") != "pending": return "Nachtmission noch offen"
			continue
		if n.get("target") != "watch" or n.get("status") != "report": return "N03 · Auslöser"
		for field in ["title","dialog","choice","prompt","outro"]:
			if not _text(n.get(field)): return "N03 · "+field
	return ""

func _read(path: String) -> Variant:
	var parser := JSON.new()
	if parser.parse(FileAccess.get_file_as_string(path)) != OK:
		error = "JSON · Zeile %d" % parser.get_error_line()
		return null
	return parser.data

func load_data(local_path := LOCAL) -> void:
	error = ""
	var data = _read(SOURCE)
	var issue := validate(data)
	if issue != "":
		push_error("MISSION_REGISTRY.json · "+issue)
		return
	if not preload("res://scripts/save_service.gd").benchmark and FileAccess.file_exists(local_path):
		var patch = _read(local_path)
		var candidate: Dictionary = data.duplicate(true)
		if error.is_empty(): error = _overlay(candidate,patch)
		if error.is_empty(): error = validate(candidate)
		if error.is_empty():
			data = candidate
		else:
			push_warning("Lokale Story verworfen · "+error)
	entries.clear()
	steps.clear()
	for m in data.missions:
		for step in m.steps:
			entries.append(step)
			steps.append([m.id,step.action,step.target,step.prompt])
	patrol = data.night[1]
	report = data.night[2]

# A local text pack cannot replace action IDs, rewards or save positions.
func _overlay(data: Dictionary, patch: Variant) -> String:
	if not patch is Dictionary or patch.size() != 2 or patch.get("schema") != 1 or not patch.get("texts") is Dictionary or patch.texts.is_empty():
		return "Ungültige Textvorlage"
	var targets := {"N02":data.night[1],"N03":data.night[2]}
	for m in data.missions:
		for i in m.steps.size():
			targets["%s/%d" % [m.id,i+1]] = m.steps[i]
	for key in patch.texts:
		var changes = patch.texts[key]
		if not targets.has(key) or not changes is Dictionary or changes.is_empty():
			return "Unbekanntes oder leeres Ziel"
		var step: Dictionary = targets[key]
		for field in changes:
			if field not in ["prompt","dialog","question","reply","speakers","choices","title","choice","outro","replies","answers","retry","return","debrief"] or not step.has(field):
				return key+" · Textfeld nicht verfügbar"
			if step[field] is Dictionary:
				if not changes[field] is Dictionary or changes[field].is_empty(): return key+" · Textliste erwartet"
				for name in changes[field]:
					if not step[field].has(name): return key+" · unbekannter Schlüssel"
					step[field][name] = changes[field][name]
			else:
				step[field] = changes[field]
	return ""
