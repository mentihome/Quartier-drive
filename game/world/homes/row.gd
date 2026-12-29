extends RefCounted

# The coordinates are the front corners of existing six-point map shells.
const SITES := [Vector2(-1.33,-50.16),Vector2(-5.2,-26.61),Vector2(-8.99,-3.07),Vector2(-8.52,20.98)]
const ROOFS := ["#645e57","#565359","#675f5e","#585457"]
const PALETTES := [
	{"Cedar":"#996849","Render":"#e7dbd0","Door":"#364143","Slats":"#596261"},
	{"Cedar":"#ad7852","Render":"#ada1dd","Door":"#385947","Slats":"#4e745c"},
	{"Render":"#f5e4c3","Door":"#523d36","Slats":"#465958"},
	{"Cedar":"#85644e","Render":"#ffe29d","Door":"#692e2b","Slats":"#903a32"}
]
const PARTS := {
	"Steel":["powder","#485463",112],
	"Bars":["powder","#4a5460",54],
	"Floor":["timber","#b6815f",85],
	"Panel":["facade_panel","#ffffff",450],
	"Belt":["lime","#655d56",450],
	"Trim":["lime","#343438",450],
	"Reveal":["timber","#604738",74],
	"PorchMetal":["lime","#666564",65],
	"Flash":["lime","#b0aaa0",115],
	"Skylight":["reflective","#374d60",115],
	"Chimney":["lime","#dfd0b5",250],
	"Cap":["lime","#414648",110],
	"Masonry":["lime","#f4f2eb",450],
	"Canopy":["lime","#596266",105],
	"Stone":["gravel","#afa696",260],
	"Render":["lime","#f6ead9",450],
	"Frame":["lime","#fff2d8",160],
	"Zinc":["lime","#4b5357",154],
	"Cedar":["timber","#8c6447",450],
	"Deck":["timber","#ba8556",95],
	"Recess":["lime","#2d2a27",450],
	"Door":["timber","#345154",152],
	"Slats":["timber","#658485",38],
	"Glass":["glass_house","#415969",215],
	"Clay":["clay","#974831",450],
	"Tiles":["clay","#94513a",55]
}
var sites:Dictionary={}
var rear_sites:Dictionary={}
var joins:Dictionary={}

func clear_deck(kit,a:Vector2,angle:float):
	# Exclude the deck plus the overhang of the individual tuft blades.
	for group in kit.groups_pending.values():
		if group[1]!="tuft" and not (group[0]=="leaf" and group[1]=="round"): continue
		var items:Array=group[3]
		for i in range(items.size()-1,-1,-1):
			var point:Vector3=items[i][0].origin
			var local:=(Vector2(point.x,point.z)-a).rotated(-angle)
			if local.x>3.48 and local.x<10.58 and local.y> -2.94 and local.y<.2 and point.y<2.:
				items.remove_at(i)

func setup(world,kit):
	var model:=preload("res://world/homes/Emme.glb").instantiate()
	for piece in model.get_children():
		kit.meshes["Emme"+piece.name]=piece.mesh
	model.free()
	var panel:=ShaderMaterial.new()
	panel.shader=preload("res://world/homes/panel.gdshader")
	panel.set_shader_parameter("grain",kit.DATA.lime)
	kit.tree_materials["facade_panel"]=panel
	var stone:=ShaderMaterial.new()
	stone.shader=preload("res://world/homes/masonry.gdshader")
	stone.set_shader_parameter("quartz",preload("res://world/stone/rock023_alb_ht.png"))
	stone.set_shader_parameter("relief",preload("res://world/stone/rock023_nrm_rgh.png"))
	kit.tree_materials["masonry"]=stone
	var fir:=ShaderMaterial.new()
	fir.shader=preload("res://world/homes/boards.gdshader")
	fir.set_shader_parameter("wood",preload("res://world/homes/fir_colour.png"))
	fir.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
	kit.tree_materials["fir"]=fir
	var steel:=StandardMaterial3D.new()
	steel.vertex_color_use_as_albedo=true
	steel.roughness_texture=kit.DATA.lime
	steel.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
	steel.uv1_triplanar=true
	steel.uv1_scale=Vector3.ONE*1.75
	steel.metallic=.44
	steel.roughness=.73
	steel.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.tree_materials["powder"]=steel
	var glass:=StandardMaterial3D.new()
	glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.albedo_color=Color(.49,.63,.69,.42)
	glass.roughness=.19
	glass.cull_mode=BaseMaterial3D.CULL_DISABLED
	kit.tree_materials["porch_glass"]=glass
	for b in world.map_data.buildings:
		if b.points.size()!=6: continue
		var outline:=PackedVector2Array()
		for pair in b.points: outline.append(Vector2(pair[0],pair[1]))
		var index:=SITES.find(outline[1])
		if index<0: continue
		var along:=outline[0]-outline[1]
		var basis:=Basis(Vector3.UP,-along.angle())
		var size:=Vector3(along.length()/12.46,1.,outline[0].distance_to(outline[5])/10.22)
		var a:=outline[1]
		var floor_y:float=world._height(a.x+2.,a.y-.62)
		var anchor:=Vector3(a.x,floor_y,a.y)
		var bounds:=Rect2(a,Vector2.ZERO)
		for v in outline: bounds=bounds.expand(v)
		sites[index]=bounds
		# The companion shell traverses the party wall in reverse order.
		joins[outline[0]]={"end":outline[5],"basis":basis,"size":size,"index":index,"floor_y":floor_y}
		clear_deck(kit,a,along.angle())
		place(kit,index,anchor,basis,size,false)
		if index==1:
			kit.piece(anchor+basis*Vector3(6.92,.01,-3.39),Vector3.ONE,Color("#55465a"),"powder",basis,"EmmeLaneArch",53)
		if index in [1,3]:
			fit_porch(world,kit,anchor,basis,size)
		if index in [1,3] and kit.meshes.has("Porch"):
			kit.piece(anchor,size,Color.WHITE,"Craft",basis,"Porch",48)
		# Follow the existing interaction marker to the threshold without
		# adding a rigid stair or changing the collision height.
		var start:Vector3=world._ground_point([-5,-6,-8,-8][index],[-54,-32,-10,12][index])
		var end:=anchor+basis*Vector3(9.65 if index==2 else 2.1,0,-.23)
		var path_dir:=(end-start).slide(Vector3.UP)
		var n:=ceili(path_dir.length()/.56)
		for j in n:
			var point:=start.lerp(end,(j+.5)/n)
			kit.piece(world._ground_point(point.x,point.z,.064),Vector3(1.25,.118,path_dir.length()/n-.022),Color("#aea394"),"gravel",Basis.looking_at(path_dir), "box",85)
		if index==2:
			world.detail.workshop_threshold=world._ground_point(end.x,end.z)
			front_bed(world,kit,anchor,basis)
			var light:OmniLight3D=kit.light(anchor+basis*Vector3(9.65,2.52,-.42),2.55)
			light.set_meta("diffuser",.38)
			continue
		# The two visible supports of the glass awning flank the access path.
		for x in [4.08,9.98]:
			var post:=anchor+basis*(size*Vector3(x,0,-2.22))
			world.detail.solids.post(Vector2(post.x,post.z),.096,2.72)
		for j in 7:
			var point:=anchor+basis*Vector3(4.13+j*.965,2.47,-2.25)
			kit.piece(point,Vector3(.095,.15,.095),Color("#ffe2ab"),"bulb",basis,"round",55)
		kit.light(anchor+basis*Vector3(6.7,2.27,-1.5),4.2)

	# The map does not guarantee that the two halves occur in street order.
	for b in world.map_data.buildings:
		if b.points.size()!=9: continue
		var a:=Vector2(b.points[-1][0],b.points[-1][1])
		if not joins.has(a): continue
		var info:Dictionary=joins[a]
		if info.end!=Vector2(b.points[0][0],b.points[0][1]): continue
		var bounds:=Rect2(a,Vector2.ZERO)
		for v in b.points: bounds=bounds.expand(Vector2(v[0],v[1]))
		rear_sites[info.index]=bounds
		place(kit,info.index,Vector3(a.x,info.floor_y,a.y),info.basis,info.size,true)
	var drain:Vector3=world._ground_point(-6.18,-75.14,.171)
	var slope:=Basis.IDENTITY
	slope.x.y=world._height(drain.x+.5,drain.z)-world._height(drain.x-.5,drain.z)
	slope.z.y=world._height(drain.x,drain.z+.5)-world._height(drain.x,drain.z-.5)
	for part in ["Grate","Rim"]:
		var tint:=Color("#3c3938") if part=="Grate" else Color("#897970")
		kit.piece(drain,Vector3.ONE,tint,"powder",slope,"EmmeLane"+part,43)
	if rear_sites.size()==4:
		preload("res://world/homes/hillside.gd").new().build(world,kit)

# Each terrace crosses a rising terrain triangle. Keep boards just above
# the original collision plane. Only the deck gets a vertical shear.
static func fit_porch(world,kit,anchor:Vector3,basis:Basis,size:Vector3):
	var bounds:AABB=kit.meshes.EmmeDeck.get_aabb()
	var ends:=[bounds.position.x,bounds.end.x]
	var offsets:=PackedFloat32Array()
	for x in ends:
		var rise:float=-INF
		for z in [bounds.position.z,bounds.end.z]:
			var point:Vector3=anchor+basis*(size*Vector3(x,0.,z))
			rise=maxf(rise,world._height(point.x,point.z)-anchor.y)
		offsets.append(rise+.032-bounds.end.y)
	var slope:float=(offsets[1]-offsets[0])/bounds.size.x
	var frame:=basis
	frame.x.y=slope/size.x
	var at:Vector3=anchor+Vector3.UP*(offsets[0]-slope*ends[0])
	kit.piece(at,size,Color("#ba8556"),"fir",frame,"EmmeDeck",95)

# From the garage entrance, only the third street half and fourth uphill half rise.
static func section_prefix(index:int,rear:bool)->String:
	if rear: return "Upper" if index==3 else "Rear"
	return "Tall" if index==2 else ""

func place(kit,index:int,anchor:Vector3,basis:Basis,size:Vector3,rear:bool):
	var prefix:=section_prefix(index,rear)
	var raised:bool=prefix in ["Tall","Upper"]
	for part in PARTS:
		var roof:bool=part in ["Clay","Tiles"]
		if part=="Deck" and index in [1,3] and not rear:continue
		if roof and prefix=="Tall": continue
		var shape:String="Emme"+("" if roof else prefix)+part
		if not kit.meshes.has(shape): continue
		if part in ["Reveal","PorchMetal"] and index not in [2,3]: continue
		if part in ["Chimney","Cap"] and index not in [1,3]: continue
		var spec:Array=PARTS[part]
		var color:=Color(PALETTES[index].get(part,spec[1]))
		var finish:String=spec[0]
		var at:=anchor
		var scale:=size
		if roof:
			color=Color(ROOFS[index])
			if raised: at.y+=2.38
			if rear:
				at+=basis*(size*Vector3(.79,0,1.66))
				scale.x*=.85
		if prefix=="Upper":
			if part in ["Slats","Frame","Zinc","Flash","Door"]: color=Color("#535863")
			if roof: color=Color("#505459")
		if part=="Cedar" and (raised or index==3): finish="fir"
		if prefix=="Tall" and part=="Glass": finish="glass_porch"
		if not rear and index==1:
			if part=="Glass": finish="glass_porch"
			if part=="Canopy": finish="porch_glass"
		kit.piece(at,scale,color,finish,basis,shape,spec[2])

# Only suppress the render mesh and window sheet. The trimesh children on
# the original shell continue to own collisions and the camera sweep.
func replaces(node:MeshInstance3D,glass:bool)->bool:
	var box:=node.get_aabb()
	var footprint:=Rect2(Vector2(box.position.x,box.position.z),Vector2(box.size.x,box.size.z))
	for bounds:Rect2 in sites.values()+rear_sites.values():
		if glass:
			if bounds.grow(.1).encloses(footprint) and footprint.size.x>10. and footprint.size.y>8.: return true
		elif footprint.is_equal_approx(bounds) and node.get_child_count()>0: return true
	return false

func front_bed(world,kit,anchor:Vector3,basis:Basis):
	# The planter stops short of the diagonal approach to the door.
	var rng:=RandomNumberGenerator.new()
	rng.seed=631
	var solids=world.detail.solids
	# Close the whole bed, including the narrow gap against the house.
	var centre:=anchor+basis*Vector3(3.38,0,-.66)
	solids.box(Vector2(centre.x,centre.z),Vector3(7.78,.76,1.32),basis.get_euler().y)
	var hedge_a:=anchor+basis*Vector3(-.86,0,-.75)
	var hedge_b:=anchor+basis*Vector3(-.86,0,3.13)
	solids.rail(Vector2(hedge_a.x,hedge_a.z),Vector2(hedge_b.x,hedge_b.z),.72,1.62)
	var curb:=Color("#b7ae99")
	kit.piece(anchor+basis*Vector3(3.38,-.16,-1.25),Vector3(7.78,.92,.14),curb,"gravel",basis)
	for x in [-.44,7.20]:
		kit.piece(anchor+basis*Vector3(x,-.16,-.61),Vector3(.14,.92,1.21),curb,"gravel",basis)
	kit.piece(anchor+basis*Vector3(3.38,.086,-.6),Vector3(7.58,.24,1.18),Color("#574638"),"gravel",basis)
	var at:=anchor+basis*Vector3(7.42,.16,-.86)
	solids.post(Vector2(at.x,at.z),.16,2.45)
	preload("res://world/oak/trees.gd").plant(kit,Vector2(at.x,at.z),at,5.7)
	for i in 94:
		var x:=rng.randf_range(-.28,7.07)
		at=anchor+basis*Vector3(x,.196,rng.randf_range(-1.09,-.19))
		var hue:=Color("#667334").lerp(Color("#a5ad57"),rng.randf())
		var h:=rng.randf_range(1.15,2.47)
		kit.piece(at,Vector3(1.42,h,1.42),hue,"grass",Basis(Vector3.UP,i),"Sedge" if i%4 else "Fescue",29)
	for i in 17:
		var distance:=i*.39
		var offset:=Vector3(maxf(1.5-distance,-.86),0,maxf(distance-2.36,0.)-.75)
		at=anchor+basis*offset
		at.y=anchor.y+.16 if offset.x>-.4 else world._height(at.x,at.z)
		var height:=1.85+.37*sin(i*.79)+rng.randf_range(-.26,.32)
		var tint:=Color("#43532b").lerp(Color("#778448"),rng.randf())
		kit.piece(at+Vector3.UP*height*.49,Vector3(.85,height,.89),tint,"leaf",Basis(Vector3.UP,i),"shrub",64)
		for j in 9:
			var stem:=at+Vector3.RIGHT.rotated(Vector3.UP,2.4*j)*rng.randf_range(.24,.46)
			var tip:=stem+Vector3.UP*height*rng.randf_range(.55,1.04)
			kit.bar(stem,tip,.016,Color("#81623b"),"timber",23)
			kit.piece(tip-Vector3.UP*.28,Vector3(1.14,1.7,1.14),tint.lightened(rng.randf()*.14),"leaf",Basis(Vector3.UP,j+i),"Privet",32)
