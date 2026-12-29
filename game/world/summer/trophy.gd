extends Node3D
# A spun cup with an open lip, two handles and a walnut plinth. Dimensions in metres.
const CENTRE:=Vector3(.155,.365,0)
const RING:=.0775
const WIRE:=.0115

func handle(side:int) -> Vector3:
	return to_global(Vector3(side*(CENTRE.x+RING),CENTRE.y,0))

func _init():
	var gold:=StandardMaterial3D.new()
	gold.albedo_color=Color("#efb64f")
	gold.metallic=.63
	gold.roughness=.24
	gold.cull_mode=BaseMaterial3D.CULL_DISABLED
	var base:=StandardMaterial3D.new()
	base.albedo_color=Color("#502f22")
	base.roughness=.38
	var foot:=CylinderMesh.new()
	foot.bottom_radius=.145
	foot.top_radius=.119
	foot.height=.09
	_part(foot,base,Vector3.UP*.045)
	var plate:=BoxMesh.new()
	plate.size=Vector3(.112,.044,.014)
	_part(plate,gold,Vector3(0,.045,.128))
	var profile:PackedVector2Array=PackedVector2Array([
		Vector2(.12,.09),Vector2(.12,.106),Vector2(.055,.13),Vector2(.029,.162),
		Vector2(.027,.217),Vector2(.058,.234),Vector2(.058,.249),Vector2(.087,.262),
		Vector2(.119,.296),Vector2(.139,.344),Vector2(.146,.41),Vector2(.159,.452),
		Vector2(.161,.464),Vector2(.15,.465),Vector2(.135,.408),Vector2(.128,.347),
		Vector2(.11,.302),Vector2(.08,.272),Vector2(0,.261)])
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 48:
		var a:=Vector3.RIGHT.rotated(Vector3.UP,TAU*i/48.)
		var b:=Vector3.RIGHT.rotated(Vector3.UP,TAU*(i+1)/48.)
		for j in profile.size()-1:
			var p:=profile[j]
			var q:=profile[j+1]
			var v:=a*p.x+Vector3.UP*p.y
			var u:=b*p.x+Vector3.UP*p.y
			var x:=a*q.x+Vector3.UP*q.y
			var y:=b*q.x+Vector3.UP*q.y
			for point in [v,x,u,u,x,y]: surface.add_vertex(point)
	surface.index()
	surface.generate_normals()
	_part(surface.commit(),gold,Vector3.ZERO)
	for side in [-1,1]:
		var handle:=TorusMesh.new()
		handle.inner_radius=RING-WIRE
		handle.outer_radius=RING+WIRE
		var node:=_part(handle,gold,Vector3(side*CENTRE.x,CENTRE.y,0))
		node.rotation.x=PI*.5
		node.scale.z=1.1

func _part(mesh:Mesh,material:Material,at:Vector3) -> MeshInstance3D:
	var node:=MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=material
	node.position=at
	add_child(node)
	return node
