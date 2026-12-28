extends Node
# Approximate hand-authored playable detail over the 500 m source map.
var world: Node3D
var kit:=preload("res://world/summer/kit.gd").new()
var weather:=preload("res://world/summer/weather.gd").new()
const Steps = preload("res://scripts/stage_steps.gd")
var stage_stairs: Steps
const TRAMPOLINE:=Vector2(-35,-4)
# Clear the outside handrail without moving the trampoline or the pitch.
const NET_RADIUS:=1.58
const SPEAKER_SIZE:=Vector3(.56,.91,.5)
const LEFT_SPEAKER:=Vector3(-1.97,1.083,1.03)
const WOOD:=Color("#90592e")
const STEEL:=Color("#3c4748")
const GOLD:=Color("#ffdd93")
const WHITE:=Color("#fff6de")
var corridor:=preload("res://world/summer/corridor.gd").new()
var dressing:=preload("res://world/summer/festival.gd").new()
var lane_centers:Dictionary={}
var arena_visuals
var score:Label3D
var _shrub:TriangleMesh
var _hedges:Array[Transform3D]=[]

func setup(w: Node3D) -> void:
	world=w
	world.add_child(kit)
	dressing.setup(world,kit)
	# Four short spur lanes on the uphill side. Existing OSM path is retained.
	for p in [Vector2(-10.5,-54.9),Vector2(-11.5,-32.6),Vector2(-12.5,-10.6),Vector2(-12.9,12.2)]:
		line(p,p+Vector2(16,-4.7),2.25,Color("#736f67"),.11,"gravel")
	# Entrance garage forecourt. Geometry is approximate, not cadastral.
	var base: Vector3 = world._ground_point(3,-77)
	var y := base.y
	world._box(Vector3(3,y+1.25,-77),Vector3(7,2.5,15),Color("#c1b9a8"),true)
	world._box(Vector3(3,y+2.62,-77),Vector3(7.3,.24,15.3),Color("#6e9146"))
	for i in range(4):
		var z := -82.4+i*3.55
		world._box(Vector3(-.54,y+1.1,z),Vector3(.09,2.12,3.0),Color("#665b4b"))
	forecourt(y)
	# Tree near middle, common garden west of lane.
	world.add_child(corridor)
	corridor.setup(world,kit)
	preload("res://world/summer/landscape.gd").new().build(w,kit,corridor)
	for point in corridor.PICNIC: table(point.x,point.y)
	grill(-28,-13)
	screen(-30,-18)
	# Keep the existing cart collision and laundry positions.
	var cart: Vector3 = world._ground_point(-1,10)
	world._box(cart+Vector3(0,.55,0),Vector3(1.8,1.1,.8),Color("#493b43"),true)
	world._box(cart+Vector3(0,1.18,0),Vector3(1.85,.16,.85),Color("#e6d9c3"))
	var laundry: Vector3 = world._ground_point(1,-12)
	for x in [-1.5,1.5]:
		world._box(laundry+Vector3(x,.9,0),Vector3(.06,1.8,.06),Color("#b8bfc0"))
	world._box(laundry+Vector3(0,1.72,0),Vector3(3,.025,.025),Color("#b8bfc0"))
	for i in range(4):
		world._box(laundry+Vector3(-1.1+i*.7,1.33,0),Vector3(.48,.58,.04),[Color("#f4e6cf"),Color("#a4bbcc"),Color("#e3adbb"),Color("#ede1c3")][i])
	
	festival(cart)
	preload("res://world/summer/houses.gd").new().build(w,kit,lane_centers)
	preload("res://world/summer/ground_shade.gd").new().bake(w,kit)
	# Keep just the transforms before batching. Shrubs have no collision
	# bodies and reading back MultiMeshes on a phone can stall rendering.
	_shrub=kit.meshes.shrub.generate_triangle_mesh()
	for group in kit.groups_pending.values():
		if group[1]!="shrub": continue
		for item in group[3]: _hedges.append(kit.global_transform * item[0])
	kit.flush()
	world.add_child(weather)
	weather.setup(w,kit)

# Called once per proposed dialogue angle. Covering a face matters more
# than crossing either of the two lower sight lines through the gestures.
func hedge_cover(eye:Vector3, faces:Array) -> int:
	if not _shrub or not kit.is_visible_in_tree(): return 0
	const HEIGHTS:=[0.,.58,.87]
	var cost:=0
	for face:Vector3 in faces:
		var nearby:Array[Transform3D]=[]
		for shrub in _hedges:
			var closest:=Geometry3D.get_closest_point_to_segment(shrub.origin,eye,face)
			if shrub.origin.distance_squared_to(closest)<4.:
				nearby.append(shrub.affine_inverse())
		for drop:float in HEIGHTS:
			# Stop at the near side of the torso, not inside the character.
			var point:Vector3=face-Vector3.UP*drop
			if drop>0.: point=point.move_toward(eye,.15)
			for inv in nearby:
				if not _shrub.intersect_segment(inv*eye,inv*point).is_empty():
					cost+=5 if drop==0. else 1
					break
	return cost

func shape(parent:Node3D,pos:Vector3,size:Vector3,color:Color,sphere:bool) -> void:
	var m:=MeshInstance3D.new()
	# Mowing rows remain children of their mission toggles. Fit each patch to the hill.
	if size.is_equal_approx(Vector3(1.02,.05,5.5)):
		var ground:=SurfaceTool.new()
		ground.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 4:
			for j in 8:
				for d in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
					var x:float=pos.x-.5+(i+d.x)*.25
					var z:float=pos.z-2.75+(j+d.y)*.6875
					ground.add_vertex(world._ground_point(x,z,.007))
		ground.generate_normals()
		m.mesh=ground.commit()
		m.material_override=kit.material("meadow",Color("#547633") if color.g>.6 else Color("#507132"))
		parent.add_child(m)
		return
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
	m.material_override=kit.material("lime",color)
	m.position=pos
	parent.add_child(m)

func table(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	for i in 5:
		kit.piece(p+Vector3(0,.76,(i-2)*.168),Vector3(2.22,.071,.161),Color("#bf8955").darkened(.06*(i%3)),"timber")
	for side in [-1,1]:
		for j in [-1,1]:
			var leg:Vector3=p+Vector3(side*.8,0,j*.46)
			kit.bar(world._ground_point(leg.x,leg.z),leg+Vector3(0,.735,-j*.29),.073,STEEL,"lime")
			var seat:Vector3=p+Vector3(side*.8,0,j*.82)
			kit.bar(world._ground_point(seat.x,seat.z),seat+Vector3.UP*.43,.065,STEEL,"lime")
			kit.piece(p+Vector3(0,.43,side*.82+j*.084),Vector3(2.14,.062,.16),Color("#b28053"),"timber")
		kit.piece(p+Vector3(side*.8,.38,0),Vector3(.07,.068,1.95),STEEL)
	var lantern:=p+Vector3(.49,.91,.09)
	kit.piece(lantern,Vector3(.119,.21,.119),GOLD,"bulb",Basis.IDENTITY,"drum")
	for j in [-1,1]:
		kit.piece(lantern+Vector3.UP*.11*j,Vector3(.145,.026,.145),STEEL,"lime",Basis.IDENTITY,"drum")
	kit.light(lantern+Vector3.UP*.12,1.65)
	for i in 3:
		var a:=p+Vector3(-.72+i*.43,.81,.22*(1-i%2*2))
		kit.piece(a,Vector3(.27,.019,.27),WHITE,"lime",Basis.IDENTITY,"drum")
		kit.piece(a+Vector3(.18,.061,0),Vector3(.087,.14,.087),Color("#9e422a"),"lime",Basis.IDENTITY,"drum")

func grill(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	dressing.kettle(p)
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
			kit.piece(p+Vector3(a,1.7,b),Vector3(.13,2.8,.13),WOOD,"timber")
	kit.piece(p+Vector3(0,3.1,0),Vector3(5.0,.12,.2),WOOD,"timber")

	kit.piece(p+Vector3.UP*3.18,Vector3(5.6,.16,4.1),WOOD,"timber")
	for i in 19:
		kit.piece(p+Vector3(0,.608,i*.19-1.71),Vector3(5,.04,.18),WOOD,"timber")
	stage_stairs = Steps.new()
	stage_stairs.install(world, p)
	for i in Steps.COUNT:
		var centre := Vector3(0, (i + .5) * Steps.RISE, Steps.FIRST + i * Steps.RUN)
		kit.piece(p + centre, Vector3(Steps.WIDTH, Steps.RISE, Steps.RUN + .02), WOOD, "timber")
	for side in [-1,1]:
		# The front left corner belongs to the ramp. Keep the speaker
		# behind the turning area, clear of the rear post.
		var speaker := p + (LEFT_SPEAKER if side < 0 else Vector3(1.97, 1.083, -1.37))
		kit.piece(speaker, SPEAKER_SIZE, STEEL)
		kit.piece(speaker + Vector3.FORWARD * .27, Vector3(.42,.42,.085),Color("#1d2626"),"lime",Basis.IDENTITY,"round")
		# Hold both strings above the concert sight line, even at the sag.
		var mast:=p+Vector3(side*2.35,3.9,-1.6)
		kit.bar(mast-Vector3.UP*.75,mast,.085,WOOD)
		garland(mast,world._ground_point(-25,-10,4.1),.22)
	dressing.platform(p,world.life.summer.stage_size=="Grosse Bühne")
	kit.light(p+Vector3.UP*2.4,7)
	kit.flush()
	weather.minute=-1

func screen(x:float,z:float) -> void:
	var p:Vector3=world._ground_point(x,z)
	dressing.projector_screen(p)

func line(a:Vector2,b:Vector2,width:float,color:Color,lift:=.17,kind:="lime"):
	var count:=ceili(a.distance_to(b))
	for i in count:
		var u:=a.lerp(b,float(i)/count)
		var v:=a.lerp(b,float(i+1)/count)
		var p:Vector3=world._ground_point(u.x,u.y,lift)
		var q:Vector3=world._ground_point(v.x,v.y,lift)
		kit.piece((p+q)*.5,Vector3(width,.023,p.distance_to(q)+.02),color,kind,Basis.looking_at(q-p))

func forecourt(y:float):
	kit.piece(Vector3(3,y+2.5,-77),Vector3(7.6,.22,15.65),STEEL)
	kit.piece(Vector3(3,y+2.78,-77),Vector3(7.28,.16,15.3),Color("#839653"),"meadow")
	var park:Vector3=world._ground_point(-6.6,-85)
	kit.bar(park,park+Vector3.UP*2,.075,STEEL)
	kit.piece(park+Vector3.UP*2,Vector3(.07,.78,.64),Color("#1455ac"))
	var label:=Label3D.new()
	label.text="P"
	label.position=park+Vector3(-.05,2,0)
	label.rotation.y=-PI/2
	label.font_size=142
	kit.add_child(label)
	preload("res://world/summer/arrival.gd").new().build(world,kit,y)
	for i in 5:
		var z:float=-84.2+i*3.55
		var a:=Vector3(-.64,y,z)
		kit.bar(a,a+Vector3.UP*2.49,.23,WHITE,"lime")
		kit.piece(a+Vector3(-.13,2.19,0),Vector3(.18,.32,.17),GOLD,"bulb")
		if i==4: break
		for j in 14:
			kit.piece(a+Vector3(-.02,1.11,.33+.224*j),Vector3(.08,2.13,.208),WOOD.lightened((j%3)*.045),"timber")
		kit.piece(a+Vector3(-.06,2.16,1.78),Vector3(.12,.095,3.12),STEEL)
		kit.piece(a+Vector3(.11,-.15,1.78),Vector3(.28,.42,3.61),STEEL)
		for j in 4:
			kit.piece(a+Vector3(-.08,1.77,.68+.73*j),Vector3(.052,.25,.58),STEEL,"glass")
		kit.piece(a+Vector3(-.09,.64,1.78),Vector3(.08,.09,.48),STEEL)
	kit.light(world._ground_point(-2,-77,2.65),9)
	for road in world.map_data.roads:
		if road.type!="footway" or absf(road.points[0][0]+9.86)>.1: continue
		for i in range(road.points.size()-1):
			var a:=Vector2(road.points[i][0],road.points[i][1])
			var b:=Vector2(road.points[i+1][0],road.points[i+1][1])
			lane_centers[Vector2i(((a+b)*50.).round())]=true
			line(a,b,2.7,Color("#736f67"),.065,"gravel")
			for side in [-1,1]:
				var d:Vector2=(b-a).normalized().orthogonal()*1.37*side
				var n:=ceili(a.distance_to(b)/.4)
				for j in n:
					var u:=a.lerp(b,float(j)/n)+d
					var v:=a.lerp(b,float(j+1)/n)+d
					var left:Vector3=world._ground_point(u.x,u.y,.052)
					var right:Vector3=world._ground_point(v.x,v.y,.052)
					kit.piece((left+right)*.5,Vector3(.17,.096,left.distance_to(right)-.009),Color("#b8ad98").darkened(.048*(j%4)),"gravel",Basis.looking_at(right-left),"box",72)

func garland(a:Vector3,b:Vector3,sag:=.55):
	var last:=a
	var n:=ceili(a.distance_to(b)*1.75)
	for i in range(1,n+1):
		var t:=float(i)/n
		var q:=a.lerp(b,t)-Vector3.UP*sin(t*PI)*sag
		kit.bar(last,q,.022,STEEL)
		kit.piece(q-Vector3.UP*.08,Vector3(.088,.121,.088),GOLD,"bulb",Basis.IDENTITY,"round")
		if i%2==0:
			var tone:Color=[Color("#ec6755"),Color("#70b7a7"),GOLD][i%3]
			kit.piece(q-Vector3.UP*.24,Vector3(.21,.245,.05),tone,"lime",Basis(Vector3.RIGHT,PI),"pine")
		last=q

func festival(cart:Vector3):
	dressing.cart(cart)
	var tree:Vector3=world._ground_point(-25,-10,4.2)
	for v in [Vector2(-19,-17),Vector2(-32,-14),Vector2(-19,0)]:
		var p:Vector3=world._ground_point(v.x,v.y)
		kit.bar(p,p+Vector3.UP*3.25,.11,WOOD)
		garland(tree,p+Vector3.UP*3.25)
		kit.light(p+Vector3.UP*2.7,8)
	for i in 12:
		var p:Vector3=world._ground_point(-11.9-i*.29,-60+i*5.9)
		kit.bar(p,p+Vector3.UP*.91,.115,STEEL)
		kit.piece(p+Vector3.UP*.94,Vector3(.16,.23,.16),GOLD,"bulb")
		if i%2==0: kit.light(p+Vector3.UP,4)
	for side in [-1,1]:
		kit.bar(cart+Vector3(side*.84,1,0),cart+Vector3(side*.84,2.25,0),.055,STEEL)
		for z in [-.42,.42]:
			kit.piece(cart+Vector3(side*.63,.26,z),Vector3(.49,.49,.09),STEEL,"lime",Basis.IDENTITY,"round")
	for i in 11:
		kit.piece(cart+Vector3((i-5)*.2,2.28,0),Vector3(.2,.13,1.5),WHITE if i%2 else Color("#db5b57"))
	var center:Vector3=world._ground_point(TRAMPOLINE.x,TRAMPOLINE.y,.81)
	kit.piece(center,Vector3(2*NET_RADIUS,.12,2*NET_RADIUS),STEEL,"lime",Basis.IDENTITY,"drum")
	for i in 32:
		var a:=center+Vector3.RIGHT.rotated(Vector3.UP,TAU*i/32)*NET_RADIUS
		var b:=center+Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/32)*NET_RADIUS
		kit.bar(a,b,.14,Color("#3988ad"))
		kit.bar(a+Vector3.UP*1.8,b+Vector3.UP*1.8,.04,STEEL)
		if i%4==0: kit.bar(world._ground_point(a.x,a.z),a+Vector3.UP*1.8,.06,STEEL)
		for j in 4:
			var point:=a.lerp(b,j*.25)
			kit.bar(point,point+Vector3.UP*1.8,.012,STEEL,"lime",24)
		for j in range(1,8):
			var offset:=Vector3.UP*j*.224
			kit.bar(a+offset,b+offset,.009,STEEL,"lime",26)
		if i%4==0:
			kit.bar(a-Vector3.UP*.09,b-Vector3.UP*.09,.078,STEEL,"lime",42)

var field_score:Label3D

func goal_frame(k,origin:Vector3,z:float,side:int,goal:float):
	var bar:=origin+Vector3(0,2.3,z)
	var depth:Vector3=Vector3.BACK*side*1.1
	k.bar(bar-Vector3.RIGHT*goal,bar+Vector3.RIGHT*goal,.1,WHITE)
	for edge in [-1,1]:
		var post:Vector3=bar+Vector3.RIGHT*edge*goal
		k.bar(post,post-Vector3.UP*2.3,.105,WHITE)
		k.bar(post,post+depth,.055,WHITE)
		k.bar(post+depth,post+depth-Vector3.UP*2.3,.05,WHITE)
		for i in 7:
			var top:=post+depth*i/7.
			k.bar(top,top-Vector3.UP*2.3,.014,WHITE)
			k.bar(top,top-Vector3.RIGHT*edge*2*goal,.014,WHITE)
	for i in 16:
		var row:=bar-Vector3.UP*i*2.3/15.
		var a:=row-Vector3.RIGHT*goal
		var b:=row+Vector3.RIGHT*goal
		k.bar(a+depth,b+depth,.014,WHITE)
		k.bar(a,a+depth,.014,WHITE)
		k.bar(b,b+depth,.014,WHITE)
	for i in 29:
		var strand:=bar+Vector3.RIGHT*goal*(i/14.-1.)
		k.bar(strand,strand+depth,.014,WHITE)
		k.bar(strand+depth,strand+depth-Vector3.UP*2.3,.014,WHITE)

func pitch():
	if is_instance_valid(field_score): return
	var center:Vector2=world.terrace.CENTER
	var half:Vector2=world.terrace.HALF
	var goal:float=world.terrace.GOAL
	var origin:Vector3=world._ground_point(center.x,center.y)
	for side in [-1,1]:
		var z:float=side*half.y
		line(center+Vector2(-half.x,z),center+Vector2(half.x,z),.085,WHITE,.026)
		line(center+Vector2(side*half.x,-half.y),center+Vector2(side*half.x,half.y),.085,WHITE,.026)
		goal_frame(kit,origin,z,side,goal)
		for edge in [-1,1]:
			var mast:=origin+Vector3(edge*8.6,0,z)
			kit.bar(mast,mast+Vector3.UP*5,.13,STEEL)
			kit.piece(mast+Vector3.UP*5,Vector3(1.2,.54,.24),WHITE,"bulb")
			kit.light(mast+Vector3.UP*4.9,14,Color("#eff6ff"))
			line(center+Vector2(edge*4,z),center+Vector2(edge*4,z-side*3),.065,WHITE,.024)
		line(center+Vector2(-4,z-side*3),center+Vector2(4,z-side*3),.065,WHITE,.024)
		var seat:=center+near_bench_offset(side)
		bench(kit,world._ground_point(seat.x,seat.y))
	field_score=scoreboard(kit,origin+Vector3(0,3,-12.8),"FC   0 : 0   GÄSTE")
	field_score.rotation.y=0
	field_score.position.z+=.24
	line(center+Vector2(-half.x,0),center+Vector2(half.x,0),.07,WHITE,.026)
	for i in 36:
		line(center+Vector2.from_angle(i*TAU/36)*2.,center+Vector2.from_angle((i+1)*TAU/36)*2.,.069,WHITE,.026)
	kit.flush()
	weather.minute=-1

func near_bench_offset(side:int) -> Vector2:
	return Vector2(side*8.45,7.5)

func bench(k,p:Vector3):
	for side in [-1,1]:
		k.bar(p+Vector3(side,0,0),p+Vector3(side,.5,0),.11,STEEL)
		k.bar(p+Vector3(side,0,.21),p+Vector3(side,.92,.21),.08,STEEL)
	for i in 3:
		k.piece(p+Vector3(0,.48,i*.16-.16),Vector3(2.54,.08,.14),WOOD,"timber")
		k.piece(p+Vector3(0,.65+i*.13,.23),Vector3(2.54,.11,.06),WOOD,"timber")

func scoreboard(k,p:Vector3,value:String) -> Label3D:
	for side in [-1,1]:
		k.bar(p+Vector3(side*1.54,0,0),p+Vector3(side*1.54,-3.5,0),.13,STEEL)
	k.piece(p,Vector3(4.32,1.18,.18),Color("#12282b"))
	var label:=Label3D.new()
	label.position=p+Vector3.FORWARD*.12
	label.rotation.y=PI
	label.font_size=96
	label.modulate=GOLD
	label.text=value
	k.add_child(label)
	return label

func _process(_delta:float):
	var match_game=world.life.football
	if not match_game.active: return
	if not match_game.tournament:
		field_score.text="FC   %d : %d   GÄSTE"%[match_game.goals,match_game.cpu_goals]
		return
	if not is_instance_valid(arena_visuals) or arena_visuals.get_parent()!=match_game.arena:
		arena_visuals=preload("res://world/summer/kit.gd").new()
		match_game.arena.add_child(arena_visuals)
		arena_visuals.position=match_game.CENTER
		for node in match_game.arena.get_children():
			if node is MeshInstance3D and node.mesh is BoxMesh:
				var c:Color=node.material_override.albedo_color
				node.material_override=kit.material("meadow" if node.mesh.size.y<.5 else "lime",c)
		arena_visuals.quality=kit.quality
		preload("res://world/summer/tournament.gd").build(arena_visuals,match_game)
		for side in [-1,1]:
			goal_frame(arena_visuals,Vector3.ZERO,side*match_game.HALF_LENGTH,side,match_game.GOAL_WIDTH)
		score=scoreboard(arena_visuals,Vector3(0,3.45,-13.7),"")
		score.rotation.y=0
		score.position.z+=.24
		arena_visuals.flush()
	score.text="FC   %d : %d   GÄSTE"%[match_game.goals,match_game.cpu_goals]
