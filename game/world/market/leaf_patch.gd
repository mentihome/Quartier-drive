extends Node3D
## Ground conforming collection cloth, bundled leaf scatter and hand socket.
const Job=preload("res://scripts/leaf_orders.gd")
const Blower=preload("res://world/market/Blower.glb")
const TONES:=["#f3bb3c","#ca5826","#fdce60","#8f421e","#d99a20","#f88a38"]
const COUNT:=9
var w
var base:Vector2
var park:Vector2
var tool:Node3D
var bed:=MultiMeshInstance3D.new()
var sound:=AudioStreamPlayer3D.new()
var air:=CPUParticles3D.new()
var time:=0.
var lift:=PackedFloat32Array()

func ground(p:Vector2,h:float)->Vector3:
	return w._ground_point(p.x,p.y,h)

func setup(world,id:String,groups:Array):
	w=world
	name="LeafPatch"+id
	base=w.detail.market.GARDENS[id]+Job.OFFSET[id]
	park=base+Vector2(-.71,-2.22)
	for i in 10:
		var x:=(i-4.5)*.16
		var tint:="#efc365" if i in [0,9] else ("#16615b" if i%2==0 else "#267873")
		pad(base+Vector2(x,.08),Vector3(.162,.024,.45),.024,tint)
	for x in [-.78,.78]:
		pad(base+Vector2(x,.08),Vector3(.046,.13,.45),.065,"#855033")
	pad(park,Vector3(.35,.24,.62),.12,"#19655e")
	pad(park,Vector3(.37,.045,.64),.25,"#334049")
	tool=Blower.instantiate()
	add_child(tool)
	dock()
	sound.bus=&"Effekte"
	tool.add_child(sound)
	sound.stream=fan()
	sound.unit_size=1.25
	sound.max_distance=11.
	tool.add_child(air)
	air.position=Vector3(0.,-.48,-.51)
	air.amount=23
	air.lifetime=.32
	air.direction=Vector3(0.,-.48,-1.)
	air.spread=16.
	air.initial_velocity_min=2.5
	air.initial_velocity_max=4.
	air.gravity=Vector3(0.,-.6,0.)
	air.color=Color(1.,.94,.72,.33)
	air.emitting=false
	var speck:=SphereMesh.new()
	speck.radius=.008
	speck.height=.014
	speck.radial_segments=5
	speck.rings=2
	speck.material=tinted(true)
	air.mesh=speck
	var leaf:=MultiMesh.new()
	leaf.transform_format=MultiMesh.TRANSFORM_3D
	leaf.use_colors=true
	leaf.mesh=w.detail.kit.meshes["Leaf"]
	leaf.instance_count=Job.TOTAL*COUNT
	bed.multimesh=leaf
	bed.material_override=tinted(false)
	bed.visibility_range_end=25.
	add_child(bed)
	lift.resize(Job.TOTAL)
	refresh(groups,0,0.)

func tinted(transparent:bool)->StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo=true
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if transparent:mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat

func pad(at:Vector2,size:Vector3,height:float,tint:String):
	var box:=BoxMesh.new()
	box.size=size
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(tint)
	box.material=mat
	var block:=MeshInstance3D.new()
	block.mesh=box
	block.visibility_range_end=32.
	add_child(block)
	block.position=ground(at,height)

func dock():
	tool.position=ground(park,.535)
	tool.rotation=Vector3(.52,PI,0.)

func refresh(groups:Array,moving:int,dt:float):
	time+=dt
	for i in Job.TOTAL:
		var p:Array=groups[i]
		var rising:=bool(moving&(1<<i))
		if dt>0. and not rising and lift[i]==0.:continue
		lift[i]=move_toward(lift[i],1. if rising else 0.,dt*6.)
		var centre:=base+Vector2((i%6-2.5)*.19,.088) if p.is_empty() else base+Vector2(p[0],p[1])*.001
		for j in COUNT:
			var n:=i*COUNT+j
			var bounce:=lift[i]*(.12+.09*sin(n*5.+time*16.))
			var drift:=Vector2.from_angle(n*2.39+lift[i]*sin(time*8.+i))*(.025+.011*j)
			var y:=.026 if not p.is_empty() else .071+.014*(i/6)
			var angle:=n*3.75
			var tilt:=sin(n*3.15+.6)*.27+lift[i]*sin(7.*time+n)*1.5
			var basis:=Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,tilt)
			basis=basis.scaled(Vector3(1.69,1.3,1.85))
			var at:=ground(centre+drift,y+bounce+.004*j)-basis*Vector3(.037,.061,0.)
			bed.multimesh.set_instance_transform(n,Transform3D(basis,at))
			if dt==0.:bed.multimesh.set_instance_color(n,Color(TONES[n%6]).srgb_to_linear())

func motor(run:bool):
	air.emitting=run
	if run and not sound.playing:sound.play()
	if not run:sound.stop()

func fan()->AudioStreamWAV:
	# Filtered wind noise and blade rotation, an integer number of cycles.
	var sample:=AudioStreamWAV.new()
	var bytes:=PackedByteArray()
	bytes.resize(22050)
	var rand:=RandomNumberGenerator.new()
	rand.seed=1742
	var low:=0.
	for i in 11025:
		var t:=i*TAU/11025.
		low=lerpf(low,rand.randf_range(-1.,1.),.42)
		var tone:=.17*sin(t*112.)+.075*sin(t*672.)
		bytes.encode_s16(i*2,roundi((low+tone)*(5000.+350.*sin(t*3.))))
	sample.mix_rate=22050
	sample.format=AudioStreamWAV.FORMAT_16_BITS
	sample.data=bytes
	sample.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sample.loop_end=11025
	return sample
