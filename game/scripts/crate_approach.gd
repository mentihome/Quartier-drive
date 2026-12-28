extends RefCounted
## Only the interaction requests this movement. A pending pickup never owns the
## item and is not part of the save. Life commits the pickup on reaching it.

var index := -1
var remaining := 0.
var settle := 0.
var speed := 0.

func start(item: int) -> void:
	index = item
	remaining = 2.65
	speed = 0.

func cancel() -> void:
	index = -1
	settle = 0.

func busy() -> bool:
	return index >= 0 or settle > 0.

func velocity(life: Node, dt: float) -> Vector3:
	if index < 0:
		settle = maxf(0., settle - dt)
		return Vector3.ZERO
	var w = life.world
	var item: Dictionary = life.items[index]
	remaining -= dt
	if life.dialog_open or life.activity.active or life.football.active or life.held >= 0 \
			or item.done or item.zone != life.zone or life.summer.film.scene_id != "":
		cancel()
		return Vector3.ZERO
	var target: Vector3 = item.node.global_position
	var from: Vector3 = w.player.global_position
	var offset := (target - from) * Vector3(1, 0, 1)
	var dist := offset.length()
	if remaining <= 0. or dist > 3.25:
		cancel()
		life.notify("Kein freier Weg zur Getränkekiste.")
		return Vector3.ZERO

	# Turn first. When standing on the box step back along the same heading.
	var facing: float = w.avatar.rotation.y
	var goal := atan2(-offset.x, -offset.z) if dist > .01 else facing
	facing = rotate_toward(facing, goal, dt * 6.)
	w.avatar.rotation.y = facing
	if absf(angle_difference(facing, goal)) > .005:
		return Vector3.ZERO
	if dist < .49 or dist > .81:
		var step := (.61 - dist) if dist < .49 else (.72 - dist)
		speed = minf(speed + dt * 6., 1.9)
		return Vector3.BACK.rotated(Vector3.UP, goal) * clampf(step / dt, -speed, speed)
	# Check the last arm length too. A narrow obstacle can fit between the
	# capsule and the box even when we are within normal picking distance.
	var ray := PhysicsRayQueryParameters3D.create(from, target + Vector3.UP * .18, 1, [w.player.get_rid()])
	var pickup := index
	cancel()
	if absf(from.y - target.y - .61) > .32 or not w.get_world_3d().direct_space_state.intersect_ray(ray).is_empty():
		life.notify("Greif von der anderen Seite nach der Getränkekiste.")
		return Vector3.ZERO
	life.pick(pickup)
	settle = .48
	return Vector3.ZERO
