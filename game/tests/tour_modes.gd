extends SceneTree

const Saves=preload("res://scripts/save_service.gd")

func _initialize():
	if OS.get_environment("XDG_DATA_HOME").is_empty() or Saves.benchmark:
		quit(2)
		return
	for file in [Saves.PATH,Saves.PATH+".bak","user://"+Saves.LEGACY]:
		if FileAccess.file_exists(file):
			quit(2)
			return
	call_deferred("run")

func open_round(title:String):
	var pressed:=false
	for button in current_scene.menu.find_children("*","Button",true,false):
		if button.text==title:
			button.pressed.emit()
			pressed=true
			break
	assert(pressed)
	await scene_changed
	for i in 4:await physics_frame
	assert(current_scene.playing and current_scene.life.summer.current()[0]=="M15")
	assert(Saves.benchmark and Saves.restore().is_empty())

func check_return(original:Array):
	current_scene._open_menu()
	await scene_changed
	for i in 4:await physics_frame
	assert(current_scene.menu.visible and not current_scene.playing and not Saves.benchmark)
	assert(current_scene.selected==3 and current_scene.life.summer.state.wallet[3]==137)
	assert(current_scene.life.summer.state.step==6 and original==saved())

func saved()->Array:
	return [FileAccess.get_file_as_bytes(Saves.PATH),FileAccess.get_file_as_bytes(Saves.PATH+".bak")]

func run():
	assert(change_scene_to_file("res://world/main.tscn")==OK)
	await scene_changed
	current_scene._select(3)
	current_scene.life.summer.state.step=6
	assert(current_scene.life.save_progress())
	current_scene.life.summer.state.wallet[3]=137
	assert(current_scene.life.save_progress())
	var original:=saved()
	assert(original[0]!=original[1])
	await open_round("Proberunde spielen")
	assert(current_scene.selected==3 and not Saves.scripted())
	var pos:Vector3=current_scene.player.position
	current_scene.move_touch=Vector2.UP
	for i in 24:await physics_frame
	assert(current_scene.player.position.distance_to(pos)>1.)
	assert(current_scene.life.save_progress() and original==saved())
	await check_return(original)
	await open_round("90 s ansehen")
	var escape:=InputEventKey.new()
	escape.keycode=KEY_ESCAPE
	escape.pressed=true
	root.push_input(escape)
	await scene_changed
	assert(not Saves.benchmark and original==saved() and current_scene.menu.visible)
	await open_round("90 s ansehen")
	assert(Saves.scripted() and current_scene.selected==0)
	for i in 5600:
		await physics_frame
		if not Saves.scripted():break
	assert(current_scene.life.dialog_open and current_scene.life.summer.current()[0]=="M16")
	assert(current_scene.camera.current and not Saves.scripted() and Saves.benchmark)
	current_scene.life.close_dialog()
	pos=current_scene.player.position
	current_scene.move_touch=Vector2.UP
	for i in 24:await physics_frame
	assert(current_scene.player.position.distance_to(pos)>1.)
	await check_return(original)
	print("TOUR MENU PASS · manual, 90 s, movement, reload, original and backup intact")
	quit()
