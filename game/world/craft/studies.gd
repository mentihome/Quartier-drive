extends RefCounted

static func install(world,k,cart:Vector3,chair:Vector3):
	var material:=ShaderMaterial.new()
	material.shader=preload("res://world/craft/finish.gdshader")
	material.set_shader_parameter("grain",preload("res://world/homes/fir_colour.png"))
	material.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
	k.tree_materials["Craft"]=material
	for source in [preload("res://world/craft/Porch.glb"),preload("res://world/craft/CartTrim.glb"),
			preload("res://world/craft/CartRose.glb"),preload("res://world/craft/Linen.glb"),preload("res://world/craft/Sage.glb")]:
		var instance:Node=source.instantiate()
		var part:MeshInstance3D=instance.get_child(0)
		k.meshes[String(part.name)]=part.mesh
		instance.free()
	# Cart-prefixed batches are moved by Market.bind_cart with the original chassis.
	for part in ["CartTrim","CartRose"]:
		k.piece(cart,Vector3.ONE,Color.WHITE,"Craft",Basis.IDENTITY,part,32)
	k.piece(chair,Vector3.ONE,Color.WHITE,"Craft",Basis(Vector3.UP,1.3),"Linen",38)
	# Retain the bed and leave the access to the swing and the fire clear.
	for i in 24:
		var a:=i*2.39996
		var q:=Vector2(-29.55,-11.52) if i<8 else Vector2(-26.29,-9.43)
		if i>=16:q=Vector2(-29.22,-7.71)
		q+=Vector2(cos(a)*.61,sin(a)*.16)
		var p:Vector3=world._ground_point(q.x,q.y,.14)
		k.piece(p,Vector3.ONE*(1.32+.21*sin(a*2.)),Color.WHITE,"Craft",Basis(Vector3.UP,a),"Sage",19)
