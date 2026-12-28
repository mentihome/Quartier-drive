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
	for center in [Vector2(-25,4),Vector2(-27,17),Vector2(-47,19),Vector2(-21,-10),Vector2(-48,3),Vector2(-16,-17),Vector2(-17,-56),Vector2(-16,-43),Vector2(-17,18)]:
		crown(center,10.6 if center==Vector2(-25,4) else r.randf_range(5.8,8.5))
	for line in [[-43.6,19.8,-43.6,32.7],[-43.6,32.7,-26,32.7],[-35,3,-36,11],[-9,-19,-10,-6],[-15.85,-27,-16.7,.7],[-18,8,-18,14],[-7,-67,-6,-58],[-3,-55,-5,-35]]:
		var a:=Vector2(line[0],line[1])
		var b:=Vector2(line[2],line[3])
		var n:=ceili(a.distance_to(b)/.35)
		for i in n:
			var v:=a.lerp(b,float(i)/n)
			plant(w._ground_point(v.x,v.y),.5+.15*sin(i*.36)+r.randf()*.25,i)
	# Plant the verge outside the paved turning and access envelopes.
	for pair in [[-26.6,5.9,-29.3,6.4],[-34,10,-34.1,15],[-21.8,2.45,-18.45,2.4],[-19.8,8.3,-18.3,8.9],[-8.9,-2.1,-9.6,4.6]]:
		var a:=Vector2(pair[0],pair[1])
		var b:=Vector2(pair[2],pair[3])
		var count:=ceili(a.distance_to(b)/.35)
		for i in count:
			var v:=a.lerp(b,float(i)/count)
			plant(w._ground_point(v.x,v.y),r.randf_range(.38,.69),i)
	for i in 37:
		var z:float=-69+i*2.6
		var x:=r.randf_range(-82,-59)
		var h:=r.randf_range(5.5,13.)
		for j in 3:
			var p:Vector3=w._ground_point(x+j*3.4,z+sin(i+j)*2.)
			var height:=h+j*.8
			k.piece(p+Vector3.UP*height*.28,Vector3(.37,height*.6,.37),Color("#604930"),"bark",Basis.IDENTITY,"trunk",146)
			for m in 7:
				var offset:=Vector3.RIGHT.rotated(Vector3.UP,m*2.4+i)*(.18-.014*m)
				offset.y=.48+.046*m
				var shade:=Color("#415d2f").lightened(.026*((m+i)%6))
				k.piece(p+offset*height,Vector3(.28,.31,.3)*height,shade,"leaf",Basis(Vector3.UP,i+m),"round",175)
	fence(Vector2(-44,19),Vector2(-44,33))
	fence(Vector2(-44,33),Vector2(-26,33))
	for i in 3300:
		var pos:=Vector2(r.randf_range(-46,-24),r.randf_range(18,35))
		var edge:=(pos-Vector2(-35,26)).abs()
		if edge.x<6.25 and edge.y<4.2: continue
		if pos.y<22 and pos.x>-35: continue
		var h:=r.randf_range(.045,.21)
		var p:Vector3=w._ground_point(pos.x,pos.y)
		k.piece(p,Vector3(.35,h,.35),Color("#98ab52").darkened(r.randf()*.48),"grass",Basis(Vector3.UP,i),"tuft",29)
		if i%13==0: k.piece(p+Vector3.UP*h,Vector3.ONE*.07,Color("#ffd561"),"leaf",Basis.IDENTITY,"bloom",20)

	entrance_garden()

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
	k.piece(p+Vector3.UP*h*.46,Vector3(.64,h,.69),shade.darkened(.35),"leaf",Basis.IDENTITY,"round",72)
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
			k.piece(tip,Vector3(.117,.101,.114)*h,shade.darkened(.38),"leaf",Basis.IDENTITY,"round",154)
			for t in 8:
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
	for pair in [[-12.4,-66,-13.1,-54],[-13.1,-54,-14,-39],[-14.8,-29,-15.36,-22],[1.2,-88,8.6,-90],[8.6,-90,15,-97]]:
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
	for v in [Vector2(7.7,-67.3),Vector2(-17.7,-62)]:
		crown(v,r.randf_range(5.5,8.6))
