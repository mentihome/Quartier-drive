extends Node3D
## World-space geometry and visual state only. The campaign owns permissions and stock.
const GARDENS:={
	"01a":Vector2(-4.6,-51.8), "01b":Vector2(12,-57.4),
	"02a":Vector2(-6.7,-29.6), "02b":Vector2(10,-34.8),
	"03a":Vector2(-4.2,-8.7), "03b":Vector2(9,-11.6),
	"04a":Vector2(-6.6,16.2), "04b":Vector2(8,12.6)
}
const STAND:=Vector2(-15.6,-71.6)
const CART:=Vector2(-15.6,-76.)
const REEL:=Vector2(-5.39,-81.09)
const SIDE:=Basis(Vector3.UP,PI/2)
const ROUTES:={
	"apple":[Vector2(-12.4,-68),Vector2(-13.6,-70),Vector2(-14.27,-71.6),Vector2(-13,-72.8),Vector2(-12.35,-74)],
	"ice":[Vector2(-12.35,-74),Vector2(-13.5,-74.9),Vector2(-14.36,-76),Vector2(-13.5,-77.4),Vector2(-12.45,-79.6)],
	"wash":[Vector2(-12.45,-79.6),Vector2(-13.4,-79),Vector2(-14.45,-79.3),Vector2(-14.3,-80.6),Vector2(-12.75,-81)]
}
var anchors:Dictionary={}
var fruit:Dictionary={}
var states:Dictionary={}
var spurs:Dictionary={}
var baskets:Dictionary={}
var cart_at_market:=false
var cart_parts:Array[Node3D]=[]
var cart_home:Vector3
var w
var k
var skin:=ShaderMaterial.new()

func ground(p:Vector2,h:=0.)->Vector3:
	return w._ground_point(p.x,p.y,h)

func mark(id:String,p:Vector3,parent:Node3D=self)->Marker3D:
	var marker:=Marker3D.new()
	marker.name=id.replace("/","_")
	parent.add_child(marker)
	marker.position=p
	anchors[id]=marker
	return marker

func build(world,kit):
	name="OrchardMarket"
	w=world
	k=kit
	kit.add_child(self)
	var source:=preload("res://world/market/Harvest.glb").instantiate()
	for part in source.get_children():
		if part is MeshInstance3D:
			k.meshes[String(part.name)]=part.mesh
		elif part.name.begins_with("Spur"):
			spurs[String(part.name)]=part.position
	assert(spurs.size()==36)
	source.free()
	skin.shader=preload("res://world/market/fruit.gdshader")
	skin.set_shader_parameter("pores",kit.DATA.lime)
	k.tree_materials.apple_skin=skin
	var steel:=StandardMaterial3D.new()
	steel.metallic=.76
	steel.roughness=.46
	steel.albedo_color=Color("#b8c5bf")
	steel.roughness_texture=k.DATA.lime
	steel.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
	k.tree_materials.market_steel=steel
	# Retain the meadow behind the apron and keep grass out of the joints.
	for group in k.groups_pending.values():
		if group[1] not in ["tuft","bloom","round","shrub","bough","Fescue","Privet","Salvia","Hydrangea","Sedge"]:continue
		var items:Array=group[3]
		for i in range(items.size()-1,-1,-1):
			var q:Vector3=items[i][0].origin
			if Rect2(-16.74,-81.64,5.41,13.72).has_point(Vector2(q.x,q.z)) or (absf(q.x+4.6)<1.2 and absf(q.z+53.55)<.98):
				items.remove_at(i)
	for id in GARDENS: garden(id)
	for p in [Vector2(-21,-69),Vector2(-24,-72),Vector2(-22,-79),Vector2(-26,-81)]:
		preload("res://world/oak/trees.gd").plant(k,p,ground(p),7.2+.95*sin(p.y))
		w.detail.solids.post(p,.21,2.5)
	forecourt()

func piece(key:String,at:Vector3,tone:String,kind:String,rot:=Basis.IDENTITY,reach:=75):
	k.piece(at,Vector3.ONE,Color(tone),kind,rot,key,reach)

func batch(parent:Node3D,key:String,material:Material,poses:Array,colors:Array)->MultiMeshInstance3D:
	var mesh:=MultiMesh.new()
	mesh.transform_format=MultiMesh.TRANSFORM_3D
	mesh.use_colors=true
	mesh.mesh=k.meshes[key]
	mesh.instance_count=poses.size()
	for i in poses.size():
		mesh.set_instance_transform(i,poses[i])
		mesh.set_instance_color(i,colors[i%colors.size()].srgb_to_linear())
	var node:=MultiMeshInstance3D.new()
	node.multimesh=mesh
	node.material_override=material
	node.visibility_range_end=28 if key=="Apple" else 12
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	return node

func apples(parent:Node3D,poses:Array)->Array:
	return [batch(parent,"Apple",skin,poses,[Color("#e13217"),Color("#c71d12"),Color("#ed501e")]),
		batch(parent,"Stem",k.material("timber"),poses,[Color("#67431b")]),
		batch(parent,"Leaf",k.material("leaf"),poses,[Color("#648528")])]

func garden(id:String):
	var p:Vector2=GARDENS[id]
	var prefix:="garden/"+id
	var tree:=mark(prefix,ground(p))
	var index:=GARDENS.keys().find(id)
	var variant:=str((index+(index>>1))%2)
	var spin:=Basis(Vector3.UP,.22*sin(index*3.8))
	var size:=Vector3(1.,1.+.087*sin(index*2.),1.)
	k.piece(tree.position,size,Color.WHITE,"rind",spin,"Trunk"+variant,116)
	k.piece(tree.position,size,Color(1.12,1.075,.83).lerp(Color(.93,1.03,.68),.5+.5*cos(index*2.)),"crown",spin,"Sprays"+variant,116)
	w.detail.solids.post(p,.168,1.62)
	var poses:=[]
	for i in 18:
		var tip:Vector3=spurs["Spur"+variant+"_"+str(i)]
		var point:Vector3=spin*(tip*size)-Vector3.UP*.068
		mark(prefix+"/pick/"+str(i),point,tree)
		poses.append(Transform3D(Basis(Vector3.UP,i*2.4),point))
	fruit[id]=apples(tree,poses)
	states[id]=[]
	states[id].resize(poses.size())
	states[id].fill("ripe")
	mark(prefix+"/approach",ground(p+Vector2(0,-1.94)))
	var basket:=mark(prefix+"/basket",ground(p+Vector2(.47,-1.82),.025))
	var willow:=MeshInstance3D.new()
	willow.mesh=k.meshes.Willow
	willow.material_override=k.material("timber",Color("#d49553"))
	willow.visibility_range_end=24
	basket.add_child(willow)
	for side in [-1,1]: mark(prefix+("/left" if side==1 else "/right"),Vector3(side*.225,.29,0),basket)
	mark(prefix+"/ground",basket.position)
	var load_poses:=[]
	for layer in 3:
		for i in 6:
			var a:=TAU*i/6+layer*.48
			load_poses.append(Transform3D(Basis(Vector3.UP,a),Vector3(.131*cos(a),.061+.081*layer,.094*sin(a))))
	baskets[id]=apples(basket,load_poses)
	fill(id,0)

# The normal campaign sells six pieces per trip. A removable slatted
# insert keeps that one layer in view near the rim of the 18-piece basket.
func small_baskets():
	var slat:=BoxMesh.new()
	slat.size=Vector3(.359,.016,.071)
	slat.material=k.material("timber",Color("#b8824b"))
	for id in GARDENS:
		var base:Marker3D=anchors["garden/"+id+"/basket"]
		for row in [-1,0,1]:
			var board:=MeshInstance3D.new()
			board.mesh=slat
			board.position=Vector3(0,.165,.076*row)
			board.visibility_range_end=16.
			base.add_child(board)
		for node in baskets[id]:
			for i in 6:
				var pose:Transform3D=node.multimesh.get_instance_transform(i)
				pose.origin.y=.217
				node.multimesh.set_instance_transform(i,pose)

# Canopies allow walking underneath them. Restrict the camera alone,
# easing into the close view as a low branch crosses the sight line.
func camera_reach(pivot:Vector3,arm:Vector3,maximum:float)->float:
	var axis:=arm.normalized()
	for tree:Vector2 in GARDENS.values():
		if tree.distance_squared_to(Vector2(pivot.x,pivot.z))>36.:continue
		var centre:=ground(tree,2.05)-pivot
		var depth:=centre.dot(axis)
		if depth<=0. or depth>maximum+2.1:continue
		var gap:=(centre-axis*depth).length()
		var limit:=maxf(1.28,depth-sqrt(maxf(0.,2.56-gap*gap)))
		var blend:=(1.-smoothstep(1.48,2.14,gap))*smoothstep(.0,.86,depth)
		maximum=minf(maximum,lerpf(arm.length(),limit,blend))
	return maximum

func set_fruit(id:String,index:int,state:String):
	assert(index>=0 and index<18 and state in ["ripe","picked","growing"])
	var anchor:Marker3D=anchors["garden/"+id+"/pick/"+str(index)]
	states[id][index]=state
	var scale_factor:=1. if state=="ripe" else (.42 if state=="growing" else 0.)
	for node in fruit[id]:
		node.multimesh.set_instance_transform(index,Transform3D(Basis(Vector3.UP,index*2.4).scaled(Vector3.ONE*scale_factor),anchor.position))

func fill(id:String,count:int):
	for node in baskets[id]: node.multimesh.visible_instance_count=clampi(count,0,18)

func signboard(at:Vector3,title:String,rot:Basis):
	var label:=Label3D.new()
	label.text=title
	label.font_size=54
	label.pixel_size=.0034
	label.outline_size=4
	label.modulate=Color("#fff1cc")
	label.transform=Transform3D(rot,at)
	label.visibility_range_end=38
	add_child(label)

func forecourt():
	# Narrow pedestrian strip alongside the existing parking bays.
	var strip:=SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 27:
		for j in 10:
			for v in [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.ZERO,Vector2.ONE,Vector2.DOWN]:
				strip.add_vertex(ground(Vector2(-16.56+(j+v.x)*.55,-81.5+(i+v.y)*.5),.108))
	strip.generate_normals()
	var path:=MeshInstance3D.new()
	path.mesh=strip.commit()
	path.material_override=k.material("gravel_pavers")
	path.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(path)
	var stand:=ground(STAND,.11)
	for side in [-1,1]:
		var leg:=stand+SIDE*Vector3(1.24*side,0,.46)
		k.bar(leg,leg+Vector3.UP*2.24,.102,Color("#865034"))
	for i in 19:
		var a:=ground(Vector2(-16.36,-80.8+i*.68),2.48+.19*cos(i*.7))
		var b:=ground(Vector2(-16.36,-80.8+(i+1)*.68),2.48+.19*cos((i+1)*.7))
		k.bar(a,b,.013,Color("#35312c"))
		k.piece(a-Vector3.UP*.054,Vector3(.074,.104,.074),Color("#ffcf7a"),"bulb",SIDE,"round")
		if i in [0,9,18]:
			k.bar(a-Vector3.UP*2.65,a,.062,Color("#654829"))
			w.detail.solids.post(Vector2(a.x,a.z),.035,2.6)
	piece("Joinery",stand,"#cf904e","fir",SIDE)
	piece("Canvas",stand,"#fff3cd","lime",SIDE)
	piece("Stripe",stand,"#ae3024","lime",SIDE)
	w.detail.solids.box(STAND,Vector3(1.12,.9,2.78))
	signboard(stand+SIDE*Vector3(0,1.94,.577),"GARTENÄPFEL",SIDE)
	mark("market/apple/table",stand+SIDE*Vector3(.86,.901,.27))
	for i in 4:
		var base:=stand+SIDE*Vector3(-.92+.7*(i%2),.901,-.24+.5*floori(i/2.))
		piece("Crate",base,"#bb8957","timber",SIDE,43)
		for j in 15:
			var spot:=base+SIDE*Vector3((j%5-2)*.106,.22+.018*sin(j*4.),(floori(j/5.)-1)*.11)
			piece("Apple",spot,["#bc2114","#e74119","#c0bf43","#eab02a"][i],"apple_skin",SIDE,34)
			piece("Stem",spot,"#46301a","timber",SIDE,19)
	for i in 3:
		piece("Crate",ground(STAND+Vector2(0,1.84),.11+i*.232),"#b18c5b","timber",Basis(Vector3.UP,.12*i),52)
	w.detail.solids.box(STAND+Vector2(0,1.84),Vector3(.64,.79,.46))
	for side in [-1,1]:
		k.light(stand+SIDE*Vector3(side*1.07,1.98,.44),1.75)
		k.piece(stand+SIDE*Vector3(side*1.07,2.03,.44),Vector3.ONE*.108,Color("#ffe09d"),"bulb",SIDE,"round")
	var pump:=ground(REEL,.178)
	piece("Alloy",pump,"#ced0c7","market_steel")
	piece("Hose",pump,"#176352","lime")
	piece("Pail",pump,"#ef9d28","lime")
	piece("EstateBucketBand",pump,"#c2ccce","market_steel",Basis.IDENTITY,24)
	piece("EstateBucketFeet",pump,"#28312e","lime",Basis.IDENTITY,24)
	piece("EstateRinse",pump,"#527288","reflective",Basis.IDENTITY,24)
	var contact:=preload("res://scripts/ground_shade.gd").new()
	add_child(contact)
	contact.prepare(2)
	contact.place(pump+Vector3(0,.019,.12),Basis.from_scale(Vector3(1.18,1.,.85)),.73)
	contact.place(pump+Vector3(-.54,.021,.17),Basis.from_scale(Vector3(.61,1.,.54)),.92)
	w.detail.solids.box(REEL,Vector3(1.35,1.08,.57))
	mark("market/wash/wand",pump+Vector3(.46,.82,.22))
	mark("market/wash/car",ground(Vector2(-3.87,-82.425),.18))
	mark("market/wash/tool",ground(REEL+Vector2(-1.,.43)))
	var board:=ground(Vector2(-15.6,-79.3),.11)
	for s in [-1,1]:
		k.bar(board+Vector3(0,0,s*.55),board+Vector3(0,1.4,s*.55),.076,Color("#805735"))
	k.piece(board+Vector3.UP*1.24,Vector3(.068,.48,1.56),Color("#194c49"),"timber")
	signboard(board+Vector3(.044,1.24,0),"AUTOWÄSCHE",SIDE)
	w.detail.solids.box(Vector2(-15.6,-79.3),Vector3(.09,1.56,1.26))
	for station in ROUTES:
		for j in 5:
			mark("market/"+station+"/"+["arrival","wait","order","exit","departure"][j],ground(ROUTES[station][j]))
	mark("market/ice/dock",ground(CART,.118))

func bind_cart(chassis:StaticBody3D,sign:Label3D,light:OmniLight3D):
	cart_home=chassis.position-Vector3.UP*.55
	cart_parts.assign([chassis,sign,light])
	for item in k.batches:
		if String(item[2]).begins_with("Cart"): cart_parts.append(item[0])
	mark("market/ice/home",cart_home)

func dock_cart(at_market:bool):
	if at_market==cart_at_market:return
	var offset:=Transform3D(SIDE,anchors["market/ice/dock"].position)*Transform3D(Basis.IDENTITY,-cart_home)
	for part in cart_parts: part.transform=(offset if at_market else offset.affine_inverse())*part.transform
	cart_at_market=at_market
