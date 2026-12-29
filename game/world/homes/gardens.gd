extends Node3D

# Ground anchors in map metres. Front faces point toward +Z.
const OVEN:=Vector2(16,-39)
const SPA:=Vector2(9,-16)
const PEN:=Vector2(6.35,6.63)
const SWING:=Vector2(-24.5,-15.5)
const BED:=Vector2(12.7,7.31)
const TOUCH:=[OVEN+Vector2(0,1.72),SPA+Vector2(1.78,1.93),PEN+Vector2(0,1.87),SWING+Vector2(0,1.58),BED-Vector2(0,1.4)]
const MESHES:=[preload("res://world/craft/Giesskanne.glb"),preload("res://world/craft/Backofen.glb"),preload("res://world/craft/Pizza.glb"),
	preload("res://world/craft/Auslauf.glb"),preload("res://world/craft/Lotti.glb"),preload("res://world/craft/Flöckli.glb"),
	preload("res://world/craft/Liege.glb"),preload("res://world/craft/Badefass.glb"),preload("res://world/craft/Sitzplatz.glb")]
var w
var k
var pie:MeshInstance3D
var hares:Array[MeshInstance3D]=[]
var swings:Array[Node3D]=[]
var surface:=ShaderMaterial.new()
var steam:CPUParticles3D
var feed:MeshInstance3D
var heat:OmniLight3D
var clock:=0.
var baking:=-1.
var eating:=0.
var jets:=false
var push:=0.
var can:MeshInstance3D
var spray:CPUParticles3D
var sprout:MeshInstance3D
var pouring:=0.
var bloom:=0.

func ground(p:Vector2,h:=0.)->Vector3:
	return w._ground_point(p.x,p.y,h)

func prop(key:String,p:Vector2,h:=0.)->MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.name=key
	node.mesh=k.meshes[key]
	node.material_override=k.tree_materials.Craft
	node.position=ground(p,h)
	node.visibility_range_end=47.
	node.visibility_range_end_margin=3.
	add_child(node)
	return node

func build(world,kit):
	w=world
	k=kit
	var solids=w.detail.solids
	for source in MESHES:
		var scene:Node=source.instantiate()
		var part:MeshInstance3D=scene.get_child(0)
		k.meshes[part.name]=part.mesh
		scene.free()
	prop("Backofen",OVEN)
	solids.box(OVEN,Vector3(2.24,2.36,1.83))
	var seat:=OVEN+Vector2(-3.55,1.22)
	prop("Sitzplatz",seat)
	solids.box(seat,Vector3(1.99,.84,1.57))
	pie=prop("Pizza",OVEN)
	pie.visible=false
	heat=OmniLight3D.new()
	heat.position=ground(OVEN,1.31)+Vector3.BACK*1.07
	heat.light_color=Color("#ff8627")
	heat.omni_range=2.55
	heat.distance_fade_enabled=true
	heat.distance_fade_begin=17.
	add_child(heat)
	prop("Auslauf",PEN)
	solids.box(PEN,Vector3(2.62,1.69,2.19))
	for id in ["Lotti","Flöckli"]:hares.append(prop(id,PEN))
	feed=MeshInstance3D.new()
	feed.mesh=SphereMesh.new()
	feed.scale=Vector3(.55,.12,.22)
	feed.material_override=k.material("lime",Color("#ff8938"))
	feed.position=ground(PEN,.28)+Vector3.BACK*.76
	feed.visible=false
	add_child(feed)
	bath(solids)
	playground(solids)
	watering()
	for p in [OVEN+Vector2(1.46,0),seat+Vector2(-1.32,0),PEN+Vector2(-1.62,.76),SPA+Vector2(1.94,-1.46)]:
		var a:=ground(p)
		solids.post(p,.084,.94)
		k.bar(a,a+Vector3.UP*.94,.115,Color("#745139"),"timber")
		k.piece(a+Vector3.UP*.88,Vector3(.17,.2,.17),Color("#ffda90"),"bulb")
		k.piece(a+Vector3.UP,Vector3(.21,.052,.21),Color("#504330"))
		k.light(a+Vector3.UP*.91,3.6)
		for j in 5:
			var q:Vector2=p+Vector2.from_angle(j*2.4)*.41
			k.piece(ground(q),Vector3.ONE*(.78+.23*cos(j*3.)),Color.WHITE,"Craft",Basis(Vector3.UP,j),"Sage",22)
	# Low herb borders and a curved string of lights around the oven seat.
	for origin in [seat+Vector2(0,-1.32),SPA+Vector2(0,-2.),PEN+Vector2(0,-1.62)]:
		for j in 12:
			var q:Vector2=origin+Vector2((j-5.5)*.27,.12*sin(j))
			var at:=ground(q)
			var spin:=Basis(Vector3.UP,j*2.4)
			k.piece(at,Vector3(.92,1.13+.21*cos(j),.92),Color("#809447"),"leaf",spin,"Privet",36)
			k.piece(at+Vector3.UP*.43,Vector3.ONE*(.8+.21*cos(j)),Color("#efb978") if j%3 else Color("#ce6c74"),"leaf",spin,"Hydrangea",32)
	var ends:=[seat+Vector2(-1.32,0),OVEN+Vector2(1.46,0)]
	var last:Vector3
	for i in 16:
		var u:=i/15.
		var q:Vector2=ends[0].lerp(ends[1],u)
		var light:=ground(q,3.03-.33*sin(PI*u))
		if i==0 or i==15:k.bar(ground(q),light,.059,Color("#805034"))
		if i:k.bar(last,light,.014,Color("#41372a"),"lime",36)
		k.piece(light-Vector3.UP*.063,Vector3(.078,.123,.078),Color("#ffc668"),"bulb",Basis.IDENTITY,"round",48)
		last=light
	for p in [OVEN,SPA,PEN]:
		var length:=2.3 if p==SPA else 1.65
		for i in (3 if p==SPA else 7):
			var loc:Vector2=p+Vector2(.36*sin(i*.55),length+i*.52)
			if p==SPA:loc.x+=i*.48
			if p==PEN and i>3:break
			var tilt:=Basis.IDENTITY
			tilt.x.y=w._height(loc.x+.5,loc.y)-w._height(loc.x-.5,loc.y)
			tilt.z.y=w._height(loc.x,loc.y+.5)-w._height(loc.x,loc.y-.5)
			k.piece(ground(loc,-.029),Vector3(1.38,.085,.494),Color("#b8aa93"),"gravel",tilt,"box",56)

func watering():
	can=prop("Giesskanne",BED,.19)
	sprout=MeshInstance3D.new()
	sprout.mesh=k.meshes.Hydrangea
	sprout.material_override=k.material("leaf",Color("#fa9874"))
	sprout.position=ground(BED+Vector2(.6,.06),.27)
	sprout.visibility_range_end=26.
	add_child(sprout)
	spray=CPUParticles3D.new()
	spray.emitting=false
	spray.amount=34
	spray.lifetime=.41
	spray.direction=Vector3(.6,-1.,0)
	spray.spread=21.
	spray.initial_velocity_min=.45
	spray.initial_velocity_max=.85
	spray.gravity=Vector3(0,-7.,0)
	spray.visibility_range_end=22.
	var drop:=SphereMesh.new()
	drop.radial_segments=5
	drop.rings=2
	drop.radius=.009
	drop.height=.038
	var wet:=StandardMaterial3D.new()
	wet.albedo_color=Color("#a4e9fc")
	wet.roughness=.12
	drop.material=wet
	spray.mesh=drop
	add_child(spray)

func bath(solids):
	var center:=ground(SPA,.055)
	prop("Badefass",SPA,.055)
	solids.post(SPA,1.5,1.)
	solids.box(SPA+Vector2(0,1.57),Vector3(.79,1.23,.43))
	for offset in [-3.94,-2.58]:
		var p:=SPA+Vector2(offset,0)
		prop("Liege",p,.19)
		solids.box(p,Vector3(.83,1.16,2.02))
		for j in 10:
			k.piece(ground(p,.112)+Vector3.BACK*(j-4.5)*.235,Vector3(1.36,.148,.226),Color("#ba8657"),"timber")
	var pool:=MeshInstance3D.new()
	var disc:=CylinderMesh.new()
	disc.top_radius=1.4
	disc.bottom_radius=1.4
	disc.height=.023
	pool.mesh=disc
	pool.position=center+Vector3.UP*.821
	surface.shader=preload("res://world/homes/warm_water.gdshader")
	pool.material_override=surface
	pool.visibility_range_end=60.
	add_child(pool)
	steam=CPUParticles3D.new()
	steam.position=pool.position
	steam.emission_shape=CPUParticles3D.EMISSION_SHAPE_SPHERE
	steam.emission_sphere_radius=.87
	steam.lifetime=2.65
	steam.preprocess=2.
	steam.gravity=Vector3(.03,.09,0)
	steam.direction=Vector3.UP
	steam.initial_velocity_min=.14
	steam.initial_velocity_max=.39
	steam.amount=25
	steam.visibility_range_end=24.
	var ramp:=Gradient.new()
	ramp.colors=PackedColorArray([Color(1,1,1,0),Color(.93,.97,1,.13),Color(1,1,1,0)])
	ramp.offsets=PackedFloat32Array([0,.38,1])
	steam.color_ramp=ramp
	var haze:=ShaderMaterial.new()
	haze.shader=preload("res://world/homes/steam.gdshader")
	var puff:=QuadMesh.new()
	puff.material=haze
	puff.size=Vector2(.84,.74)
	steam.mesh=puff
	steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(steam)

func playground(solids):
	var top:=ground(SWING,2.86)
	for s in [-1,1]:
		var point:Vector2=SWING+Vector2(s*1.55,0)
		for side in [-1,1]:
			var foot:=point+Vector2(0,side*.85)
			k.bar(ground(foot,-.14),top+Vector3.RIGHT*1.55*s,.139,Color("#ba8251"))
		solids.box(point,Vector3(.16,2.8,1.78))
		var pivot:=Node3D.new()
		add_child(pivot)
		pivot.position=top+Vector3.RIGHT*s*.72
		swings.append(pivot)
		solids.box(SWING+Vector2(s*.72,0),Vector3(.66,1.2,.61))
		for x in [-.264,.264,0.]:
			var bit:=MeshInstance3D.new()
			bit.mesh=k.meshes.box
			bit.position=Vector3(x,-2.28 if x==0. else -1.14,0)
			bit.scale=Vector3(.66,.081,.32) if x==0. else Vector3(.023,2.32,.023)
			bit.material_override=k.material("timber",Color("#d45529") if s==1 else Color("#3796ad")) if x==0. else k.material("lime",Color("#e9d7a5"))
			pivot.add_child(bit)
	k.bar(top-Vector3.RIGHT*1.8,top+Vector3.RIGHT*1.8,.168,Color("#99613a"))

func nearby(p:Vector3)->Dictionary:
	for i in TOUCH.size():
		if Vector2(p.x,p.z).distance_to(TOUCH[i])>1.23:continue
		var labels:=["Pizza backen" if baking<0 else ("Pizza holen" if baking==0 else "Nachsehen"),"Düsen aus" if jets else "Sprudelbad","Füttern" if eating<=0 else "Zuschauen","Anstossen","Giessen" if bloom<=0. else "Beet ansehen"]
		return {"kind":"garden","index":i,"name":labels[i],"pos":ground(TOUCH[i],.86)}
	return {}

func act(i:int):
	match i:
		0:
			if baking<0:
				baking=4.
				pie.visible=true
				w.life.notify("Die Pizza ist im Ofen.")
			elif baking==0:
				baking=-1.
				pie.visible=false
				w.life.notify("Knusprig! Die Pizza ist fertig.")
			else:w.life.notify("Noch %d Sekunden."%ceili(baking))
		1:
			jets=not jets
			surface.set_shader_parameter("jets",jets)
		2:
			if eating<=0:eating=7.
		3:push=9.
		4:
			if bloom>0.:
				w.life.notify("Die Erde ist noch feucht.")
			elif pouring<=0.:
				pouring=3.2

func _physics_process(dt:float):
	if not w.playing or not w.life or w.life.zone!="outside":return
	clock+=dt
	pouring=maxf(0.,pouring-dt)
	bloom=maxf(0.,bloom-dt)
	var lift:=smoothstep(0.,.62,minf(pouring,3.2-pouring))
	can.position=ground(BED,.19+.69*lift)
	can.rotation.z=-.96*lift
	spray.position=can.position+can.basis*Vector3(.465,.393,0)
	spray.emitting=lift>.88
	if spray.emitting:bloom=55.
	sprout.scale=Vector3.ONE*(.29+.82*smoothstep(0.,2.,3.2-pouring)*smoothstep(0.,6.,bloom))
	if baking>0:baking=maxf(0.,baking-dt)
	pie.position=ground(OVEN,1.104)+Vector3.BACK*(1.13 if baking==0 else .923)
	heat.light_energy=(1.38 if baking>0 else .36)+.12*sin(clock*13.)
	steam.speed_scale=1.85 if jets else .79
	steam.emitting=w.camera.global_position.distance_squared_to(steam.position)<576.
	steam.visible=steam.emitting
	eating=maxf(0.,eating-dt)
	feed.visible=eating>0.
	for i in 2:
		var side:=float(2*i-1)
		var t:=clock*2.+i*2.2
		var weight:=smoothstep(.0,1.65,minf(eating,7.-eating))
		var offset:=Vector3(side*(.75+.15*sin(t)),.08*maxf(0.,sin(2.*t)),.24+.23*sin(t))
		hares[i].position=ground(PEN,.033)+offset.lerp(Vector3(side*.218,.012*sin(9.*t),.423),weight)
		hares[i].rotation.y=lerpf(side*.48*cos(t),-side*.39,weight)
		hares[i].rotation.x=weight*(.23+.09*sin(5.*t))
		swings[i].rotation.x=sin(clock*2.07+i*.84)*(.024+.22*push/9.)
	push=maxf(0.,push-dt)
