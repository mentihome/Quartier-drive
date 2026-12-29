extends Node3D

# A folding bracket clamps to the existing start flag or the west laundry
# post. Only the shade, ferrules and tassel move about the brass eyelet.
var swing:=Node3D.new()
var light:=OmniLight3D.new()
var paper:=ShaderMaterial.new()
var stripes:Array[MeshInstance3D]=[]
var phase:=0.
var marked:=false

func _part(parent:Node3D,mesh:Mesh,p:Vector3,color:Color)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	var paint:=StandardMaterial3D.new()
	paint.albedo_color=color
	paint.metallic=.35
	paint.roughness=.44
	node.mesh=mesh
	node.material_override=paint
	node.position=p
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_range_end=32.
	parent.add_child(node)
	return node

func _ring(height:float,radius:float,thick:float,color:Color)->MeshInstance3D:
	var band:=CylinderMesh.new()
	band.top_radius=radius
	band.bottom_radius=radius
	band.radial_segments=48
	band.height=thick
	return _part(swing,band,Vector3(0,height,0),color)

func _rod(a:Vector3,b:Vector3,diameter:float):
	var bar:=CylinderMesh.new()
	bar.height=a.distance_to(b)
	bar.top_radius=diameter*.5
	bar.bottom_radius=bar.top_radius
	bar.radial_segments=8
	var rod:=_part(self,bar,(a+b)*.5,Color("#a56e38"))
	rod.quaternion=Quaternion(Vector3.UP,a.direction_to(b))

func build():
	_rod(Vector3.ZERO,Vector3(0,.32,0),.065)
	_rod(Vector3(0,.32,0),Vector3(-.58,.32,0),.043)
	_rod(Vector3(0,.015,0),Vector3(-.32,.32,0),.03)
	_rod(Vector3(-.5,.32,0),Vector3(-.5,.26,0),.02)
	add_child(swing)
	swing.position=Vector3(-.5,.26,0)
	var gold:=Color("#d59744")
	var ink:=Color("#24152c")
	_ring(-.08,.009,.16,gold)
	_ring(-.16,.143,.045,ink)
	_ring(-.179,.145,.014,gold)
	var shade:=SphereMesh.new()
	shade.radius=.295
	shade.height=.644
	shade.radial_segments=48
	shade.rings=44
	var panel:=_part(swing,shade,Vector3(0,-.46,0),gold)
	paper.shader=preload("res://world/summer/lantern_paper.gdshader")
	panel.material_override=paper
	for i in [-1,0,1]:
		stripes.append(_ring(-.46+i*.101,.303 if i==0 else .294,.052,ink))
	_ring(-.747,.145,.014,gold)
	_ring(-.771,.143,.04,ink)
	_ring(-.821,.014,.068,gold)
	_ring(-.86,.032,.032,gold)
	var tassel:=CylinderMesh.new()
	tassel.top_radius=.024
	tassel.bottom_radius=.052
	tassel.height=.14
	tassel.radial_segments=12
	_part(swing,tassel,Vector3(0,-.94,0),Color("#ac1d30"))
	light.position=Vector3(0,-.46,0)
	light.omni_range=4.7
	light.distance_fade_enabled=true
	light.distance_fade_begin=17.
	swing.add_child(light)

func place(at:Vector3,bands:int,settled:bool):
	position=at
	marked=settled
	for i in 3:stripes[i].visible=(i==1)==(bands==1)
	light.light_color=Color("#68ffaf") if marked else Color("#ffad4d")
	paper.set_shader_parameter("secured",marked)
	visible=true
	advance(0.)

func advance(dt:float):
	phase+=dt
	var wind:=sin(phase*3.76)*(.76+.24*cos(phase*1.58))
	swing.rotation.x=wind*(.045 if marked else .29)
	swing.rotation.z=.054*sin(phase*3.76+.4)
	light.light_energy=1.65 if marked else 2.1+.34*wind
