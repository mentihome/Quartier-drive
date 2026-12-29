extends RefCounted

# The path runs outside the four uphill survey corners. The matching wear
# mask in surface.gdshader is painted directly on the existing playable mesh.
static func trail(z:float)->float:
	return 19.3+.16*maxf(-z-7.,0.)

func build(w,k):
	var rng:=RandomNumberGenerator.new()
	rng.seed=3021
	for z in range(-56,26):
		var a:Vector3=w._ground_point(trail(z)+1.36,z)
		var b:Vector3=w._ground_point(trail(z+1)+1.36,z+1)
		var mid:Vector3=(a+b)*.5
		var frame:=Basis.looking_at((a-b).slide(Vector3.UP))
		frame.z.y=(b.y-a.y)/(b-a).slide(Vector3.UP).length()
		var h:=.41*smoothstep(0.,4.,minf(z+56,25-z))
		if h>.0:
			w.detail.solids.box(Vector2(mid.x,mid.z),Vector3(.46,h+.05,1.02),frame.get_euler().y)
			k.piece(mid+Vector3.UP*(h*.5-.08),Vector3(.45,h+.16,1.019),Color.WHITE,"masonry",frame,"box",95)
			# Taper the grassy cap back into the rising bank.
			var shoulder:=frame
			shoulder.x.y=(w._height(mid.x+1.58,mid.z)-mid.y-h-.05)/1.36
			k.piece(mid+Vector3.UP*(h-.071)+shoulder.x*.9,Vector3(1.37,.14,1.019),Color("#789345"),"meadow",shoulder,"box",95)
			for j in 3:
				var top:=mid+frame.z*((j-1)*.33)+Vector3.UP*h
				k.piece(top,Vector3(.52,.083,.39),Color("#647131"),"grass",frame,"round",35)
				k.piece(top,Vector3(.63,rng.randf_range(.29,.62),.57),Color("#abb450"),"grass",Basis(Vector3.UP,z+j),"Fescue",24)
		if z%2==0:
			k.piece(w._ground_point(trail(z)-1.09,z),Vector3(.68,.52,.68),Color("#969937"),"grass",Basis(Vector3.UP,z),"Sedge",26)
	# Open ends face the lane. Leave the grass path and all doors clear.
	for offset in [Vector2(0,0),Vector2(2.55,-23.5)]:
		var corner:Vector2=Vector2(16.8,12)+offset
		for delta in [Vector2(-7,0),Vector2(0,-7)]:
			fence(w,k,corner,corner+delta,rng)
		var bed:=corner-Vector2(2,2.1)
		w.detail.solids.box(bed,Vector3(2.14,1.,1.25))
		var pos:Vector3=w._ground_point(bed.x,bed.y,.03)
		var tilt:=Basis(Vector3.BACK,atan((w._height(bed.x+1,bed.y)-w._height(bed.x-1,bed.y))*.5))
		k.piece(pos,Vector3.ONE,Color("#577471"),"lime",tilt,"EmmeBedRail",55)
		k.piece(pos,Vector3.ONE,Color.WHITE,"porch_glass",tilt,"EmmeBedPane",43)
		for j in 3:
			var x:=corner.x-4.1-j*1.07
			w.detail.solids.box(Vector2(x,corner.y-3),Vector3(.94,.35,4.12))
			var p:Vector3=w._ground_point(x,corner.y-3,.07)
			k.piece(p,Vector3(.84,.18,4.1),Color("#926445"),"gravel",tilt,"box",51)
			for sign_x in [-1,1]:
				k.piece(p+tilt.x*.43*sign_x,Vector3(.05,.24,4.14),Color("#906b46"),"timber",tilt,"box",45)
			for i in 9:
				k.piece(p+Vector3(0,.08,i*.44-1.78),Vector3(.54,.46,.55),Color("#79893a"),"leaf",Basis(Vector3.UP,i*1.44),"Privet",30)
	var wire:=ShaderMaterial.new()
	wire.shader=preload("res://world/homes/wire.gdshader")
	k.tree_materials["trellis"]=wire
	var mesh:=QuadMesh.new()
	k.meshes["GardenWire"]=mesh
	w.detail.solids.rail(Vector2(17.9,14),Vector2(17.9,26),.062,1.)
	var previous:Vector3
	for i in 7:
		var foot:Vector3=w._ground_point(17.9,14.+i*2)
		k.piece(foot+Vector3.UP*.48,Vector3(.055,1.09,.055),Color("#828887"),"lime",Basis.IDENTITY,"box",42)
		if i>0:
			var plane:=Basis(Vector3.UP,-PI*.5)
			plane.x.y=(foot.y-previous.y)*.5
			k.piece((foot+previous)*.5+Vector3.UP*.5,Vector3(2,.94,1),Color.WHITE,"trellis",plane,"GardenWire",26)
			k.bar(previous+Vector3.UP*.98,foot+Vector3.UP*.98,.022,Color("#9e9d95"),"lime",42)
		previous=foot
	for i in 22:
		var z:=14.+i*.56
		var x:=17.38+.28*sin(z)
		var r:=rng.randf_range(.27,.69)
		if i%7<4:
			k.piece(w._ground_point(x,z,-.08),Vector3(r,.36*r,r),Color("#dbd4c2"),"fieldstone",Basis(Vector3.UP,z),["RockA","RockB","RockC"][i%3],65)
		k.piece(w._ground_point(x+.38,z),Vector3(1.,r*1.8,.95),Color("#b4bc68"),"grass",Basis(Vector3.UP,i),"Sedge",32)
		if i%7>=4:
			k.piece(w._ground_point(x,z),Vector3(1.1,1.15+r,1.1),Color("#889953"),"leaf",Basis(Vector3.UP,z),"Privet",38)

func fence(w,k,a:Vector2,b:Vector2,rng:RandomNumberGenerator):
	w.detail.solids.rail(a,b,.12,.99)
	var dir:=(b-a).normalized()
	var rot:=Basis(Vector3.UP,-dir.angle())
	var wood:=Color("#bfaa8c")
	var last:Vector3
	for i in 43:
		var p:=a.lerp(b,i/42.)
		var point:Vector3=w._ground_point(p.x,p.y)
		if i%14==0:
			k.piece(point+Vector3.UP*.47,Vector3(.112,1.09,.11),wood,"timber",rot,"box",65)
			if i>0:
				for h in [.23,.69]:
					k.bar(last+Vector3.UP*h,point+Vector3.UP*h,.065,wood,"timber",63)
			last=point
		else:
			var h:=rng.randf_range(.83,.96)
			var board:=rot*Basis(Vector3.BACK,rng.randf_range(-.04,.04))
			k.piece(point+Vector3.UP*h*.5+rot.z*.051,Vector3(.104,h,.037),wood*rng.randf_range(.72,1.14),"timber",board,"box",54)
