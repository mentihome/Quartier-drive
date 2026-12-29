extends SceneTree
# Run with -- --tour-play --festival-zone using a disposable profile.
const Saves=preload("res://scripts/save_service.gd")

func _initialize():
	if Saves.tour!="play" or not "--festival-zone" in OS.get_cmdline_user_args() or OS.get_environment("XDG_DATA_HOME").is_empty():
		quit(2)
		return
	call_deferred("run")

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	for i in 8: await physics_frame
	var world=current_scene
	assert(Saves.benchmark and not Saves.scripted() and world.playing)
	assert(world.life.summer.stage_size=="Grosse Bühne")
	assert(world.life.summer.current()[0]=="M15")
	for channel in ["bark","normal_tex","rough","cavities","moss"]:
		assert(world.detail.kit.tree_materials.park_rind.get_shader_parameter(channel) is Texture2D)
	assert(world.detail.kit.tree_materials.fir.get_shader_parameter("relief").get_height()==1024)
	for key in ["Privet","Fescue","Sedge","Hydrangea","Salvia","EmmePorchMetal","EmmeReveal"]:
		assert(world.detail.kit.meshes.has(key))
	var pos:Vector3=world.player.position
	assert(Vector2(pos.x,pos.z).distance_to(Vector2(-4.2,12.3))<.3)
	world.move_touch=Vector2.LEFT.rotated(world.heading)
	for i in 24: await physics_frame
	world.move_touch=Vector2.ZERO
	assert(pos.slide(Vector3.UP).distance_to(world.player.position.slide(Vector3.UP))>.5)
	var game=world.life
	var index:int=game.items.find_custom(func(item): return item.id=="snack")
	assert(index>=0)
	var basket=game.items[index].node
	assert(basket.get_child(0).mesh is ArrayMesh)
	assert(basket.get_child(0).mesh.surface_get_arrays(0)[Mesh.ARRAY_COLOR]!=null)
	game.pick(index)
	assert(game.held==index and not basket.get_child(1).visible)
	game.drop_or_shoot()
	assert(game.held==-1 and basket.get_child(1).visible)
	assert(basket.position.distance_to(world.player.position)<1.5)
	assert(not FileAccess.file_exists(Saves.PATH))
	print("FESTIVAL ZONE PASS · movement, basket pickup/drop, no save, materials and large stage")
	quit()
