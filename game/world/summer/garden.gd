extends RefCounted
## Reusable leaf sprays, planting and split rails. One mesh per species.
var k
var w
var r:=RandomNumberGenerator.new()

func build(world,kit):
	w=world
	k=kit
	r.seed=2308
	var border:=preload("res://world/oak/Borders.glb").instantiate()
	for part in border.get_children(): k.meshes[String(part.name)]=part.mesh
	border.free()
	var mophead:=preload("res://world/oak/Mophead.glb").instantiate()
	k.meshes["Mophead"]=mophead.get_node("Mophead").mesh
	mophead.free()
	var petals:=ShaderMaterial.new()
	petals.shader=preload("res://world/oak/mophead.gdshader")
	k.meshes["bough"]=spray(11)
	k.meshes["bloom"]=flower()
	preload("res://world/oak/trees.gd").prepare(k)
	k.tree_materials["Mophead"]=petals
	k.meshes["shrub"]=preload("res://world/summer/foliage.gd").cluster(718,25)
	for center in [Vector2(-25,-10),Vector2(-27,5),Vector2(-56,4),Vector2(-21,-18),Vector2(-48,6),Vector2(-16,-17),Vector2(-54,-61),Vector2(-58,-39),Vector2(-17,18)]:
		if center!=w.detail.corridor.TRUNK:w.detail.solids.post(center,.21,2.75)
		crown(center,10.6 if center==Vector2(-25,-10) else r.randf_range(5.8,8.5))
	for line in [[-55,-24,-55,4],[-55,4,-36,4],[-35,5,-36,11],[-9,-19,-10,-6],[-15.85,-27,-16.7,-12],[-16.7,-8,-16.7,.7],[-18,8,-18,14],[-7,-67,-6,-58],[-3,-55,-5,-35]]:
		var a:=Vector2(line[0],line[1])
		var b:=Vector2(line[2],line[3])
		# Keep the cross street and the legacy workshop marker open.
		var driveway:=a==Vector2(-9,-19)
		var split:=a.lerp(b,7./13.)
		var resume:=a.lerp(b,11./13.)
		if driveway:
			w.detail.solids.rail(a,split,.52,.78)
			w.detail.solids.rail(resume,b,.52,.78)
		elif a in [Vector2(-15.85,-27),Vector2(-16.7,-8),Vector2(-18,8),Vector2(-7,-67)]:
			w.detail.solids.rail(a,b,.52,.72)
		var n:=ceili(a.distance_to(b)/.35)
		# Seven metres before the driveway, two metres after it.
		var first_count:=roundi(n*7./9.)
		for i in n:
			var v:=a.lerp(b,float(i)/n)
			if driveway:
				# Redistribute the same number of plants without changing later RNG draws.
				if i<first_count:
					v=a.lerp(split,float(i)/(first_count-1))
				else:
					v=resume.lerp(b,float(i-first_count)/(n-first_count))
			plant(w._ground_point(v.x,v.y),.5+.15*sin(i*.36)+r.randf()*.25,i)
	# Plant the verge outside the paved turning and access envelopes.
	for pair in [[-26.6,-8.1,-29.3,-7.6],[-34,10,-34.1,15],[-21.8,-11.55,-18.45,-11.6],[-19.8,-5.7,-18.3,-5.1],[-8.9,-2.1,-9.6,4.6]]:
		var a:=Vector2(pair[0],pair[1])
		var b:=Vector2(pair[2],pair[3])
		var count:=ceili(a.distance_to(b)/.35)
		for i in count:
			var v:=a.lerp(b,float(i)/count)
			plant(w._ground_point(v.x,v.y),r.randf_range(.38,.69),i)
	preload("res://world/oak/trees.gd").forest(k)
	for i in 37:
		var z:float=-69+i*2.6+sin(i*4.3)*2.1
		var x:=r.randf_range(-82,-59)
		var h:=r.randf_range(5.5,13.)
		for j in 3:
			var p:Vector3=w._ground_point(x+j*3.4,z+sin(i+j)*2.)
			var height:=h+j*.8+1.4*sin(i*j+2.7*i)
			var hue:=Color("#b1c9a7").lerp(Color("#fff4b1"),r.randf())
			var scale:=Vector3(r.randf_range(.66,.95),1.,r.randf_range(.71,.94))
			var species:="wide" if (i+j)%3==0 else "upright"
			k.piece(p,scale*height,hue,species,Basis(Vector3.UP,i+j),"edge",220)
	fence(Vector2(-55,-24),Vector2(-55,4))
	fence(Vector2(-55,4),Vector2(-36,4))
	for i in 3300:
		var pos:=Vector2(r.randf_range(-56,-36),r.randf_range(-25,5))
		var edge:Vector2=(pos-w.terrace.CENTER).abs()
		if edge.x<8.5 and edge.y<13: continue
		var h:=r.randf_range(.045,.21)
		var p:Vector3=w._ground_point(pos.x,pos.y)
		k.piece(p,Vector3(.35,h,.35),Color("#98ab52").darkened(r.randf()*.48),"grass",Basis(Vector3.UP,i),"tuft",29)
		if i%13==0: k.piece(p+Vector3.UP*h,Vector3.ONE*.07,Color("#ffd561"),"leaf",Basis.IDENTITY,"bloom",20)

	entrance_garden()
	verges()
	entry_bend()
	if not "survey-layout" in OS.get_cmdline_user_args(): pasture()
	rock_gardens()
	festival_beds()
	# Irregular grass fringes. Keep clear of the paved paths and stage ramp.
	for bed in [Vector2(-25,-10),Vector2(-29.6,-11.5),Vector2(-29,-8.2),Vector2(-2.8,14.4),Vector2(.96,10.85),Vector2(-3.3,8.65)]:
		for i in 145:
			var q:Vector2=bed+Vector2.from_angle(i*2.4)*r.randf_range(.42,1.52)
			if q.y>5 and (q.distance_to(Vector2(-1,10))<1.72 or absf(q.y-(8.56-.294*q.x))<1.16): continue
			if q.y<0 and q.x> -24.02 and absf(q.y+10)<1.04: continue
			var h:=r.randf_range(.49,1.28)
			var hue:=Color("#697532").lerp(Color("#b4b65e"),r.randf())
			k.piece(w._ground_point(q.x,q.y),Vector3(h,h,h),hue,"grass",Basis(Vector3.UP,i),"Fescue",18)

	# Run behind the stage, beyond the wheelchair turning circle and ramp.
	# An uneven understory lets the distant ridgeline show above the hedge.
	r.seed=540
	for i in 29:
		var x:float=-33.45+i*.46
		var z:float=5.4+.47*sin(i*.48)+r.randf_range(-.26,.26)
		if absf(x+28.5)<1.78: continue # Keep the treasure hunt approach clear.
		var height:float=1.51+.36*sin(i*.78)+r.randf_range(-.29,.24)
		plant(w._ground_point(x,z),height,i+4)
		if i%5 in [0,1]:
			plant(w._ground_point(x+.12,z-.69),height*.54,i+8)
	for point in preload("res://world/summer/corridor.gd").PICNIC:
		for i in 76:
			var q:Vector2=point+Vector2(r.randf_range(-1.02,1.02),(.83 if i%2 else -.83)+r.randf_range(-.2,.2))
			var hue:=Color("#57632e").lerp(Color("#88964e"),r.randf())
			k.piece(w._ground_point(q.x,q.y),Vector3(.72,r.randf_range(.31,.66),.72),hue,"grass",Basis(Vector3.UP,i),"Fescue",15)

func festival_beds():
	# Keep the ramp, pickup, kerb cuts and the centre of the lane open.
	r.seed=1803
	for pair in [[-3.8,14.1,-2.2,14.32],[1.1,13.66,4.4,12.63],[-2.91,9.05,-1.89,8.9],[.36,9.86,1.54,10.75],[-32.93,-1.13,-32.32,-1.26],[-30.29,-11.8,-28.84,-11.96],[-26.2,-10.24,-26.4,-9.3]]:
		var a:=Vector2(pair[0],pair[1])
		var b:=Vector2(pair[2],pair[3])
		var n:=ceili(a.distance_to(b)/.47)
		var variety:=r.randi_range(0,3)
		for j in n+1:
			var v:=a.lerp(b,float(j)/n)+Vector2.from_angle(j*2.4)*.17
			var h:=r.randf_range(.43,.98)
			var pos:Vector3=w._ground_point(v.x,v.y)
			plant(pos,h,7*variety+j%4)
			for t in 9:
				var q:=v+Vector2.from_angle(t*2.4)*r.randf_range(.27,.64)
				var at:Vector3=w._ground_point(q.x,q.y)
				var h_scale:=r.randf_range(.69,1.28)
				k.piece(at,Vector3(1.,h_scale,1.),Color("#879758"),"grass",Basis(Vector3.UP,t),"Sedge" if t%3 else "Fescue",23)
				var bloom:=Color("#efd5df") if j%2 else Color("#bc83c7")
				if t%3==1:
					k.piece(at+Vector3.UP*.18*h_scale,Vector3.ONE*h_scale,bloom,"leaf",Basis(Vector3.UP,t)*Basis(Vector3.RIGHT,.25),"Salvia",21)

func fence(a:Vector2,b:Vector2):
	w.detail.solids.rail(a,b,.105,1.05)
	var n:=ceili(a.distance_to(b)/1.8)
	var prev:=Vector3.ZERO
	for i in n+1:
		var u:=a.lerp(b,float(i)/n)
		var p:Vector3=w._ground_point(u.x,u.y)
		k.bar(p,p+Vector3.UP*1.05,.105,Color("#8b6540"))
		if i:
			for h in [.38,.84]:
				k.bar(prev+Vector3.UP*h,p+Vector3.UP*h,.085,Color("#a17f55"))
		prev=p

func plant(p:Vector3,h:float,index:int):
	var near:=(p.x> -34 and p.x< -16 and p.z> -14 and p.z<6.5) or (p.x> -8 and p.x<5 and p.z>7 and p.z<16)
	var shade:=Color("#a8bd59").darkened(.15+.28*r.randf())
	if near: shade=Color("#699051").lerp(Color("#435d34"),.5+.44*sin(p.z*6.+p.x))
	k.piece(p+Vector3.UP*h*.46,Vector3(1.02,h*1.07,1.08),shade,"leaf",Basis(Vector3.UP,p.z*3.),"shrub",72)
	for j in 5:
		var offset:=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*.23
		var q:=p+offset+Vector3.UP*h*r.randf_range(.42,.99)
		var tip:=shade.lightened(.08*r.randf())
		if near:
			k.piece(q-Vector3.UP*.12,Vector3(1.,h,1.),tip,"leaf",Basis(Vector3.UP,p.x+j*2.4),"Privet",24)
		else:
			k.piece(q,Vector3.ONE*.5,tip,"leaf",Basis(Vector3.UP,j),"bough",50)
		if index%7<4:
			var color:Color=[Color("#f76d75"),Color("#fff4db"),Color("#be5480"),Color("#b9a1f6")][(index/7)%4]
			var size:=r.randf_range(.13,.22)
			if near:
				var angle:=j*2.4+p.z
				var flower_type:="Hydrangea" if index%3 else "Salvia"
				var tilt:=Basis(Vector3.UP,angle)*Basis(Vector3.RIGHT,.38*sin(angle))
				var head:=q+offset*.41+Vector3.UP*.021
				if flower_type=="Hydrangea" and p.x< -16.:
					# Retain the light mesh for the lowest preset.
					var petal:Color=[Color("#c56c87"),Color("#efdcc2"),Color("#ad5379"),Color("#9883bd")][(index/7)%4]
					k.piece(head,Vector3.ONE*size*5.7,petal,"Mophead",tilt,"Mophead",27)
				else:
					k.piece(head,Vector3.ONE*size*5.7,color,"leaf",tilt,flower_type,27)
			else:
				k.piece(q+offset*.46+Vector3.UP*.17,Vector3.ONE*size,color,"leaf",Basis(Vector3.UP,j),"bloom",36)

func crown(site:Vector2,h:float):
	preload("res://world/oak/trees.gd").plant(k,site,w._ground_point(site.x,site.y),h)

func spray(count:int) -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in count:
		var axis:=Vector3(cos(i*2.4),r.randf_range(-1.,1.),sin(i*2.4)).normalized()
		var center:=axis*r.randf_range(.17,.48)
		# A folded blade with a raised vein and tapered tip.
		var x:=axis.cross(Vector3.UP).normalized()*.055
		var y:=(axis-Vector3.UP*.32)*.119
		var normal:=(axis+Vector3.UP*1.35).normalized()
		var vein:=normal*.024
		for sign in [-1,1]:
			var edge:Vector3=x*sign
			for v in [-y,edge,vein,vein,edge,y]:
				var shade:=.55 if v==-y else (1. if v==y else .82)
				st.set_color(Color(shade,shade,shade*.86))
				st.set_normal((normal+edge*6.).normalized())
				st.add_vertex(center+v)
	return st.commit()

func flower() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 15:
		var axis:=Vector3(cos(i*2.4),r.randf_range(-.35,1.6),sin(i*2.4)).normalized()
		var center:=axis*.34
		var x:=axis.cross(Vector3.UP).normalized()*.21
		var y:=x.cross(axis)
		for v in [x,y,-x,-x,-y,x]:
			st.set_normal((axis+Vector3.UP*.5).normalized())
			st.add_vertex(center+v)
	return st.commit()

func entrance_garden():
	r.seed=8711
	for pair in [[-14.8,-29,-15.36,-22],[1.2,-88,8.6,-90],[8.6,-90,15,-97]]:
		fence(Vector2(pair[0],pair[1]),Vector2(pair[2],pair[3]))
	for row in [[-12.1,-66,-13,-52],[-13,-50,-13.8,-40],[-6.3,-68.3,1.6,-69],[-6.8,-86.7,7,-85.7],[-8,-53,-3.3,-54.4],[-8,-46,-6,-37],[-10,-28,-8,-19],[-14,-28,-14.5,-23]]:
		var a:=Vector2(row[0],row[1])
		var b:=Vector2(row[2],row[3])
		var count:=ceili(a.distance_to(b)/.37)
		for j in count:
			var v:=a.lerp(b,float(j)/count)+Vector2.from_angle(j*2.4)*.19
			plant(w._ground_point(v.x,v.y),.69+.22*sin(j*.47)+r.randf()*.34,j+3)
	var height:float=w._height(3,-77)+2.855
	for i in 1300:
		var q:=Vector3(r.randf_range(-.54,6.54),height,r.randf_range(-84.51,-69.49))
		var h:=r.randf_range(.075,.26)
		k.piece(q,Vector3(.44,h,.44),Color("#b9c857").darkened(r.randf()*.41),"grass",Basis(Vector3.UP,i),"tuft",55)
		if i%7==0:
			k.piece(q+Vector3.UP*h,Vector3.ONE*.11,Color("#ffe381"),"leaf",Basis.IDENTITY,"bloom",53)
	for v in [Vector2(7.7,-67.3),Vector2(-42,-79)]:
		crown(v,r.randf_range(5.5,8.6))

func verges():
	r.seed=1856
	# Trace the west edge of the 5 m approach, then taper into the footway.
	var path:=Curve2D.new()
	for v in [Vector2(-13.5,-82.56),Vector2(-11.1,-81.65),Vector2(-10.23,-80.6),Vector2(-10.77,-75.5),Vector2(-11.56,-68.02),Vector2(-12.1,-63.1),Vector2(-11.14,-60),Vector2(-11.26,-58.2)]:
		path.add_point(v)
	for i in range(1,path.point_count-1):
		var tangent:Vector2=(path.get_point_position(i+1)-path.get_point_position(i-1)).normalized()*.58
		path.set_point_in(i,-tangent)
		path.set_point_out(i,tangent)
	var n:=ceili(path.get_baked_length()/.375)
	var prev:=Vector3.ZERO
	for i in n+1:
		var v:=path.sample_baked(i*path.get_baked_length()/n)
		var base:Vector3=w._ground_point(v.x,v.y,lerpf(.135,.052,smoothstep(-63.1,-60.,v.y)))
		if i:
			k.piece((base+prev)*.5,Vector3(.224,.164,base.distance_to(prev)-.009),Color("#d0bfa5").darkened(r.randf()*.18),"gravel",Basis.looking_at(base-prev),"box",85)
		prev=base
		if v.y< -78.3 or v.y>-67.6 or absf(v.y+72.)<1.4 or v.y>-69.: continue
		var q:=v-Vector2(r.randf_range(.48,.79),0)
		plant(w._ground_point(q.x,q.y),r.randf_range(.52,.98),i)
	# Plant small groups with gaps at both branches and at the garage door.
	for bed in [[-6.5,-87.5,2.,-86.5],[-5.7,-67.6,.2,-68.6],[-16.5,-67.9,-15.4,-67.],[2.,-63.,13.,-66.],[-16.1,-85.7,-18.3,-82.9],[-8.,-60.,-1.,-62.]]:
		var a:=Vector2(bed[0],bed[1])
		var b:=Vector2(bed[2],bed[3])
		for j in ceili(a.distance_to(b)*2.1):
			var q:=a.lerp(b,j/(2.1*a.distance_to(b)))+Vector2.from_angle(j*2.4)*.26
			plant(w._ground_point(q.x,q.y),.95+.49*sin(j*.64),j+9)
	for pos in [Vector2(-11.42,-77.7),Vector2(-6.62,-67.8),Vector2(-13.36,-52.5),Vector2(-14.65,-36.4)]:
		lantern(w._ground_point(pos.x,pos.y))
	for i in 1350:
		var v:=Vector2(r.randf_range(1.,23.),r.randf_range(-98.,-56.))
		if v.y<-64. and v.y>-86. and v.x<7.2: continue
		var h:=r.randf_range(.14,.41)
		var p:Vector3=w._ground_point(v.x,v.y)
		k.piece(p,Vector3(.6,h,.6),Color("#bfcd55").darkened(.32*r.randf()),"grass",Basis(Vector3.UP,i),"tuft",41)
		if i%6==0:
			k.piece(p+Vector3.UP*h*.79,Vector3.ONE*.105,Color("#ffe584"),"leaf",Basis.IDENTITY,"bloom",38)

func lantern(base:Vector3):
	var metal:=Color("#343933")
	k.piece(base+Vector3.UP*1.52,Vector3(.088,3.04,.088),metal,"lime",Basis.IDENTITY,"drum",85)
	for layer in [[.31,.17,.62],[.64,.21,.062],[2.97,.29,.12],[3.36,.51,.068],[3.43,.32,.073]]:
		k.piece(base+Vector3.UP*layer[0],Vector3(layer[1],layer[2],layer[1]),metal,"lime",Basis.IDENTITY,"drum",85)
	k.piece(base+Vector3.UP*3.18,Vector3(.315,.32,.315),Color("#fff0b9"),"bulb",Basis.IDENTITY,"drum",85)
	k.light(base+Vector3.UP*2.94,6.8)

func entry_bend():
	# Continue the existing granite coping around the inside of the turn.
	var curve:=Curve2D.new()
	curve.add_point(Vector2(-5.98,-101.))
	curve.add_point(Vector2(-8.97,-89.),Vector2(.6,-2.4),Vector2(-.45,1.8))
	curve.add_point(Vector2(-7.23,-86.05),Vector2(-1.55,-.49))
	var corner:=SurfaceTool.new()
	corner.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pivot:Vector3=w._ground_point(-10.73,-84.4,.163)
	var steps:=ceili(curve.get_baked_length()/.36)
	var prev:=Vector3.ZERO
	for i in steps+1:
		var v:=curve.sample_baked(i*curve.get_baked_length()/steps)
		var p:Vector3=w._ground_point(v.x,v.y,.124)
		if i and v.y>=-90.:
			for vertex in [pivot,prev+Vector3.UP*.039,p+Vector3.UP*.039]:
				corner.add_vertex(vertex)
		if i:
			k.piece((p+prev)*.5,Vector3(.208,.163,p.distance_to(prev)-.009),Color("#c1b7a3").darkened(r.randf()*.15),"gravel",Basis.looking_at(p-prev),"box",70)
		prev=p
		if i%2==0 and v.y< -87.:
			plant(w._ground_point(v.x+.73,v.y),r.randf_range(.51,.91),i/2)
	corner.generate_normals()
	var bend:=MeshInstance3D.new()
	bend.mesh=corner.commit()
	bend.material_override=k.material("gravel",Color("#686562"))
	bend.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	k.add_child(bend)
	lantern(w._ground_point(-7.65,-89.3))
	fence(Vector2(-6.9,-89.),Vector2(-3.55,-101.5))

func pasture():
	# Fence follows the outside bend. Leave the cross-street and the full
	# approach from the public footpath to the stage clear.
	r.seed=18567
	var border:=Curve2D.new()
	for p in [Vector2(-15.95,-88),Vector2(-17.25,-82),Vector2(-17.5,-77),Vector2(-17.3,-68),Vector2(-13.5,-59),Vector2(-14.2,-45),Vector2(-15.9,-37),Vector2(-20,-32),Vector2(-32,-28),Vector2(-46,-26),Vector2(-55,-24)]:
		border.add_point(p)
	for i in range(1,border.point_count-1):
		var tangent:Vector2=(border.get_point_position(i+1)-border.get_point_position(i-1))*.16
		border.set_point_in(i,-tangent)
		border.set_point_out(i,tangent)
	var n:=ceili(border.get_baked_length()/2.15)
	var prev:=Vector3.ZERO
	for i in n+1:
		var v:=border.sample_baked(i*border.get_baked_length()/n)
		var p:Vector3=w._ground_point(v.x,v.y)
		k.bar(p-Vector3.UP*.15,p+Vector3.UP*1.04,.132,Color("#946c43"),"timber",108)
		if i:
			for h in [.38,.82]:
				k.bar(prev+Vector3.UP*h,p+Vector3.UP*h,.098,Color("#be955c"),"timber",108)
		prev=p
		if i%6<3 and i>6:
			for j in 4:
				var a:=v+Vector2.from_angle(2.4*j)*.57
				plant(w._ground_point(a.x,a.y),r.randf_range(.43,.88),i+j)
	for i in 1800:
		var p:=Vector2(r.randf_range(-48,-14),r.randf_range(-88,-31))
		var pos:Vector3=w._ground_point(p.x,p.y)
		var h:=r.randf_range(.17,.43)
		k.piece(pos,Vector3(.68,h,.68),Color("#bec948").darkened(r.randf()*.34),"grass",Basis(Vector3.UP,i),"tuft",41)
		if i%4==0:
			k.piece(pos+Vector3.UP*h*.73,Vector3.ONE*.138,Color("#ffda63"),"leaf",Basis.IDENTITY,"bloom",53)

# Low dry planting at the lot edges, away from the four approaches.
func rock_gardens():
	var rocks:=preload("res://world/stone/Fieldstones.glb").instantiate()
	for part in rocks.get_children():
		k.meshes[String(part.name)]=part.mesh
	rocks.free()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/stone/stone.gdshader")
	mat.set_shader_parameter("quartz",preload("res://world/stone/rock023_alb_ht.png"))
	mat.set_shader_parameter("relief",preload("res://world/stone/rock023_nrm_rgh.png"))
	k.tree_materials["fieldstone"]=mat
	r.seed=2715
	for bed in [Vector2(-5.7,-43),Vector2(-7.4,-24),Vector2(-11.2,2.8),Vector2(-10.5,25),Vector2(-5.2,-63.6)]:
		var height:=r.randf_range(4.3,5.8)
		if bed.y< -60:
			preload("res://world/oak/trees.gd").plant(k,bed,w._ground_point(bed.x,bed.y),7.4,true)
		else:
			crown(bed,height)
		for i in 12:
			var v:Vector2=bed+Vector2(-.61+.22*sin(i*1.2),.35*(i-6))
			var radius:=r.randf_range(.33,.75)
			var shade:=Color("#fff5e6").lerp(Color("#d8d9ce"),r.randf())
			k.piece(w._ground_point(v.x,v.y),Vector3(radius,.74*radius,radius),shade,"fieldstone",Basis(Vector3.UP,i*2.37),["RockA","RockB","RockC"][i%3],64)
			if i%2==0: plant(w._ground_point(v.x+.54,v.y),r.randf_range(.4,.75),i+14)
