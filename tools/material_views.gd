extends "res://tests/world_corridor.gd"

# Compare only public fixtures in the running M15 world.
func run():
	var path:=OS.get_environment("MODEL_VIEWS")
	assert(DirAccess.dir_exists_absolute(path) and not FileAccess.file_exists("res://world/private_profiles.json"))
	assert(not OS.get_environment("XDG_DATA_HOME").is_empty())
	RenderingServer.render_loop_enabled=false
	await start()
	summer.film.finish()
	w.ambience.stop()
	summer.state.step=32
	summer.state.minutes=1140
	summer.state.choices["M12-build"]="Grosse Bühne"
	summer.state.choices["M14-game"]="band"
	summer.refresh()
	w.detail.weather.mode=1
	w.detail.market.dock_cart(false)
	for layer in w.find_children("*","CanvasLayer",true,false):layer.hide()
	for label in w.find_children("*","Label3D",true,false):
		if not w.detail.kit.is_ancestor_of(label):label.hide()
	var cam:=Camera3D.new()
	w.add_child(cam)
	cam.current=true
	cam.fov=49.
	var poses:=[
		["haus",Vector3(-2.4,1.83,12.2),Vector3(-2.05,1.98,19.2)],
		["glace",w._ground_point(-2.45,12.65,1.54),w._ground_point(-1,10,1.22)],
		["sitz",w._ground_point(-26.65,-8.1,1.43),w._ground_point(-29.25,-8.75,1.09)],
		["garten",w._ground_point(-28.18,-6.51,1.22),w._ground_point(-29.28,-8.01,.59)],
		["baum",w._ground_point(-30.4,-13.2,1.39),w._ground_point(-25,-10,2.5)],
		["grill",w._ground_point(-30.25,-13.67,1.65),w._ground_point(-28,-12,.77)],
		["buehne",w._ground_point(-27,-5.5,1.56),w._ground_point(-31,1,1.55)],
		["tor",w._ground_point(-49,1,1.6),w._ground_point(-45,-10,.91)],
		["garage",Vector3(-17,4,-70),Vector3(-4,2,-79)]]
	var hill:="hill" in OS.get_cmdline_user_args()
	if hill:
		poses=[
			["wiese",Vector3(39,12.4,34),Vector3(-52,1,55)],
			["holz",w._ground_point(24,17,2.0),Vector3(14,4,21)],
			["weg",w._ground_point(19,9,1.7),w._ground_point(20,-6,1.35)],
			["hang",Vector3(52,19,31),Vector3(0,3,6)],
			["gartenweg",w._ground_point(21,5,1.8),Vector3(12,2,13)],
			["giebel",w._ground_point(27,-4,3),Vector3(14,3,-4)],
			["tal",Vector3(44,15,14),Vector3(-3,4,-16)]]
	var lane:="lane" in OS.get_cmdline_user_args()
	if lane:
		poses=[
			["balkon",w._ground_point(-9,-13,2.3),Vector3(-3,3,-5)],
			["violett",w._ground_point(-10,-33,1.85),Vector3(-1,2.2,-25)],
			["gelb",w._ground_point(-6,10,1.8),Vector3(-1,1.87,19)],
			["baum",w._ground_point(-18,-5,1.62),w._ground_point(-25,-10,1.9)],
			["garage",w._ground_point(-11,-72,1.9),w._ground_point(-1,-78,1.15)],
			["staender",w._ground_point(-13,-8,1.78),Vector3(-6,2.83,-4)],
			["bogen",w._ground_point(-4.24,-35,1.64),Vector3(.51,1.23,-30.8)],
			["wurzel",w._ground_point(-21,-12,1.24),w._ground_point(-25,-10,.96)],
			["weg",w._ground_point(-12,-18,1.78),Vector3(-16,1.42,-3)]]
	var places:="places" in OS.get_cmdline_user_args()
	if places:
		poses=[
			["ofen",w._ground_point(19.65,-34.6,1.62),w._ground_point(16,-39,1.05)],
			["bad",w._ground_point(13,-10.9,2.05),w._ground_point(9,-16,.65)],
			["hasen",w._ground_point(7.9,12,1.34),w._ground_point(5.6,8.45,.78)],
			["schaukel",w._ground_point(-19,-15,1.56),w._ground_point(-23,-17,1.34)],
			["giessen",w._ground_point(14.4,4.6,1.3),w._ground_point(12.7,7.3,.44)],
			["stall",w._ground_point(5.6,9.86,1.18),w._ground_point(6.35,6.63,.72)],
			["holzplatz",w._ground_point(-22,-11,1.6),w._ground_point(-24.5,-15.5,1.3)],
			["garten",Vector3(28,14,-6),Vector3(9,1,-19)]]
	for level in [2,0]:
		w.detail.weather.set_quality(level)
		for pose in poses:
			if "wiese" in OS.get_cmdline_user_args() and pose[0]!="wiese":continue
			if "pc-study" in OS.get_cmdline_user_args() and (level==0 or pose[0] not in ["haus","glace","sitz","garten"]):continue
			if hill and level==0 and pose[0] not in ["holz","weg"]:continue
			if lane and level==0 and pose[0] not in ["balkon","baum"]:continue
			if places and level==0 and pose[0] not in ["bad","hasen"]:continue
			if not places and not lane and not hill and level==0 and pose[0] not in ["glace","garten","haus","sitz"]:continue
			summer.state.minutes=1140
			summer.seconds=0
			w.detail.weather.update_sky(1140,summer.state.day)
			cam.position=pose[1]
			cam.look_at(pose[2])
			RenderingServer.render_loop_enabled=true
			for i in 2:await RenderingServer.frame_post_draw
			print("VIEW ",pose[0],level," ",cam.global_transform," cost ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME)," ",RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
			assert(root.get_texture().get_image().save_jpg(path.path_join(pose[0]+str(level)+".jpg"),.96)==OK)
			RenderingServer.render_loop_enabled=false
	w.queue_free()
	for i in 3:await process_frame
	print("MODEL VIEWS PASS")
	quit()
