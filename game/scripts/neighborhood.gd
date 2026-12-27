extends Node

const Library = preload("res://scripts/characters.gd")
const CELL := 0.5
var actors: Array[Node3D] = []
var homes := {}
var states := {}
var grid := AStarGrid2D.new()
var center := Vector2.ZERO
var clock := 8.0
var world
var conversation: Node3D
var mission := {}
var completed := {}
var notification := ""
var flash := 0.0
var progress_path := ""
var ledger := {}
var writable := false

func _restore(slot: String) -> void:
	if OS.has_feature("editor") and "--no-progress" in OS.get_cmdline_user_args():return
	var prefix := "test-progress-" if OS.has_feature("editor") and "--test-progress" in OS.get_cmdline_user_args() else "progress-"
	progress_path = "user://"+prefix+slot+".json"
	writable = true
	if not FileAccess.file_exists(progress_path):return
	var data = JSON.parse_string(FileAccess.get_file_as_string(progress_path))
	if not data is Dictionary or data.get("version")!=1 or not data.get("actors") is Dictionary:
		writable=false
		push_warning("Unbekannter Spielstand bleibt unangetastet.")
		return
	ledger=data.actors
	for actor in actors:
		var record = ledger.get(actor.get_meta("slot"),{})
		if not record is Dictionary:continue
		states[actor].affinity=int(record.get("affinity",0))
		if record.get("done",false):
			completed[actor]=true
		elif data.get("active","")==actor.get_meta("slot"):
			var profile: Dictionary=actor.get_meta("profile")
			mission={"owner":actor,"goal":profile.get("goal",""),"title":profile.get("mission","")}

func _save() -> void:
	if not writable:return
	for actor in actors:
		ledger[actor.get_meta("slot")]={"affinity":states[actor].affinity,"done":completed.has(actor)}
	var active: String="" if mission.is_empty() else mission.owner.get_meta("slot")
	var temp:=progress_path+".tmp"
	var file:=FileAccess.open(temp,FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify({"version":1,"actors":ledger,"active":active}))
		file.flush()
		var valid:=file.get_error()==OK
		file.close()
		if valid and DirAccess.rename_absolute(ProjectSettings.globalize_path(temp),ProjectSettings.globalize_path(progress_path))==OK:return
	push_warning("Missionsstand konnte nicht gesichert werden.")


func _tempo(data: Dictionary) -> float:
	var trait_text := str(data.get("personality","")).to_lower()
	if trait_text.contains("ruhig") or trait_text.contains("entspannt"):return 0.82
	if trait_text.contains("sport") or trait_text.contains("aktiv") or trait_text.contains("lebhaft"):return 1.17
	return 1.0


func _cell(point: Vector3) -> Vector2i:
	return Vector2i(((Vector2(point.x,point.z)-center)/CELL).round())

func _point(cell: Vector2i) -> Vector3:
	var xy := center+Vector2(cell)*CELL
	return Vector3(xy.x,world._height(xy.x,xy.y),xy.y)

func _free(start: Vector2i) -> Vector2i:
	for r in 32:
		for x in range(-r,r+1):
			for z in range(-r,r+1):
				if maxi(absi(x),absi(z))!=r:
					continue
				var c := start+Vector2i(x,z)
				if grid.is_in_boundsv(c) and not grid.is_point_solid(c):
					return c
	return Vector2i.ZERO

func _navigation() -> void:
	if world.in_court:
		grid.region = Rect2i(-15,-6,31,18)
	else:
		center = Vector2(world.player.position.x,world.player.position.z)
		grid.region = Rect2i(-42,-42,85,85)
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	if world.in_court:
		for obstacle in [Vector2i(-7,2),Vector2i(7,2),Vector2i(-9,-3)]:
			grid.fill_solid_region(Rect2i(obstacle-Vector2i(1,1),Vector2i(3,3)))
		return
	for building in world.map_data.get("buildings",[]):
		var poly := PackedVector2Array()
		for p in building.points:
			poly.append((Vector2(p[0],p[1])-center)/CELL)
		var bounds := Rect2(poly[0],Vector2.ZERO)
		for p in poly:bounds=bounds.expand(p)
		var area := Rect2i(bounds.grow(2)).intersection(grid.region)
		for x in range(area.position.x,area.end.x):
			for z in range(area.position.y,area.end.y):
				if Geometry2D.is_point_in_polygon(Vector2(x,z),poly):
					grid.fill_solid_region(Rect2i(x-1,z-1,3,3).intersection(grid.region))

func populate(scene: Node3D, selected: Node3D) -> void:
	world=scene
	_navigation()
	for path in Library.roster():
		var id := path.get_file().get_basename()
		if id==selected.get_meta(&"slot"):continue
		var lod := path.get_basename()+"_lod.glb"
		var actor := Library.load_model(lod if Library.quality<3 and FileAccess.file_exists(lod) else path)
		if not actor:continue
		add_child(actor)
		var data: Dictionary=actor.get_meta(&"profile")
		var i := actors.size()
		var side := -1 if i%2==0 else 1
		var tools := preload("res://scripts/activity.gd").new()
		actor.add_child(tools)
		var home: String=data.get("home","")
		if not homes.has(home):
			var n := homes.size()
			var cell := Vector2i((n%3-1)*11,-5+int(n/3.0)*3)
			if not scene.in_court:
				cell=Vector2i(Vector2.RIGHT.rotated(n*TAU/3.0)*28)
			homes[home]=_free(cell)
		var start := Vector2i(side*(3+int(i/2.0)*2),-4 if i<6 else 5+i%4)
		actor.position=_point(_free(start))
		actor.rotation.y=-side*0.65
		actors.append(actor)
		var schedule := {}
		for block in str(data.get("schedule","0 Walk, 9 Hobby, 19 Home")).split(","):
			var parts := block.strip_edges().split(" ",false)
			if parts.size()==2 and parts[0].is_valid_int():
				schedule[clampi(parts[0].to_int(),0,23)]=parts[1]
		states[actor]={"tools":tools,"plan":schedule,"tempo":_tempo(data),"task":"","path":[],"wait":i*0.37,"mood":data.get("mood","ruhig"),
			"reaction":0.0,"home":homes[home],"index":i,"turn":0,"affinity":0}
		Library.animate(actor,"Idle")
		actor.get_meta("motion_player").seek(0.17*i,true)

	_restore(selected.get_meta("slot"))

func _plan(state: Dictionary) -> String:
	var hour := -1
	for key in state.plan:
		if key<=clock and key>hour:hour=key
	return state.plan.get(hour,"Home")

func _destination(actor: Node3D, state: Dictionary, data: Dictionary) -> Vector2i:
	var i: int=state.index
	if state.task=="Home":
		return _free(state.home+Vector2i(i%3-1,i%2))
	if state.task=="Social":
		var links := str(data.get("relations","")).split(",")
		for other in actors:
			if other==actor:continue
			for link in links:
				if link.strip_edges()!="" and link.strip_edges()==other.get_meta("profile").get("name",""):
					return _free(_cell(other.position)+Vector2i(2,0))
	if state.task=="Hobby":
		var dest: Vector2i={"Football":Vector2i(9,5),"Garden":Vector2i(-12,-2),"Craft":Vector2i(-7,5),
			"Grill":Vector2i(-8,-1),"Dance":Vector2i(0,4)}.get(data.get("activity",""),Vector2i(4,3))
		return _free(dest+Vector2i(i%3-1,i%4))
	state.turn+=1
	var n: int=state.turn
	var radius := 13 if world.in_court else 34
	return _free(Vector2i((i*5+n*7)%(2*radius)-radius,(i*3+n*5)%12-3))

func _step(actor: Node3D,delta: float) -> void:
	var state: Dictionary=states[actor]
	var data: Dictionary=actor.get_meta("profile")
	var player: AnimationPlayer=actor.get_meta("motion_player")
	var task := _plan(state)
	if task!=state.task:
		state.task=task
		state.path=[]
		state.wait=0.0
	if state.reaction>0:
		state.reaction-=delta
		return
	if state.wait>0:
		state.wait-=delta
		return
	if state.path.is_empty():
		var target := _destination(actor,state,data)
		var route := grid.get_id_path(_free(_cell(actor.position)),target,true)
		state.path=route.slice(1)
	if state.path.is_empty():
		var activity: String=data.get("activity","Gesture") if task=="Hobby" else "Talk" if task=="Social" else "Idle"
		if activity=="Grill" and not player.has_animation(activity):activity="Craft"
		if not player.has_animation(activity):activity="Gesture"
		player.speed_scale=1
		Library.animate(actor,activity,0.26)
		if activity in ["Garden","Craft","Football"]:
			state.tools.play(actor,activity)
		state.wait=4.0 if task=="Walk" else 8.0
		return
	if state.tools.kind!="":state.tools.clear()
	var position_next := _point(state.path[0])
	# Give a busy waypoint to the first arrival and pick a different route.
	for neighbor in actors:
		if neighbor==actor:continue
		var radius := 0.81 if Library.mobility(neighbor)=="wheel" or Library.mobility(actor)=="wheel" else 0.60
		var offset := neighbor.position-actor.position
		if offset.length_squared()>1.6 or offset.dot(position_next-actor.position)<=0:continue
		if neighbor.position.distance_to(position_next)<radius and offset.length()<radius+0.05:
			state.path=[]
			state.wait=0.6+0.09*(state.index%7)
			Library.animate(actor,"Gesture" if state.task=="Social" else "Idle",0.16)
			return
	var dir := position_next-actor.position
	var speed: float={"wheel":1.1,"crawl":0.32}.get(Library.mobility(actor),1.14 if data.get("years",20)>=12 else 0.78)
	speed*=state.tempo
	if state.mood=="fröhlich":speed*=1.1
	if state.mood=="besorgt":speed*=0.8
	actor.rotation.y=lerp_angle(actor.rotation.y,atan2(dir.x,dir.z),1.0-exp(-10*delta))
	actor.position=actor.position.move_toward(position_next,speed*delta)
	if actor.position.distance_squared_to(position_next)<0.0001:state.path.pop_front()
	Library.animate(actor,"Walk",0.18)
	player.speed_scale=speed*player.current_animation_length/(TAU*0.325*0.792) if Library.mobility(actor)=="wheel" else Library.playback(actor,"Walk",speed,0.94)

func tick(delta: float) -> void:
	clock=fmod(clock+delta/12.0,24.0)
	flash=maxf(0,flash-delta)
	for actor in actors:
		if actor==conversation:continue
		var distance := actor.position.distance_to(world.player.position)
		actor.visible=distance<48
		var player: AnimationPlayer=actor.get_meta("motion_player")
		player.active=actor.visible
		if states[actor].tools.kind!="" and player.current_animation!=states[actor].tools.kind:
			states[actor].tools.clear()
		var gap := 1.95 if world.action_clip!="" else 1.34
		if conversation and actor!=conversation and actor.position.distance_to(conversation.position)<1.32:
			gap=3.2
		if distance<gap:
			if states[actor].reaction>0:
				states[actor].reaction-=delta
				continue
			Library.animate(actor,"Idle",0.2)
			continue
		_step(actor,delta)

func event(kind: String) -> void:
	for actor in actors:
		if actor==conversation or actor.position.distance_to(world.player.position)>5:continue
		var state: Dictionary=states[actor]
		state.reaction=1.8
		state.wait=0.0
		state.tools.clear()
		var reaction: String=actor.get_meta("profile").get("reaction","Gesture")
		state.mood="besorgt" if reaction=="Concern" else "fröhlich"
		Library.animate(actor,reaction,0.18)
	if mission.get("goal","")==kind:
		var owner: Node3D=mission.owner
		states[owner].affinity+=1
		completed[owner]=true
		notification="Erledigt · "+str(mission.title)
		flash=4
		mission={}
		_save()

func talk(actor: Node3D) -> String:
	conversation=actor
	states[actor].tools.clear()
	actor.get_meta("motion_player").speed_scale=1.0
	var data: Dictionary=actor.get_meta("profile")
	for pair in [[actor,world.avatar],[world.avatar,actor]]:
		var gaze = pair[0].get_meta("gaze")
		gaze.partner=pair[1].find_children("*","Skeleton3D",true,false)[0]
	Library.animate(actor,"Talk",0.16)
	var line: String=data.get("dialog","Hoi!")
	if completed.has(actor):line="Danke für deine Hilfe!"
	elif not mission.is_empty() and mission.owner==actor:line=str(mission.title)
	elif mission.is_empty():line+="  "+str(data.get("mission",""))
	return str(data.get("name",""))+" · "+line

func answer(yes: bool) -> void:
	if not conversation:return
	var data: Dictionary=conversation.get_meta("profile")
	if yes and mission.is_empty() and not completed.has(conversation) and not str(data.get("goal","")).is_empty():
		mission={"owner":conversation,"title":data.get("mission",""),"goal":data.goal}
	states[conversation].mood="fröhlich" if yes else "ruhig"
	states[conversation].affinity+=1 if yes else 0
	_save()

func finish() -> void:
	if conversation:
		conversation.get_meta("gaze").partner=null
		world.avatar.get_meta("gaze").partner=null
		states[conversation].wait=0.0
		conversation=null
