extends RefCounted
## Dress the existing residential bend. Leave the last bay open for M01.
var w
var k
const RUBBER:=Color("#212328")
const ALLOY:=Color("#afb1ad")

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
	pad.material_override=k.material("gravel",Color("#686562"))
	pad.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.add_child(pad)
	for i in 5:
		var z:=-84.2+i*3.55
		for j in 12:
			var x:=-6.85+.49*j
			var a:Vector3=w._ground_point(x,z,.184)
			var b:Vector3=w._ground_point(x+.49,z,.184)
			k.piece((a+b)*.5,Vector3(.09,.009,a.distance_to(b)),Color("#f5ebd7"),"lime",Basis.looking_at(b-a))
	for side in [-1,1]:
		k.piece(Vector3(3,level+2.83,-77+side*7.64),Vector3(7.46,.21,.115),ALLOY)
		k.piece(Vector3(3+side*3.67,level+2.83,-77),Vector3(.115,.21,15.37),ALLOY)
	car(-82.425,Color("#f8f6ea"),preload("res://world/market/wash_vehicle.gd").new())
	car(-75.325,Color("#495461"))

func car(z:float,paint:Color,vehicle=null):
	var p:Vector3=w._ground_point(-3.87,z,.18)
	var basis:=Basis(Vector3.BACK,atan2(w._height(p.x+2,z)-w._height(p.x-2,z),4.))
	var pose:=Transform3D(basis,p)
	var original=k
	if vehicle:
		vehicle.build(w,k,pose)
		k=vehicle.kit
		pose=Transform3D.IDENTITY
		basis=Basis.IDENTITY
		# Keep the liner inside the tapered bonnet and rear quarter.
		k.piece(Vector3(0,.48,0),Vector3(3.62,.33,1.41),RUBBER)
	else:
		w._box(pose*Vector3(0,.57,0),Vector3(3.91,.54,1.66),RUBBER,true)
	# Loft the rounded body and a separate tapered greenhouse along the wheelbase.
	shell(pose,[[-2.08,.38,.76,.76],[-1.95,.29,.88,.96],[-1.57,.28,.91,1.02],[.92,.28,.91,.94],[1.84,.32,.88,.84],[2.12,.39,.76,.72]],paint,.96)
	shell(pose,[[-1.92,.91,.84,1.],[ -1.53,.92,.84,1.47],[-1.23,.93,.84,1.54],[.22,.92,.85,1.51],[1.07,.87,.85,.94]],Color("#243441"),.81)
	k.piece(pose*Vector3(-.57,1.525,0),Vector3(1.81,.06,1.31),paint,"lime",basis)
	for s in [-1,1]:
		var rot:=basis*Basis(Vector3.RIGHT,PI*.5)
		for x in [-1.34,1.33]:
			var hub:=pose*Vector3(x,.337,.86*s)
			var wheel=vehicle.hub(hub) if vehicle else k
			if vehicle:hub=Vector3.ZERO
			for layer in [[.68,.245,0.,RUBBER],[.46,.25,.006,ALLOY],[.38,.256,.01,RUBBER],[.14,.26,.017,ALLOY]]:
				wheel.piece(hub+basis.z*s*layer[2],Vector3(layer[0],layer[1],layer[0]),layer[3],"lime",rot,"drum")
			for i in 5:
				wheel.piece(hub+basis.z*s*.14,Vector3(.045,.425,.014),ALLOY,"lime",basis*Basis(Vector3.BACK,i*PI/5))
		for pair in [[-1.82,-1.47],[-.56,-.56],[.98,.22]]:
			k.bar(pose*Vector3(pair[0],.95,s*.835),pose*Vector3(pair[1],1.51,s*.66),.089,paint if pair[0]!=-.56 else RUBBER,"lime")
		for x in [-1.15,-.32]:
			k.piece(pose*Vector3(x,.862,.91*s),Vector3(.19,.035,.038),ALLOY,"lime",basis)
		k.piece(pose*Vector3(.59,1.02,.93*s),Vector3(.22,.105,.19),paint,"lime",basis,"round")
		k.piece(pose*Vector3(-2.04,.774,s*.602),Vector3(.13,.135,.35),Color("#bd2822"),"lime",basis)
		k.piece(pose*Vector3(2.06,.722,s*.56),Vector3(.14,.11,.4),ALLOY,"lime",basis)
		k.piece(pose*Vector3(2.075*s,.48,0),Vector3(.125,.14,1.47),RUBBER,"lime",basis)
		k.piece(pose*Vector3(2.143*s,.515,0),Vector3(.02,.13,.43),ALLOY,"lime",basis)
	if vehicle:
		vehicle.finish(original)
		k=original

func shell(t:Transform3D,sections:Array,paint:Color,taper:float):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var last:=PackedVector3Array()
	for data in sections:
		var ring:=PackedVector3Array()
		for u in [Vector2(-.84,0),Vector2(.84,0),Vector2(1,.17),Vector2(taper,.86),Vector2(taper*.9,1),Vector2(-taper*.9,1),Vector2(-taper,.86),Vector2(-1,.17)]:
			ring.append(t*Vector3(data[0],lerpf(data[1],data[3],u.y),u.x*data[2]))
		for i in 8:
			var j:=(i+1)%8
			if not last.is_empty():
				for v in [ring[i],ring[j],last[i],last[i],ring[j],last[j]]: st.add_vertex(v)
			if data==sections.front() or data==sections.back():
				st.add_vertex((ring[0]+ring[4])*.5)
				st.add_vertex(ring[i])
				st.add_vertex(ring[j])
		last=ring
	st.generate_normals()
	var mesh:=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=k.material("reflective" if taper<.9 else "lime",paint)
	mesh.visibility_range_end=90
	k.add_child(mesh)
