extends Node3D

# A bronze participation medal resting on its club ribbon.
func _init():
	var copper:=StandardMaterial3D.new()
	copper.albedo_color=Color("#bd6528")
	copper.metallic=.55
	copper.roughness=.32
	var brass:=copper.duplicate() as StandardMaterial3D
	brass.albedo_color=Color("#f9ca71")
	var fabric:=StandardMaterial3D.new()
	fabric.albedo_color=Color("#116561")
	var hem:=StandardMaterial3D.new()
	hem.albedo_color=Color("#f7edd8")
	for side in [-1,1]:
		var fold:=Node3D.new()
		add_child(fold)
		fold.rotation.y=side*.4
		var strap:=BoxMesh.new()
		strap.size=Vector3(.045,.003,.34)
		_part(fold,strap,fabric,Vector3(0,.003,-.17))
		for x in [-.016,.016]:
			var stripe:=BoxMesh.new()
			stripe.size=Vector3(.004,.001,.34)
			_part(fold,stripe,hem,Vector3(x,.005,-.17))
	var disk:=CylinderMesh.new()
	disk.top_radius=.086
	disk.bottom_radius=.084
	disk.height=.012
	_part(self,disk,copper,Vector3.UP*.012)
	var rim:=TorusMesh.new()
	rim.inner_radius=.076
	rim.outer_radius=.084
	_part(self,rim,brass,Vector3.UP*.018)
	for n in 5:
		var bar:=BoxMesh.new()
		bar.size=Vector3(.006,.004,.115)
		var edge:=_part(self,bar,brass,Vector3.UP*.02)
		edge.rotation.y=n*TAU/5.
		edge.translate_object_local(Vector3(.018,0,0))

func _part(parent:Node,mesh:Mesh,material:Material,where:Vector3)->MeshInstance3D:
	var instance:=MeshInstance3D.new()
	instance.mesh=mesh
	instance.material_override=material
	parent.add_child(instance)
	instance.position=where
	return instance
