extends RefCounted
## Reusable, closed crown core with a broken silhouette of peripheral leaves.
## Colour gradients baked into the vertices retain some depth on mobile.
static func cluster(seed_value:int, sprays:int) -> ArrayMesh:
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 4:
		for col in 7:
			for corner in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
				var longitude:float=fmod(col+corner.x,7.)*TAU/7.
				var lat:float=(row+corner.y)*PI/4.
				var axis:=Vector3(cos(longitude)*sin(lat),cos(lat),sin(longitude)*sin(lat))
				var radius:=.421+.053*sin(axis.x*9.+axis.y*5.)+.047*cos(axis.z*11.+axis.x*5.)
				st.set_color(Color.WHITE*(.63+.26*axis.y+.11*sin(axis.z*10.)))
				st.set_normal((axis+Vector3.UP*.46).normalized())
				st.add_vertex(axis*radius)
	for i in sprays:
		var az:=i*2.39996
		var up:=rng.randf_range(-.74,1.)
		var radial:=Vector3(cos(az),0,sin(az))
		var normal:=radial*sqrt(1.-up*up)+Vector3.UP*up
		var center:=normal*rng.randf_range(.34,.51)
		var side:=radial.cross(Vector3.UP)*rng.randf_range(.048,.081)
		var tip:=(normal+Vector3.UP*.38)*rng.randf_range(.081,.126)
		var tint:=rng.randf_range(.86,1.22)+up*.18
		for point in [-tip,side,tip,-tip,tip,-side]:
			st.set_normal((normal+Vector3.UP*.8).normalized())
			st.set_color(Color.WHITE*(tint+point.y))
			st.add_vertex(center+point)
	return st.commit()
