extends RefCounted

# The two handles follow the bowed tubes in tools/model_gardens.py.
const TOP := Vector3(0., .499, 0.)
const SIDE := Vector3(-.25145, .24902, 0.)
const ROSE := Vector3(.465, .393, 0.)
const TUBE := Vector3(.218, .242, 0.)
const LENGTH := 4.2
var approach := 0.
var elapsed := 0.

func start():
	approach = 2.65
	elapsed = 0.

func walk(garden, dt: float) -> Vector3:
	if approach <= 0.: return Vector3.ZERO
	var w = garden.w
	var p: Vector3 = w.player.global_position
	var stance: Vector2 = garden.BED + Vector2(.04, -.89)
	var step := stance - Vector2(p.x, p.z)
	approach -= dt
	if approach <= 0. or step.length() > 2.:
		stop(garden)
		w.life.notify("Geh vorne ans Beet.")
		return Vector3.ZERO
	var turn := PI if step.length() < .025 else atan2(-step.x, -step.y)
	w.avatar.rotation.y = rotate_toward(w.avatar.rotation.y, turn, dt * 7.)
	if absf(angle_difference(w.avatar.rotation.y, turn)) > .02: return Vector3.ZERO
	if step.length() < .025:
		approach = 0.
		return Vector3.ZERO
	var speed := minf(1.85, minf(sqrt(14. * step.length()), (2.65 - approach) * 7.))
	var v := (step / dt).limit_length(speed)
	return Vector3(v.x, 0., v.y)

func rest(garden):
	garden.can.basis = Basis.IDENTITY
	garden.can.position = garden.ground(garden.BED, .19) + Vector3.FORWARD * .18

func stop(garden):
	var grip = garden.w.avatar.grip
	if grip and elapsed > 0.:
		grip.weight = 0.
		grip.squat = 0.
		grip.rings.clear()
		grip.targets.clear()
	approach = 0.
	elapsed = 0.
	garden.pouring = 0.
	garden.spray.emitting = false
	rest(garden)

func advance(garden, dt: float):
	if approach > 0.: return
	elapsed = minf(elapsed + dt, LENGTH)
	garden.pouring = LENGTH - elapsed
	var edge: float = minf(elapsed, garden.pouring)
	var reach := smoothstep(.05, .70, edge)
	var lift := smoothstep(.74, 1.42, edge)
	var tilt := smoothstep(1.30, 1.80, edge)
	var can: MeshInstance3D = garden.can
	rest(garden)
	can.position += Vector3(-.365 * tilt, .58 * lift + .07 * tilt, -.07 * lift - .11 * tilt)
	can.basis = Basis(Vector3.UP, -.32 * tilt) * Basis(Vector3.BACK, -1.28 * tilt)
	var grip = garden.w.avatar.grip
	if grip:
		var top := can.to_global(TOP)
		var side := can.to_global(SIDE)
		# Tangents at the crown and at 45 degrees along the side handle.
		var crown := can.global_basis * Basis(Vector3.RIGHT, PI / 2.)
		var rail := can.global_basis * Basis(Vector3.BACK, -atan2(.176, .116))
		grip.targets = {".L":top + crown * Vector3(.012, -.014, -.026),
				".R":side + rail * Vector3(-.026, 0., -.018)}
		grip.rings = {".L":Transform3D(crown, top), ".R":Transform3D(rail, side)}
		grip.weight = reach
		grip.squat = smoothstep(0., .66, edge) * (1.21 - .70 * lift + .13 * tilt)
	# Release drops from the brass face in the direction of the tilted tube.
	garden.spray.direction = can.basis * TUBE.normalized()
	garden.spray.position = can.position + can.basis * ROSE + garden.spray.direction * .05
	garden.spray.emitting = tilt > .96
	if garden.spray.emitting: garden.bloom = 55.
	if garden.pouring <= 0.: stop(garden)
