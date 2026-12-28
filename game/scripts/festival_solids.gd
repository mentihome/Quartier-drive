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

func restore_position(saved:Vector3)->Vector3:
	if not _overlaps(saved,.389):return saved
	var probe:=PhysicsShapeQueryParameters3D.new()
	probe.shape=world.player.get_child(0).shape
	probe.exclude=[world.player.get_rid()]
	var space:PhysicsDirectSpaceState3D=world.get_world_3d().direct_space_state
	for ring in range(1,31):
		for turn in 24:
			var offset:=Vector2.from_angle(turn*TAU/24.)*ring*.1
			var candidate:Vector3=world._ground_point(saved.x+offset.x,saved.z+offset.y,.95)
			if _overlaps(candidate,.45):continue
			probe.transform=Transform3D(Basis.IDENTITY,candidate)
			if space.intersect_shape(probe,1).is_empty():return candidate
	# Preserve the record even if a future prop has blocked the entire area.
	return saved
