extends SceneTree

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var world = load("res://world/court.tscn").instantiate()
	root.add_child(world)
	var picker=world.get_child(-1)
	assert(picker.slots.size()>=6)
	for i in picker.slots.size():
		var data: Dictionary = world.Characters.profile(picker.slots[i])
		assert(data.years>=18 and data.playable)
		assert(picker.preview.get_meta("motion_player").has_animation("Idle"))
		picker._select(1)
	picker._accept()
	var life = world.life
	var positions := {}
	for npc in life.actors:
		positions[npc]=npc.position
	assert(life.homes.size()>=3)
	for i in 110:await physics_frame
	var active := 0
	for actor in positions:
		if positions[actor].distance_to(actor.position)>0.1:active+=1
	assert(active>=6)
	for hour in [10,13,15,21]:
		life.clock=float(hour)
		for i in 4:await physics_frame
		assert(life.states[life.actors[0]].task=={10:"Hobby",13:"Home",15:"Social",21:"Home"}[hour])
	var npc=life.actors[0]
	world.friend=npc
	world._begin("Talk")
	world._response(false)
	assert(life.mission.is_empty())
	world._begin("Talk")
	world._response(true)
	assert(not life.mission.is_empty())
	life.event(life.mission.goal)
	assert(life.completed.has(npc))
	for clip in ["Craft","Football","Dance","Garden","Jump","Smile"]:
		world._perform(clip)
		for i in 15:await physics_frame
		assert(world.avatar.get_meta("motion_player").current_animation==clip)
		for i in 180:await physics_frame
		assert(world.mode=="")
	print("PASS adult filter, NPC movement, schedules, responses, mission and activity menu")
	quit()
