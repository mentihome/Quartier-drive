extends AnimatableBody3D
## The first car from arrival.gd keeps its original meshes and wheelbase.
## Its two shells are also the hit surface. No screen-space hit rectangles.
const Kit=preload("res://world/summer/kit.gd")
const LANE:=10.7
const WHEEL:=.34
var kit=Kit.new()
var wheels:Array[Node3D]=[]
var panels:Array[MeshInstance3D]=[]
var faces:=PackedVector3Array()
var mud:=ShaderMaterial.new()
var destination:Vector3
var left:=0.
var speed:=0.
var tyres:=AudioStreamPlayer3D.new()
var world
var query:=PhysicsShapeQueryParameters3D.new()

func build(w,base,pose:Transform3D):
	world=w
	name="WashVehicle"
	sync_to_physics=false
	destination=pose.origin
	transform=pose
	add_child(kit)
	kit.meshes=base.meshes
	kit.materials=base.materials
	var hull:=BoxShape3D.new()
	hull.size=Vector3(4.24,1.19,1.86)
	var bounds:=CollisionShape3D.new()
	bounds.shape=hull
	bounds.position.y=.79
	add_child(bounds)
	query.shape=hull
	query.exclude=[get_rid()]
	query.margin=.04
	mud.shader=preload("res://world/market/silt.gdshader")
	mud.set_shader_parameter("grit",Kit.DATA.gravel)
	add_child(tyres)
	tyres.unit_size=4.
	tyres.max_distance=19.
	w.add_child(self)

func hub(at:Vector3)->Node3D:
	var wheel=Kit.new()
	wheel.meshes=kit.meshes
	wheel.materials=kit.materials
	wheel.position=at
	add_child(wheel)
	wheels.append(wheel)
	return wheel

func finish(base):
	for node in kit.get_children():
		if node is MeshInstance3D:
			panels.append(node)
			faces.append_array(node.mesh.get_faces())
	var shade=preload("res://scripts/ground_shade.gd").new()
	add_child(shade)
	shade.prepare(5)
	shade.place(Vector3(0.,.017,0.),Basis.from_scale(Vector3(5.9,1.,3.28)),.79)
	for wheel in wheels:
		shade.place(Vector3(wheel.position.x,.019,wheel.position.z),Basis.from_scale(Vector3(1.,1.,.75)),.91)
	shade.multimesh.visible_instance_count=5
	for group in [kit]+wheels:
		group.flush()
		base.batches.append_array(group.batches)

func coat(bits:int):
	mud.set_shader_parameter("clean",bits)
	for panel in panels:
		panel.material_overlay=null if bits==65535 else mud

func display(value:bool):
	visible=value
	collision_layer=1 if value else 0

func pose_at(distance:float)->Transform3D:
	var x:=destination.x-distance
	var z:=destination.z
	var slope:=atan2(world._height(x+2,z)-world._height(x-2,z),4.)
	return Transform3D(Basis(Vector3.BACK,slope),world._ground_point(x,z,.18))

func clear_at(pose:Transform3D)->bool:
	query.transform=pose.translated_local(Vector3.UP*.79)
	if not get_world_3d().direct_space_state.intersect_shape(query,1).is_empty():return false
	# Walkers aren't physics bodies. Check the same footprint with space for feet.
	for npc in world.npcs:
		if not npc.node.visible:continue
		var p:Vector3=pose.affine_inverse()*npc.node.global_position
		if absf(p.x)<2.57 and absf(p.z)<1.36 and absf(p.y)<2.:return false
	return true

func advance(dt:float)->bool:
	var pace:=move_toward(speed,minf(3.4,sqrt(4.*left)),2.25*dt)
	var remaining:=maxf(left-pace*dt,0.)
	var next:=pose_at(remaining)
	if not clear_at(next):
		speed=0.
		tyres.stop()
		return false
	transform=next
	speed=pace
	left=remaining
	for wheel in wheels:wheel.rotation.z=left/WHEEL
	if left==0.:
		speed=0.
		tyres.stop()
	else:
		if not tyres.stream:tyres.stream=road_noise()
		if not tyres.playing:tyres.play()
		tyres.pitch_scale=.84+.13*speed
		tyres.volume_db=lerpf(-14.,-3.,speed/3.4)
	return true

func hit(screen:Vector2)->Vector3:
	var origin:=to_local(world.camera.project_ray_origin(screen))
	var direction:Vector3=global_basis.inverse()*world.camera.project_ray_normal(screen)
	var best:=Vector3.INF
	var range_squared:=INF
	for i in range(0,faces.size(),3):
		var result=Geometry3D.ray_intersects_triangle(origin,direction,faces[i],faces[i+1],faces[i+2])
		if result!=null and origin.distance_squared_to(result)<range_squared:
			best=result
			range_squared=origin.distance_squared_to(result)
	return best

# Match silt.gdshader. Follow the wheel arches so even the lowest row
# of mud can be reached above the tyre instead of through it.
static func zone(p:Vector3)->int:
	if not p.is_finite() or absf(p.x)>=1.92 or p.z<.5:return -1
	var arch:=maxf(0.,1.-absf(absf(p.x)-1.34)/.52)
	var bottom:=.37+.31*sqrt(arch)
	var edge:=.84+.39*(1.-smoothstep(.25,1.11,p.x))*(1.-smoothstep(1.41,1.89,absf(p.x)))
	if p.y<bottom or p.y>edge:return -1
	return floori((p.x+1.92)/.48)+(8 if p.y>=(bottom+edge)*.5 else 0)

# Low tyre rumble and tread on the asphalt. No recorded sound or music.
static func road_noise()->AudioStreamWAV:
	var wave:=AudioStreamWAV.new()
	wave.format=AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate=22050
	var data:=PackedByteArray()
	data.resize(wave.mix_rate*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=815
	var slow:=0.
	var fast:=0.
	for i in wave.mix_rate:
		var sample:=rng.randf_range(-1.,1.)
		slow=lerpf(slow,sample,.032)
		fast=lerpf(fast,sample,.35)
		var pressure:=.76+.24*sin(i*TAU*42./wave.mix_rate)
		data.encode_s16(i*2,roundi((slow*19200.+fast*2300.)*pressure))
	wave.data=data
	wave.loop_mode=AudioStreamWAV.LOOP_FORWARD
	wave.loop_end=wave.mix_rate
	return wave
