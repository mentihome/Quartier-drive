extends Node3D
## World anchors only. The shared movie controller owns camera, input and timing.
const Site = preload("res://world/summer/terrace.gd")
const PICNIC := [Vector2(-22,-13), Vector2(-26,-5), Vector2(-20,-3)]
const TRUNK := Site.TREE
const WIDTH := 1.8
const STAGE_FORK := Vector2(-28,-3)
var world:Node3D
var tracks := {}
var footpaths:Array[MeshInstance3D]=[]
var paths:Array[PackedVector2Array]=[]

func setup(w:Node3D,kit):
	world=w
	name="Quartier"
	# These positions follow the existing lane, leaving the interaction points intact.
	var junction:=Vector2(-18,-10)
	var turn:=Vector2(-21,-7)
	var approach:=Vector2(-23.5,-4)
	paths.append(PackedVector2Array([Vector2(-13,-10),junction,Vector2(-23.8,-10)]))
	paths.append(PackedVector2Array([junction,turn,approach,Site.LANDING]))
	paths.append(PackedVector2Array([Site.LANDING,STAGE_FORK,Vector2(-34,-6),Vector2(-36,-10)]))
	paths.append(PackedVector2Array([STAGE_FORK,Vector2(-30,-2),Vector2(-32.69,-4.45)]))
	for line in paths:pave(kit,line)
	# Leave room for child0's turning circle, including the outside wheel.
	var court:=Site.LANDING
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 32:
		var a:=Vector2.from_angle(TAU*i/32.)
		var b:=Vector2.from_angle(TAU*(i+1)/32.)
		for j in 6:
			var r:=float(j)/3.
			var ring:=[a*r,b*(r+1./3.),a*(r+1./3.)]
			if j>0: ring.append_array([a*r,b*r,b*(r+1./3.)])
			for v in ring:
				var p:Vector2=court+v
				surface.set_color(Color(clampf(-edge_distance(p)*2.5,0.,1.),1,1))
				surface.add_vertex(w._ground_point(p.x,p.y,.055))
	add_surface(kit,surface)
	var body:=StaticBody3D.new()
	body.name="Festbaum"
	body.position=w._ground_point(TRUNK.x,TRUNK.y,1.35)
	var collider:=CollisionShape3D.new()
	var shape:=CylinderShape3D.new()
	shape.height=2.7
	shape.radius=.38
	collider.shape=shape
	body.add_child(collider)
	add_child(body)
	track("C00",[Vector3(-12,14,-104),Vector3(-12,9,-90),Vector3(-11,6,-76),Vector3(-10,5,-58),
		Vector3(-11.5,4,-33),Vector3(-12.9,3,-19),Vector3(-15,2.4,-12),Vector3(-19,1.9,-10)])
	track("C03",[Vector3(-42,7,-24),Vector3(-37,6,-20),Vector3(-36,4,-14),Vector3(-37,3,-10)])

func add_surface(kit,surface:SurfaceTool):
	surface.generate_normals()
	var node:=MeshInstance3D.new()
	node.mesh=surface.commit()
	node.material_override=kit.material("gravel_pavers")
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	footpaths.append(node)

func on_path(point:Vector2) -> bool:
	if point.distance_squared_to(Site.LANDING)<4.8: return true
	for path in paths:
		for i in range(1,path.size()):
			var near_point:=Geometry2D.get_closest_point_to_segment(point,path[i-1],path[i])
			if point.distance_squared_to(near_point)<1.45: return true
	return false

func pave(kit,points:PackedVector2Array):
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for corner in points:
		for j in 20:
			for v in [Vector2.ZERO,Vector2.from_angle(j*PI*.1)*.9,Vector2.from_angle((j+1)*PI*.1)*.9]:
				surface.set_color(Color(clampf(-edge_distance(corner+v)*2.5,0.,1.),1,1))
				surface.add_vertex(world._ground_point(corner.x+v.x,corner.y+v.y,.033))
	for i in range(1,points.size()):
		var a:Vector2=points[i-1]
		var b:Vector2=points[i]
		var axis:=(b-a).normalized()
		var across:=axis.orthogonal()
		var steps:=ceili(a.distance_to(b)*3.)
		for j in steps:
			var p:=a.lerp(b,float(j)/steps)
			var q:=a.lerp(b,float(j+1)/steps)
			for strip in 6:
				var u:=across*(strip-3)*WIDTH/6.
				var v:=u+across*WIDTH/6.
				for point in [p+u,p+v,q+u,q+u,p+v,q+v]:
					surface.set_color(Color(clampf(-edge_distance(point)*2.5,0.,1.),1,1))
					surface.add_vertex(world._ground_point(point.x,point.y,.038+.002*i))
	add_surface(kit,surface)

func edge_distance(point:Vector2)->float:
	var d:=point.distance_to(Site.LANDING)-2.
	for line in paths:
		for i in range(1,line.size()):
			var p:=Geometry2D.get_closest_point_to_segment(point,line[i-1],line[i])
			d=minf(d,point.distance_to(p)-WIDTH*.5)
	return d

func track(id:String,points:Array):
	var path:=Path3D.new()
	path.name=id
	path.curve=Curve3D.new()
	for i in points.size():
		var p:Vector3=points[i]
		var tangent:Vector3=(points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)])/6.
		path.curve.add_point(world._ground_point(p.x,p.z,p.y),-tangent,tangent)
	add_child(path)
	tracks[id]=path.curve

func shot(id:String,progress:float) -> Transform3D:
	var curve:Curve3D=tracks[id]
	var distance:=curve.get_baked_length()*clampf(progress,0.,1.)
	var eye:=curve.sample_baked(distance,true)
	var target:Vector3=world._ground_point(Site.CENTER.x,Site.CENTER.y,.25)
	if id=="C00":
		var ahead:=curve.sample_baked(minf(distance+14.,curve.get_baked_length()),true)
		var vista:Vector3=world._ground_point(-11,-50,-1.)
		target=vista.lerp(ahead,smoothstep(0.,.31,progress)).lerp(world._ground_point(TRUNK.x,TRUNK.y,1.65),smoothstep(.76,1.,progress))
	return Transform3D(Basis.IDENTITY,eye).looking_at(target)

# StoryFilm samples these routes directly, including the first frame and pause.
const ESTABLISHING_SECONDS := {"C00":6.0,"C03":5.5}
