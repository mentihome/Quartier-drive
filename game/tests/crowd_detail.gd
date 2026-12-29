extends "res://tests/world_corridor.gd"

func check_skin(part:MeshInstance3D,full:Mesh):
	var mesh:=part.mesh
	assert(mesh!=full and mesh.surface_get_array_index_len(0)<=full.surface_get_array_index_len(0)/2)
	var streams:=mesh.surface_get_arrays(0)
	var vertices:int=streams[Mesh.ARRAY_VERTEX].size()
	var indices:PackedInt32Array=streams[Mesh.ARRAY_INDEX]
	for index in indices:assert(index>=0 and index<vertices)
	var bones:PackedInt32Array=streams[Mesh.ARRAY_BONES]
	var weights:PackedFloat32Array=streams[Mesh.ARRAY_WEIGHTS]
	assert(weights.size()==bones.size() and weights.size()==vertices*4)
	for i in vertices:
		var total:=0.
		for j in 4:
			var bone:=bones[i*4+j]
			assert(bone>=0 and bone<part.skin.get_bind_count())
			total+=weights[i*4+j]
		assert(absf(total-1.)<.001)

func run():
	await start()
	summer.film.finish()
	for i in 6:await process_frame
	assert(w.avatar.controlled and not w.avatar.crowd_detail)
	var weather=w.detail.weather
	var eye:Camera3D=w.camera
	var previous:=eye.global_transform
	var fov:=eye.fov
	eye.fov=58.
	assert(eye.current)
	weather.set_quality(0)
	for i in 7:
		var actor=w.npcs[i].node
		var detail=actor.crowd_detail
		eye.global_transform=Transform3D(Basis.IDENTITY,actor.global_position+Vector3.BACK*2.)
		actor._update_shadows()
		assert(not detail.distant and detail.parts.size()==(2 if i==0 else 1))
		var part:MeshInstance3D=actor.model.find_child("Henley",true,false)
		var skin:=part.skin
		var material:=part.get_active_material(0)
		var full:=part.mesh
		var skeleton=actor.skeleton
		eye.global_position=actor.global_position+Vector3.BACK*20.
		actor._update_shadows()
		assert(detail.distant and actor.skeleton==skeleton and skin==part.skin)
		assert(part.get_active_material(0)==material)
		for pair in detail.parts:check_skin(pair.node,pair.full)
		actor.stage_pose("Talk")
		assert(not detail.distant and part.mesh==full and part.get_active_material(0)==material)
		actor.stage_pose("")
	var actor=w.npcs[1].node
	# Simulate a replacement asset under the same stable ID.
	var cache:=load("res://world/crowd/adult1.res")
	var checksum:String=cache.get_meta("source")
	cache.set_meta("source","out-of-date")
	var stale:=preload("res://scripts/crowd_detail.gd").new()
	stale.prepare(actor.model,actor.role)
	cache.set_meta("source",checksum)
	assert(stale.parts.is_empty())
	# At 720 logical pixels, FOV 58, hold the previous choice around 8 m.
	for pair in [[5.,false],[8.,false],[15.,true],[8.,true],[5.,false],[15.,true]]:
		eye.global_position=actor.global_position+Vector3.BACK*pair[0]
		actor._update_shadows()
		assert(actor.crowd_detail.distant==pair[1])
	eye.fov=20.
	actor._update_shadows()
	assert(not actor.crowd_detail.distant)
	eye.fov=fov
	actor._update_shadows()
	assert(actor.crowd_detail.distant)
	actor.crowd_detail.update(actor,summer.film.camera)
	assert(not actor.crowd_detail.distant)
	for level in [1,2,0]:
		weather.set_quality(level)
		actor._update_shadows()
		assert(actor.crowd_detail.distant==(level==0))
	game.meter.display()
	actor._update_shadows()
	assert(game.dialog_open and not actor.crowd_detail.distant)
	game.close_dialog()
	eye.global_transform=previous
	var f=game.football
	f.start(false,0,"",true)
	for i in 5:await physics_frame
	var original:int=w.selected
	for step in 2:
		assert(not w.avatar.crowd_detail and f.squad.players.size()==4)
		for player in f.squad.players:assert(not player.crowd_detail)
		if step==0:
			game.swap_button.pressed.emit()
			for i in 4:await physics_frame
			assert(w.selected!=original)
	f.abandon()
	for i in 4:await physics_frame
	assert(w.selected==original and not w.avatar.crowd_detail)
	print("CROWD DETAIL PASS · seven rigs, skin, kit, lens, film, menu, pitch, switch")
	w.queue_free()
	for i in 3:await process_frame
	quit()
