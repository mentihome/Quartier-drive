extends SceneTree

const Library=preload("res://scripts/characters.gd")
var totals := [0,0]
var sampled := 0

func _initialize() -> void:
	run.call_deferred()

func check(actor: Node3D, tier: int) -> int:
	var animator: AnimationPlayer=actor.get_meta("motion_player")
	var sk: Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
	var data: Dictionary=actor.get_meta("profile")
	var required := ["Idle","Walk","Run","Gesture","Talk","Dance","Smile"]
	if not tier:
		required.append_array(["Sit","Concern"])
		if data.mobility!="crawl":
			required.append_array(["Reach","Eat","Drink","Pickup","PutDown","OpenDoor","Carry","Garden","Craft","Football"])
		if data.mobility=="walk":required.append("Jump")
		if data.playable and data.mobility=="walk":required.append("Grill")
	for clip in required:assert(animator.has_animation(clip),clip)
	for bone in ["head","wrist.R","upperarm01.L","Jaw","Cheeks","Brow"]:
		assert(sk.find_bone(bone)>=0,bone)
	if data.mobility=="wheel":
		assert(sk.find_bone("WheelR")>=0 and sk.find_bone("WheelL")>=0)
	for clip in animator.get_animation_list():
		if clip=="RESET":continue
		animator.play(clip,0)
		animator.advance(0)
		var origin := []
		for i in sk.get_bone_count():origin.append(sk.get_bone_pose(i))
		var changed := false
		for t in [0.19,0.45,0.77]:
			animator.seek(t*animator.current_animation_length,true)
			for i in sk.get_bone_count():
				var pose := sk.get_bone_pose(i)
				assert(pose.is_finite(),clip)
				changed=changed or not pose.is_equal_approx(origin[i])
		assert(changed,clip)
		if clip in ["Talk","Smile","Concern"]:
			var id := sk.find_bone({"Talk":"Jaw","Smile":"Cheeks","Concern":"Brow"}[clip])
			assert(not sk.get_bone_pose(id).origin.is_equal_approx(origin[id].origin),clip)
		sampled+=1
	var triangles := 0
	for mesh in actor.find_children("*","MeshInstance3D",true,false):
		for i in mesh.mesh.get_surface_count():
			triangles+=mesh.mesh.surface_get_array_index_len(i)/3
	totals[tier]+=triangles
	assert(triangles>0)
	return triangles

func run() -> void:
	var paths := Library.roster()
	var adults := 0
	var homes := {}
	for path in paths:
		var full := 0
		var profile := Library.profile(path)
		if profile.get("playable",false):adults+=1
		homes[profile.get("home","")]=true
		for tier in 2:
			var model := Library.load_model(path if tier==0 else path.get_basename()+"_lod.glb")
			assert(model!=null)
			root.add_child(model)
			var count := check(model,tier)
			if tier==0:full=count
			else:assert(count<full)
			model.free()
		print("verified ",path.get_file())
	assert(paths.size()>=12 and adults>=6 and homes.size()>=3)
	print("PASS roster ",paths.size()," adults ",adults," clips ",sampled," triangles ",totals)
	quit()
