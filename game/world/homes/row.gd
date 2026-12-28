extends RefCounted

# The coordinates are the front corners of existing six-point map shells.
const SITES := [Vector2(-1.33,-50.16),Vector2(-5.2,-26.61),Vector2(-8.99,-3.07),Vector2(-8.52,20.98)]
const ROOFS := ["#886e60","#806962","#996750","#75665c"]
const PALETTES := [
	{"Cedar":"#996849","Render":"#e7dbd0","Door":"#364143","Slats":"#596261"},
	{"Cedar":"#ad7852","Render":"#fff3cf","Door":"#385947","Slats":"#4e745c"},
	{},
	{"Cedar":"#85644e","Render":"#af9dc9","Door":"#692e2b","Slats":"#903a32"}
]
const PARTS := {
	"Reveal":["timber","#604738",74],
	"PorchMetal":["lime","#666564",65],
	"Flash":["lime","#b0aaa0",115],
	"Skylight":["reflective","#374d60",115],
	"Chimney":["lime","#dfd0b5",250],
	"Cap":["lime","#414648",110],
	"Gallery":["timber","#86513a",145],
	"Awning":["lime","#59715b",95],
	"Stripe":["lime","#ffefca",95],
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
	"Dormer":["lime","#424645",250],
	"DormerGlass":["glass_house","#415969",215],
	"Glass":["glass_house","#415969",215],
	"Clay":["clay","#974831",450],
	"Tiles":["clay","#94513a",55]
}
var sites:Dictionary={}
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
	for key in PARTS:
		kit.meshes["Emme"+key]=model.get_node(key).mesh
	model.free()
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
		joins[outline[0]]={"end":outline[5],"angle":along.angle(),"index":index}
		clear_deck(kit,a,along.angle())
		for part in PARTS:
			if index!=0 and part.begins_with("Dormer"): continue
			if part=="Canopy" and index==1: continue
			if part=="Gallery" and index!=1: continue
			if part in ["Awning","Stripe"]: continue
			if part in ["Reveal","PorchMetal"] and index!=3: continue
			if part in ["Chimney","Cap"] and index not in [1,3]: continue
			var spec:Array=PARTS[part]
			var color:=Color(PALETTES[index].get(part,spec[1]))
			if part in ["Clay","Tiles"]: color=Color(ROOFS[index])
			var finish:String=spec[0]
			if index==3 and part=="Glass": finish="glass_porch"
			if index==3 and part=="Cedar":
				finish="fir"
				var fir:=ShaderMaterial.new()
				fir.shader=preload("res://world/homes/boards.gdshader")
				fir.set_shader_parameter("wood",preload("res://world/homes/fir_colour.png"))
				fir.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
				kit.tree_materials[finish]=fir
			if index==3 and part=="Canopy":
				finish="porch_glass"
				var glass:=StandardMaterial3D.new()
				glass.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				glass.albedo_color=Color(.49,.63,.69,.42)
				glass.roughness=.19
				glass.cull_mode=BaseMaterial3D.CULL_DISABLED
				kit.tree_materials[finish]=glass
			kit.piece(anchor,size,color,finish,basis,"Emme"+part,spec[2])
		# Follow the existing interaction marker to the threshold without
		# adding a rigid stair or changing the collision height.
		var start:Vector3=world._ground_point([-5,-6,-8,-8][index],[-54,-32,-10,12][index])
		var end:=anchor+basis*Vector3(2.1,0,-.23)
		var path_dir:=(end-start).slide(Vector3.UP)
		var n:=ceili(path_dir.length()/.56)
		for j in n:
			var point:=start.lerp(end,(j+.5)/n)
			kit.piece(world._ground_point(point.x,point.z,.064),Vector3(1.25,.118,path_dir.length()/n-.022),Color("#aea394"),"gravel",Basis.looking_at(path_dir), "box",85)
		for j in 7:
			var point:=anchor+basis*Vector3(4.13+j*.965,2.47,-2.25)
			kit.piece(point,Vector3(.095,.15,.095),Color("#ffe2ab"),"bulb",basis,"round",55)
		kit.light(anchor+basis*Vector3(6.7,2.27,-1.5),4.2)

# Only suppress the render mesh and window sheet. The trimesh children on
# the original shell continue to own collisions and the camera sweep.
func replaces(node:MeshInstance3D,glass:bool)->bool:
	var box:=node.get_aabb()
	var footprint:=Rect2(Vector2(box.position.x,box.position.z),Vector2(box.size.x,box.size.z))
	for bounds:Rect2 in sites.values():
		if glass:
			if bounds.grow(.1).encloses(footprint) and footprint.size.x>10. and footprint.size.y>8.: return true
		elif footprint.is_equal_approx(bounds) and node.get_child_count()>0: return true
	return false
