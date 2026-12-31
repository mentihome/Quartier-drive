extends SceneTree

func _initialize():
	for file in OS.get_cmdline_user_args():
		var doc:=GLTFDocument.new()
		var state:=GLTFState.new()
		var err:=doc.append_from_file(file,state)
		print(file.get_file(), " append=",error_string(err))
		if err==OK:
			var model=doc.generate_scene(state)
			print("usable=",model!=null," animations=",state.get_animations().size())
			if model:model.free()
	quit()
