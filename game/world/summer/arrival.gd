extends RefCounted
## Dress the existing residential bend. Leave the last bay open for M01.
var w
var k
var hinges:Dictionary={}
const ALLOY:=Color("#afb1ad")

# A single copy of the drawn apron and curved junction serves shoes, shadows
# and footfalls. These surfaces sit above the original terrain collider.
var asphalt:TriangleMesh
var bounds:AABB

func surface_y(p:Vector3)->float:
	if not asphalt or p.x<bounds.position.x or p.x>bounds.end.x or p.z<bounds.position.z or p.z>bounds.end.z:
		return -INF
	var hit:=asphalt.intersect_segment(Vector3(p.x,bounds.end.y+.1,p.z),Vector3(p.x,bounds.position.y-.1,p.z))
	return -INF if hit.is_empty() else hit.position.y

func build(world,kit,level:float):
	w=world
	k=kit
	var paving:=SurfaceTool.new()
	paving.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last:=PackedVector3Array()
	for i in 81:
		var z:=-86.5+i*.25
		var apron:=smoothstep(-86.5,-84.35,z)*(1.-smoothstep(-69.8,-66.5,z))
		var lane:=-7.48-(z+82.82)*.108
		var start:=lane-.25
		var stop:=lerpf(lane,-.39,apron)
		var row:=PackedVector3Array()
		for j in 17:
			var x:=lerpf(start,stop,j/16.)
			row.append(w._ground_point(x,z,.168))
			if i and j:
				for v in [last[j-1],last[j],row[j-1],row[j-1],last[j],row[j]]:
					paving.add_vertex(v)
		if i and (z<-84.25 or z>-69.75):
			k.bar(last[-1],row[-1],.145,Color("#c1b6a4"),"gravel")
		last=row
	if not "survey-layout" in OS.get_cmdline_user_args():
		# The two 5 m wide strips meet at a bend. Their outer corners
		# leave a wedge when the old through road ends at the forecourt.
		var junction:=Vector2(-12.59,-84.86)
		var incoming:=(junction-Vector2(-11.58,-89.)).normalized()
		var outgoing:=(Vector2(-10.04,-83.84)-junction).normalized()
		var a:=-incoming.orthogonal()*2.5
		var b:=-outgoing.orthogonal()*2.5
		var origin:Vector3=w._ground_point(junction.x,junction.y,.15)
		var prev:Vector3=w._ground_point(junction.x+a.x,junction.y+a.y,.15)
		for i in range(1,13):
			var v:=junction+a.slerp(b,i/12.)
			var q:Vector3=w._ground_point(v.x,v.y,.15)
			for vertex in [origin,prev,q]: paving.add_vertex(vertex)
			k.bar(prev,q,.156,Color("#caba9e"),"gravel")
			prev=q
	paving.generate_normals()
	var pad:=MeshInstance3D.new()
	pad.mesh=paving.commit()
	bounds=pad.mesh.get_aabb()
	asphalt=pad.mesh.generate_triangle_mesh()
	pad.material_override=k.material("gravel",Color("#686562"))
	pad.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.add_child(pad)
	for i in 5:
		var z:=-84.2+i*3.55
		# Continue the recessed jambs down to the sloping apron.
		var toe:float=w._height(-.82,z)+.14
		if toe<level:
			k.piece(Vector3(-.679,(level+toe)*.5,z),Vector3(.228,level-toe+.018,.23),Color("#d1cbbf"),"lime")
		# Short yellow end marks keep the garage apron visually open.
		for j in 2:
			var x:=-6.85+.22*j
			var a:Vector3=w._ground_point(x,z,.184)
			var b:Vector3=w._ground_point(x+.22,z,.184)
			k.piece((a+b)*.5,Vector3(.09,.009,a.distance_to(b)),Color("#ffcc37"),"lime",Basis.looking_at(b-a))
		for side in [-1,1]:
			if (i==0 and side<0) or (i==4 and side>0):continue
			var a:Vector3=w._ground_point(-6.83,z,.185)
			var b:Vector3=w._ground_point(-6.83,z+.23*side,.185)
			k.piece((a+b)*.5,Vector3(.09,.009,a.distance_to(b)),Color("#ffcc37"),"lime",Basis.looking_at(b-a))
	for side in [-1,1]:
		k.piece(Vector3(3,level+2.83,-77+side*7.64),Vector3(7.46,.21,.115),ALLOY)
		k.piece(Vector3(3+side*3.67,level+2.83,-77),Vector3(.115,.21,15.37),ALLOY)
	k.piece(Vector3(-.816,level+2.53,-77),Vector3(.122,.51,15.68),Color("#d1cbbf"),"lime",Basis.IDENTITY,"box",115)
	var prefab:=preload("res://world/market/Valley.glb").instantiate()
	for part in prefab.get_children():
		if part is MeshInstance3D:
			k.meshes["Estate"+part.name]=part.mesh
		elif part.name.begins_with("Hinge"):
			hinges[String(part.name).trim_prefix("Hinge")]=part.position
	assert(hinges.size()==4)
	prefab.free()
	for key in FINISHES:
		var finish:=StandardMaterial3D.new()
		finish.albedo_color=Color(FINISHES[key][0])
		finish.roughness=FINISHES[key][1]
		finish.metallic=FINISHES[key][2]
		finish.cull_mode=BaseMaterial3D.CULL_DISABLED
		if key=="Tyre":
			finish.roughness_texture=k.DATA.gravel
			finish.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
		k.tree_materials["Estate"+key]=finish
	car(-82.425,Color("#e4e2dc"),preload("res://world/market/wash_vehicle.gd").new())
	car(-75.325,Color("#405976"))

const FINISHES:={
	"Seal":["#131519",.75,.03], "Dark":["#222426",.41,.14],
	"Bright":["#b2b7bb",.24,.69], "Lens":["#851627",.22,.25],
	"Red":["#fa3929",.26,.18], "Pearl":["#d4dfe1",.29,.22],
	"Tyre":["#222326",.92,.0], "Rim":["#c6cbd2",.26,.7], "Rotor":["#4a4846",.58,.48]
}

func car(z:float,paint:Color,vehicle=null):
	var p:Vector3=w._ground_point(-3.87,z,.18)
	var basis:=Basis(Vector3.BACK,atan2(w._height(p.x+2,z)-w._height(p.x-2,z),4.))
	var pose:=Transform3D(basis,p)
	var body=Node3D.new() if not vehicle else vehicle.kit
	if vehicle:
		vehicle.build(w,k,pose)
	else:
		body.transform=pose
		k.add_child(body)
		# Keep the original parked collision without a visible box inside the arches.
		var hull:=StaticBody3D.new()
		var shape:=BoxShape3D.new()
		shape.size=Vector3(3.91,.54,1.66)
		var bound:=CollisionShape3D.new()
		bound.shape=shape
		hull.add_child(bound)
		hull.position=pose*Vector3(0,.57,0)
		w.add_child(hull)
	var contact
	if not vehicle:
		contact=preload("res://scripts/ground_shade.gd").new()
		k.add_child(contact)
		contact.prepare(5)
		contact.place(p+Vector3.UP*.016,Basis.from_scale(Vector3(5.9,1.,3.28)),.79)
	var enamel:=ShaderMaterial.new()
	enamel.shader=preload("res://world/market/enamel.gdshader")
	enamel.set_shader_parameter("paint",paint)
	var glass:=ShaderMaterial.new()
	glass.shader=preload("res://world/homes/reflection.gdshader")
	# Keep only the actual wash surfaces directly under vehicle.kit.
	var trim:=Node3D.new()
	body.add_child(trim)
	for key in ["Body","Glazing","Roof","Seal","Dark","Bright","Lens","Red","Pearl"]:
		var mat:Material=enamel if key in ["Body","Roof"] else (glass if key=="Glazing" else k.tree_materials["Estate"+key])
		attach(body if key in ["Body","Glazing"] else trim,key,mat,90 if key in ["Body","Roof","Glazing"] else 46)
	# Blender stores the door skin in vehicle space. Rebase the group at
	# its hinge, keeping the neutral pose and the wash shader coordinates.
	for suffix:String in hinges:
		var hinge:=Node3D.new()
		hinge.name="Door"+suffix
		hinge.position=hinges[suffix]
		body.add_child(hinge)
		for key in ["Body","Glazing","Dark","Bright"]:
			var mat:Material=enamel if key=="Body" else (glass if key=="Glazing" else k.tree_materials["Estate"+key])
			var panel:=attach(hinge,key+suffix,mat,90 if key in ["Body","Glazing"] else 34)
			panel.position=-hinge.position
			if key in ["Body","Glazing"]:
				panel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON
				if vehicle: vehicle.panels.append(panel)
	for s in [-1,1]:
		for x in [-1.34,1.33]:
			var at:=Vector3(x,.34,.86*s)
			var axle:Node3D=vehicle.hub(at) if vehicle else body
			if not vehicle:
				var footprint:=pose*at
				footprint.y=w._height(footprint.x,footprint.z)+.52
				at=pose.affine_inverse()*footprint
				contact.place(footprint-Vector3.UP*.322,Basis.from_scale(Vector3(1.,1.,.75)),.94)
			for key in ["Tyre","Rim","Rotor"]:
				var wheel:=attach(axle,key,k.tree_materials["Estate"+key],80 if key=="Tyre" else 43)
				if not vehicle:wheel.position=at
				if s<0:wheel.rotation.y=PI
	if vehicle:vehicle.finish(k)

func attach(parent:Node3D,key:String,finish:Material,reach:int)->MeshInstance3D:
	var part:=MeshInstance3D.new()
	part.name=key
	part.mesh=k.meshes["Estate"+key]
	part.material_override=finish
	part.visibility_range_end=reach
	part.lod_bias=.52
	if key not in ["Body","Glazing","Roof","Tyre"]:
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part)
	return part
