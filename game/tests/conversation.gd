extends "res://tests/chapter_one.gd"

func wait_frames(n:int):
	for i in n: await physics_frame

func obstacle(at:Vector3):
	var wall:=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	collision.shape=BoxShape3D.new()
	collision.shape.size=Vector3.ONE*.35
	wall.add_child(collision)
	w.add_child(wall)
	wall.global_position=at
	return wall

func check_view(actor):
	var view:=root.get_visible_rect()
	var panel:Rect2=g.dialog.get_global_rect()
	assert(view.encloses(panel))
	for button in g.dialog_box.get_children():
		assert(panel.encloses(button.get_global_rect()))
	var points:PackedVector2Array=[]
	for person in [w.avatar,actor]:
		var eyes:Vector3=g.conversation._eyes(person)
		var pixel:Vector2=w.camera.unproject_position(eyes)
		assert(not w.camera.is_position_behind(eyes))
		assert(view.grow(-48).has_point(pixel) and pixel.x<panel.position.x-48)
		points.append(pixel)
	assert(points[0].distance_to(points[1])>view.size.x*.18)
	print("FACES ",points," PANEL ",panel," VIEW ",view)

func approach():
	await start()
	w.ambience.stop()
	w.ambience.stream=null
	s.film.finish()
	w.detail.weather.set_quality(0)
	await walk(Vector2(-12,-10))
	await action()
	await walk()

func run():
	await approach()
	await wait_frames(12)
	var i:int=g.nearest().index
	var actor=w.npcs[i].node
	var place:Vector3=actor.position
	var orbit:Transform3D=w.camera.global_transform
	var heading:float=w.heading
	# Two identical display names must not select another actor.
	var bystander=w.npcs[2 if i!=2 else 3]
	bystander.name=w.npcs[i].name
	key(KEY_E)
	assert(g.dialog_open and g.conversation.speaker==actor)
	var greeting:String=g.dialog_box.get_child(1).text
	assert(greeting==s.registry.entries[1].dialog)
	await wait_frames(4)
	assert(not g.map_view.visible and not w.action_button.is_visible_in_tree())
	if actor.model:
		assert(w.avatar.motion.current_animation=="Talk")
		assert(actor.motion.current_animation=="Idle")
		assert(bystander.node.model.get_meta("gaze").partner==null)
	await wait_frames(13)
	if actor.model:
		assert(actor.motion.current_animation=="Talk" and w.avatar.motion.current_animation=="Idle")
		assert(w.avatar.model.get_meta("gaze").partner==actor.skeleton)
		for person in [actor,w.avatar]:
			var other=w.avatar if person==actor else actor
			var towards:Vector3=(other.global_position-person.global_position).slide(Vector3.UP)
			assert(-person.global_basis.z.normalized().dot(towards.normalized())>.99)
	var shot:Transform3D=w.camera.global_transform
	assert(not orbit.is_equal_approx(shot))
	var faces:=[g.conversation._eyes(w.avatar),g.conversation._eyes(actor)]
	assert(w.detail.hedge_cover(shot.origin,faces)==0)
	check_view(actor)
	key(KEY_4)
	assert(s.state.seen.is_empty())
	key(KEY_1)
	assert(g.dialog_box.get_child(1).text==s.registry.entries[1].speakers[w.npcs[i].id])
	assert(g.dialog_box.get_child(1).text!=greeting and s.state.seen==[i])
	await wait_frames(10)
	assert(shot.is_equal_approx(w.camera.global_transform) and actor.position==place)
	key(KEY_ESCAPE)
	assert(g.conversation.speaker==null and w.camera.global_transform.is_equal_approx(orbit))
	assert(w.heading==heading and g.map_view.visible and w.action_button.is_visible_in_tree())
	key(KEY_E)
	key(KEY_1)
	await wait_frames(4)
	assert(g.dialog_box.get_child_count()==7)
	# Reading the answer and immediately asking again retains the open side.
	assert(w.camera.global_position.distance_to(shot.origin)<.3)
	check_view(actor)
	key(KEY_3)
	assert(g.dialog_box.get_child(1).text.contains("Baum"))
	# A non-character panel with the same title must release the shot.
	g._open_dialog(w.npcs[i].name,"Test",[])
	await wait_frames(2)
	assert(not g.conversation.speaker and g.dialog.size.x==700)
	if actor.model: assert(w.avatar.model.get_meta("gaze").partner==null)
	g.close_dialog()
	# A wall at either camera mount changes the angle. With both blocked
	# keep the normal collision-tested orbit instead of shooting through walls.
	var wall=obstacle(shot.origin)
	g._open_dialog("Test","Test",[])
	await wait_frames(2)
	g.talk(i)
	await wait_frames(5)
	var reverse:Transform3D=w.camera.global_transform
	print("ANGLE ",shot.origin," -> ",reverse.origin," ",g.conversation._framed)
	assert(g.conversation._framed and reverse.origin.distance_to(shot.origin)>1.)
	# The new path through the hedge changes the NPC's phase. Put a real
	# shrub on the alternative sight line to exercise the same fallback
	# independently of where the two actors stopped to talk.
	g.close_dialog()
	var bush:=MeshInstance3D.new()
	bush.mesh=w.detail.kit.meshes["shrub"]
	bush.position=reverse.origin.lerp(faces[0],.5)
	w.add_child(bush)
	w.detail._hedges.append(bush.global_transform)
	g._open_dialog("Test","Test",[])
	await wait_frames(2)
	g.talk(i)
	await wait_frames(5)
	assert(g.conversation._framed and reverse.origin.distance_to(w.camera.global_position)<.3)
	var cover:int=w.detail.hedge_cover(w.camera.global_position,faces)
	assert(cover>0)
	print("HEDGE PASS · M01 clear, obstructed samples behind wall fallback ",cover)
	check_view(actor)
	g.close_dialog()
	w.detail._hedges.pop_back()
	bush.queue_free()
	var other_wall=obstacle(reverse.origin)
	g._open_dialog("Test","Test",[])
	await wait_frames(2)
	g.talk(i)
	await wait_frames(5)
	assert(not g.conversation._framed and w.camera.current and g.dialog_open)
	wall.queue_free()
	other_wall.queue_free()
	key(KEY_ESCAPE)
	await wait_frames(3)
	var saved:Array=g.Saves.restore().summer.seen
	assert(saved.size()==1 and saved.front()==i and s.state.friends[str(i)]==1)
	await restart()
	assert(s.state.seen.size()==1 and s.state.seen.front()==i and s.state.friends[str(i)]==1)
	assert(not g.conversation.speaker and not g.dialog_open and w.camera.current)
	print("CONVERSATION PASS · M01 · turn taking · 2 angles + blocked · resume")
	quit()
