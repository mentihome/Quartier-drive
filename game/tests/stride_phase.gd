extends SceneTree

const Cast = preload("res://scripts/characters.gd")

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var switches := 0
	var largest_error := 0.
	for id in Cast.IDS:
		var actor := Cast.load_id(id, false)
		assert(actor != null)
		root.add_child(actor)
		var player: AnimationPlayer = actor.get_meta("motion_player")
		var walking := Cast.mobility(actor) == "walk"
		# Left and right support as well as the wrap between the last and first frame.
		for source in ["Walk", "Run"]:
			var target := "Run" if source == "Walk" else "Walk"
			for phase: float in [.0, .14, .37, .50, .86, .997]:
				player.play(source, 0.)
				player.advance(0.)
				player.seek(phase * player.current_animation_length, true)
				Cast.animate(actor, target, .13)
				var expected := phase if walking else 0.
				var error := absf(player.current_animation_position / player.current_animation_length - expected)
				largest_error = maxf(largest_error, error)
				assert(error < .0001, id + " lost its support phase switching to " + target)
				player.advance(.031)
				var next := fposmod(expected + .031 / player.current_animation_length, 1.)
				assert(absf(player.current_animation_position / player.current_animation_length - next) < .0001)
				switches += 1
		# An action or a new take must still begin at the authored start marker.
		Cast.animate(actor, "Talk", .13)
		assert(is_zero_approx(player.current_animation_position))
		player.advance(.17)
		Cast.animate(actor, "Walk", .13)
		assert(is_zero_approx(player.current_animation_position))
		player.advance(.17)
		Cast.animate(actor, "Run", 0.)
		assert(is_zero_approx(player.current_animation_position))
		actor.free()
	print("STRIDE PHASE PASS ", switches, " max error ", largest_error)
	quit()
