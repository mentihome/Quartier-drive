extends Node3D
## The reel, wand and pail share three Blender meshes in Harvest.glb.
## Split the triangles at the handle once, without changing the source GLB.
const GRIP:=Vector3(.42,.48,.21)
const NOZZLE:=Vector3(.49,1.02,.22)-GRIP
const BASE:=Vector3(.38,.15,.2)-GRIP
var nozzle:=Node3D.new()
const LINKS:=10
var hose:=MultiMeshInstance3D.new()
var stream:=MeshInstance3D.new()
var mist:=CPUParticles3D.new()
var sound:=AudioStreamPlayer3D.new()
var socket:Vector3
var rest:Vector3
var pieces:=0

func setup(m):
	rest=m.anchors["market/wash/wand"].global_position+GRIP-Vector3(.46,.82,.22)
	socket=rest+BASE
	add_child(nozzle)
	nozzle.position=rest
	for batch in m.k.batches:
		if not batch[2] in ["Hose","Alloy","Pail"]:continue
		var shapes:MultiMesh=batch[0].multimesh
		var arrays:Array=shapes.mesh.surface_get_arrays(0)
		var v:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var ids:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		var moving:=PackedInt32Array()
		var fixed:=PackedInt32Array()
		for i in range(0,ids.size(),3):
			var centre:Vector3=(v[ids[i]]+v[ids[i+1]]+v[ids[i+2]])/3.
			var match_wand:=centre.x>.35 and centre.z>.15 and centre.y>(.55 if batch[2]=="Hose" else .14)
			var dest:=moving if match_wand else fixed
			dest.append_array(ids.slice(i,i+3))
		if moving.is_empty() or fixed.is_empty():continue
		arrays[Mesh.ARRAY_INDEX]=fixed
		var stand:=ArrayMesh.new()
		stand.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		shapes.mesh=stand
		arrays[Mesh.ARRAY_INDEX]=moving
		var rod:=MeshInstance3D.new()
		var part:=ArrayMesh.new()
		part.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
		rod.mesh=part
		rod.position=-GRIP
		if batch[2]=="Alloy":rod.material_override=m.k.tree_materials.market_steel
		else:rod.material_override=m.k.material("lime",Color("#176352" if batch[2]=="Hose" else "#ef9d28"))
		nozzle.add_child(rod)
		pieces+=1
	line(hose,.016,.016,Color("#176352"))
	line(stream,.009,.047,Color(.66,.9,1.,.64))
	add_child(mist)
	mist.emitting=false
	mist.amount=46
	mist.lifetime=.31
	mist.direction=Vector3(.08,.48,1.)
	mist.spread=68.
	mist.gravity=Vector3.DOWN*6.3
	mist.initial_velocity_min=.33
	mist.initial_velocity_max=1.6
	mist.scale_amount_min=.45
	mist.scale_amount_max=1.13
	var drop:=SphereMesh.new()
	drop.radial_segments=6
	drop.rings=3
	drop.radius=.022
	drop.height=.057
	drop.material=stream.material_override
	mist.mesh=drop
	mist.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	sound.bus=&"Effekte"
	add_child(sound)
	sound.stream=water()
	sound.unit_size=3.
	sound.max_distance=13.
	park()

func line(node:GeometryInstance3D,a:float,b:float,color:Color):
	var pipe:=CylinderMesh.new()
	pipe.top_radius=b
	pipe.bottom_radius=a
	pipe.height=1.
	pipe.radial_segments=9
	if node==hose:
		var links:=MultiMesh.new()
		links.transform_format=MultiMesh.TRANSFORM_3D
		links.mesh=pipe
		links.instance_count=LINKS
		hose.multimesh=links
	else:stream.mesh=pipe
	var coat:=StandardMaterial3D.new()
	coat.albedo_color=color
	if color.a<1.:
		coat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
		coat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	node.material_override=coat
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)

func join_points(node:Node3D,a:Vector3,b:Vector3):
	var d:=b-a
	node.visible=d.length()>.004
	if not node.visible:return
	var axis:=Basis(Quaternion(Vector3.UP,d.normalized()))
	node.transform=Transform3D(axis.scaled_local(Vector3(1.,d.length(),1.)),(a+b)*.5)

func feed(end:Vector3):
	# Let the flexible hose fall to the pavement instead of cutting across
	# the wrist. Keep the reel side fixed to the end of the existing coil.
	var start:=socket
	var slack:=minf(.44,start.distance_to(end)*.57)
	hose.visible=slack>.004
	if not hose.visible:return
	var previous:=start
	for i in LINKS:
		var t:=(i+1.)/LINKS
		var knot:=start.lerp(end,t)+Vector3(.03,-slack,.19)*sin(PI*t)
		knot.y=maxf(start.y-.105,knot.y)
		var d:=knot-previous
		var axis:=Basis(Quaternion(Vector3.UP,d.normalized()))
		var link:=Transform3D(axis.scaled_local(Vector3(1.,d.length()+.008,1.)),(previous+knot)*.5)
		hose.multimesh.set_instance_transform(i,link)
		previous=knot

func park():
	nozzle.transform=Transform3D(Basis.IDENTITY,rest)
	hose.hide()
	off()

func off():
	stream.hide()
	mist.emitting=false
	if sound.playing:sound.stop()

func direct(hand:Vector3,target:Vector3,amount:float,wet:bool):
	var turn:=Quaternion(NOZZLE.normalized(),(target-hand).normalized())
	nozzle.transform=Transform3D(Basis(Quaternion.IDENTITY.slerp(turn,amount)),rest.lerp(hand,amount))
	var tip:=nozzle.transform*NOZZLE
	feed(nozzle.transform*BASE)
	if not wet:
		off()
		return
	join_points(stream,tip,target)
	mist.position=target
	mist.emitting=true
	sound.position=tip
	if not sound.playing:sound.play()

static func water()->AudioStreamWAV:
	var sound_data:=AudioStreamWAV.new()
	sound_data.mix_rate=22050
	sound_data.format=AudioStreamWAV.FORMAT_16_BITS
	var noise:=RandomNumberGenerator.new()
	noise.seed=2820
	var samples:=PackedByteArray()
	samples.resize(2*sound_data.mix_rate)
	var prev:=0.
	for i in sound_data.mix_rate:
		var sample:=noise.randf_range(-1.,1.)
		var jet:=(sample-prev*.75)*(.83+.1*sin(i*.002)+.05*sin(i*.041))
		samples.encode_s16(2*i,roundi(jet*2300.))
		prev=sample
	sound_data.data=samples
	sound_data.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sound_data.loop_end=sound_data.mix_rate
	return sound_data
