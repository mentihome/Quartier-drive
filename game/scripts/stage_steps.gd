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

# The shared trainers extend behind the heel as well as beyond the
# toe bone. Coordinates are in multiples of standing ankle height.
# Include the outside edges when the foot turns across a riser.
const SOLE := [
	Vector2(0., -1.08), Vector2(.40, -.90), Vector2(.62, -.38), Vector2(.68, .45),
	Vector2(.62, 1.25), Vector2(.40, 1.81), Vector2(.24, 1.96), Vector2(0., 2.),
	Vector2(-.24, 1.96), Vector2(-.40, 1.81), Vector2(-.62, 1.25), Vector2(-.68, .45),
	Vector2(-.62, -.38), Vector2(-.40, -.90)
]

# Negative values are available clearance. Blend over the last part
# of the approach, using the actual leading edge for each orientation.
func sole_lift(ankle: Vector3, shoe: Basis, clearance: float) -> float:
	var front := FIRST - (RUN + .02) * .5
	var centre := ankle - base - shoe.y * clearance
	var lift := -INF
	for sample: Vector2 in SOLE:
		var point := centre + (shoe.x * sample.x + shoe.z * sample.y) * clearance
		if absf(point.x) > WIDTH * .5: continue
		var z := point.z - front
		if z <= -.12 or z >= RUN * COUNT + .12: continue
		# Only the nearest riser can be in the transition band.
		var step := clampi(roundi(z / RUN), 0, COUNT - 1)
		var height := RISE * (step + smoothstep(-.058, 0., z - step * RUN))
		lift = maxf(lift, height - point.y)
	return lift
