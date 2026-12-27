extends Node3D

var hinge: Node3D
var parcel: Node3D
var stool: Node3D
var kettle: Node3D
var snack: Node3D
var cup: Node3D
var palette := {}

func part(parent: Node3D, p: Vector3, size: Vector3, color: String, solid := false, form := "box") -> MeshInstance3D:
	var obj := MeshInstance3D.new()
	var shape: Shape3D
	if form == "box":
		var block := BoxMesh.new()
		block.size = size
		obj.mesh = block
		var collider := BoxShape3D.new()
		collider.size = size
		shape = collider
	elif form == "round":
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = size.x
		cylinder.bottom_radius = size.z
		cylinder.height = size.y
		cylinder.radial_segments = 20
		obj.mesh = cylinder
	else:
		var ball := SphereMesh.new()
		ball.radial_segments = 16
		ball.rings = 8
		obj.mesh = ball
		obj.scale = size
	if not palette.has(color):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(color)
		material.roughness = 0.88
		palette[color] = material
	obj.material_override = palette[color]
	obj.position = p
	parent.add_child(obj)
	if solid:
		var body := StaticBody3D.new()
		var collision := CollisionShape3D.new()
		collision.shape = shape
		body.add_child(collision)
		obj.add_child(body)
	return obj

func group(p: Vector3) -> Node3D:
	var node := Node3D.new()
	add_child(node)
	node.position = p
	return node

func _ready() -> void:
	part(self,Vector3(0,-0.12,0),Vector3(48,0.22,48),"7d9057",true)
	part(self,Vector3(0,-0.046,0),Vector3(16,0.092,12),"9f9480",true)
	for i in range(-7,8):
		part(self,Vector3(i,0.001,0),Vector3(0.012,0.002,12),"817365")
	for i in range(-5,6):
		part(self,Vector3(0,0.001,i),Vector3(16,0.002,0.012),"817365")
	for i in range(34):
		var a := TAU*i/34
		var pos := Vector3(cos(a),0,sin(a))*(13+sin(8*a)*2)
		part(self,pos+Vector3.UP*1.4,Vector3(0.19,2.8,0.21),"604531",false,"round")
		for j in 3:
			part(self,pos+Vector3.UP*(2.6+j*1.3),Vector3(0.05,3.8,1.85-j*0.37),["365b45","436948","587b51"][j],false,"round")
	for side in [-1,1]:
		part(self,Vector3(9*side,0.45,0),Vector3(0.66,0.92,18),"47643d",true)
		part(self,Vector3(0,0.45,10*side),Vector3(18,0.92,0.66),"47643d",true)
		for z in range(-7,9,3):
			part(self,Vector3(8.45*side,0.32,z),Vector3(0.16,0.64,0.16),"674533")
		for y in [0.29,0.57]:
			part(self,Vector3(8.45*side,y,0),Vector3(0.09,0.13,15),"a07755")
	_build_house()
	_build_props()

func _build_house() -> void:
	part(self,Vector3(0,0.01,-6),Vector3(7,0.04,4.2),"b88457",true)
	part(self,Vector3(0,1.5,-8),Vector3(7,3,0.16),"f4ddba",true)
	for side in [-1,1]:
		part(self,Vector3(side*3.5,1.5,-6),Vector3(0.16,3,4),"e0c79e",true)
		part(self,Vector3(side*2.13,1.5,-4),Vector3(2.82,3,0.18),"e8d4b1",true)
		part(self,Vector3(side*0.73,1.23,-3.89),Vector3(0.12,2.46,0.16),"664433")
		var x: float = side*2.19
		part(self,Vector3(x,1.54,-3.88),Vector3(1.37,1.26,0.08),"42312c")
		part(self,Vector3(x,1.54,-3.82),Vector3(1.25,1.14,0.06),"688797")
		part(self,Vector3(x,1.54,-3.75),Vector3(0.06,1.2,0.06),"f8ead7")
		part(self,Vector3(x,1.54,-3.75),Vector3(1.27,0.06,0.06),"f8ead7")
		for s in [-1,1]:
			part(self,Vector3(x+s*0.9,1.54,-3.83),Vector3(0.41,1.25,0.08),"456053")
		part(self,Vector3(x,0.89,-3.68),Vector3(1.55,0.22,0.31),"704931")
		for i in 9:
			part(self,Vector3(x-0.65+0.16*i,1.04,-3.61),Vector3(0.21,0.19,0.23),"bb4240" if i%2 else "e5a66b",false,"ball")
		var roof := part(self,Vector3(side*1.97,3.89,-6),Vector3(4.47,0.2,5.28),"824331")
		roof.rotation.z = -side*0.41
		for i in range(11):
			var span := 3.64-i*0.345
			part(self,Vector3(side*span/2,3.1+i*0.15,-4.03),Vector3(span,0.145,0.18),"805535")
	part(self,Vector3(0,2.74,-4),Vector3(1.5,0.54,0.18),"795039",true)
	part(self,Vector3(0,3,-6),Vector3(7.3,0.12,4.4),"734a38")
	part(self,Vector3(0,1.48,-7.87),Vector3(1.65,0.86,0.04),"73989b")
	part(self,Vector3(0,0.04,-6),Vector3(3.6,0.016,2.2),"936455")
	hinge = group(Vector3(-0.69,0,-4))
	part(hinge,Vector3(0.69,1.21,0),Vector3(1.37,2.39,0.1),"36604f",true)
	for i in range(8):
		part(hinge,Vector3(i*0.17+0.096,1.2,0.054),Vector3(0.01,2.32,0.01),"294e42")
	part(hinge,Vector3(1.21,1.14,0.115),Vector3(0.22,0.048,0.09),"dfb459")

func _build_props() -> void:
	parcel = group(Vector3(-3.3,0.98,1.0))
	part(self,Vector3(-3.3,0.42,1),Vector3(0.87,0.84,0.71),"816047",true)
	part(parcel,Vector3.ZERO,Vector3(0.38,0.28,0.3),"d49355")
	for y in [-0.103,0.09]:
		part(parcel,Vector3(0,y,0),Vector3(0.4,0.04,0.32),"9e6035")
	stool = group(Vector3(3.3,0,1.0))
	part(stool,Vector3(0,0.39,0),Vector3(0.75,0.09,0.51),"96623d")
	for x in [-0.27,0.27]:
		part(stool,Vector3(x,0.18,0),Vector3(0.096,0.36,0.42),"493834")
	kettle = group(Vector3(-4.7,0,-1.7))
	part(kettle,Vector3(0,0.755,0),Vector3(0.28,0.2,0.14),"242e32",false,"round")
	for i in 3:
		var a := i*TAU/3
		part(kettle,Vector3(cos(a)*0.156,0.34,sin(a)*0.156),Vector3(0.036,0.68,0.036),"353637")
	for i in range(-4,5):
		part(kettle,Vector3(i*0.05,0.86,0),Vector3(0.01,0.01,0.36),"a1a29b")
	snack = group(Vector3.ZERO)
	part(snack,Vector3.ZERO,Vector3(0.092,0.112,0.09),"b5432a",false,"ball")
	cup = group(Vector3.ZERO)
	part(cup,Vector3.ZERO,Vector3(0.043,0.13,0.031),"2d8490",false,"round")
	snack.hide()
	cup.hide()
