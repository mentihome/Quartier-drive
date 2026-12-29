extends SceneTree
# Default to the disposable review.sh fixture. A complete local atelier is opt-in.
const Cast = preload("res://scripts/characters.gd")

func _initialize():
	run.call_deferred()

func run():
	var roster := "--roster" in OS.get_cmdline_user_args()
	var slots := Cast.bindings() if roster else {"adult0":"41", "adult1":"42", "child0":"43"}
	var seen := {}
	for role in Cast.IDS if roster else slots.keys():
		var slot := str(slots.get(role, ""))
		if not slot.is_valid_int() or slot.length() < 2 or slot.length() > 6 or slot[0] in ["+", "-"] or seen.has(slot):
			push_error("Missing, invalid or repeated binding for " + role)
			quit(1)
			return
		seen[slot] = true
		for suffix in ["", "_mid", "_lod"]:
			var path: String = "user://atelier/runtime/" + slot + suffix + ".glb"
			var actor := Cast.load_model(path)
			if not actor or not Cast.valid_profile(role, actor.get_meta("profile")):
				push_error("Could not load role " + role + suffix)
				quit(1)
				return
			root.add_child(actor)
			var rig: Skeleton3D = actor.find_children("*", "Skeleton3D", true, false)[0]
			var player: AnimationPlayer = actor.get_meta("motion_player")
			for wheel in ["WheelL", "WheelR"]:
				if (rig.find_bone(wheel) >= 0) != (role == "child0"):
					push_error("Wheel rig mismatch for " + role + suffix)
					quit(1)
					return
			# Test actual imported keys, including the reduced action library.
			for sample in [["Talk", "Jaw", 0.22], ["Idle", "Blink", 0.6458]]:
				var bone := rig.find_bone(sample[1])
				if bone < 0 or not player.has_animation(sample[0]):
					push_error("Missing bone or clip for " + role + suffix)
					quit(1)
					return
				player.play(sample[0])
				player.seek(0.0, true)
				var rest := rig.get_bone_pose_position(bone)
				player.seek(player.current_animation_length * sample[2], true)
				var travel := rig.get_bone_pose_position(bone).distance_to(rest)
				if not is_finite(travel) or travel <= 0.003 or travel >= 0.015:
					push_error("Facial travel outside limits for " + role + suffix + " " + sample[1])
					quit(1)
					return
			print("FACIAL TRACKS ", role, suffix)
			if Cast.mobility(actor) == "walk":
				for clip in ["Walk", "Run"]:
					if not check_stance(actor, rig, player, clip):
						push_error("Foot drift above 1 cm for " + role + suffix + " " + clip)
						quit(1)
						return
			actor.free()
	print("PORTRAITS PASS")
	quit()

# Compare ankle travel in the imported animation to the cycle distance
# used by Cast.playback, assuming a straight, level path at steady speed.
func check_stance(actor: Node3D, rig: Skeleton3D, player: AnimationPlayer, clip: String) -> bool:
	var stance := 0.50 if clip == "Walk" else 0.30
	var cycle: float = actor.get_meta("profile").get(clip.to_lower() + "_cycle", 0.0)
	if not is_finite(cycle) or cycle <= 0:
		return false
	var error := 0.0
	player.play(clip)
	for side in [".L", ".R"]:
		var foot := rig.find_bone("foot" + side)
		if foot < 0:
			return false
		var anchor := Vector3.ZERO
		for sample in 21:
			var phase := stance * (sample / 20.0 - 0.5)
			var t := fposmod(phase + (0.5 if side == ".L" else 0.0), 1.0)
			player.seek(t * player.current_animation_length, true)
			var point := rig.to_global(rig.get_bone_global_pose(foot).origin)
			if sample == 0:
				anchor = point
			var target := anchor + Vector3.FORWARD * cycle * stance * sample / 20.0
			error = maxf(error, point.distance_to(target))
	print("STANCE ", clip, " ", error)
	return is_finite(error) and error < 0.01
