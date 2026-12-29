extends "res://tests/world_corridor.gd"
## Check the imported meshes and articulated pivots in the production scene.
func run():
	await start()
	var car=w.life.wash.car
	assert(car.panels.size()==10 and car.wheels.size()==4)
	var triangles:=0
	for mesh:MeshInstance3D in car.find_children("*","MeshInstance3D",true,false):
		var arrays:=mesh.mesh.surface_get_arrays(0)
		assert(arrays[Mesh.ARRAY_TEX_UV]!=null)
		triangles+=mesh.mesh.surface_get_array_index_len(0)/3
	for door in ["FrontR","FrontL","RearR","RearL"]:
		var pivot:Node3D=car.kit.get_node("Door"+door)
		var skin:MeshInstance3D=pivot.get_node("Body"+door)
		var glass:MeshInstance3D=pivot.get_node("Glazing"+door)
		assert(skin in car.panels and glass in car.panels and pivot.get_child_count()==4)
		assert((pivot.transform*skin.transform).is_equal_approx(Transform3D.IDENTITY))
		var centre:=skin.get_aabb().get_center()
		var old:=skin.to_global(centre)
		pivot.rotation.y=.55*signf(pivot.position.z)
		assert(skin.to_global(centre).distance_to(old)>.12)
		pivot.rotation.y=0.
	for wheel:Node3D in car.wheels:
		var tyre:MeshInstance3D=wheel.get_node("Tyre")
		assert(absf(tyre.get_aabb().size.y*.5-car.WHEEL)<.001)
		assert(absf(wheel.position.z)>.85 and absf(wheel.position.z)<.87)
	# Compare the spatial index to a full triangle scan, including misses.
	var faces:=PackedVector3Array()
	for mesh in car.panels: faces.append_array(mesh.mesh.get_faces())
	var rays:=[]
	for i in 32:
		for j in 12:rays.append(Vector3(-2.22+i*.143,.214+j*.121,2.))
	var begin:=Time.get_ticks_usec()
	var hits:=[]
	for p in rays:
		var best:=Vector3.INF
		for i in range(0,faces.size(),3):
			var hit=Geometry3D.ray_intersects_triangle(p,Vector3.FORWARD,faces[i],faces[i+1],faces[i+2])
			if hit!=null and (not best.is_finite() or hit.z>best.z):best=hit
		hits.append(best)
	var scan:=Time.get_ticks_usec()-begin
	begin=Time.get_ticks_usec()
	var indexed:=[]
	for p in rays:indexed.append(car.surface.intersect_ray(p,Vector3.FORWARD).get("position",Vector3.INF))
	var query:=Time.get_ticks_usec()-begin
	var zones:={}
	for i in rays.size():
		var a:Vector3=hits[i]
		var b:Vector3=indexed[i]
		assert(a==b or a.distance_to(b)<.0001)
		if car.zone(b)>=0:zones[car.zone(b)]=true
	assert(zones.size()==16)
	print("ESTATE PASS triangles=",triangles," wash=",faces.size()/3," rays=",rays.size()," scan_us=",scan," indexed_us=",query)
	w.queue_free()
	for frame in 4:await process_frame
	quit()
