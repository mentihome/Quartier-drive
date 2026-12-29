extends SceneTree
# Disposable festival profile. Only the starting pose is staged, then the
# regular player controller resolves each drive against production geometry.
const Saves=preload("res://scripts/save_service.gd")
const Furniture=preload("res://world/summer/furniture.gd")
const Houses=preload("res://world/homes/row.gd")
var w
var results:=0
var failures:=0
var folder:=OS.get_environment("NEIGHBORS_OBSTACLES")
var frames:=0

func _initialize():
	if Saves.tour!="play" or not ("--festival-zone" in OS.get_cmdline_user_args() or "--market-zone" in OS.get_cmdline_user_args()) or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	Engine.physics_ticks_per_second=30
	if not folder.is_empty(): RenderingServer.render_loop_enabled=false
	run.call_deferred()

func keyboard(code:Key,down:bool):
	var k:=InputEventKey.new()
	k.physical_keycode=code
	k.keycode=code
	k.pressed=down
	Input.parse_input_event(k)
	Input.flush_buffered_events()
	assert(Input.is_physical_key_pressed(code)==down)

func steer(touch:bool,down:bool):
	if not touch:
		keyboard(KEY_SHIFT,down)
		keyboard(KEY_W,down)
		return
	var event:=InputEventScreenTouch.new()
	event.position=Vector2(158,453)
	event.pressed=down
	root.push_input(event,true)
	if down:
		var drag:=InputEventScreenDrag.new()
		drag.position=event.position+Vector2(0,-91)
		root.push_input(drag,true)
	assert(w.move_touch.is_equal_approx(Vector2.UP if down else Vector2.ZERO))

func pos()->Vector2:
	return Vector2(w.player.position.x,w.player.position.z)

func trial(label:String,p:Vector2,axis:Vector2,extent:float,touch:bool,record:=false):
	var dir:=axis.normalized()
	# Stay clear of the hedge behind the third approach.
	var runup:=1.44 if p==Vector2(-20,-3) else 1.84
	# The large stage leaves 1.62 m to the net. Keep the full capsule
	# outside the wing when sprinting north from that gap.
	if label=="trampoline" and dir.y<0:runup=1.15
	var origin:=p-dir*(extent+runup)
	w.player.position=w._ground_point(origin.x,origin.y,1.01)
	w.player.velocity=Vector3.ZERO
	w.heading=atan2(-dir.x,-dir.y)
	w.avatar.rotation.y=w.heading
	for tick in 12:await physics_frame
	var start:=pos()
	if label in ["stage","trampoline"]:assert(start.distance_to(origin)<.04)
	if record and not folder.is_empty():RenderingServer.render_loop_enabled=true
	steer(touch,true)
	var closest:=INF
	var peak:=0.
	var hit:=false
	for tick in 39:
		await physics_frame
		closest=minf(closest,(p-pos()).dot(dir)-extent)
		peak=maxf(peak,w.player.get_position_delta().slide(Vector3.UP).length()*30.)
		for i in w.player.get_slide_collision_count():
			var c:KinematicCollision3D=w.player.get_slide_collision(i)
			if c.get_normal().dot(Vector3(dir.x,0,dir.y))<-.7:hit=true
	steer(touch,false)
	var distance:=(pos()-start).dot(dir)
	var valid:=hit and closest>.29 and absf(distance-(runup-.4))<.17 and peak>(2.75 if touch else 4.)
	print("DRIVE ",label," ","touch" if touch else "shift-W"," ",snappedf(closest,.01)," ",snappedf(distance,.01)," ",snappedf(peak,.01)," ",hit," ",valid)
	if not valid:failures+=1
	results+=1
	for tick in 6:await physics_frame
	if record and not folder.is_empty():RenderingServer.render_loop_enabled=false

func capture():
	assert(root.get_texture().get_image().save_jpg(folder.path_join("%04d.jpg"%frames),.95)==OK)
	frames+=1

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	w=current_scene
	for tick in 18: await physics_frame
	assert(Saves.benchmark and not Saves.scripted() and w.playing)
	assert(w.life.summer.stage_size=="Grosse Bühne")
	# The stage bodies are installed by the story, outside FestivalSolids.
	var stage_extent:=Vector2(5.5,1.8)
	# Check the original home circuits independently of the active mission.
	for i in w.npcs.size():
		var resident=w.npcs[i]
		for j in 96:
			var p:Vector2=resident.home+Vector2.from_angle(TAU*j/96.)*float(resident.get("radius",1.3))
			var radius:=.38 if i<6 else .265
			assert(not w.detail.solids._overlaps(Vector3(p.x,0,p.y),radius))
			var offset:Vector2=(p-w.terrace.STAGE).abs()-stage_extent
			assert(offset.max(Vector2.ZERO).length()>radius)
	print("CIRCUITS PASS · 96 samples on each of 12 home circles")
	if not folder.is_empty():RenderingServer.frame_post_draw.connect(capture)
	for touch in [false,true]:
		var sign_dir:=1 if touch else -1
		var east:=Vector2.RIGHT*sign_dir
		var south:=Vector2.DOWN*sign_dir
		var detail=w.detail
		for table in detail.corridor.PICNIC:
			await trial("table"+str(table),table,east,1.09,touch,table==Vector2(-22,-13) and not touch)
		await trial("trampoline",detail.TRAMPOLINE,south,detail.NET_RADIUS,touch,touch)
		await trial("chair",Furniture.CHAIR,east,.76,touch)
		await trial("bowl",Furniture.HEARTH,east,.49,touch)
		await trial("tree",Vector2(-25,-10),east,.38,touch)
		await trial("small_tree",Vector2(-21,-18),east,.21,touch)
		await trial("cart",Vector2(-1,10),south,.4,touch)
		await trial("wood",Vector2(-55,-15),east,.055,touch,not touch)
		await trial("hedge",Vector2(-16.7,-6),east,.3,touch)
		await trial("garage_hedge",Vector2(-6.5,-62.5),Vector2.RIGHT,.26,touch)
		await trial("garden_hedge",Vector2(-18,11),Vector2.LEFT,.26,touch)
		var axis:=Vector2(.298,.955).normalized()
		var along:=Vector2(axis.y,-axis.x)
		await trial("return_hedge",Houses.SITES[2]-along*.86+axis*1.45,along,.36,touch)
		for i in [0,1,3]:
			await trial("canopy"+str(i+1),Houses.SITES[i]+along*4.08-axis*2.22,axis,.096,touch)
		await trial("garage",Vector2(-.5,-71.775),Vector2.RIGHT,0.,touch)
		for i in Houses.SITES.size():
			var door:Vector2=Houses.SITES[i]+Vector2(2,-.62)
			if i==2:
				var entry:Vector3=detail.workshop_threshold
				door=Vector2(entry.x,entry.z)+Vector2(.298,.955)*.23
			await trial("house"+str(i+1),door,Vector2(.298,.955),0.,touch)
		await trial("stage",w.terrace.STAGE,east,stage_extent.x,touch)
	if not folder.is_empty():RenderingServer.frame_post_draw.disconnect(capture)
	assert(not FileAccess.file_exists(Saves.PATH))
	print("DRIVES ",results," missed ",failures," frames ",frames)
	if failures or results!=46:
		quit(1)
		return
	print("SOLIDS PASS · 23 approaches with keyboard sprint and touch")
	quit()
