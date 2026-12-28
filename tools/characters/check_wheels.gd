extends SceneTree
# Pass exported GLBs after "--". Sample the data before gameplay correction.
func _initialize() -> void:
	var paths := OS.get_cmdline_user_args()
	if paths.is_empty():
		printerr("Pass one or more wheelchair GLB paths after --")
		quit(2)
		return
	for path in paths:
		if not check_file(path):
			printerr("Wheel rotation check failed for ",path.get_file())
			quit(1)
			return
	print("WHEEL CLIPS PASS ", paths.size())
	quit()

func check_file(path: String) -> bool:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	if doc.append_from_file(path, state) != OK: return false
	var actor := doc.generate_scene(state)
	if not actor: return false
	var players := actor.find_children("*","AnimationPlayer",true,false)
	var rigs := actor.find_children("*","Skeleton3D",true,false)
	var valid := not players.is_empty() and not rigs.is_empty()
	if valid:
		var hubs := ["WheelL", "WheelR"]
		if rigs[0].find_bone("CasterL") >= 0 or rigs[0].find_bone("CasterR") >= 0:
			hubs.append_array(["CasterL", "CasterR"])
		for clip in ["Walk","Run"]:
			if not players[0].has_animation(clip):
				valid = false
				break
			var anim: Animation = players[0].get_animation(clip)
			for name in hubs:
				if not check_track(anim, name, 4. if name.begins_with("Caster") else 1.):
					valid = false
	actor.free()
	return valid

func check_track(anim: Animation, hub: String, expected: float) -> bool:
	for i in anim.get_track_count():
		if anim.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
		if anim.track_get_path(i).get_concatenated_subnames() != hub: continue
		# Accumulate short signed steps. Endpoints alone cannot detect a
		# reversed half-turn or even a completely stationary wheel.
		var previous := anim.rotation_track_interpolate(i, 0.)
		var angle := 0.
		for sample in range(1, 129):
			var q := anim.rotation_track_interpolate(i, anim.length * sample / 128.)
			var axis := Basis(q * previous.inverse()) * Vector3.UP
			var step := atan2(axis.z, axis.y)
			if step < -.00001 or absf(axis.x) > .001: return false
			angle += step
			previous = q
		print("ROLL ", hub, " ", angle / TAU)
		return absf(angle / TAU - expected) < .001
	return false
