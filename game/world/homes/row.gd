extends RefCounted

# The coordinates are the front corners of existing six-point map shells.
const SITES := [Vector2(-1.33,-50.16),Vector2(-5.2,-26.61),Vector2(-8.99,-3.07),Vector2(-8.52,20.98)]
const PILOTS := [0,2]
const PARTS := {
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
		if index not in PILOTS: continue
		var along:=outline[0]-outline[1]
		var basis:=Basis(Vector3.UP,-along.angle())
		var size:=Vector3(along.length()/12.46,1.,outline[0].distance_to(outline[5])/10.22)
		var a:=outline[1]
		var floor_y:float=world._height(a.x+2.,a.y-.62)
		var anchor:=Vector3(a.x,floor_y,a.y)
		var bounds:=Rect2(a,Vector2.ZERO)
		for v in outline: bounds=bounds.expand(v)
		sites[index]=bounds
		clear_deck(kit,a,along.angle())
		for part in PARTS:
			if index!=0 and part.begins_with("Dormer"): continue
			var spec:Array=PARTS[part]
			var color:=Color(spec[1])
			if index==0:
				color={"Cedar":Color("#996849"),"Render":Color("#e7dbd0"),"Door":Color("#364143"),"Slats":Color("#596261"),"Tiles":Color("#784435")}.get(part,color)
			kit.piece(anchor,size,color,spec[0],basis,"Emme"+part,spec[2])
		# Follow the existing interaction marker to the threshold without
		# adding a rigid stair or changing the collision height.
		var start:Vector3=world._ground_point(-5,-54) if index==0 else world._ground_point(-8,-10)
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
