extends RefCounted

const WOOD := Color("#79472d")
const IRON := Color("#394445")
const IVORY := Color("#f6ecd6")
var kit

func build(w, k, lane_centers:Dictionary):
	kit=k
	k.meshes["pantiles"]=preload("res://world/summer/pantiles.obj")
	var shutters:=preload("res://world/summer/louvre.glb").instantiate()
	k.meshes["louvre"]=shutters.get_node("Louvre").mesh
	shutters.free()
	var row:=preload("res://world/homes/row.gd").new()
	row.setup(w,k)
	var roads:Dictionary={}
	var distant:Dictionary={}
	# The map generator owns collisions. Dress its render surfaces before actors spawn.
	for node in w.get_children():
		if not node is MeshInstance3D: continue
		if not node.material_override is StandardMaterial3D: continue
		var color:Color=node.material_override.albedo_color
		if node.mesh is BoxMesh and node.mesh.size.y==250:
			node.hide() # keep the map boundary colliders
		elif node.mesh is ArrayMesh:
			if row.replaces(node,color.to_html(false)=="3e4d54"):
				# The source wall triangles face inward on these lots.
				# Keep the exact collision mesh and support approaches from both sides.
				for shape in node.find_children("*","CollisionShape3D",true,false):
					if shape.shape is ConcavePolygonShape3D:
						shape.shape.backface_collision=true
				node.hide()
				continue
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
				"595854":
					if node.get_aabb().get_center().length()<73:
						node.material_override=k.material("clay",Color("#a6563a"))
					else:
						group_surface(distant,node,"roof")
				"3e4d54":
					node.material_override=k.material("glass",Color("#6593ac"))
					var centre:Vector3=node.get_aabb().get_center()
					if centre.length()<73:
						frames(node)
					else:
						group_surface(distant,node,"windows")
				_:
					if node.get_aabb().get_center().length()>78:
						group_surface(distant,node,"wall",color.darkened(.145))
					else:
						node.material_override=k.material("lime",color)
		elif node.mesh is BoxMesh:
			node.material_override=k.material("timber",color)
	for key:Vector3i in distant:
		var section:=MeshInstance3D.new()
		section.mesh=distant[key].commit()
		match key.y:
			0: section.material_override=k.material("clay",Color("#a6563a"))
			1:
				section.material_override=k.material("glass",Color("#374750"))
				section.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				section.visibility_range_end=385.
				section.add_to_group("valley_windows")
			2: section.material_override=k.material("lime")
		k.add_child(section)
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
		if outline.size()==6 and row.sites.has(row.SITES.find(outline[1])): continue
		if center.distance_to(Vector2(3.3,-77.1))<2.8: continue
		if outline.size()>5 and valley_block(center):
			terrace_roofs(outline,y+b.height)
			continue
		if outline.size()==4 and not w._gable_ridge(outline,y+b.height,b.height).is_empty(): continue
		var edge:=Vector2.ZERO
		for i in outline.size():
			var d:=outline[(i+1)%outline.size()]-outline[i]
			if d.length()>edge.length(): edge=d
		var angle:=edge.angle()
		if outline.size()==9 and row.joins.has(outline[-1]):
			var join:Dictionary=row.joins[outline[-1]]
			if join.end==outline[0] and row.rear_sites.has(join.index): continue
		var rect:=Rect2(outline[0].rotated(-angle),Vector2.ZERO)
		for v in outline: rect=rect.expand(v.rotated(-angle))
		if rect.size.x>35 or rect.size.y>24 or rect.size.y<3: continue
		var mid:=rect.get_center().rotated(angle)
		var p:=Vector3(mid.x,y+b.height,mid.y)
		var near_home:=mid.x>-8 and mid.x<20 and mid.y>-56 and mid.y<30
		var rot:=Basis(Vector3.UP,-angle)
		if rot.x.x<0: rot=rot.rotated(Vector3.UP,PI)
		roof(p,rot,rect.size,near_home)
		if near_home:
			trim(outline,p.y)
			if mid.x<8: cladding(outline,p.y,roundi((mid.y+46.)/23.))
		if near_home and mid.x<8:
			balcony(p,rot,rect.size)
	for i in 4:
		var a:Vector2=row.SITES[i]
		var door:=a+Vector2(2,-.62)
		var tone:Color=[Color("#355755"),WOOD,Color("#6b343a"),Color("#506045")][i]
		var mailbox:Vector3=w._ground_point(-8.3-i*.75,-54+i*22+1.25)
		k.bar(mailbox,mailbox+Vector3.UP,.08,IRON)
		k.piece(mailbox+Vector3.UP,Vector3(.24,.39,.52),tone)
		k.piece(mailbox+Vector3(-.13,1.08,0),Vector3(.04,.04,.43),IRON)
		if i==2 and row.sites.has(i): continue
		if row.sites.has(i):
			var side:=Basis(Vector3.UP,.303)
			var foot:Vector3=w._ground_point(door.x,door.y)
			for x in [5.15,10.99]:
				flower_box(foot+side.x*(x-2.1)-side.z*.28+Vector3.UP*.83,side.x)
			for x in [3.8,10.29]:
				flower_box(foot+side.x*(x-2.1)-side.z*2.29+Vector3.UP*.45,side.z)
			continue
		veranda(w,a,i)
		var p:Vector3=w._ground_point(door.x,door.y,.13)
		var rot:=Basis(Vector3.UP,.3)
		k.piece(p+Vector3.UP*1.13,Vector3(1.45,2.26,.22),IVORY,"lime",rot)
		k.piece(p+Vector3.UP*1.08-rot.z*.13,Vector3(1.17,2.16,.14),tone,"timber",rot)
		k.piece(p+Vector3.UP*1.56-rot.z*.22,Vector3(.76,.62,.05),IVORY,"glass",rot)
		k.piece(p+Vector3.UP*2.4-rot.z*.45,Vector3(2.1,.13,1.3),IRON,"lime",rot)
		k.piece(p+Vector3.UP-.42*rot.x-.22*rot.z,Vector3(.055,.34,.07),IVORY)

# Original shell bodies remain on the map. Only the render triangles move
# into per-material cells. Source walls from main._building are non-indexed.
func group_surface(groups:Dictionary,node:MeshInstance3D,kind:String,tint:=Color.WHITE):
	var centre:=node.get_aabb().get_center()
	var layer:=["roof","windows","wall"].find(kind)
	var id:=Vector3i(floori(centre.x/128.),layer,floori(centre.z/128.))
	if not groups.has(id):
		var batch:=SurfaceTool.new()
		batch.begin(Mesh.PRIMITIVE_TRIANGLES)
		groups[id]=batch
	var surface:SurfaceTool=groups[id]
	if kind=="wall":
		var arrays:=node.mesh.surface_get_arrays(0)
		var positions:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
		var pigment:=tint.srgb_to_linear()
		if RenderingServer.get_current_rendering_method()=="gl_compatibility":
			pigment=Color(pow(tint.r,1.26),pow(tint.g,1.26),pow(tint.b,1.26))
		var flats:=positions.size()>36 and valley_block(Vector2(centre.x,centre.z))
		# The non-indexed shell starts with top faces. Boundary vertices
		# shared by the roof and walls can have smoothed normals.
		var roof_end:=0
		if flats:
			var top:=node.get_aabb().end.y
			while roof_end+2<positions.size():
				if minf(positions[roof_end].y,minf(positions[roof_end+1].y,positions[roof_end+2].y))<top-.01: break
				roof_end+=3
		var low:=node.get_aabb().end.y-6.4
		var facade:=Color("#dec68c") if centre.z>60 else Color("#edd497")
		var cap:=Color("#46535b")
		if RenderingServer.get_current_rendering_method()!="gl_compatibility":
			facade=facade.srgb_to_linear()
			cap=cap.srgb_to_linear()
		for i in positions.size():
			if flats:
				pigment=cap if i<roof_end else facade.darkened(.21 if positions[i].y<low else .04)
			surface.set_color(pigment)
			surface.set_normal(node.transform.basis*normals[i])
			surface.add_vertex(node.transform*positions[i])
	else:
		surface.append_from(node.mesh,0,node.transform)
	node.hide()
	if node.get_child_count()==0: node.queue_free()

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
		if a.x<15 and a.x>-12 and a.y<7.:
			kit.bar(a.lerp(c,.68),b.lerp(d,.68),.046,IVORY)
			kit.bar(c-dir*.095,d+dir*.095,.12,WOOD)
			kit.bar(a-dir*.095,b+dir*.095,.205,Color("#ada18b"),"gravel")
			for j in [-1,1]:
				var runner:Vector3=(a+b)*.5+dir*.515*j
				kit.bar(runner,runner+Vector3.UP*1.08,.092,WOOD)
		var tint:Color=[Color("#315553"),Color("#854c39"),Color("#4c6342"),Color("#3d4756")][posmod(roundi(node.get_aabb().get_center().z/22.),4)]
		if a.x<15 and a.x>-12 and a.y<5 and (i/6)%2==0:
			flower_box((a+b)*.5,dir)
		for side in [-1,1]:
			var mid:Vector3=(a+d)*.5+dir*.69*side
			var rotation:=Basis.looking_at(dir.cross(Vector3.UP))
			if absf(a.x)<15 and absf(a.z)<65:
				kit.piece(mid,Vector3.ONE,tint,"timber",rotation,"louvre",80)
			else:
				kit.piece(mid,Vector3(.39,1.13,.083),tint,"timber",rotation)
			for h in [-.42,.42]:
				kit.bar(mid-.2*dir+Vector3.UP*h,mid+.2*dir+Vector3.UP*h,.10,IRON,"timber",35)

func roof(p:Vector3,r:Basis,size:Vector2,detail:bool):
	var half:=size.y*.5+.63
	var rise:=minf(half*.58,4.4)
	var span:=size.x+1.5
	var shade:Color=[Color("#aa5539"),Color("#754237"),Color("#975538"),Color("#664d48")][posmod(roundi(p.z*.12),4)]
	for side in [-1,1]:
		var slope:=r*Basis(Vector3.RIGHT,side*atan2(rise,half))
		kit.piece(p+r.z*side*half*.5+Vector3.UP*rise*.5,Vector3(span,.23,Vector2(half,rise).length()),shade,"clay",slope,"box",440)
		var lip:Vector3=p+r.z*side*half
		kit.bar(lip-r.x*span*.5,lip+r.x*span*.5,.16,IRON,"lime",120)
		if detail:
			for j in range(1,ceili(span)):
				var tail:Vector3=lip+r.x*(j-span*.5)-Vector3.UP*.15
				kit.bar(tail,tail-r.z*.79*side,.11,WOOD,"timber",53)
			var tiles:=slope if side==1 else slope*Basis(Vector3.UP,PI)
			var pitch:=Vector2(half,rise).length()
			var nx:=ceili(span/1.14)
			var nz:=ceili(pitch/1.42)
			var start:Vector3=lip-tiles.x*span*.5+tiles.y*.117
			for x in nx:
				for z in nz:
					var at:Vector3=start+tiles.x*(x+.5)*span/nx-tiles.z*(z+.5)*pitch/nz
					var tint:=shade.lightened(.045+.035*sin(14*x+63*z+p.x))
					kit.piece(at,Vector3(span/nx,1,pitch/nz),tint,"clay",tiles,"pantiles",42)
			# Half-round zinc gutter and brackets below the lower course.
			var gutter:Vector3=lip+tiles.z*.095+tiles.y*.04
			kit.piece(gutter,Vector3(.142,span,.142),IRON,"lime",tiles*Basis(Vector3.BACK,PI*.5),"drum",85)
		var drain:Vector3=lip-r.z*side*.6-r.x*(size.x*.5-.2)
		if detail:
			kit.bar(drain,drain+r.z*.6*side,.105,IRON,"lime",85)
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
	var flue:=p+r.x*minf(2.,size.x*.3)+Vector3.UP*rise
	kit.piece(flue,Vector3(.8,2,.65),IVORY,"lime",r,"box",165)
	kit.piece(flue+Vector3.UP,Vector3(1,.14,.85),IRON,"lime",r,"box",100)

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


func trim(outline:PackedVector2Array,eave:float):
	for i in outline.size():
		var v:=outline[i]
		var next:=outline[(i+1)%outline.size()]
		var a:=Vector3(v.x,eave,v.y)
		var b:=Vector3(next.x,eave,next.y)
		kit.bar(a,b,.27,WOOD,"timber",130)
		kit.bar(a-Vector3.UP*.36,b-Vector3.UP*.36,.16,WOOD,"timber",95)
		kit.bar(a-Vector3.UP*6.48,b-Vector3.UP*6.48,.17,Color("#998774"),"gravel",90)
		if (next-v).length()>5:
			var pipe:=a+(b-a).normalized()*.2
			kit.bar(pipe,pipe-Vector3.UP*7,.14,IRON,"lime",85)

func flower_box(p:Vector3,dir:Vector3):
	var rot:=Basis.looking_at(dir.cross(Vector3.UP))
	kit.piece(p-Vector3.UP*.16,Vector3(1.12,.23,.56),Color("#995133"),"timber",rot,"box",50)
	for j in 7:
		var center:=p+dir*(j-3)*.145
		if p.z>12. and p.z<23. and p.x> -8. and p.x<5.:
			var d:=sin(3.7*j+p.x)
			var spin:=rot*Basis(Vector3.UP,d*2.6)
			kit.piece(center-Vector3.UP*.064,Vector3(.42,.48,.53),Color("#73914b"),"leaf",spin,"Privet",26)
			var buds:=Color("#d85e77").lerp(Color("#fff3ce"),.49+.46*d)
			kit.piece(center+Vector3.UP*(.05+.05*d)+rot.z*.08,Vector3.ONE*(.66+.19*d),buds,"leaf",spin,"Hydrangea",28)
			continue
		kit.piece(center,Vector3(.27,.24,.58),Color("#506634"),"leaf",rot,"round",43)
		var bloom:Color=[Color("#e54963"),Color("#f8c8a5"),Color("#b72843")][j%3]
		kit.piece(center+Vector3.UP*(.12+.06*sin(j)),Vector3(.145,.17,.54),bloom,"leaf",rot,"round",37)

# Slim timber and zinc canopy along the existing uphill facade, clear of the door.
func veranda(w,a:Vector2,index:int):
	var r:=Basis(Vector3.UP,.303)
	var origin:Vector3=w._ground_point(a.x,a.y)
	var p:=origin+r.x*6.86
	var frame:Color=[IRON,WOOD,IVORY,WOOD][index]
	var span:=5.3 if index%2==0 else 4.65
	var edge:=p-r.z*2.15+Vector3.UP*2.69
	kit.piece(edge,Vector3(span+.23,.185,.16),frame,"timber",r)
	for i in 9:
		var q:Vector3=edge+r.x*(i-4)*span/8.
		kit.bar(q,q+r.z*2.18+Vector3.UP*.39,.083,frame)
		if i<8:
			kit.piece(q+r.x*span/16.+r.z*1.08+Vector3.UP*.22,Vector3(span/8.-.05,.047,2.2),Color("#8c9a9a"),"glass",r*Basis(Vector3.RIGHT,-.177))
		kit.piece(q-Vector3.UP*.15,Vector3(.095,.12,.095),Color("#ffce78"),"bulb",r,"round",47)
		if i in [0,8]:
			var foot:Vector3=w._ground_point(q.x,q.z)
			kit.bar(foot,q,.145,frame)
			flower_box(foot+Vector3.UP*.41+r.z*.48,r.z)
	for i in 14:
		kit.piece(p-r.z*(i+.5)*.167+Vector3.UP*.066,Vector3(span+.34,.117,.161),Color("#b18964"),"timber",r)
	if index!=0: return
	# Street-facing dormer on the first roof.
	var face:=p+Vector3.UP*8.46+r.z*.78
	kit.piece(face+r.z*1.67,Vector3(6.7,1.98,3.37),IRON,"timber",r,"box",110)
	kit.piece(face+r.z*1.58+Vector3.UP,Vector3(7,.16,3.56),Color("#677275"),"lime",r,"box",110)
	for side in [-1,1]:
		var center:Vector3=face+r.x*1.62*side
		kit.piece(center-r.z*.05,Vector3(2.62,1.34,.145),Color("#282724"),"lime",r,"box",99)
		for j in [-1,0,1]:
			kit.piece(center+r.x*j*.822-r.z*.13,Vector3(.757,1.14,.038),Color("#647f8d"),"glass",r,"box",99)

func cladding(outline:PackedVector2Array,eave:float,index:int):
	# Floor levels come from the map generator. Keep the 35 mm glazing offset clear.
	var tone:Color=[Color("#794b32"),Color("#9a684a"),Color("#593d31"),Color("#84634c")][posmod(index,4)]
	for i in outline.size():
		var a:=Vector3(outline[i].x,eave,outline[i].y)
		var b:=Vector3(outline[i-1].x,eave,outline[i-1].y)
		var r:=Basis.looking_at(b-a)
		var span:=a.distance_to(b)
		var mid:=(a+b)*.5
		var deep:=index==0 or index==2
		var height:=1.52 if deep else .84
		kit.piece(mid-Vector3.UP*height*.5,Vector3(.105,height,span),tone,"timber",r,"box",135)
		kit.bar(a-Vector3.UP*height,b-Vector3.UP*height,.16,tone.darkened(.4),"timber",125)
		if deep:
			kit.piece(mid-Vector3.UP*5.61,Vector3(.05,2.77,span),tone.lightened(.11),"timber",r,"box",115)
			kit.bar(a-Vector3.UP*4.22,b-Vector3.UP*4.22,.13,tone.darkened(.36),"timber",110)
		if span<3.: continue
		var count:=ceili(span/.69)
		for j in count:
			var start:=a.lerp(b,(j+.5)/count)
			kit.bar(start,start-Vector3.UP*height,.116,tone.darkened(.18),"timber",69)

# The irregular flat-roof group below the end garden. Fit the coping to
# each surveyed segment and keep the solar racks inside the roof polygon.
func valley_block(center:Vector2)->bool:
	return center.x<1 and center.x> -134 and center.y>32 and center.y<126

func terrace_roofs(points:PackedVector2Array,y:float):
	var bounds:=Rect2(points[0],Vector2.ZERO)
	for i in points.size():
		var p:=points[i]
		var q:=points[i-1]
		bounds=bounds.expand(p)
		var a:=Vector3(p.x,y+.11,p.y)
		var b:=Vector3(q.x,y+.11,q.y)
		kit.bar(a,b,.35,IRON,"lime",240)
		if p.distance_to(q)<6.:continue
		var columns:=mini(5,int(p.distance_to(q)/3.))
		for j in columns:
			var base:=a.lerp(b,float(j+1)/(columns+1))
			for level in 2:
				var sill:=base-Vector3.UP*(6.09-level*2.5)
				var along:=(b-a).normalized()
				kit.bar(sill-along*.67,sill+along*.67,.23,IRON,"lime",155)
				for side in [-1,1]:
					var edge:Vector3=sill+along*.53*side
					kit.bar(edge,edge+Vector3.UP*1.28,.17,IRON,"lime",155)
	for z in range(ceili(bounds.position.y+2.),floori(bounds.end.y-2.),4):
		for x in range(ceili(bounds.position.x+3.),floori(bounds.end.x-3.),6):
			var fits:=true
			for offset in [Vector2(-2.9,1.6),Vector2(2.9,1.6),Vector2(-2.9,-1.6),Vector2(2.9,-1.6),Vector2.ZERO]:
				if not Geometry2D.is_point_in_polygon(Vector2(x,z)+offset,points):fits=false
			if not fits:continue
			var frame:=Basis(Vector3.RIGHT,-.19)
			for i in 3:
				var pos:=Vector3(x+(i-1)*1.85,y+.46,z)
				kit.piece(pos,Vector3(1.82,.12,2.55),Color("#283a4f"),"lime",frame,"box",220)
				kit.piece(pos+Vector3(0,-.22,.65),Vector3(1.5,.63,.16),IRON,"lime",Basis.IDENTITY,"box",170)
