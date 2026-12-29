extends SceneTree
const Cast=preload("res://scripts/characters.gd")

func _initialize():
	run.call_deferred()

func run():
	var checks:=0
	var joints:=PackedStringArray()
	var clips:=PackedStringArray()
	for i in 6:
		var prev:=1000000
		for tier in ["","_mid","_lod"]:
			var id:="adult"+str(i)
			var file:String="res://cast/population/"+id+tier+".res"
			assert(ResourceLoader.exists(file))
			var resource:PackedScene=load(file)
			assert(resource.get_meta("license").contains("Copyright (c) 2020 Microsoft"))
			assert(Cast.valid_profile(id,resource.get_meta("profile")))
			var actor=Cast.prepare_actor(resource.instantiate(),file,resource.get_meta("profile"))
			assert(actor and actor.has_meta("jersey") and actor.has_meta("gaze"))
			root.add_child(actor)
			var rig:Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
			var names:=PackedStringArray()
			for bone in rig.get_bone_count():names.append(rig.get_bone_name(bone))
			if joints.is_empty():joints=names
			assert(joints==names and names.has("Gaze.R") and names.has("Blink"))
			var player:AnimationPlayer=actor.get_meta("motion_player")
			var keys:=player.get_animation_list()
			if clips.is_empty():clips=keys
			assert(keys==clips and keys.size()>=21)
			var polys:=0
			var found:=0
			for part in actor.find_children("*","MeshInstance3D",true,false):
				for k in part.mesh.get_surface_count():
					polys+=part.mesh.surface_get_arrays(k)[Mesh.ARRAY_INDEX].size()/3
					var mat=part.mesh.surface_get_material(k)
					if not mat.resource_name.begins_with("Rocketbox_"):continue
					found+=1
					assert(mat.albedo_texture and mat.albedo_texture.get_width()==[1024,512,256][["","_mid","_lod"].find(tier)])
					assert(mat.albedo_texture.get_image()!=null)
					if not mat.resource_name.contains("opacity"):
						assert(mat.normal_texture.get_width()>0 and mat.roughness_texture.get_width()>0)
			assert(found>=2 and polys>0 and polys<prev)
			prev=polys
			for key in keys:
				player.play(key)
				player.advance(player.get_animation(key).length*.36)
				assert(player.is_playing())
				for b in rig.get_bone_count():assert(rig.get_bone_global_pose(b).is_finite())
				checks+=1
			print("PASS ",id,tier," ",polys," triangles ",joints.size()," joints ",keys.size()," clips")
			root.remove_child(actor)
			actor.free()
	print("RESIDENT CHECKS ",checks)
	quit()
