extends Node3D
## The original public clothesline stays at its registered position.
const TINT:=[Color("#e9b05e"),Color("#68a7bb"),Color("#ce735c"),Color("#66a891")]
const DRAPE=preload("res://world/summer/towelling.gdshader")
var towels:Array[MeshInstance3D]=[]
var pins:Array[Node3D]=[]
var sound:=AudioStreamPlayer3D.new()
var kit

static func shape(parent:Node3D,at:Vector3,size:Vector3,paint:Color,k,model:="box"):
	var m:=MeshInstance3D.new()
	m.mesh=k.meshes[model]
	m.scale=size
	m.position=at
	m.material_override=k.material("lime",paint)
	m.visibility_range_end=28.
	parent.add_child(m)
	return m

static func load_basket(root:MeshInstance3D,k):
	# Both laundry errands use the woven mesh from Harvest.glb. The split
	# root lets the existing two-handed transfer animate the whole load.
	root.mesh=null
	root.material_override=null
	var willow:=MeshInstance3D.new()
	willow.mesh=k.meshes.Willow
	willow.position.y=-.15
	willow.material_override=k.material("timber",Color("#bb8f57"))
	root.add_child(willow)
	var folded:Array[MeshInstance3D]=[]
	for i in 4:
		var cloth:=MeshInstance3D.new()
		cloth.mesh=k.meshes["round"]
		cloth.position=Vector3(.018*cos(5.*i),-.039+i*.043,.014*sin(5.*i))
		cloth.scale=Vector3(.35,.115,.26)
		cloth.rotation.y=.12*cos(i*3)
		cloth.material_override=k.material("lime",TINT[i])
		root.add_child(cloth)
		folded.append(cloth)
	return folded

func build(world,k):
	kit=k
	name="Clothesline"
	world.add_child(self)
	position=world._ground_point(1.,-12.)
	var sheet:=PlaneMesh.new()
	sheet.size=Vector2(.52,.66)
	sheet.subdivide_width=18
	sheet.subdivide_depth=12
	sheet.orientation=PlaneMesh.FACE_Z
	for i in 4:
		var at:=Vector3(-1.1+i*.7,1.39,0.)
		var panel:=MeshInstance3D.new()
		panel.mesh=sheet
		panel.position=at
		panel.visibility_range_end=37.
		var material:=ShaderMaterial.new()
		material.shader=DRAPE
		material.set_shader_parameter("dye",TINT[i])
		material.set_shader_parameter("dry",1.)
		material.set_shader_parameter("offset",float(i)*1.47)
		panel.material_override=material
		add_child(panel)
		towels.append(panel)
		var pair:=Node3D.new()
		pair.position=at+Vector3.UP*.33
		add_child(pair)
		for side in [-1.,1.]:
			var clip=shape(pair,Vector3(.189*side,.008,0.),Vector3(.026,.095,.039),Color("#bd874f"),kit)
			clip.rotation.z=side*.11
			shape(pair,Vector3(.189*side,.012,.002),Vector3(.031,.019,.046),Color("#817667"),kit)
		pins.append(pair)
	sound.bus=&"Effekte"
	add_child(sound)
	sound.stream=snap_sound()
	sound.unit_size=2.
	sound.max_distance=9.

func point(i:int)->Vector3:
	return pins[i].global_position

# During the gesture the top hem follows the two hands. Keep the anchors
# fixed while the rest of the fabric unfolds under gravity.
func drape(i:int,top:Vector3,span:float,drop:float):
	var panel:=towels[i]
	panel.scale=Vector3(span,drop,1.)
	panel.global_position=top-Vector3.UP*.33*drop

func set_load(row:Dictionary,minute:int,duration:int):
	for i in 4:
		var stamp:int=0 if row.is_empty() else row.towels[i]
		drape(i,point(i),1.,1.)
		towels[i].visible=row.is_empty() or stamp>0
		pins[i].visible=true
		if towels[i].visible:
			var dry:=clampf(1.-float(stamp-minute)/duration,0.,1.) if stamp else 1.
			towels[i].material_override.set_shader_parameter("dry",dry)

static func snap_sound()->AudioStreamWAV:
	var wave:=AudioStreamWAV.new()
	wave.mix_rate=22050
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	var bytes:=PackedByteArray()
	bytes.resize(7200)
	var rng:=RandomNumberGenerator.new()
	rng.seed=302
	var last:=0.
	for i in 3600:
		var t:=float(i)/wave.mix_rate
		var noise:=rng.randf_range(-1.,1.)
		var brush:=.17*(noise+last)*sin(PI*i/3600.)
		var pin:=(noise-last)*exp(-absf(t-.106)*390.)*.34
		bytes.encode_s16(2*i,roundi((brush+pin)*18500.))
		last=noise
	wave.data=bytes
	return wave
