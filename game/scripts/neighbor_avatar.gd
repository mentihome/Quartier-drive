extends Node3D
# Original low-poly prototype avatar. All dimensions are in metres.
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
var phase := 0.0
var body: Node3D
var wheel: Array[Node3D] = []
var chair := false
var sitting := false

func setup(profile: Dictionary) -> void:
	chair = profile.get("chair",false)
	sitting = chair
	var skin := Color(profile.get("skin","#c99272"))
	var shirt := Color(profile.get("shirt","#405877"))
	var hair := Color(profile.get("hair","#392c26"))
	var pants := Color(profile.get("pants","#37414b"))
	body = Node3D.new()
	add_child(body)
	var torso_y := 0.30 if chair else 0.10
	part(body,Vector3(0,torso_y,0),Vector3(.46,.54,.28),shirt)
	part(body,Vector3(0,torso_y+.37,0),Vector3(.32,.34,.31),skin,true)
	part(body,Vector3(0,torso_y+.49,.015),Vector3(.34,.15,.32),hair,true)
	if profile.get("long_hair",false):
		part(body,Vector3(0,torso_y+.25,.13),Vector3(.38,.44,.15),hair,true)
	if profile.get("beard",false):
		part(body,Vector3(0,torso_y+.27,-.12),Vector3(.23,.13,.11),hair,true)
	for side in [-1,1]:
		part(body,Vector3(side*.067,torso_y+.39,-.153),Vector3(.034,.035,.02),Color("#33383a"),true)
		var arm := Node3D.new()
		arm.position = Vector3(side*.32,torso_y+.17,0)
		body.add_child(arm)
		arms.append(arm)
		part(arm,Vector3(0,-.14,0),Vector3(.14,.31,.15),shirt)
		part(arm,Vector3(0,-.34,0),Vector3(.115,.19,.12),skin,true)
		var leg := Node3D.new()
		leg.position = Vector3(side*.13,torso_y-.28,0)
		body.add_child(leg)
		legs.append(leg)
		part(leg,Vector3(0,-.20,0),Vector3(.18,.41,.19),pants)
		part(leg,Vector3(0,-.45,-.04),Vector3(.21,.16,.30),Color("#423a34"))
		if chair:
			leg.rotation.x = -1.3
			var w := Node3D.new()
			w.position=Vector3(side*.34,-.43,.04)
			add_child(w)
			wheel.append(w)
			var mesh:=CylinderMesh.new()
			mesh.top_radius=.32
			mesh.bottom_radius=.32
			mesh.height=.10
			var m:=MeshInstance3D.new()
			m.mesh=mesh
			m.rotation.z=PI/2
			m.material_override=mat(Color("#22282a"))
			w.add_child(m)
			part(w,Vector3(side*.055,0,0),Vector3(.025,.50,.055),Color("#aab4b8"))
		if chair:
			part(self,Vector3(side*.23,-.22,.0),Vector3(.06,.08,.58),Color("#283640"))
	if chair:
		part(self,Vector3(0,-.17,.12),Vector3(.46,.09,.48),Color("#24303b"))
		part(self,Vector3(0,.11,.23),Vector3(.46,.50,.09),Color("#26323b"))
	var scale_value := float(profile.get("scale",1.0))
	scale = Vector3.ONE*scale_value

func mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = .85
	return m

func part(parent: Node3D,pos: Vector3,size: Vector3,color: Color,round_part:=false) -> void:
	var m := MeshInstance3D.new()
	if round_part:
		var s := SphereMesh.new()
		s.radius=.5
		s.height=1.0
		s.radial_segments=10
		s.rings=5
		m.mesh=s
		m.scale=size
	else:
		var b := BoxMesh.new()
		b.size=size
		m.mesh=b
	m.material_override=mat(color)
	m.position=pos
	parent.add_child(m)

func animate(delta: float,speed: float) -> void:
	phase += delta*(2.2+speed*2.5)
	var power := clampf(speed/2.8,0,1)
	body.position.y = sin(phase*2)*.022*power
	for i in arms.size():
		arms[i].rotation.x = sin(phase+i*PI)*.65*power if not chair else -.55+sin(phase+i*PI)*.13*power
		if not chair:
			legs[i].rotation.x = -sin(phase+i*PI)*.58*power
	if chair:
		for w in wheel:
			w.rotate_x(delta*speed/0.32)


func gesture(time_left:float) -> void:
	for i in arms.size():
		arms[i].rotation.x=-.8+sin(time_left*9+i*1.7)*.45
