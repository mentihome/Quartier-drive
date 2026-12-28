extends RefCounted

var w
var k
var rng:=RandomNumberGenerator.new()
const BARK:=Color("#71442a")

func build(world,kit,corridor):
	w=world
	k=kit
	rng.seed=742
	k.meshes["tuft"]=tuft()
	k.meshes["sprig"]=sprig()
	k.meshes["fir"]=conifer()
	hills()
	preload("res://world/summer/garden.gd").new().build(w,k)
	for v in [Vector2(25,-42),Vector2(25,-20),Vector2(22,5),Vector2(23,26)]:
		tree(v.x,v.y,rng.randf_range(5.4,7.3))
	for i in 460:
		var v:=Vector2(rng.randf_range(38,145),rng.randf_range(-59,110))
		if sin(v.x*.089)+cos(v.y*.114)<-.35: continue
		fir(w._ground_point(v.x,v.y),rng.randf_range(6,15))
	for i in 4:
		var start:=Vector2(-9-i*.8,-51+i*22)
		for j in 28:
			var p:=start+Vector2(.37,-.108)*j
			if j<6 or i==1:
				bush(p,i)
		for j in 12:
			bush(start+Vector2(-.03*j,.48*j+8),i)
	for j in 17:
		bush(Vector2(-.1+j*.49,-85.4),j%3)
	for j in 34:
		if absf(9-j*.57)>1.65: bush(Vector2(-16.3,-1-j*.57),j%4)
	for i in 11500:
		var x:=rng.randf_range(-56,26)
		var z:=rng.randf_range(-87,40)
		var lane:=-12.88-.051*z
		if absf(x-lane)<1.78 or (z < -62 and x>-13): continue
		if x>lane and fposmod(z+54.9+(x-lane)*.294+1.8,22)<4: continue
		if x>-19 and x<20 and z>8 and z<21: continue
		if x<-12 and z>-12 and z<24 and corridor.on_path(Vector2(x,z)): continue
		var h:=rng.randf_range(.08,.28)
		if absf(x+45)<9 and absf(z+10)<13: continue
		if x>-44 and x<-17 and z>-10 and z<34: h*=.35
		k.piece(w._ground_point(x,z),Vector3(.43,h,.43),Color("#9eb846").darkened(rng.randf()*.3),"grass",Basis(Vector3.UP,rng.randf()*TAU),"tuft",32)
		if i%22==0 and h>.14:
			k.piece(w._ground_point(x,z,h),Vector3(.066,.045,.066),Color("#ffe291"),"leaf",Basis.IDENTITY,"round",25)

	woodland()
	# Small stands along the outer meadow and forest edge.
	for i in 190:
		var x:=rng.randf_range(29,62)
		var z:=rng.randf_range(-113,-58)
		if sin(x*.23)+cos(z*.32)>-.24:
			fir(w._ground_point(x,z),rng.randf_range(6.,13.))

func tuft() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 14:
		var a:=Vector3(rng.randf()-.5,0,rng.randf()-.5)
		var side:=Vector3.RIGHT.rotated(Vector3.UP,rng.randf()*TAU)*.05
		for v in [a,a+side,a*1.2+Vector3.UP*rng.randf_range(.45,1.)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(v)
	return st.commit()

func bush(pos:Vector2,index:int):
	var p:Vector3=w._ground_point(pos.x,pos.y)
	var h:=rng.randf_range(.48,.87)
	k.piece(p+Vector3.UP*h*.43,Vector3(.92,h,.87),Color("#809e41"),"leaf",Basis(Vector3.UP,pos.x),"shrub")
	for i in 7:
		var a:=p+Vector3(rng.randf()*.68-.34,h*.79+rng.randf()*.22,rng.randf()*.6-.3)
		var flower:Color=[Color("#f4bbac"),Color("#f5e7ca"),Color("#e45d80"),Color("#b494e4")][index]
		k.piece(a,Vector3(.175,.175,.175),flower,"leaf",Basis.IDENTITY,"bloom",40)
	k.piece(p+Vector3(-.37,.06,.14),Vector3(.28,.23,.36),Color("#938a7c"),"gravel",Basis.IDENTITY,"round",46)

func tree(x:float,z:float,h:float):
	var p:Vector3=w._ground_point(x,z)
	var fork:=p+Vector3.UP*h*.32
	k.piece((p+fork)*.5,Vector3(.096,.33,.096)*h,BARK,"timber",Basis.IDENTITY,"trunk",175)
	for i in 6:
		var v:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/6)
		k.bar(p+Vector3.UP*h*.078,p+v*h*.086,.029*h,BARK,"timber",50)
	for i in 13:
		var a:=i*2.4
		var out:=Vector3(cos(a),0,sin(a))
		var limb:=fork+(out*.15+Vector3.UP*.13)*h
		var tip:=limb+(out*rng.randf_range(.02,.23)+Vector3.UP*rng.randf_range(.07,.4))*h
		k.bar(fork,limb,.035*h,BARK,"timber",175)
		k.bar(limb,tip,.021*h,BARK,"timber",175)
		var tone:=Color("#78983f").darkened(rng.randf()*.37)
		k.piece(tip,Vector3(.34,.26,.34)*h,tone,"leaf",Basis.IDENTITY,"round",175)
		for j in 27:
			var v:=Vector3(rng.randf()-.5,rng.randf()-.5,rng.randf()-.5).normalized()
			var q:=tip+v*Vector3(.21,.15,.21)*h
			k.piece(q,Vector3(.19,.17,.19)*h,tone.lightened(rng.randf()*.14),"leaf",Basis(Vector3.UP,a+j),"sprig",70)

func fir(p:Vector3,h:float):
	k.piece(p+Vector3.UP*h*.3,Vector3(.42,.6*h,.42),BARK,"timber",Basis.IDENTITY,"trunk",330)
	var shade:=Color("#294e3e").lerp(Color("#526c36"),.5+.45*sin(p.z*1.47))
	k.piece(p,Vector3(h,h,h),shade,"leaf",Basis(Vector3.UP,p.x),"fir",410)

func elevation(x:float,z:float) -> float:
	var blend:=smoothstep(250,510,maxf(absf(x),absf(z)))
	var base:float=w._height(x,z)
	var hill:=58+37*sin(x*.009+sin(z*.011))+18*cos(z*.018)+9*sin(x*.024+z*.013)+5*cos(x*.037-z*.021)
	return lerpf(base,hill,blend)

func hills():
	# Procedural scenery outside the licensed 500 m square.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(-910,910,20):
		for z in range(-910,910,20):
			if maxi(absi(x+10),absi(z+10))<250: continue
			for v in [Vector2(0,0),Vector2(20,0),Vector2(0,20),Vector2(20,0),Vector2(20,20),Vector2(0,20)]:
				var px:float=x+v.x
				var pz:float=z+v.y
				var y:=elevation(px,pz)
				if maxf(absf(px),absf(pz))==250: y-=.24
				st.set_color(Color("#496637") if sin(px*.034)+cos(pz*.053)>.66 else Color("#95a753"))
				st.add_vertex(Vector3(px,y,pz))
	# Join the 10 m survey edge to the 20 m horizon mesh, including odd samples.
	for edge in 4:
		for i in range(-250,250,20):
			var a:=Vector2(i,250).rotated(edge*PI*.5).round()
			var b:=Vector2(i+20,250).rotated(edge*PI*.5).round()
			var c:=(a+b)*.5
			var left:Vector3=w._ground_point(a.x,a.y)
			var mid:Vector3=w._ground_point(c.x,c.y)
			var right:Vector3=w._ground_point(b.x,b.y)
			var low:=left-Vector3.UP*.24
			var end:=right-Vector3.UP*.24
			st.set_color(Color("#597235"))
			for v in [left,mid,low,low,mid,end,mid,right,end]: st.add_vertex(v)
	st.generate_normals()
	var mesh:=MeshInstance3D.new()
	mesh.mesh=st.commit()
	mesh.material_override=k.material("meadow")
	k.add_child(mesh)
	for i in 1600:
		var x:=rng.randf_range(-605,605)
		var z:=rng.randf_range(-605,605)
		if maxf(absf(x),absf(z))<275: continue
		var p:=Vector3(x,elevation(x,z),z)
		if sin(x*.034)+cos(z*.053)>.55:
			for j in 3:
				var q:=p+Vector3(j*7+sin(z)*5.,0,sin(x+j)*11.)
				q.y=elevation(q.x,q.z)-1
				k.piece(q,Vector3.ONE*(13.+4.*cos(z+j)),Color("#34553b"),"leaf",Basis(Vector3.UP,x),"fir",790)
		elif i%18==0:
			k.piece(p,Vector3(17,15,10),Color("#ebd5ae"),"lime",Basis.IDENTITY,"box",780)
			for s in [-1,1]:
				k.piece(p+Vector3(0,8,s*3),Vector3(20,1,7),Color("#80432f"),"clay",Basis(Vector3.RIGHT,s*.47),"box",780)

func sprig() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 24:
		var angle:=i*2.4
		var dir:=Vector3(cos(angle),rng.randf_range(-.9,.9),sin(angle)).normalized()
		var center:=dir*rng.randf_range(.16,.51)
		var edge:=dir.cross(Vector3.UP)*.072
		var tip:=dir*.18+Vector3.UP*rng.randf_range(-.12,.15)
		for point in [-edge,tip,edge,-edge,edge,-tip]:
			st.set_normal((dir+Vector3.UP).normalized())
			st.add_vertex(center+point)
	return st.commit()


func conifer() -> ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for level in 5:
		var radius:=.215-level*.032
		var y:=.14+level*.154
		for i in 12:
			var tips:=[Vector3.UP*(y+.26)]
			for j in [i,i+1]:
				var a:float=j*TAU/12.+level*.68
				var spread:=radius*(1. if j%2==0 else .63)
				tips.append(Vector3(cos(a)*spread,y+.042*(j%2),sin(a)*spread))
			for v in tips:
				st.set_color(Color.WHITE.darkened(.06*(4-level)))
				st.set_normal(Vector3(v.x,.15,v.z).normalized())
				st.add_vertex(v)
	return st.commit()

# Low-detail broadleaf trees for the hills beyond the survey. Keep the
# distant tree line in large MultiMesh cells instead of one node per copse.
func woodland():
	var r:=RandomNumberGenerator.new()
	r.seed=18511
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 3:
		for col in 6:
			for corner in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
				var angle:float=(col+corner.x)*TAU/6.
				var lat:float=(row+corner.y)*PI/3.
				var axis:=Vector3(cos(angle)*sin(lat),cos(lat),sin(angle)*sin(lat))
				mesh.set_color(Color.WHITE*(.71+.28*axis.y))
				mesh.set_normal((axis+Vector3.UP*.51).normalized())
				mesh.add_vertex(Vector3.UP*.36+axis*Vector3(.385,.48,.385))
	k.meshes["grove"]=mesh.commit()
	for i in 620:
		var x:=r.randf_range(-600.,600.)
		var z:=r.randf_range(-600.,600.)
		if maxf(absf(x),absf(z))<300.: continue
		if sin(x*.034)+cos(z*.053)<.24: continue
		for j in 17:
			var v:=Vector2(x,z)+Vector2.from_angle(r.randf()*TAU)*r.randf_range(2.,33.)
			var p:=Vector3(v.x,elevation(v.x,v.y)-1.4,v.y)
			var height:=r.randf_range(8.,17.)
			var tint:=Color("#244a38").lerp(Color("#799344"),r.randf()*.74)
			k.piece(p,Vector3.ONE*height,tint,"leaf",Basis(Vector3.UP,v.y),"grove",790)
