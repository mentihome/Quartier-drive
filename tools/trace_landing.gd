extends "res://tests/world_corridor.gd"
# Observe the original test, with a copy of the controller script in
# the resource cache for this process only. No changes to motion or input.
var controller:Script
func _initialize():
	var home:=OS.get_environment("XDG_DATA_HOME")
	if home.is_empty() or not OS.get_user_data_dir().begins_with(home+"/") or FileAccess.file_exists("user://summer_v2.json"):
		quit(2)
		return
	controller=load("res://scripts/main.gd")
	var src:String=controller.source_code
	var entry:="\tif roaming:\n\t\tplanar=stride("
	assert(src.count(entry)==1)
	var probe:="\t\tplanar=life.summer.approach_speaker(planar,delta)"
	print("LIMITER PRESENT ",src.contains(probe))
	src=src.replace(entry,"\tvar probe_pre:=planar\n"+entry)
	if src.contains(probe):
		src=src.replace(probe,"\t\tprobe_pre=planar\n"+probe)
	else:
		src=src.replace("\tplayer.velocity.x=planar.x","\tprobe_pre=planar\n\tplayer.velocity.x=planar.x")
	var marker:="\tplayer.move_and_slide()"
	assert(src.count(marker)==1)
	var sample:="""
	if roaming and life.summer.state.step in [6,7] and player.position.z> -7.5:
		var probe_hits:Array=[]
		for probe_i in player.get_slide_collision_count():
			var probe_contact=player.get_slide_collision(probe_i)
			var probe_body=probe_contact.get_collider()
			probe_hits.append([str(probe_body.get_path()),str(probe_contact.get_normal()),probe_contact.get_collider_shape_index(),probe_body.get_class()])
		var probe_actor=npcs[6].node
		var probe_requested:=Vector2(local.x,local.z)*run_speed
		var probe_v:=player.get_position_delta()/delta
		var probe_gap:float=(player.position-probe_actor.position).slide(Vector3.UP).length()
		var probe_current:Array=life.summer.current()
		var probe_target:String=life.summer.objective_id()
		var probe_selected:Dictionary=life.nearest()
		var probe_focus:=str(probe_selected.get("kind",""))
		if probe_focus=="npc":probe_focus=npcs[probe_selected.index].id
		print("TRACE ",JSON.stringify({"frame":Engine.get_physics_frames(),"step":life.summer.state.step,"task":probe_current[0],"action":probe_current[1],"target":probe_target,"focus":probe_focus,"actor":npcs[6].id,"at":str(player.position),"npc":str(probe_actor.position),"gap":probe_gap,"requested":probe_requested.length(),"request_vec":str(probe_requested),"pre":probe_pre.length(),"pre_vec":str(probe_pre),"post":planar.length(),"post_vec":str(planar),"actual":Vector2(probe_v.x,probe_v.z).length(),"actual_vec":str(probe_v),"contacts":probe_hits}))
"""
	src=src.replace(marker,marker+sample)
	controller.source_code=src
	if controller.reload()!=OK:
		quit(2)
		return
	super._initialize()
