extends RefCounted
# Additional dressing for existing interactions. No inventory or mission state here.
const OAK:=Color("#a16637")
const IRON:=Color("#354244")
const LINEN:=Color("#ffedc8")
const RED:=Color("#bd4740")
const LIGHT:=Color("#ffcb76")
var kit
var world

func setup(w,k):
	world=w
	kit=k
	var drum:=CylinderMesh.new()
	drum.height=1
	drum.radial_segments=24
	kit.meshes["drum"]=drum
	var bowl:=CylinderMesh.new()
	bowl.height=1
	bowl.bottom_radius=.27
	bowl.radial_segments=24
	kit.meshes["bowl"]=bowl

func kettle(p:Vector3):
	kit.piece(p+Vector3.UP*.64,Vector3(1.06,.42,1.06),IRON,"lime",Basis.IDENTITY,"bowl")
	kit.piece(p+Vector3.UP*.85,Vector3(.91,.04,.91),Color("#da6838"),"bulb",Basis.IDENTITY,"drum",35)
	for i in 3:
		var d:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3)
		var foot:=p+d*.39
		kit.bar(world._ground_point(foot.x,foot.z),p+d*.21+Vector3.UP*.51,.05,IRON)
	for i in range(-6,7):
		var width:=sqrt(.49*.49-pow(i*.073,2))
		var a:=p+Vector3(i*.073,.91,0)
		kit.bar(a-Vector3.BACK*width,a+Vector3.BACK*width,.02,IRON,"lime",35)
	for i in 4:
		kit.piece(p+Vector3(i*.156-.24,.96,.06*sin(i)),Vector3(.093,.1,.37),Color("#a74d27"),"lime",Basis(Vector3.RIGHT,PI*.5),"drum",30)
	for side in [-1,1]:
		kit.piece(p+Vector3(side*.56,.75,0),Vector3(.18,.055,.29),OAK,"timber")

func projector_screen(p:Vector3):
	for side in [-1,1]:
		var leg:Vector3=p+Vector3.RIGHT*side*1.84
		kit.bar(leg,leg+Vector3.UP*2.7,.095,IRON)
		kit.bar(leg+Vector3.UP*.76,leg+Vector3.BACK*.6,.068,IRON)
		kit.piece(p+Vector3(0,1.6+side*1.04,0),Vector3(3.74,.095,.13),IRON)
	kit.piece(p+Vector3.UP*1.6,Vector3(3.61,2,.077),LINEN)
	# Fold-out projector shelf, clear of the trunk and letter.
	var shelf:Vector3=world._ground_point(p.x,p.z+3.65)
	for side in [-1,1]:
		kit.bar(shelf+Vector3(side*.31,0,0),shelf+Vector3(side*.31,.83,0),.055,IRON)
	kit.piece(shelf+Vector3.UP*.83,Vector3(.87,.058,.51),OAK,"timber")
	kit.piece(shelf+Vector3.UP*.94,Vector3(.42,.16,.32),IRON)
	kit.piece(shelf+Vector3(.11,.95,-.17),Vector3(.115,.08,.115),Color("#678ea7"),"glass",Basis(Vector3.RIGHT,PI/2),"drum")

func cart(p:Vector3):
	for i in 13:
		kit.piece(p+Vector3(-.92,.63,(i-6)*.058),Vector3(.08,.96,.052),OAK,"timber")
	for i in 21:
		kit.piece(p+Vector3((i-10)*.082,.63,.411),Vector3(.074,.95,.047),Color("#50877c"),"timber")
	for i in 5:
		var q:=p+Vector3((i-2)*.32,1.28,0)
		kit.piece(q,Vector3(.285,.12,.34),IRON)
		var flavour:Color=[LINEN,RED,Color("#a4bb75"),Color("#74452c"),Color("#ecafc2")][i]
		kit.piece(q+Vector3.UP*.1,Vector3(.25,.14,.29),flavour,"lime",Basis.IDENTITY,"round",32)
	for i in 11:
		var fabric:=LINEN if i%2 else RED
		kit.piece(p+Vector3((i-5)*.2,2.17,.72),Vector3(.2,.27,.061),fabric,"lime",Basis.IDENTITY,"round")
	var sign:=Label3D.new()
	sign.text="G L A C E"
	sign.font_size=68
	sign.modulate=LINEN
	sign.position=p+Vector3(0,.75,.45)
	sign.visibility_range_end=36
	kit.add_child(sign)
	kit.light(p+Vector3.UP*1.96,4)

func platform(p:Vector3,large:bool):
	# The story creates its two solid wing blocks. Cap them at their local elevations.
	if large:
		for side in [-1,1]:
			var wing:Vector3=world._ground_point(p.x+side*4,p.z)
			for j in 18:
				kit.piece(wing+Vector3(0,.81,(j-8.5)*.2),Vector3(3,.045,.19),OAK,"timber")
			kit.piece(wing+Vector3(0,3.18,0),Vector3(3,.17,4.05),OAK,"timber")
			for z in [-1.6,1.6]:
				kit.piece(wing+Vector3(side*1.39,1.9,z),Vector3(.14,2.52,.14),OAK,"timber")
	for i in 23:
		var x:=(i-11)*.205
		kit.piece(p+Vector3(x,1.8,1.62),Vector3(.19,2.44,.086),OAK.darkened(.05*(i%4)),"timber")
		if i%2==0:
			kit.piece(p+Vector3(x,2.89,-1.84),Vector3(.13,.19,.13),LIGHT,"bulb",Basis.IDENTITY,"round")
	for side in [-1,1]:
		kit.bar(p+Vector3(side*2.35,2.33,-1.6),p+Vector3(side*1.64,3.05,-1.6),.13,OAK)
		var mic:=p+Vector3(side*.87,.64,-.6)
		kit.piece(mic,Vector3(.4,.065,.4),IRON,"lime",Basis.IDENTITY,"drum",42)
		kit.bar(mic,mic+Vector3.UP*1.5,.035,IRON)
		kit.bar(mic+Vector3.UP*1.5,mic+Vector3(0,1.57,.29),.069,IRON)
	# A physical till on a trestle table for C09/C10. No parallel wallet.
	var desk:Vector3=world._ground_point(-32,8)
	for x in [-.75,.75]:
		for side in [-1,1]:
			kit.bar(desk+Vector3(x,0,side*.34),desk+Vector3(x,.8,-side*.34),.071,IRON)
	kit.piece(desk+Vector3.UP*.81,Vector3(1.96,.1,.86),OAK,"timber")
	kit.piece(desk+Vector3.UP*.96,Vector3(.52,.22,.39),Color("#456457"))
	kit.piece(desk+Vector3(0,.98,-.2),Vector3(.29,.04,.04),LINEN)
	kit.piece(desk+Vector3(.55,.89,0),Vector3(.29,.05,.4),LINEN)
