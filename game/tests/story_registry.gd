extends SceneTree

const Registry = preload("res://scripts/story_registry.gd")

func _initialize():
	var registry := Registry.new()
	var base = JSON.parse_string(FileAccess.get_file_as_string(Registry.SOURCE))
	assert(registry.validate(base) == "")
	for field in ["requires","id","steps","status"]:
		var broken: Dictionary = base.duplicate(true)
		broken.missions[0].erase(field)
		assert(registry.validate(broken) != "")
	for field in ["action","target","prompt","dialog","choices"]:
		var broken: Dictionary = base.duplicate(true)
		broken.missions[0].steps[0].erase(field)
		assert(registry.validate(broken) != "")
	var invalid: Dictionary = base.duplicate(true)
	invalid.missions[0].steps.reverse()
	assert(registry.validate(invalid) != "")
	invalid = base.duplicate(true)
	invalid.missions[1].steps[1].speakers.erase("adult2")
	assert(registry.validate(invalid) != "")
	for field in ["dialog","replies"]:
		invalid = base.duplicate(true)
		invalid.missions.back().steps[0].erase(field)
		assert(registry.validate(invalid) != "")
	invalid = base.duplicate(true)
	invalid.missions.back().steps[0].replies.erase("no")
	assert(registry.validate(invalid) != "")
	for index in [9,10]:
		invalid = base.duplicate(true)
		invalid.missions[index].steps[0].replies.erase("Rätselduell")
		assert(registry.validate(invalid)!="")
	invalid = base.duplicate(true)
	invalid.night[2].target = "unknown"
	assert(registry.validate(invalid) != "")
	for field in ["choices","answers","title","return","prompt","retry","question","replies","debrief"]:
		invalid=base.duplicate(true)
		invalid.night[1].erase(field)
		assert(registry.validate(invalid)!="")
	for wrong in [{"answers":{"two":"Einen Streifen melden"}},{"choices":{"skip":"Los"}},{"target":"watch"}]:
		invalid=base.duplicate(true)
		var modify:={"schema":1,"texts":{"N02":wrong}}
		assert(registry._overlay(invalid,modify)!="" or registry.validate(invalid)!="")
	registry.load_data(ProjectSettings.globalize_path("res://../docs/dot.example.json"))
	assert(registry.error=="" and registry.entries[10].choices.Alleine=="Ich versuche es selbst.")
	assert(registry.entries.back().replies.work.begins_with("Zäme hei") and registry.entries.back().replies.no=="Nei.")
	assert(registry.patrol.answers.one=="Ein breiter Streifen" and registry.patrol.choices.line.begins_with("Ich prüfe"))
	assert(registry.entries[1].dialog=="Hallo! Was ist das für ein Brief?")
	assert(registry.entries[1].speakers.adult1.begins_with("In der Garage"))
	var file := "user://registry_test_%d.json" % Time.get_ticks_usec()
	var patch := {"schema":1,"texts":{"M11/1":{"replies":{"Versöhnen":"Am Grill sind wir ein Team."}},"M02/3":{"choices":{"Gold":"Sonnengelb"}},"N03":{"prompt":"Zur Garage"}}}
	var writer := FileAccess.open(file,FileAccess.WRITE)
	writer.store_string(JSON.stringify(patch))
	writer.close()
	registry.load_data(file)
	assert(registry.error == "" and registry.steps.size()==47)
	assert(registry.entries[28].replies["Versöhnen"]=="Am Grill sind wir ein Team.")
	assert(registry.entries[8].choices.Gold=="Sonnengelb" and registry.report.prompt=="Zur Garage")
	for bad in [{"action":"skip"},{"choices":{"Grün":"Falsch"}},{"choices":{"Blau":"Gold – richtig sommerlech."}},{"prompt":42}]:
		var copy: Dictionary = base.duplicate(true)
		var bad_patch := patch.duplicate(true)
		bad_patch.texts["M02/3"].merge(bad,true)
		assert(registry._overlay(copy,bad_patch)!="" or registry.validate(copy)!="")
	registry.load_data(file+".missing")
	assert(registry.entries[8].choices.Gold==base.missions[1].steps[2].choices.Gold and registry.steps.size()==47)
	DirAccess.remove_absolute(file)
	print("STORY REGISTRY PASS")
	quit()
