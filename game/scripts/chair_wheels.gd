extends SkeletonModifier3D

# Rear hubs and optional caster pairs. All distances are local to the skeleton, +Z forward,
# wheel centres one radius above the floor. The route owns all translation.
var _previous: Transform3D
var _started := false
var _sides: Array[RunningGear] = []

class RunningGear:
	var rear: int
	var fork: int
	var caster: int
	var hub: Transform3D
	var stem: Transform3D
	var tyre: Transform3D
	var drive := 0.
	var swivel := 0.
	var roll := 0.

	func bind(sk: Skeleton3D, side: String, steer: bool) -> bool:
		rear = sk.find_bone("Wheel" + side)
		fork = sk.find_bone("Fork" + side)
		caster = sk.find_bone("Caster" + side)
		if rear < 0: return false
		hub = sk.get_bone_global_rest(rear)
		if not steer: return hub.origin.y > .01
		if fork < 0 or caster < 0: return false
		stem = sk.get_bone_global_rest(fork)
		tyre = sk.get_bone_global_rest(caster)
		return hub.origin.y > .01 and tyre.origin.y > .01 and stem.origin.z > tyre.origin.z

	func advance(relative: Transform3D) -> void:
		# Signed travel automatically gives opposite wheel spins in a pivot.
		var forward := (Vector3.BACK + relative.basis.z).normalized()
		drive = wrapf(drive + (relative * hub.origin - hub.origin).dot(forward) / hub.origin.y, -PI, PI)
		if caster < 0: return
		var travel := relative * stem.origin - stem.origin
		var distance := Vector2(travel.x, travel.z).length()
		if distance < .000001: return
		# Trail sets the distance required to swing the fork into line.
		var trail := stem.origin.z - tyre.origin.z
		var tangent := relative.basis.inverse() * travel
		var aim := atan2(tangent.x, tangent.z)
		var next := rotate_toward(swivel, aim, distance / trail)
		var start := Basis(Vector3.UP, swivel)
		var finish := Basis(Vector3.UP, next)
		var offset := tyre.origin - stem.origin
		var path := travel + relative.basis * (finish * offset) - start * offset
		var direction := (start.z + relative.basis * finish.z).normalized()
		roll = wrapf(roll + path.dot(direction) / tyre.origin.y, -PI, PI)
		swivel = next

	func apply(sk: Skeleton3D) -> void:
		sk.set_bone_global_pose(rear, Transform3D(Basis(Vector3.RIGHT, drive) * hub.basis, hub.origin))
		if caster < 0: return
		var yaw := Basis(Vector3.UP, swivel)
		sk.set_bone_global_pose(fork, Transform3D(yaw * stem.basis, stem.origin))
		var centre := stem.origin + yaw * (tyre.origin - stem.origin)
		sk.set_bone_global_pose(caster, Transform3D(yaw * Basis(Vector3.RIGHT, roll) * tyre.basis, centre))

func bind(sk: Skeleton3D) -> bool:
	_sides.clear()
	_started = false
	var steer := sk.find_bone("CasterL") >= 0 or sk.find_bone("CasterR") >= 0
	for side in ["L", "R"]:
		var gear := RunningGear.new()
		if not gear.bind(sk, side, steer):
			_sides.clear()
			return false
		_sides.append(gear)
	return true

func _process_modification() -> void:
	var sk := get_skeleton()
	# Pitch is suspension travel over kerbs, not a steering command.
	# The route advances in XZ. Keep the scale for non-unit imported rigs.
	var current := sk.global_transform
	current.origin.y = 0.
	var front := current.basis.z
	current.basis = Basis(Vector3.UP, atan2(front.x, front.z)).scaled(Vector3.ONE * front.length())
	var delta := _previous.affine_inverse() * current if _started else Transform3D.IDENTITY
	_previous = current
	_started = true
	# A respawn or room transition is not a wheel stroke.
	for side in _sides:
		if delta.origin.length_squared() < 1.:
			side.advance(delta)
		side.apply(sk)
