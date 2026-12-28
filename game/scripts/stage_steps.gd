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
