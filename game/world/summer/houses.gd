extends RefCounted

const WOOD := Color("#79472d")
const IRON := Color("#394445")
const IVORY := Color("#f6ecd6")
var kit

func build(w, k, lane_centers:Dictionary):
	kit=k
	var roads:Dictionary={}
	# The map generator owns collisions. Dress its render surfaces before actors spawn.
	for node in w.get_children():
		if not node is MeshInstance3D: continue
		if not node.material_override is StandardMaterial3D: continue
		var color:Color=node.material_override.albedo_color
		if node.mesh is BoxMesh and node.mesh.size.y==250:
			node.hide() # keep the map boundary colliders
		elif node.mesh is ArrayMesh:
			match color.to_html(false):
				"729253": node.material_override=k.material("meadow",Color("#738e46"))
				"4c5256":
					# The widened footway already follows this centreline. Avoid overlapping asphalt.
					var center_road:Vector3=node.get_aabb().get_center()
					var lane:=lane_centers.has(Vector2i((Vector2(center_road.x,center_road.z)*100.).round()))
					if not lane:
						var cell:=Vector2i(floori(center_road.x/48.),floori(center_road.z/48.))
						if not roads.has(cell):
							var batch:=SurfaceTool.new()
							batch.begin(Mesh.PRIMITIVE_TRIANGLES)
							roads[cell]=batch
						roads[cell].append_from(node.mesh,0,node.transform)
					node.hide()
					node.queue_free()
				"595854": node.material_override=k.material("clay",Color("#a6563a"))
				"3e4d54":
					node.material_override=k.material("glass",Color("#6593ac"))
					node.visibility_range_end=155
					if node.get_aabb().get_center().length()<95: frames(node)
				_: node.material_override=k.material("lime",color)
		elif node.mesh is BoxMesh:
			node.material_override=k.material("timber",color)
	# Preserve the generator's triangles. Only its non-colliding road strips are batched.
	for surface in roads.values():
		var road:=MeshInstance3D.new()
		road.mesh=surface.commit()
		road.material_override=k.material("gravel",Color("#686562"))
		road.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		road.add_to_group("road_tiles")
		k.add_child(road)
	for b in w.map_data.buildings:
		var outline:=PackedVector2Array()
		var y:=-INF
		var center:=Vector2.ZERO
		for pair in b.points:
			var v:=Vector2(pair[0],pair[1])
			outline.append(v)
			center+=v
			y=maxf(y,w._height(v.x,v.y))
		center/=outline.size()
		if center.distance_to(Vector2(3.3,-77.1))<2.8: continue
		if outline.size()==4 and not w._gable_ridge(outline,y+b.height,b.height).is_empty(): continue
		var edge:=Vector2.ZERO
		for i in outline.size():
			var d:=outline[(i+1)%outline.size()]-outline[i]
			if d.length()>edge.length(): edge=d
		var angle:=edge.angle()
		var rect:=Rect2(outline[0].rotated(-angle),Vector2.ZERO)
		for v in outline: rect=rect.expand(v.rotated(-angle))
		if rect.size.x>35 or rect.size.y>24 or rect.size.y<3: continue
		var mid:=rect.get_center().rotated(angle)
		var p:=Vector3(mid.x,y+b.height,mid.y)
		var near_home:=mid.x>-8 and mid.x<20 and mid.y>-56 and mid.y<30
		var rot:=Basis(Vector3.UP,-angle)
		if rot.x.x<0: rot=rot.rotated(Vector3.UP,PI)
		roof(p,rot,rect.size,near_home)
		if near_home and mid.x<8:
			balcony(p,rot,rect.size)
	for i in 4:
		var a:Vector2=[Vector2(-1.33,-50.16),Vector2(-5.2,-26.61),Vector2(-8.99,-3.07),Vector2(-8.52,20.98)][i]
		var door:=a+Vector2(2,-.62)
		var p:Vector3=w._ground_point(door.x,door.y,.13)
		var rot:=Basis(Vector3.UP,.3)
		var tone:Color=[Color("#355755"),WOOD,Color("#6b343a"),Color("#506045")][i]
		k.piece(p+Vector3.UP*1.13,Vector3(1.45,2.26,.22),IVORY,"lime",rot)
		k.piece(p+Vector3.UP*1.08-rot.z*.13,Vector3(1.17,2.16,.14),tone,"timber",rot)
		k.piece(p+Vector3.UP*1.56-rot.z*.22,Vector3(.76,.62,.05),IVORY,"glass",rot)
		k.piece(p+Vector3.UP*2.4-rot.z*.45,Vector3(2.1,.13,1.3),IRON,"lime",rot)
		k.piece(p+Vector3.UP-.42*rot.x-.22*rot.z,Vector3(.055,.34,.07),IVORY)
		var mailbox:Vector3=w._ground_point(-8.3-i*.75,-54+i*22+1.25)
		k.bar(mailbox,mailbox+Vector3.UP,.08,IRON)
		k.piece(mailbox+Vector3.UP,Vector3(.24,.39,.52),tone)
		k.piece(mailbox+Vector3(-.13,1.08,0),Vector3(.04,.04,.43),IRON)

func frames(node:MeshInstance3D):
	var vs:PackedVector3Array=node.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	if vs.size()%6!=0: return
	for i in range(0,vs.size(),6):
		var a:=vs[i]
		var b:=vs[i+1]
		var c:=vs[i+2]
		var d:=vs[i+4]
		var dir:=(b-a).normalized()
		for pair in [[a,b],[a,c],[b,d],[c,d],[(a+b)/2,(c+d)/2]]:
			kit.bar(pair[0],pair[1],.067,IVORY)
		kit.bar(a-.1*dir,b+.1*dir,.15,WOOD)
		for side in [-1,1]:
			var mid:Vector3=(a+d)*.5+dir*.69*side
			kit.piece(mid,Vector3(.39,1.13,.083),Color("#49615a"),"timber",Basis.looking_at(dir.cross(Vector3.UP)))
			for h in [-.42,.42]:
				kit.bar(mid-.2*dir+Vector3.UP*h,mid+.2*dir+Vector3.UP*h,.10,IRON,"timber",35)

func roof(p:Vector3,r:Basis,size:Vector2,detail:bool):
	var half:=size.y*.5+.63
	var rise:=minf(half*.58,4.4)
	var span:=size.x+1.5
	var shade:=Color("#a95035") if int(p.z)%3 else Color("#63423a")
	for side in [-1,1]:
		var slope:=r*Basis(Vector3.RIGHT,side*atan2(rise,half))
		kit.piece(p+r.z*side*half*.5+Vector3.UP*rise*.5,Vector3(span,.23,Vector2(half,rise).length()),shade,"clay",slope,"box",440)
		var lip:Vector3=p+r.z*side*half
		kit.bar(lip-r.x*span*.5,lip+r.x*span*.5,.16,IRON,"lime",120)
		var drain:Vector3=lip-r.z*side*.6-r.x*(size.x*.5-.2)
		kit.bar(drain,drain-Vector3.UP*7,.105,IRON,"lime",85)
		var end:Vector3=p+r.x*side*size.x*.5
		var rows:=16 if detail else 5
		for i in rows:
			kit.piece(end+Vector3.UP*rise*(i+.43)/rows,Vector3(.16,rise/rows+.02,2*half*(1.-float(i)/rows)),WOOD,"timber",r,"box",440)
		if detail:
			for s in [-1,1]:
				var beam:Vector3=end+r.x*.65*side
				kit.bar(beam+r.z*half*s,beam+Vector3.UP*rise,.22,WOOD,"timber",130)
			kit.piece(end+Vector3.UP*1.15+r.x*.1*side,Vector3(.14,1.45,1.24),IRON,"glass",r)
	kit.piece(p+Vector3.UP*rise,Vector3(span,.21,.26),shade,"clay",r,"box",320)
	kit.piece(p+r.x*2+Vector3.UP*rise,Vector3(.8,2,.65),IVORY,"lime",r,"box",165)

func balcony(p:Vector3,r:Basis,size:Vector2):
	var q:=p-r.x*(size.x*.5+.56)-Vector3.UP*3.56
	kit.piece(q,Vector3(1.65,.2,5.6),WOOD,"timber",r,"box",130)
	for i in 27:
		kit.piece(q-r.x*.76+r.z*(i-13)*.2+Vector3.UP*.51,Vector3(.11,1,.14),WOOD,"timber",r)
	kit.piece(q-r.x*.76+Vector3.UP*1.04,Vector3(.17,.12,5.65),WOOD,"timber",r)
	for side in [-1,1]:
		var a:Vector3=q+r.z*2.65*side
		kit.bar(a,a-Vector3.UP*5,.18,WOOD)
		kit.bar(a,a+Vector3.UP,.13,WOOD)
		kit.bar(a+Vector3.UP-r.x*.76,a+Vector3.UP+r.x*.76,.13,WOOD)
