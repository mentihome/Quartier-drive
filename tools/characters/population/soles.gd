extends SceneTree
const Cast=preload("res://scripts/characters.gd")
func _initialize():
	run.call_deferred()

# Test the lowest skinned vertex of each shoe at the portrait pose.
# A per-side minimum catches an uneven rest pose. This does not measure
# slip during a stride or contact with terrain in an active mission.
func run():
	assert("--residents" in OS.get_cmdline_user_args())
	for t in [0,1,2]:
		Cast.quality=t
		for n in 6:
			var actor=Cast.public_actor("adult"+str(n))
			assert(actor and actor.has_meta("resident"))
			root.add_child(actor)
			var sk:Skeleton3D=actor.find_children("*","Skeleton3D",true,false)[0]
			var body=actor.find_child("Resident",true,false)
			var player=actor.get_meta("motion_player")
			player.play("Idle")
			player.advance(.28)
			var mats=[]
			for i in body.skin.get_bind_count():
				var bone=body.skin.get_bind_bone(i)
				if bone<0:bone=sk.find_bone(body.skin.get_bind_name(i))
				mats.append(sk.global_transform*sk.get_bone_global_pose(bone)*body.skin.get_bind_pose(i))
			var sole=[INF,INF]
			for s in body.mesh.get_surface_count():
				var a=body.mesh.surface_get_arrays(s)
				var pos=a[Mesh.ARRAY_VERTEX]
				var ids=a[Mesh.ARRAY_BONES]
				var wt=a[Mesh.ARRAY_WEIGHTS]
				assert(ids.size()==pos.size()*4 and wt.size()==ids.size())
				for i in pos.size():
					var p=Vector3.ZERO
					for k in range(4):
						var j=4*i+k
						if wt[j]>0:p+=(mats[ids[j]]*pos[i])*wt[j]
					var side=int(p.x>0)
					sole[side]=min(sole[side],p.y)
			for height in sole:assert(absf(height)<.005)
			print("SHOE ",t," ",n," ",sole)
			actor.free()
	print("SOLE TEST PASS · 36 shoes")
	quit()
