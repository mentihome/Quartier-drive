extends StaticBody3D
## The capsule follows a continuous slope. Feet use the visible tread tops.
const FIRST := -2.6
const RUN := .34
const RISE := .20
const COUNT := 3
const WIDTH := 2.
var base: Vector3

func install(world: Node3D, platform: Vector3) -> void:
	base = platform
	# Start below the paving to avoid a lip at the bottom. Join the last
	# tread to the deck before the capsule encounters the stage wall.
	var start := FIRST - RUN
	var end := FIRST + (COUNT - 1) * RUN
	var height := COUNT * RISE
	# A flat cap covers the last half tread and overlaps the stage.
	# A box ending in the middle would leave a gap under the landing.
	var points := PackedVector3Array()
	for x in [-WIDTH * .5, WIDTH * .5]:
		points.append(Vector3(x, -.035, start))
		points.append(Vector3(x, height, end))
		points.append(Vector3(x, height, end + RUN * .5))
		points.append(Vector3(x, -.035, end + RUN * .5))
	var collision := CollisionShape3D.new()
	var shape := ConvexPolygonShape3D.new()
	shape.points = points
	collision.shape = shape
	add_child(collision)
	position = platform
	world.add_child(self)

func tread(point: Vector3) -> float:
	var level := floori((point.z - base.z - FIRST) / RUN + .5) + 1
	return base.y + clampi(level, 0, COUNT) * RISE

# A planted ankle alone misses the toe as it crosses the next riser.
# Raise the shoe progressively over the last 12 cm of the approach.
# Negative values are clearance already available below the sole.
func sole_lift(ankle: Vector3, axis: Vector3, clearance: float) -> float:
	var lift := -INF
	var front := FIRST - (RUN + .02) * .5
	for length in [-.046, 0., .144]:
		var point: Vector3 = ankle + axis * length - base
		if absf(point.x) > WIDTH * .5: continue
		var z := point.z - front
		if z <= -.12 or z >= RUN * COUNT + .12: continue
		var height := 0.
		for i in COUNT:
			height += RISE * smoothstep(-.12, 0., z - i * RUN)
		lift = maxf(lift, height + clearance - point.y)
	return lift
