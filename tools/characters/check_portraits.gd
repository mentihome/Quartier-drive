extends SceneTree
# Only run in the disposable fixture home created by review.sh.
const Cast = preload("res://scripts/characters.gd")

func _initialize():
	run.call_deferred()

func run():
	for slot in ["41", "42", "43"]:
		for suffix in ["", "_mid", "_lod"]:
			var path: String = "user://atelier/runtime/" + slot + suffix + ".glb"
			var actor := Cast.load_model(path)
			assert(actor != null, path)
			root.add_child(actor)
			var rig: Skeleton3D = actor.find_children("*", "Skeleton3D", true, false)[0]
			var player: AnimationPlayer = actor.get_meta("motion_player")
			assert((rig.find_bone("WheelL") >= 0) == (slot == "43"))
			# Test actual imported keys, including the reduced action library.
			for sample in [["Talk", "Jaw", 0.22], ["Idle", "Blink", 0.6458]]:
				var bone := rig.find_bone(sample[1])
				assert(bone >= 0 and player.has_animation(sample[0]), path)
				player.play(sample[0])
				player.seek(0.0, true)
				var rest := rig.get_bone_pose_position(bone)
				player.seek(player.current_animation_length * sample[2], true)
				var travel := rig.get_bone_pose_position(bone).distance_to(rest)
				assert(is_finite(travel) and travel > 0.003 and travel < 0.015, path + str(sample))
			print("FACIAL TRACKS ", slot, suffix)
			if slot != "43":
				check_stance(actor, rig, player, "Walk")
				check_stance(actor, rig, player, "Run")
			actor.free()
	print("PORTRAITS PASS")
	quit()

# Compare ankle travel in the imported animation to the cycle distance
# used by Cast.playback, assuming a straight, level path at steady speed.
func check_stance(actor: Node3D, rig: Skeleton3D, player: AnimationPlayer, clip: String):
	var stance := 0.50 if clip == "Walk" else 0.30
	var cycle: float = actor.get_meta("profile")[clip.to_lower() + "_cycle"]
	var error := 0.0
	player.play(clip)
	for side in [".L", ".R"]:
		var foot := rig.find_bone("foot" + side)
		assert(foot >= 0)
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
	assert(is_finite(error) and error < 0.01, clip + " stance drifted by " + str(error))
