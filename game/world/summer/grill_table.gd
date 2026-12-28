extends Node3D
# Positioned directly on Festival.kettle, using the same ground point.
const GRATE_TOP:=.928
const FOOD=preload("res://world/summer/skewer.gdshader")
var sticks:Array[MeshInstance3D]=[]
var turn:=[0.,0.,0.]
var entry:=[0.,0.,0.]
var out:=[0.,0.,0.]

func frame_camera(camera:Camera3D):
	camera.global_position=global_position+Vector3(0,2.38,.95)
	camera.fov=46.
	camera.look_at(global_position+Vector3(0,.9,.065))

func piece(mesh:Mesh,material:Material,point:Vector3)->MeshInstance3D:
	var item:=MeshInstance3D.new()
	item.mesh=mesh
	item.material_override=material
	item.position=point
	add_child(item)
	return item

func setup_grate():
	var steel:=StandardMaterial3D.new()
	steel.albedo_color=Color("#837874")
	steel.metallic=.52
	steel.roughness=.39
	var coals:=CylinderMesh.new()
	coals.height=.012
	coals.top_radius=.47
	coals.bottom_radius=.47
	var fire:=ShaderMaterial.new()
	fire.shader=preload("res://world/summer/charcoal.gdshader")
	piece(coals,fire,Vector3.UP*.879)
	var rim:=TorusMesh.new()
	rim.inner_radius=.49
	rim.outer_radius=.525
	piece(rim,steel,Vector3.UP*.904)
	# One shared grate for the walk-up view and M11.
	var rod:=CylinderMesh.new()
	rod.radial_segments=8
	rod.top_radius=.012
	rod.bottom_radius=.012
	rod.height=1.
	var rods:=MultiMesh.new()
	rods.transform_format=MultiMesh.TRANSFORM_3D
	rods.mesh=rod
	rods.instance_count=13
	for j in range(-6,7):
		var length:=2.*sqrt(.505*.505-pow(.073*j,2))
		var basis:=Basis(Vector3.RIGHT,PI*.5).scaled_local(Vector3(1,length,1))
		rods.set_instance_transform(j+6,Transform3D(basis,Vector3(.073*j,GRATE_TOP-rod.top_radius,0)))
	var grate:=MultiMeshInstance3D.new()
	grate.multimesh=rods
	grate.material_override=steel
	add_child(grate)
	for part in get_children():
		part.visibility_range_end=36.

func setup():
	var steel:=StandardMaterial3D.new()
	steel.albedo_color=Color("#837874")
	steel.metallic=.52
	steel.roughness=.39
	# Separate prep and serving boards, supported by the stove handles.
	var plank:=BoxMesh.new()
	plank.size=Vector3(.55,.08,.16)
	for side in [-1,1]:
		var tint:=Color("#754430") if side<0 else Color("#bc834a")
		for j in range(-3,4):
			var timber:Material=get_parent().detail.kit.material("timber",tint.lightened(.035*(j%3)))
			piece(plank,timber,Vector3(.833*side,.852,j*.162))
		var rail:=BoxMesh.new()
		rail.size=Vector3(.043,.109,1.14)
		for x in [-.257,.257]:
			piece(rail,steel,Vector3(.833*side+x,.842,0))
	setup_food()

func setup_food():
	for i in 3:
		var food:=MeshInstance3D.new()
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		_piece(surface,Vector3.ZERO,Vector3(.008,.008,.396),Color("#cb9456"))
		_piece(surface,Vector3(0,0,.347),Vector3(.026,.026,.084),Color("#87502b"))
		for k in 7:
			var at:=Vector3(.004*sin(k*2.),0,(k-3)*.077)
			if k%2:
				_piece(surface,at,Vector3(.064,.06,.026),Color("#608337") if k==3 else Color("#b53417"))
			elif i==2:
				for j in 9:
					var kernel:=Vector3.RIGHT.rotated(Vector3.FORWARD,j*TAU/9.)*.048
					_piece(surface,at+kernel,Vector3(.023,.023,.054),Color("#f0b335"))
			else:
				var shade:=Color("#f4b294") if i==0 else Color("#df4a12")
				_piece(surface,at,Vector3(.069,.065,.063),shade)
		food.mesh=surface.commit()
		var spice:=ShaderMaterial.new()
		spice.shader=FOOD
		food.material_override=spice

		add_child(food)
		sticks.append(food)
		update_food(i,0,0.,0.)

func set_resting():
	setup_food()
	for i in 3:
		update_food(i,1,.76,1.)
		sticks[i].visibility_range_end=27.

# Same profile for each ingredient, with slight irregularities along the edge.
func _piece(mesh:SurfaceTool,at:Vector3,size:Vector3,tint:Color):
	var points:=PackedVector3Array()
	var normals:=PackedVector3Array()
	for y in 9:
		var v:=PI*y/8.
		for j in 12:
			var u:=TAU*j/12.
			var normal:=Vector3(sin(v)*cos(u),sin(v)*sin(u),cos(v))
			var wobble:=.07*sin(3*u+v)*sin(v) if size.x>.03 else 0.
			points.append(at+size*normal*(1.+wobble))
			normals.append((normal/size).normalized())
	mesh.set_color(tint.srgb_to_linear())
	for y in 8:
		for j in 12:
			var a:=y*12+j
			var b:=y*12+(j+1)%12
			for idx in [a,b,a+12,b,b+12,a+12]:
				mesh.set_normal(normals[idx])
				mesh.add_vertex(points[idx])

func update_food(i:int,phase:int,heat:float,dt:float):
	var stick:=sticks[i]
	var sauce:=stick.material_override as ShaderMaterial
	if phase==0:
		entry[i]=0.
		turn[i]=0.
		sauce.set_shader_parameter("first",0.)
		sauce.set_shader_parameter("second",0.)
	elif phase==1:
		sauce.set_shader_parameter("first",heat)
	elif phase==2:
		sauce.set_shader_parameter("second",heat)
		turn[i]=minf(1.,turn[i]+dt*2.6)
	else:
		out[i]=minf(1.,out[i]+dt*1.92)
	if phase!=0:entry[i]=minf(1.,entry[i]+dt*2.25)
	var spin:=PI*smoothstep(0.,1.,turn[i])
	stick.rotation.z=spin
	var rail:=(i-1)*.155
	var x:=lerpf(-.833+rail,(i-1)*.255,smoothstep(0.,1.,entry[i]))
	x=lerpf(x,.833+rail,smoothstep(0.,1.,out[i]))
	var height:float=.96+.036*(entry[i]-out[i])+.095*sin(spin)
	height+=.16*(sin(PI*entry[i])+sin(PI*out[i]))
	stick.position=Vector3(x,height,0)
