extends StaticBody3D
# All anchors are expressed in the shared world's metre coordinates.
# Group the small primitive shapes on one static body. The existing camera
# sweep, player capsule and visibility rays all see the same surfaces.
const Furniture=preload("res://world/summer/furniture.gd")
var world

func install(w):
	name="FestivalSolids"
	world=w
	w.add_child(self)
	var detail=w.detail
	for p in detail.corridor.PICNIC:
		box(p,Vector3(2.18,.785,1.92))
	post(detail.TRAMPOLINE,detail.NET_RADIUS,2.9)
	post(Furniture.CHAIR,.75,2.05)
	post(Furniture.HEARTH,.5,.5)

func place(p:Vector2,shape:Shape3D,height:float,angle:=0.):
	var child:=CollisionShape3D.new()
	child.position=world._ground_point(p.x,p.y,height*.5-.015)
	child.rotation.y=angle
	child.shape=shape
	add_child(child)

func post(p:Vector2,radius:float,height:float):
	var shape:=CylinderShape3D.new()
	shape.radius=radius
	shape.height=height
	place(p,shape,height)

func box(p:Vector2,size:Vector3,angle:=0.):
	var shape:=BoxShape3D.new()
	shape.size=size
	place(p,shape,size.y,angle)

func rail(a:Vector2,b:Vector2,width:float,height:float):
	# Short spans follow the terrain without a tall collider downhill.
	var n:=ceili(a.distance_to(b)/1.8)
	var dir:=b-a
	for i in n:
		box(a.lerp(b,(i+.5)/n),Vector3(width,height,dir.length()/n+.01),atan2(dir.x,dir.y))

# Old outdoor saves can put the capsule inside what used to be decoration.
# Use the projected geometry while the new physics bodies are still syncing.
func _overlaps(p:Vector3,radius:float)->bool:
	for part:CollisionShape3D in get_children():
		var offset:Vector3=part.transform.affine_inverse()*p
		var distance:=Vector2(offset.x,offset.z).abs()
		if part.shape is BoxShape3D:
			var size:Vector3=part.shape.size
			if (distance-Vector2(size.x,size.z)*.5).max(Vector2.ZERO).length()<radius:return true
		elif distance.length()<part.shape.radius+radius:return true
	return false

# Trimesh walls are hollow. A capsule can fit behind the wall of the
# workshop even though it cannot get back out. Only query nearby outlines
# during recovery, never in the movement loop.
func nearby_buildings(saved:Vector3)->Array[PackedVector2Array]:
	var outlines:Array[PackedVector2Array]=[]
	for building in world.map_data.buildings:
		var points:=PackedVector2Array()
		for vertex in building.points:
			points.append(Vector2(vertex[0],vertex[1]))
		if points.size()<3: continue
		var bounds:=Rect2(points[0],Vector2.ZERO)
		for v in points: bounds=bounds.expand(v)
		if bounds.grow(3.5).has_point(Vector2(saved.x,saved.z)):
			outlines.append(points)
	return outlines

func clear_of_walls(p:Vector2,outlines:Array[PackedVector2Array])->bool:
	for outline in outlines:
		if Geometry2D.is_point_in_polygon(p,outline): return false
		for j in outline.size():
			if p.distance_to(Geometry2D.get_closest_point_to_segment(p,outline[j-1],outline[j]))<.45:
				return false
	return true

func restore_position(saved:Vector3)->Vector3:
	if not _overlaps(saved,.389):return saved
	var outlines:=nearby_buildings(saved)
	var probe:=PhysicsShapeQueryParameters3D.new()
	probe.shape=world.player.get_child(0).shape
	probe.exclude=[world.player.get_rid()]
	var space:PhysicsDirectSpaceState3D=world.get_world_3d().direct_space_state
	for ring in range(1,31):
		for turn in 24:
			var offset:=Vector2.from_angle(turn*TAU/24.)*ring*.1
			var candidate:Vector3=world._ground_point(saved.x+offset.x,saved.z+offset.y,.95)
			if _overlaps(candidate,.45):continue
			if not clear_of_walls(Vector2(candidate.x,candidate.z),outlines): continue
			probe.transform=Transform3D(Basis.IDENTITY,candidate)
			if space.intersect_shape(probe,1).is_empty():return candidate
	# Preserve the record even if a future prop has blocked the entire area.
	return saved
