extends RefCounted
## Reusable leaf sprays, planting and split rails. One mesh per species.
var k
var w
var r:=RandomNumberGenerator.new()

func build(world,kit):
	w=world
	k=kit
	r.seed=2308
	k.meshes["bough"]=spray(17)
	k.meshes["bloom"]=flower()
	k.meshes["bark"]=bark()
	k.meshes["shrub"]=preload("res://world/summer/foliage.gd").cluster(718,25)
	k.meshes["canopy"]=preload("res://world/summer/foliage.gd").cluster(537,21)
	for center in [Vector2(-25,-10),Vector2(-27,5),Vector2(-56,4),Vector2(-21,-18),Vector2(-48,6),Vector2(-16,-17),Vector2(-54,-61),Vector2(-58,-39),Vector2(-17,18)]:
		crown(center,10.6 if center==Vector2(-25,-10) else r.randf_range(5.8,8.5))
	for line in [[-55,-24,-55,4],[-55,4,-36,4],[-35,5,-36,11],[-9,-19,-10,-6],[-15.85,-27,-16.7,-12],[-16.7,-8,-16.7,.7],[-18,8,-18,14],[-7,-67,-6,-58],[-3,-55,-5,-35]]:
		var a:=Vector2(line[0],line[1])
		var b:=Vector2(line[2],line[3])
		var n:=ceili(a.distance_to(b)/.35)
		for i in n:
			var v:=a.lerp(b,float(i)/n)
			plant(w._ground_point(v.x,v.y),.5+.15*sin(i*.36)+r.randf()*.25,i)
	# Plant the verge outside the paved turning and access envelopes.
	for pair in [[-26.6,-8.1,-29.3,-7.6],[-34,10,-34.1,15],[-21.8,-11.55,-18.45,-11.6],[-19.8,-5.7,-18.3,-5.1],[-8.9,-2.1,-9.6,4.6]]:
		var a:=Vector2(pair[0],pair[1])
		var b:=Vector2(pair[2],pair[3])
		var count:=ceili(a.distance_to(b)/.35)
		for i in count:
			var v:=a.lerp(b,float(i)/count)
			plant(w._ground_point(v.x,v.y),r.randf_range(.38,.69),i)
	for i in 37:
		var z:float=-69+i*2.6+sin(i*4.3)*2.1
		var x:=r.randf_range(-82,-59)
		var h:=r.randf_range(5.5,13.)
		for j in 3:
			var p:Vector3=w._ground_point(x+j*3.4,z+sin(i+j)*2.)
			var height:=h+j*.8+1.4*sin(i*j+2.7*i)
			k.piece(p+Vector3.UP*height*.28,Vector3(.37,height*.6,.37),Color("#604930"),"bark",Basis.IDENTITY,"trunk",146)
			for m in 5:
				var offset:=Vector3.RIGHT.rotated(Vector3.UP,m*2.4+i)*(.18-.014*m)
				offset.y=.48+.046*m
				var shade:=Color("#3b5939").lerp(Color("#92a74b"),.35+.3*sin(i+j*3.+m*.8))
				k.piece(p+offset*height,Vector3(.35,.34,.33)*height,shade,"leaf",Basis(Vector3.UP,i+m),"canopy",159)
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

func fence(a:Vector2,b:Vector2):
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
	var shade:=Color("#a8bd59").darkened(.15+.28*r.randf())
	k.piece(p+Vector3.UP*h*.46,Vector3(1.02,h*1.07,1.08),shade,"leaf",Basis(Vector3.UP,p.z*3.),"shrub",72)
	for j in 5:
		var offset:=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)*.23
		var q:=p+offset+Vector3.UP*h*r.randf_range(.42,.99)
		k.piece(q,Vector3.ONE*.5,shade.lightened(.08*r.randf()),"leaf",Basis(Vector3.UP,j),"bough",50)
		if index%7<4:
			var color:Color=[Color("#f76d75"),Color("#fff4db"),Color("#be5480"),Color("#b9a1f6")][(index/7)%4]
			k.piece(q+offset*.46+Vector3.UP*.17,Vector3.ONE*r.randf_range(.13,.22),color,"leaf",Basis(Vector3.UP,j),"bloom",36)

func limb(a:Vector3,b:Vector3,width:float):
	var axis:=Basis.looking_at(b-a,Vector3.FORWARD if absf((b-a).normalized().y)>.95 else Vector3.UP)*Basis(Vector3.RIGHT,-PI*.5)
	k.piece(a,Vector3(width,a.distance_to(b)*1.07,width),Color("#65462e"),"bark",axis,"bark",120)

func crown(site:Vector2,h:float):
	var p:Vector3=w._ground_point(site.x,site.y)
	var fork:=p+Vector3(.12,h*.265,0)
	limb(p-Vector3.UP*.14,fork,h*.088)
	for j in 8:
		var v:=Vector3.RIGHT.rotated(Vector3.UP,j*2.4)
		limb(p+Vector3.UP*.64,p+v*.9-Vector3.UP*.13,.29)
	for i in 16:
		var out:=Vector3.RIGHT.rotated(Vector3.UP,i*2.4)
		var y:=float(i)/16.
		var mid:=fork+(out*(.18-.09*y)+Vector3.UP*(.085+.24*y))*h
		limb(fork-Vector3.UP*.21,mid,h*(.037-.011*y))
		for j in 3:
			var radial:=out.rotated(Vector3.UP,(j-1)*.68)
			var tip:=mid+h*(radial*(.22-.11*y)+Vector3.UP*(.06+.13*y+r.randf()*.11))
			limb(mid,tip,h*.014)
			var shade:=Color("#79943b").darkened(.38*r.randf())
			k.piece(tip,Vector3(.148,.134,.145)*h,shade.darkened(.12),"leaf",Basis(Vector3.UP,i+j),"canopy",154)
			for t in 6:
				var axis:=Vector3(cos(t*2.4),r.randf_range(-1.4,1.4),sin(t*2.4)).normalized()
				var q:=tip+axis*.072*h
				k.piece(q,Vector3.ONE*(.141*h),shade.lightened(.11*maxf(0,axis.y)),"leaf",Basis(Vector3.UP,t+i),"bough",88)

func spray(count:int) -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in count:
		var axis:=Vector3(cos(i*2.4),r.randf_range(-1.,1.),sin(i*2.4)).normalized()
		var center:=axis*r.randf_range(.17,.48)
		var x:=axis.cross(Vector3.UP)*.062
		var y:=(axis-Vector3.UP*.32)*.109
		var normal:=(axis+Vector3.UP*1.35).normalized()
		for v in [-y,-x,x,-x,y,x]:
			st.set_normal(normal)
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

func bark() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 4:
		for i in 15:
			for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
				var a:float=TAU*(i+uv.x)/15.
				var t:float=(j+uv.y)*.25
				var n:=Vector3(cos(a),0,sin(a))
				st.set_normal(n)
				st.add_vertex(Vector3.UP*t+n*(.53-.23*t+.047*sin(a*7.+t*2.)))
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
		if v.y< -78.3 or v.y>-67.6: continue
		var q:=v-Vector2(r.randf_range(.48,.79),0)
		plant(w._ground_point(q.x,q.y),r.randf_range(.52,.98),i)
	# Plant small groups with gaps at both branches and at the garage door.
	for bed in [[-6.5,-87.5,2.,-86.5],[-5.7,-67.6,.2,-68.6],[-13.,-70.3,-14.5,-67.],[2.,-63.,13.,-66.],[-16.1,-85.7,-18.3,-82.9],[-8.,-60.,-1.,-62.]]:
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
	for p in [Vector2(-15.95,-88),Vector2(-14.65,-82),Vector2(-12.2,-77),Vector2(-13.2,-68),Vector2(-13.5,-59),Vector2(-14.2,-45),Vector2(-15.9,-37),Vector2(-20,-32),Vector2(-32,-28),Vector2(-46,-26),Vector2(-55,-24)]:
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
