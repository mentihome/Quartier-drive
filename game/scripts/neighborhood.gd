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
var clothes:=preload("res://world/summer/wash_line.gd").new()
var market:=preload("res://world/market/market.gd").new()
var solids:=preload("res://scripts/festival_solids.gd").new()
var corridor:=preload("res://world/summer/corridor.gd").new()
var gardens:=preload("res://world/homes/gardens.gd").new()
var dressing:=preload("res://world/summer/festival.gd").new()
var arrival:=preload("res://world/summer/arrival.gd").new()
var lane_centers:Dictionary={}
var workshop_threshold:=Vector3.INF
var arena_visuals
var score:Label3D
var _shrub:TriangleMesh
var _hedges:Array[Transform3D]=[]
var seat_mount:=Transform3D.IDENTITY
var _seat_top:=Vector3.INF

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
	solids.install(world)
	preload("res://world/summer/landscape.gd").new().build(w,kit,corridor)
	var border:=preload("res://world/summer/dusk.gd")
	border.prepare(kit)
	border.margin(kit,world,corridor)
	dressing.tables(corridor.PICNIC)
	grill(-28,-13)
	screen(-30,-18)
	# Keep the existing cart collision and laundry positions.
	var cart: Vector3 = world._ground_point(-1,10)
	# The original full collision envelope also protects the undercarriage.
	var chassis:=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(1.8,1.1,.8)
	collision.shape=shape
	chassis.name="GlaceChassis"
	chassis.position=cart+Vector3.UP*.55
	chassis.add_child(collision)
	world.add_child(chassis)
	var laundry: Vector3 = world._ground_point(1,-12)
	for x in [-1.5,1.5]:
		world._box(laundry+Vector3(x,.9,0),Vector3(.06,1.8,.06),Color("#b8bfc0"))
	world._box(laundry+Vector3(0,1.72,0),Vector3(3,.025,.025),Color("#b8bfc0"))
	clothes.build(world,kit)

	festival(cart)
	preload("res://world/summer/houses.gd").new().build(w,kit,lane_centers)
	market.build(world,kit)
	world.add_child(gardens)
	gardens.build(world,kit)
	preload("res://world/summer/ground_shade.gd").new().bake(w,kit)
	# Keep just the transforms before batching. The dense rails alone cannot
	# describe the leaves, and reading MultiMeshes on a phone can stall rendering.
	_shrub=kit.meshes.shrub.generate_triangle_mesh()
	for group in kit.groups_pending.values():
		if group[1]=="SeatIron":
			seat_mount=kit.global_transform*group[3][0][0]
			var bounds:AABB=kit.meshes.SeatIron.get_aabb()
			_seat_top=seat_mount.origin
			_seat_top.y=(seat_mount*bounds).end.y
		if group[1]!="shrub": continue
		for item in group[3]: _hedges.append(kit.global_transform * item[0])
	kit.flush()
	market.bind_cart(chassis,dressing.cart_sign,dressing.cart_light)
	world.add_child(weather)
	weather.setup(w,kit)

# The swing frame extends above its walk collider. Raise the view only
# where the line from the shoes to the camera grazes the top of the frame.
func seat_camera_lift(feet:Vector3,eye:Vector3)->float:
	var offset:=_seat_top-feet
	if offset.length_squared()>36.:return 0.
	var span:=eye-feet
	var floor_span:=Vector2(span.x,span.z)
	var to_seat:=Vector2(offset.x,offset.z)
	var t:=to_seat.dot(floor_span)/maxf(.001,floor_span.length_squared())
	if t<=.18 or t>=1.32:return 0.
	var gap:=to_seat.distance_to(floor_span*t)
	var side:=1.-smoothstep(.32,1.62,gap)
	var depth:=smoothstep(.18,.58,t)*(1.-smoothstep(1.,1.32,t))
	var rise:=offset.y-span.y*t
	# Keep the soles clear as the player tilts the view. Limit the change
	# near the player so that the original wall sweep retains priority.
	var lift:=clampf((rise+.25)/maxf(t,.45),0.,1.16)
	return side*depth*lift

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
	kit.piece(p,Vector3.ONE,Color("#a48562"),"timber",Basis.IDENTITY,"StageOak",155)
	kit.piece(p,Vector3.ONE,Color("#434640"),"lime",Basis.IDENTITY,"StageIron",78)
	for i in 19:
		kit.piece(p+Vector3(0,.608,i*.19-1.71),Vector3(5,.04,.18),WOOD,"ShowDeck")
	stage_stairs = Steps.new()
	stage_stairs.install(world, p)
	for i in Steps.COUNT:
		var centre := Vector3(0, (i + .5) * Steps.RISE, Steps.FIRST + i * Steps.RUN)
		kit.piece(p + centre, Vector3(Steps.WIDTH, Steps.RISE, Steps.RUN + .02), WOOD, "ShowDeck")
	preload("res://world/summer/show.gd").backline(kit,p,LEFT_SPEAKER,SPEAKER_SIZE)
	for side in [-1,1]:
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
	arrival.build(world,kit,y)
	for i in 5:
		var z:float=-84.2+i*3.55
		var a:=Vector3(-.64,y,z)
		kit.bar(a,a+Vector3.UP*2.49,.23,WHITE,"lime")
		kit.piece(a+Vector3(-.13,2.19,0),Vector3(.18,.32,.17),GOLD,"bulb")
		if i==4: break
		# Recessed weathered boards, perimeter seal and paired latch plates.
		var stain:Color=[Color("#91847a"),Color("#887969"),Color("#948477"),Color("#85796f")][i]
		var mid:=a+Vector3(-.02,1.11,1.775)
		# The original box is level, while the apron falls along the row.
		# Extend the door to the lower corner and bury the toe on the high side.
		var bottom:float=minf(world._height(-.75,z),world._height(-.75,z+3.55))+.14
		var drop:=maxf(0.,mid.y-1.1-bottom)
		mid.y-=drop*.5
		kit.piece(mid,Vector3(.092,2.2+drop,3.26),STEEL)
		for j in 18:
			var board:=mid+Vector3(-.064,0,(j-8.5)*.174)
			kit.piece(board,Vector3(.055,2.09+drop,.168),stain.darkened(.12*absf(sin(j*27.+i))),"garage_fir")
		kit.piece(mid+Vector3(-.035,1.17+drop*.5,0),Vector3(.20,.21,3.35),Color("#bab4a6"),"lime")
		kit.piece(a+Vector3(.11,-.15,1.78),Vector3(.28,.42,3.61),STEEL)
		for side in [-1,1]:
			var latch:=mid+Vector3(-.104,-.22-drop*.5,side*.131)
			kit.piece(latch,Vector3(.03,.21,.082),STEEL,"lime",Basis.IDENTITY,"box",36)
			kit.piece(latch+Vector3(-.053,.045,.069*side),Vector3(.08,.034,.181),Color("#c7bba6"),"lime",Basis.IDENTITY,"box",36)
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
		kit.bar(last,q,.013,STEEL)
		kit.piece(q-Vector3.UP*.08,Vector3(.088,.121,.088),GOLD,"bulb",Basis.IDENTITY,"round")
		var dye:Color=[Color("#d8735e"),Color("#6daea0"),Color("#ffda99"),Color("#d595ad"),Color("#ffefce")][i%5]
		var axis:Vector3=(q-last).normalized()
		var normal:Vector3=axis.cross(Vector3.UP).normalized()
		var orientation:=Basis(axis,normal.cross(axis),normal)
		kit.piece((q+last)*.5,Vector3(.265,.305,.31),dye,"DuskCloth",orientation,"DuskCloth",48)
		last=q

const PATH_LIGHTS:=12

static func path_light(index:int)->Vector2:
	return Vector2(-11.9-index*.29,-60+index*5.9)

func festival(cart:Vector3):
	dressing.cart(cart)
	var tree:Vector3=world._ground_point(-25,-10,4.2)
	for v in [Vector2(-19,-17),Vector2(-32,-14),Vector2(-19,0)]:
		var p:Vector3=world._ground_point(v.x,v.y)
		kit.bar(p,p+Vector3.UP*3.25,.11,WOOD)
		garland(tree,p+Vector3.UP*3.25)
		kit.light(p+Vector3.UP*2.7,8)
	for i in PATH_LIGHTS:
		var location:=path_light(i)
		var p:Vector3=world._ground_point(location.x,location.y)
		kit.bar(p,p+Vector3.UP*.91,.115,STEEL)
		kit.piece(p+Vector3.UP*.94,Vector3(.16,.23,.16),GOLD,"bulb")
		if i%2==0: kit.light(p+Vector3.UP,4)
	preload("res://world/summer/furniture.gd").place(world,kit,cart,TRAMPOLINE,NET_RADIUS)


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
	assert(is_equal_approx(world.terrace.GOAL,2.25))
	var origin:Vector3=world._ground_point(center.x,center.y)
	for side in [-1,1]:
		var z:float=side*half.y
		line(center+Vector2(-half.x,z),center+Vector2(half.x,z),.085,WHITE,.026)
		line(center+Vector2(side*half.x,-half.y),center+Vector2(side*half.x,half.y),.085,WHITE,.026)
		preload("res://world/summer/show.gd").goal(kit,origin+Vector3.BACK*z,side)
		for edge in [-1,1]:
			var mast:=origin+Vector3(edge*8.6,0,z)
			kit.bar(mast,mast+Vector3.UP*5,.13,STEEL)
			preload("res://world/summer/dusk.gd").flood(kit,mast+Vector3.UP*5,origin+Vector3(edge*2,0,side*4))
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
