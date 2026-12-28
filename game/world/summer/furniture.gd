extends RefCounted
# All offsets are relative to existing anchors. No replacement physics bodies.
const CHAIR:=Vector2(-29.25,-8.75)
const HEARTH:=Vector2(-29.65,-10.75)
const PALETTE:={
	"SeatIron":"#303438","SeatCane":"#80482c","SeatWeave":"#b98b57",
	"SeatLinen":"#f1dfbd","SeatOchre":"#c76635",
	"FireIron":"#512d24","FireRim":"#301d18","FireLog":"#523324","FireCoal":"#ffffff",
	"CartTyre":"#262425","CartSteel":"#b9b4a7","CartBrass":"#bd8748",
	"CartCoral":"#b03d39","CartCream":"#fff0ce","CartGlass":"#a1cbda",
	"JumpPad":"#1979a2","JumpMat":"#343740","JumpPole":"#444752","JumpMark":"#e6dbc4"
}

static func place(world,kit,cart:Vector3,net:Vector2,radius:float):
	var chair:Vector3=world._ground_point(CHAIR.x,CHAIR.y)
	var fire:Vector3=world._ground_point(HEARTH.x,HEARTH.y)
	var base:Vector3=world._ground_point(net.x,net.y)
	# The ring rests on adjustable feet, with the basket remaining vertical.
	var feet_ring:Array[Vector3]=[]
	for i in 12:
		var point:=chair+Vector3.RIGHT.rotated(Vector3.UP,i*TAU/12)*.641
		var ground:Vector3=world._ground_point(point.x,point.z)
		chair.y=maxf(chair.y,ground.y)
		if i%3==0: feet_ring.append(ground)
	for point in feet_ring:
		kit.bar(point-Vector3.UP*.025,Vector3(point.x,chair.y+.04,point.z),.079,Color("#3d3d39"),"lime",35)
	var source:=preload("res://world/summer/Fete.glb").instantiate()
	for piece in source.get_children():
		var key:=String(piece.name)
		var site:=cart
		var basis:=Basis.IDENTITY
		if key.begins_with("Seat"):
			site=chair
			basis=Basis(Vector3.UP,1.3)
		elif key.begins_with("Fire"):
			site=fire
		elif key.begins_with("Jump"):
			site=base
		kit.meshes[key]=piece.mesh
		var kind:="timber" if key in ["FireLog","SeatCane","SeatWeave"] else "lime"
		if key=="FireCoal":
			var embers:=ShaderMaterial.new()
			embers.shader=preload("res://world/summer/charcoal.gdshader")
			kit.tree_materials[key]=embers
			kind=key
		elif key in ["CartGlass","CartSteel","CartBrass","FireIron","FireRim","SeatIron"]:
			var metal:=StandardMaterial3D.new()
			metal.albedo_color=Color(PALETTE[key])
			metal.metallic=.68
			metal.roughness=.31
			metal.cull_mode=BaseMaterial3D.CULL_DISABLED
			if key=="CartGlass":
				metal.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
				metal.albedo_color=Color(.63,.85,.98,.23)
				metal.roughness=.09
				metal.metallic=.17
			kit.tree_materials[key]=metal
			kind=key
		var reach:=32 if key in ["SeatWeave","CartGlass","FireCoal","JumpMark"] else 83
		kit.piece(site,Vector3.ONE,Color(PALETTE[key]),kind,basis,key,reach)
	source.free()
	kit.light(fire+Vector3.UP*.73,2.7,Color("#ff7831"))
	var mesh:=CylinderMesh.new()
	mesh.top_radius=1.51
	mesh.bottom_radius=radius
	mesh.height=1.71
	mesh.radial_segments=48
	mesh.cap_bottom=false
	mesh.cap_top=false
	var fabric:=ShaderMaterial.new()
	fabric.shader=preload("res://world/summer/safety_net.gdshader")
	kit.meshes["JumpNet"]=mesh
	kit.tree_materials["webbing"]=fabric
	kit.piece(base+Vector3.UP*1.745,Vector3.ONE,Color.WHITE,"webbing",Basis.IDENTITY,"JumpNet",56)
	# Paired steel U feet reach the uneven terrace below the horizontal mat.
	for i in range(0,8,2):
		var feet:Array[Vector3]=[]
		for j in [i,i+1]:
			var leg:=base+Vector3.RIGHT.rotated(Vector3.UP,TAU*j/8)*1.55
			var foot:Vector3=world._ground_point(leg.x,leg.z,.024)
			feet.append(foot)
			kit.bar(foot,leg+Vector3.UP*.78,.057,Color("#8e9394"))
		kit.bar(feet[0],feet[1],.052,Color("#8e9394"))
