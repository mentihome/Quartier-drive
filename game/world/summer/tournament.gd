extends RefCounted
# Trubschachen is the existing bus destination. Keep the playable rectangle
# shared with the home pitch and build the scenery only for the away match.
const WHITE:=Color("#fff6de")
const WOOD:=Color("#a76132")
const STEEL:=Color("#344849")
const WINE:=Color("#ac3026")
const GOLD:=Color("#ffc547")
const Trees=preload("res://world/oak/trees.gd")

static func build(k,game):
	Trees.forest(k)
	k.piece(Vector3(0,-.31,0),Vector3(160,.5,160),Color("#789751"),"meadow")
	k.piece(Vector3(0,-.11,0),Vector3(28,.18,33),Color("#cfb591"),"gravel")
	for i in 6:
		k.piece(Vector3(0,.007,-10+i*4),Vector3(14,.014,2.),Color("#69a962"),"meadow")
	var half:Vector2=game.Site.HALF
	line(k,-half.x,0,half.x,0)
	for j in 48:
		var a:=Vector2.from_angle(j*TAU/48)*2.
		var b:=Vector2.from_angle((j+1)*TAU/48)*2.
		line(k,a.x,a.y,b.x,b.y)
	for side in [-1,1]:
		var z:float=side*half.y
		line(k,half.x*side,-half.y,half.x*side,half.y)
		line(k,-half.x,z,half.x,z)
		line(k,-4,z-side*3,4,z-side*3)
		for edge in [-1,1]:
			line(k,4*edge,z,4*edge,z-side*3)
			var corner:=Vector3(edge*(half.x+.15),0,z)
			k.bar(corner,corner+Vector3.UP*1.34,.042,WHITE)
			k.piece(corner+Vector3(.21*edge,1.18,0),Vector3(.42,.3,.035),GOLD)
			var mast:=Vector3(edge*9.,0,z)
			k.bar(mast,mast+Vector3.UP*5.5,.14,STEEL)
			k.piece(mast+Vector3.UP*5.5,Vector3(1.62,.54,.31),STEEL)
			for j in 4:
				k.piece(mast+Vector3((j-1.5)*.38,5.5,-.17*side),Vector3(.32,.36,.08),WHITE,"bulb")
		for i in 28:
			var tone:=GOLD if i%2 else WINE
			k.piece(Vector3(side*8.14,.67,(i-13.5)*.88),Vector3(.065,.64,.86),tone)
		for j in 4:
			var x:float=side*(3.1+j*1.36)
			for end in [-1,1]:
				k.piece(Vector3(x,.62,end*12.74),Vector3(1.28,.62,.06),WINE if j%2 else GOLD)
		stand(k,side)
		for row in 2:
			for j in 11:
				var variation:=sin(j*6.72+row*3.7+side)
				var p:=Vector3((j-5)*5.+variation,0,side*(20.+row*8.+variation))
				if row==1:p=Vector3(p.z,0,p.x)
				k.piece(p,Vector3.ONE*(8.+variation*2.),Color.WHITE,"wide" if j%2 else "upright",Basis.IDENTITY,"edge",145)
		# A low hedge encloses the back of each goal.
		for i in 26:
			k.piece(Vector3(i-12.5,.53,side*16),Vector3(1.13,1.24,.98),Color("#406538").lerp(Color("#8ca64a"),sin(i*3.6)*.22+.35),"leaf")

static func line(k,x:float,z:float,u:float,v:float):
	k.bar(Vector3(x,.025,z),Vector3(u,.025,v),.074,WHITE,"lime")

static func stand(k,side:int):
	# Timber bleachers face the pitch, with a central flight of steps.
	for tier in 4:
		var x:=side*(10.3+tier*.94)
		var h:=.22+tier*.34
		k.piece(Vector3(x,h*.5,0),Vector3(.96,h,15.8),Color("#76604a"),"timber")
		k.piece(Vector3(x-.24*side,h+.04,0),Vector3(.42,.08,1.5),GOLD)
		for wing in [-1,1]:
			var seat:=Vector3(x,h+.32,wing*4.35)
			k.piece(seat,Vector3(.42,.11,6.88),WOOD,"timber")
			k.piece(seat+Vector3(.2*side,.23,0),Vector3(.07,.26,6.88),WINE if tier%2 else WOOD,"timber")
			for leg in [-3,0,3]:
				k.piece(seat+Vector3(0,-.18,leg),Vector3(.22,.36,.09),STEEL)
	for z in [-7.8,0,7.8]:
		var p:=Vector3(13.7*side,0,z)
		k.bar(p,p+Vector3.UP*3.6,.17,STEEL)
		k.bar(p+Vector3.UP*2.3,p+Vector3(-side*2.8,3.82,0),.13,STEEL)
	k.piece(Vector3(side*12.,3.86,0),Vector3(4.58,.13,16.22),Color("#395753"),"lime",Basis(Vector3.BACK,-.13*side))
	k.piece(Vector3(side*9.74,4.09,0),Vector3(.13,.32,16.26),WINE)
