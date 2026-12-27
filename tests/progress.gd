extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func enter(scene: String) -> Node:
	var world = load("res://world/"+scene+".tscn").instantiate()
	root.add_child(world)
	world.get_child(-1)._accept()
	return world

func run() -> void:
	if not "--test-progress" in OS.get_cmdline_user_args():
		push_error("Use -- --test-progress to isolate the test save.")
		quit(1)
		return
	var lib=load("res://scripts/characters.gd")
	for path in lib.roster():
		var id: String=path.get_file().get_basename()
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://test-progress-"+id+".json"))
	var world=enter("court")
	var life=world.life
	var giver=life.actors[0]
	var slot=giver.get_meta("slot")
	life.talk(giver)
	life.answer(true)
	life.finish()
	var goal=life.mission.goal
	world.free()
	world=enter("main")
	life=world.life
	assert(life.mission.owner.get_meta("slot")==slot)
	assert(life.mission.goal==goal)
	life.event(goal)
	assert(life.completed.has(life.actors[0]))
	world.free()
	world=enter("court")
	life=world.life
	assert(life.mission.is_empty())
	assert(life.completed.has(life.actors[0]))
	assert(life.states[life.actors[0]].affinity==2)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(life.progress_path))
	print("PASS persisted active and completed mission across court/main/court")
	quit()
