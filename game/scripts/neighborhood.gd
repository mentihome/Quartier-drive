extends Node
# Approximate hand-authored playable detail over the 500 m source map.
var world: Node3D
var foliage: Array[Node3D] = []
var rng := RandomNumberGenerator.new()

func setup(w: Node3D) -> void:
	world=w
	rng.seed=112
	# Four short spur lanes on the uphill side. Existing OSM path is retained.
	for p in [Vector2(-10.5,-54.9),Vector2(-11.5,-32.6),Vector2(-12.5,-10.6),Vector2(-12.9,12.2)]:
		world._road_segment(p,p+Vector2(16,-4.7),2.25)
	# Entrance garage forecourt. Geometry is approximate, not cadastral.
	world._road_segment(Vector2(-9,-69),Vector2(-1,-72),9.0)
	var base: Vector3 = world._ground_point(3,-77)
	var y := base.y
	world._box(Vector3(3,y+1.25,-77),Vector3(7,2.5,15),Color("#c1b9a8"),true)
	world._box(Vector3(3,y+2.62,-77),Vector3(7.3,.24,15.3),Color("#6e9146"))
	for i in range(4):
		var z := -82.4+i*3.55
		world._box(Vector3(-.54,y+1.1,z),Vector3(.09,2.12,3.0),Color("#665b4b"))
		for stripe in range(6):
			world._box(Vector3(-.60,y+1.1,z-1.2+stripe*.48),Vector3(.03,2.08,.025),Color("#413b33"))
	for i in range(5):
		var z := -84.0+i*3.5
		world._road_segment(Vector2(-7.3,z),Vector2(-3.7,z),.075)
	# Tree near middle, common garden west of lane.
	tree(-25,4,7.4)
	table(-22,1)
	table(-26,9)
	table(-22,12)
	grill(-28,1)
	screen(-30,-4)
	# Goals appear after clearing the field.
	for p in [Vector2(-27,17),Vector2(-21,-10),Vector2(25,-42),Vector2(25,-20),Vector2(22,5),Vector2(23,26),Vector2(-42,20),Vector2(-48,3)]:
		tree(p.x,p.y,rng.randf_range(3.5,5.8))
	for i in range(36):
		var z := rng.randf_range(-59,28)
		var x := rng.randf_range(22,31)
		shrub(x,z)
	# Simple outdoor objects: terrace, ice cream cart, laundry, accessible ramp.
	var cart: Vector3 = world._ground_point(-1,10)
	world._box(cart+Vector3(0,.55,0),Vector3(1.8,1.1,.8),Color("#493b43"),true)
	world._box(cart+Vector3(0,1.18,0),Vector3(1.85,.16,.85),Color("#e6d9c3"))
	var laundry: Vector3 = world._ground_point(1,-12)
	for x in [-1.5,1.5]:
		world._box(laundry+Vector3(x,.9,0),Vector3(.06,1.8,.06),Color("#b8bfc0"))
	world._box(laundry+Vector3(0,1.72,0),Vector3(3,.025,.025),Color("#b8bfc0"))
	for i in range(4):
		world._box(laundry+Vector3(-1.1+i*.7,1.33,0),Vector3(.48,.58,.04),[Color("#f4e6cf"),Color("#a4bbcc"),Color("#e3adbb"),Color("#ede1c3")][i])
	
func tree(x:float,z:float,h:float) -> void:
	var root := Node3D.new()
	root.position=world._ground_point(x,z)
	world.add_child(root)
	shape(root,Vector3(0,h*.30,0),Vector3(.55,h*.6,.55),Color("#64523d"),false)
	var crown:=Node3D.new()
	crown.position=Vector3(0,h*.62,0)
	root.add_child(crown)
	foliage.append(crown)
	for i in range(7):
		var a:=float(i)*TAU/7
		shape(crown,Vector3(cos(a)*h*.19,rng.randf_range(-.3,.7),sin(a)*h*.19),Vector3(h*.58,h*.36,h*.56),Color("#61823d").lightened(rng.randf_range(0,.12)),true)
	shape(crown,Vector3(0,h*.2,0),Vector3(h*.55,h*.37,h*.55),Color("#789644"),true)

func shape(parent:Node3D,pos:Vector3,size:Vector3,color:Color,sphere:bool) -> void:
	var m:=MeshInstance3D.new()
	if sphere:
		var s:=SphereMesh.new()
		s.radius=.5
		s.height=1
		s.radial_segments=8
		s.rings=4
		m.mesh=s
		m.scale=size
	else:
		var b:=BoxMesh.new()
		b.size=size
		m.mesh=b
	m.material_override=world._material(color)
	m.position=pos
	parent.add_child(m)

func shrub(x:float,z:float) -> void:
	shape(world,world._ground_point(x,z,.3),Vector3(.8,.65,.8),Color("#74944f"),true)

func table(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	world._box(p+Vector3(0,.76,0),Vector3(2.0,.10,.8),Color("#aa8253"))
	for i in [-1,1]:
		world._box(p+Vector3(i*.76,.38,0),Vector3(.12,.76,.55),Color("#4b5f42"))
		world._box(p+Vector3(0,.43,i*.82),Vector3(2,.10,.32),Color("#b18b59"))
		for j in [-1,1]:
			world._box(p+Vector3(j*.78,.20,i*.82),Vector3(.10,.40,.14),Color("#4b5f42"))

func grill(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	shape(world,p+Vector3(0,.54,0),Vector3(1.25,.65,1.25),Color("#443734"),true)
	shape(world,p+Vector3(0,.82,0),Vector3(.75,.13,.75),Color("#e08031"),true)
	var light:=OmniLight3D.new()
	light.position=p+Vector3(0,1.2,0)
	light.light_color=Color("#ff9c49")
	light.light_energy=.6
	light.omni_range=4.0
	world.add_child(light)
	
func stage(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	world._box(p+Vector3(0,.3,0),Vector3(5,.6,3.6),Color("#a38155"),true)
	for a in [-2.35,2.35]:
		for b in [-1.6,1.6]:
			world._box(p+Vector3(a,1.7,b),Vector3(.13,2.8,.13),Color("#a38155"))
	world._box(p+Vector3(0,3.1,0),Vector3(5.0,.12,.2),Color("#a38155"))

func screen(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	world._box(p+Vector3(0,1.6,0),Vector3(3.6,2.0,.08),Color("#edece3"))
	for a in [-1.84,1.84]:
		world._box(p+Vector3(a,1.2,0),Vector3(.08,2.4,.08),Color("#65523d"))

func pitch(x:float,z:float) -> void:
	for i in [-1,1]:
		world._road_segment(Vector2(x-6,z+i*4),Vector2(x+6,z+i*4),.055)
		world._road_segment(Vector2(x+i*6,z-4),Vector2(x+i*6,z+4),.055)
		var p:Vector3=world._ground_point(x+i*6,z)
		for j in [-1,1]:
			world._box(p+Vector3(0,.65,j*.85),Vector3(.07,1.3,.07),Color("#ffffff"))
		world._box(p+Vector3(0,1.3,0),Vector3(.07,.07,1.75),Color("#ffffff"))

func _process(_delta:float) -> void:
	var t:=Time.get_ticks_msec()*.001
	for i in foliage.size():
		foliage[i].rotation.z=sin(t*.95+i)*.018
