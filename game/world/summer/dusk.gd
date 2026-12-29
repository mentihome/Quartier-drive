extends RefCounted


static func prepare(k):
	# Four narrow folds hang from the cord. Only the lower edge moves.
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		for v in [Vector2(i*.25,0),Vector2((i+1)*.25,0),Vector2(.5,1)]:
			cloth.set_uv(v)
			cloth.add_vertex(Vector3(v.x-.5,-v.y,.055*sin(v.x*PI*3.)*(1.-v.y)))
	cloth.generate_normals()
	k.meshes["DuskCloth"]=cloth.commit()
	var fabric:=ShaderMaterial.new()
	fabric.shader=preload("res://world/summer/bunting.gdshader")
	k.tree_materials["DuskCloth"]=fabric
	for source in [preload("res://world/summer/Flood.glb"),preload("res://world/summer/Windowbox.glb"),preload("res://world/summer/Hurricane.glb"),preload("res://world/summer/Wayside.glb")]:
		var model:Node=source.instantiate()
		for part in model.get_children():
			var key:="Dusk"+String(part.name)
			k.meshes[key]=part.mesh
			if key in ["DuskVerge","DuskOxeye","DuskGeranium","DuskCedar"]:
				var shader:=ShaderMaterial.new()
				shader.shader=preload("res://world/summer/border.gdshader")
				shader.set_shader_parameter("wood",key=="DuskCedar")
				shader.set_shader_parameter("grass",key=="DuskVerge")
				shader.set_shader_parameter("boards",preload("res://world/homes/fir_colour.png"))
				shader.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
				k.tree_materials[key]=shader
				continue
			var mat:=StandardMaterial3D.new()
			mat.vertex_color_use_as_albedo=true
			mat.cull_mode=BaseMaterial3D.CULL_DISABLED
			mat.roughness=.52
			if key in ["DuskBrass","DuskHousing"]:
				mat.metallic=.69
				mat.roughness=.33
			if key=="DuskLens":
				mat.emission_enabled=true
				mat.emission=Color("#ffe6ca")
			if key=="DuskPane":
				mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				mat.albedo_color=Color(1,1,1,.14)
				mat.roughness=.13
			if key in ["DuskFlame","DuskWax"]:
				mat.emission_enabled=true
				mat.emission=Color("#ffb251") if key=="DuskFlame" else Color("#ff7f32")
			k.tree_materials[key]=mat
		model.free()

static func light_level(k,level:float):
	if not k.tree_materials.has("DuskFlame"):return
	if k.tree_materials.has("ShowDeck"):
		k.tree_materials.ShowDeck.set_shader_parameter("dusk",level)
	k.tree_materials.DuskFlame.emission_energy_multiplier=level*4.6
	k.tree_materials.DuskWax.emission_energy_multiplier=level*1.38
	k.tree_materials.DuskLens.emission_energy_multiplier=level*1.75

static func lantern(k,p:Vector3):
	for key in ["DuskBrass","DuskPane","DuskWax","DuskFlame"]:
		k.piece(p,Vector3.ONE,Color.WHITE,key,Basis.IDENTITY,key,22)
	var lamp:OmniLight3D=k.light(p+Vector3.UP*.252,1.11,Color("#ffae59"))
	lamp.set_meta("diffuser",.18)
	lamp.omni_attenuation=.68

static func stage(k,p:Vector3):
	# Mount at the apron, between stair and corner, outside the ramp.
	var centre:=p+Vector3(1.69,.004,-2.035)
	for key in ["DuskCedar","DuskGeranium"]:
		k.piece(centre,Vector3.ONE,Color.WHITE,key,Basis.IDENTITY,key,37)
	var box:=StaticBody3D.new()
	box.name="StageFlowers"
	var hit:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(.92,.32,.39)
	hit.shape=shape
	box.add_child(hit)
	box.position=centre+Vector3.UP*.15
	k.add_child(box)
	lantern(k,p+Vector3(1.33,.63,-1.53))
	lantern(k,p+Vector3(-2.22,.63,-1.11))

static func margin(k,w,route):
	var rng:=RandomNumberGenerator.new()
	rng.seed=321568
	# Work from the union of the paved strips. A shared junction has no internal kerb.
	for line in route.paths:
		for i in range(1,line.size()):
			var a:Vector2=line[i-1]
			var b:Vector2=line[i]
			var count:=ceili(a.distance_to(b)/.27)
			var normal:Vector2=(b-a).normalized().orthogonal()
			for j in count:
				var u:=a.lerp(b,float(j)/count)
				var v:=a.lerp(b,float(j+1)/count)
				for side in [-1,1]:
					var outwards:Vector2=normal*side
					var m:Vector2=u+outwards*.886
					var n:Vector2=v+outwards*.886
					if route.edge_distance((m+n)*.5)<-.022:continue
					var start:Vector3=w._ground_point(m.x,m.y,.031)
					var end:Vector3=w._ground_point(n.x,n.y,.031)
					k.bar(start.lerp(end,.014),start.lerp(end,.986),.046,Color("#978b76"),"gravel")
					var patch:=.5+.32*sin(m.x*1.85+m.y*1.15)+.18*cos(m.y*3.3-m.x*.75)
					for t in (2 if patch>.61 else 1):
						var q:Vector2=m.lerp(n,rng.randf())+outwards*rng.randf_range(.09,.26+t*.23)
						if route.edge_distance(q)<.061 or (absf(q.x+32.69)<.8 and q.y> -4.8):continue
						if q.y> -2.9 and q.x< -28.4:continue
						var scale:=rng.randf_range(.44,.85)+.28*patch
						var pos:Vector3=w._ground_point(q.x,q.y,-.008)
						var spin:=Basis(Vector3.UP,rng.randf()*TAU)
						var size:=Vector3(scale*(1.1+.26*patch),scale*(.81+.68*patch),scale)
						k.piece(pos,size,Color.WHITE,"DuskVerge",spin,"DuskVerge",18)
						if patch>.45 and rng.randf()<.26:
							k.piece(pos,size,Color.WHITE,"DuskOxeye",spin,"DuskOxeye",16)

	# Discontinuous tussocks between the buttress roots. Keep the crown's
	# interaction radius open and use the same instanced grass as the path.
	var tree:Vector2=preload("res://world/summer/terrace.gd").TREE
	for i in 11:
		var angle:=i*2.4+rng.randf_range(-.19,.19)
		var radius:=rng.randf_range(.64,1.19)
		for j in rng.randi_range(4,9):
			var direction:=Vector2.from_angle(angle+rng.randf_range(-.21,.21))
			var q:=tree+direction*(radius+rng.randf_range(-.16,.16))
			if route.edge_distance(q)<.22:continue
			var height:=rng.randf_range(.76,1.58)
			var size:=Vector3(rng.randf_range(.83,1.45),height,1.1)
			var pos:Vector3=w._ground_point(q.x,q.y,-.012)
			k.piece(pos,size,Color.WHITE,"DuskVerge",Basis(Vector3.UP,rng.randf()*TAU),"DuskVerge",18)

static func flood(k,head:Vector3,focus:Vector3):
	var beam:=(focus-head).normalized()
	var right:=Vector3.UP.cross(beam).normalized()
	var tilt:=Basis(right,beam,right.cross(beam))
	for key in ["DuskHousing","DuskLens"]:
		k.piece(head,Vector3.ONE,Color.WHITE,key,tilt,key,92)
	var light:=SpotLight3D.new()
	light.position=head+beam*.1
	light.basis=Basis.looking_at(beam,Vector3.UP)
	light.spot_range=21.
	light.spot_angle=46.
	light.spot_attenuation=.64
	light.spot_angle_attenuation=.82
	light.light_color=Color("#fff1da")
	light.distance_fade_enabled=true
	light.distance_fade_begin=32.
	light.distance_fade_length=10.
	k.add_child(light)
	k.lights.append(light)
