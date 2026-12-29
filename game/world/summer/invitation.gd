extends Node3D
# Both sheets and all their print share a face transform, clear of the trunk.
const OFFSET:=.455
const INK:=Color("143f3c")
const PAPER:=Color("fff0cb")
const BRICK:=Color("a73522")

func _init():
	for side in [-1,1]:
		var face:=Node3D.new()
		face.position.z=side*OFFSET
		face.rotation.y=PI if side<0 else 0
		add_child(face)
		_panel(face,0.,0.,.44,.57,.02,PAPER)
		_panel(face,.181,.011,.44,.121,.002,INK)
		_panel(face,-.207,.011,.39,.066,.002,BRICK)
		_panel(face,-.056,.011,.34,.003,.002,BRICK)
		_print(face,"FC   /   TRUBSCHACHEN",.181,.024,PAPER)
		_print(face,"E I N L A D U N G",.078,.021,BRICK)
		_print(face,"GRÜMPELTURNIER",.008,.038,INK)
		_print(face,"★   WANDERPOKAL   ★",-.114,.026,INK)
		_print(face,"Anmälde bis Sunntig",-.207,.026,PAPER)
		var pin:=MeshInstance3D.new()
		var sphere:=SphereMesh.new()
		sphere.radius=.012
		sphere.height=.024
		sphere.radial_segments=12
		sphere.rings=6
		pin.mesh=sphere
		pin.position=Vector3(0,.26,.014)
		pin.material_override=ink_material(BRICK)
		face.add_child(pin)

func ink_material(tone:Color) -> StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=tone
	return mat

func _panel(face:Node3D,y:float,z:float,width:float,height:float,depth:float,tone:Color):
	var m:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	box.size=Vector3(width,height,depth)
	m.mesh=box
	m.position=Vector3(0,y,z)
	m.material_override=ink_material(tone)
	m.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	face.add_child(m)

func _print(face:Node3D,line:String,y:float,height:float,tone:Color):
	var label:=Label3D.new()
	if "★" in line:label.font=preload("res://fonts/DejaVuSans.ttf")
	label.text=line
	label.font_size=64
	label.pixel_size=height/64.
	label.outline_size=0
	label.modulate=tone
	label.position=Vector3(0,y,.014)
	label.double_sided=false
	face.add_child(label)
