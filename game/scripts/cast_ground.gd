extends RefCounted
# The 0.4 street surface has no collision and spans two triangles per segment.
# Only move the visual mesh, leaving the shared physics and save positions alone.
const CELL := 10.
const Arrival = preload("res://world/summer/arrival.gd")
var cells := {}
var arrival: Arrival
var paving: TriangleMesh
var paving_bounds: Rect2

func _init(world) -> void:
	# The gravel and landing are above the terrain collider. Share one
	# acceleration structure over their rendered triangles across the cast.
	arrival = world.detail.arrival
	var faces := PackedVector3Array()
	for path in world.detail.corridor.footpaths:
		faces.append_array(path.global_transform * path.mesh.get_faces())
	if not faces.is_empty():
		paving = TriangleMesh.new()
		paving.create_from_faces(faces)
		paving_bounds = Rect2(Vector2(faces[0].x,faces[0].z),Vector2.ZERO)
		for v in faces:
			paving_bounds = paving_bounds.expand(Vector2(v.x,v.z))
	for road in world.map_data.get("roads",[]):
		for i in range(1,road.points.size()):
			var a:=Vector2(road.points[i-1][0],road.points[i-1][1])
			var b:=Vector2(road.points[i][0],road.points[i][1])
			var length:=a.distance_to(b)
			var width:=float(road.width)
			if length<.02 or width<=0:continue
			var side:=(b-a).normalized().orthogonal()*width/2
			var corners:=[a+side,a-side,b+side,b-side]
			var heights:=PackedFloat32Array()
			for p in corners:heights.append(world._height(p.x,p.y)+.15)
			var bounds:=Rect2(a,Vector2.ZERO).expand(b).grow(width/2)
			var first:=_key(bounds.position)
			var last:=_key(bounds.end)
			var segment:=[a+side,(b-a)/(length*length),-2*side/(width*width),heights]
			for x in range(first.x,last.x+1):
				for y in range(first.y,last.y+1):
					var key:=Vector2i(x,y)
					if not cells.has(key):cells[key]=[]
					cells[key].append(segment)

func _key(point:Vector2) -> Vector2i:
	return Vector2i((point/CELL).floor())

func lift(position:Vector3,foot:float) -> float:
	var point:=Vector2(position.x,position.z)
	var top:=maxf(foot,arrival.surface_y(position))
	for segment in cells.get(_key(point),[]):
		var offset:Vector2=point-segment[0]
		var u:=offset.dot(segment[1])
		var v:=offset.dot(segment[2])
		if minf(u,v)<0 or maxf(u,v)>1:continue
		var h:PackedFloat32Array=segment[3]
		if u+v<=1:
			top=maxf(top,h[0]+u*(h[2]-h[0])+v*(h[1]-h[0]))
		else:
			top=maxf(top,h[3]+(1-u)*(h[1]-h[3])+(1-v)*(h[2]-h[3]))
	if paving and paving_bounds.has_point(point):
		var start := Vector3(point.x,foot+.55,point.y)
		var hit := paving.intersect_segment(start,Vector3(point.x,foot,point.y))
		if not hit.is_empty():
			top = maxf(top,hit.position.y)
	return clampf(top-foot,0,.55)

# A crawling rig has contacts on both sides of the origin. Estimate the
# supporting plane in world axes so turning in place cannot change the slope.
func crawl_normal(world, centre: Vector3) -> Vector3:
	const REACH := .24
	var dx := _rise(world, centre, Vector3.RIGHT * REACH)
	var dz := _rise(world, centre, Vector3.BACK * REACH)
	return Vector3(-dx, 2. * REACH, -dz).normalized()

func _rise(world, centre: Vector3, offset: Vector3) -> float:
	var low := centre - offset
	var high := centre + offset
	low.y = world._height(low.x, low.z)
	high.y = world._height(high.x, high.z)
	low.y += lift(low, low.y)
	high.y += lift(high, high.y)
	# Ignore a kerb or the edge of a plank. A discontinuity is not a ramp.
	if absf((low.y + high.y) * .5 - centre.y) > .025: return 0.
	return clampf(high.y - low.y, -.12, .12)
