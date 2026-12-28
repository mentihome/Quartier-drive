extends "res://tests/chapter_one.gd"

func run():
	await start()
	s.film.finish()
	for i in 4:await physics_frame
	var weather=w.detail.weather
	var sun:DirectionalLight3D=weather.sun
	weather.set_quality(2)
	var original=g.Saves.restore()
	g.meter.display()
	for level in [0,1,2]:
		var button:Button
		for option in g.dialog_box.get_children():
			if option is Button and option.pressed.is_connected(g.meter.cycle_quality):
				button=option
		assert(button and button.text.ends_with(g.meter.PRESETS[level]))
		button.pressed.emit()
		assert(weather.preset==level)
		assert(sun.shadow_enabled==(level!=0))
		assert(sun.directional_shadow_mode==DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS)
		assert(is_equal_approx(sun.directional_shadow_max_distance,[24.,36.,47.][level]))
		for group in w.detail.kit.batches:
			if group[2]=="bough":
				assert(group[0].visible and group[0].cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
	g.close_dialog()
	assert(g.Saves.restore()==original)
	await check_walk_shade()
	check_distance()
	w.compact_hud=false
	g.hud.layout()
	await physics_frame
	check_labels()
	for away in [false,true]:
		var f=g.football
		f.start(away,0,"",true)
		for i in 4:await physics_frame
		var shade=f.arena.get_node("PitchShade")
		for level in [2,0,1,2]:
			weather.set_quality(level)
			for i in 2:await physics_frame
			assert(w.get_node("WalkShade").multimesh.visible_instance_count==0)
			assert(shade.used>7 and shade.used<=19 and shade.multimesh.visible_instance_count==shade.used)
			assert(shade.position==f.CENTER)
			assert(shade.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF)
		var initial:int=w.selected
		g.swap_button.pressed.emit()
		for i in 4:await physics_frame
		assert(w.selected!=initial and shade.used>7)
		f.abandon()
		for i in 2:await physics_frame
		assert(w.selected==initial and not is_instance_valid(shade))
	w.queue_free()
	await process_frame
	print("LIGHTING PASS · labels, camera, distance, cast, both pitches, return")
	quit()

func check_walk_shade():
	var shade=w.get_node("WalkShade")
	var weather=w.detail.weather
	var initial:int=w.selected
	weather.set_quality(0)
	for step in [0,1,-1]:
		if step!=0:
			w._open_menu()
			w._select(step)
			w.menu.enter.pressed.emit()
			s.film.finish()
		for i in 6:await process_frame
		assert(shade.rig==w.avatar.skeleton and is_instance_valid(shade.rig))
		assert(shade.used>0 and shade.used==shade.multimesh.visible_instance_count)
		assert(shade.rig.skeleton_updated.is_connected(shade._place_shadows))
	assert(w.selected==initial)
	weather.set_quality(2)
	for i in 2:await process_frame
	assert(shade.used==0 and not w.avatar.skeleton.skeleton_updated.is_connected(shade._place_shadows))

func check_distance():
	var actor=w.npcs[1].node
	var camera:Camera3D=w.camera
	var origin:=camera.global_position
	assert(actor.visible and not actor.shadow_parts.is_empty())
	for pair in [[15.,true],[31.,true],[34.,false],[31.,false],[29.,true],[39.,false]]:
		camera.global_position=actor.global_position+Vector3.BACK*pair[0]
		actor._update_shadows()
		assert(actor.casts_nearby==pair[1] and actor.visible)
		for part in actor.shadow_parts:
			assert((part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_ON)==pair[1])
	actor.stage_pose("Talk")
	actor._update_shadows()
	assert(actor.casts_nearby)
	actor.stage_pose("")
	camera.global_position=origin
	actor._update_shadows()

func check_labels():
	var label:Label3D=g.destinations[0].label
	var original:=label.global_position
	var canvas:=root.get_visible_rect().size
	for point in [g.map_view.get_global_rect().get_center(),g.pass_button.get_parent().get_global_rect().get_center(),g.objective.get_global_rect().get_center(),Vector2(1,canvas.y*.5)]:
		label.global_position=w.camera.project_position(point,6.)
		g._size_world_labels()
		assert(label.visible and label.scale.x<.01)
	label.global_position=w.camera.project_position(canvas*.5,6.)
	g._size_world_labels()
	assert(label.scale.x>.99)
	label.hide()
	g._size_world_labels()
	assert(not label.visible)
	label.show()
	label.global_position=original
