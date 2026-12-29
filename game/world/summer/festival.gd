extends RefCounted
# Additional dressing for existing interactions. No inventory or mission state here.
const OAK:=Color("#a16637")
const IRON:=Color("#354244")
const LINEN:=Color("#ffedc8")
const RED:=Color("#bd4740")
const LIGHT:=Color("#ffcb76")
var kit
var world
var resting_food:Node3D
var till:Node3D
var ramp_entry: Vector2
var turning_point: Vector2

func setup(w,k):
	world=w
	kit=k
	var drum:=CylinderMesh.new()
	drum.height=1
	drum.radial_segments=24
	kit.meshes["drum"]=drum

func kettle(p:Vector3):
	var shell:=preload("res://world/summer/kettle.glb").instantiate()
	kit.add_child(shell)
	shell.position=p
	for part in shell.get_children():
		part.visibility_range_end=65. if part.name=="Enamel" else 39.
		if part.name=="Grip":
			part.material_override=kit.material("timber",OAK)
			continue
		var mat:=StandardMaterial3D.new()
		mat.albedo_color={"Steel":Color("#acafad"),"Enamel":Color("#334146"),"Vent":Color("#171310")}[String(part.name)]
		mat.roughness=.31 if part.name=="Steel" else .24
		mat.metallic=.75 if part.name=="Steel" else .22
		if part.name=="Enamel":
			mat.albedo_color=Color("#1e292b")
			mat.roughness_texture=kit.DATA.lime
			mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_ALPHA
			mat.uv1_triplanar=true
			mat.roughness=.4
		mat.clearcoat_enabled=part.name=="Enamel"
		mat.clearcoat=.51
		part.material_override=mat
	var grate:=preload("res://world/summer/grill_table.gd").new()
	kit.add_child(grate)
	grate.name="Grate"
	grate.position=p
	grate.setup_grate()
	var skewers:=preload("res://world/summer/grill_table.gd").new()
	kit.add_child(skewers)
	skewers.position=p
	skewers.set_resting()
	resting_food=skewers
	# Each foot ends on the surveyed slope and enters its GLB socket.
	for i in 3:
		var d:=Vector3.RIGHT.rotated(Vector3.UP,i*TAU/3)
		var foot:=p+d*.39
		kit.bar(world._ground_point(foot.x,foot.z),p+d*.225+Vector3.UP*.48,.047,IRON)

func projector_screen(p:Vector3):
	for side in [-1,1]:
		var leg:Vector3=p+Vector3.RIGHT*side*1.84
		kit.bar(leg,leg+Vector3.UP*2.7,.095,IRON)
		kit.bar(leg+Vector3.UP*.76,leg+Vector3.BACK*.6,.068,IRON)
		kit.piece(p+Vector3(0,1.6+side*1.04,0),Vector3(3.74,.095,.13),IRON)
	kit.piece(p+Vector3.UP*1.6,Vector3(3.61,2,.077),Color("#b4af9f"))
	# Fold-out projector shelf, clear of the trunk and letter.
	var shelf:Vector3=world._ground_point(p.x,p.z+3.65)
	for side in [-1,1]:
		kit.bar(shelf+Vector3(side*.31,0,0),shelf+Vector3(side*.31,.83,0),.055,IRON)
	kit.piece(shelf+Vector3.UP*.83,Vector3(.87,.058,.51),OAK,"timber")
	kit.piece(shelf+Vector3.UP*.94,Vector3(.42,.16,.32),IRON)
	kit.piece(shelf+Vector3(.11,.95,-.17),Vector3(.115,.08,.115),Color("#678ea7"),"glass",Basis(Vector3.RIGHT,PI/2),"drum")

var cart_sign:Label3D
var cart_light:OmniLight3D

func cart(p:Vector3):
	kit.material("gravel_stand").set_shader_parameter("stand_origin",Vector3(p.x,p.z,1.))
	# The hardstand follows the bank. Keep the player's ground collision.
	for i in 7:
		for j in 5:
			var q:Vector3=world._ground_point(p.x+(i-3)*.42,p.z+(j-2)*.39)
			kit.piece(q-Vector3.UP*.038,Vector3(.419,.125,.389),Color.WHITE,"gravel_stand",Basis.IDENTITY,"box",65)
	var sign:=Label3D.new()
	sign.text="G L A C E"
	cart_sign=sign
	sign.font_size=29
	sign.modulate=LINEN
	sign.position=p+Vector3(0,.79,.424)
	sign.visibility_range_end=36
	kit.add_child(sign)
	cart_light=kit.light(p+Vector3.UP*1.59,1.15)

# Shared with both the rehearsal and the C08 hand targets.
func mic_base(p:Vector3,side:int)->Vector3:
	return p+Vector3(side*.87,.64,-.6)

func platform(p:Vector3,large:bool):
	install_ramp(p)
	preload("res://world/summer/dusk.gd").stage(kit,p)
	apron(p,large)
	# The story creates its two solid wing blocks. Cap them at their local elevations.
	if large:
		for side in [-1,1]:
			var wing:Vector3=world._ground_point(p.x+side*4,p.z)
			for j in 18:
				kit.piece(wing+Vector3(0,.81,(j-8.5)*.2),Vector3(3,.045,.19),OAK,"ShowDeck")
			# Skirt all four edges, including the small step up from the main deck.
			for edge in [-1,1]:
				for i in 15:
					kit.piece(wing+Vector3((i-7)*.2,.39,edge*1.811),Vector3(.198,.84,.032),OAK,"ShowDeck")
				for i in 18:
					kit.piece(wing+Vector3(edge*1.511,.39,(i-8.5)*.2),Vector3(.032,.84,.198),OAK,"ShowDeck")
			kit.piece(wing+Vector3(0,3.18,0),Vector3(3,.17,4.05),OAK,"timber")
			for z in [-1.6,1.6]:
				kit.piece(wing+Vector3(side*1.39,1.9,z),Vector3(.14,2.52,.14),OAK,"timber")
	# A festoon sags between the load-bearing posts. Keep the singers visible.
	var last:=p+Vector3(-2.35,3.04,-1.84)
	for i in range(1,17):
		var t:=float(i)/16.
		var q:=p+Vector3(4.7*t-2.35,3.04-.22*sin(t*PI),-1.84)
		kit.bar(last,q,.014,IRON,"lime",31)
		if i<16:
			kit.bar(q,q-Vector3.UP*.068,.038,IRON,"lime",31)
			kit.piece(q-Vector3.UP*.104,Vector3(.078,.098,.078),LIGHT,"bulb",Basis.IDENTITY,"round")
		last=q
	# Match the skirt to the deck along the exposed side behind the rail.
	for side in [-1,1]:
		for i in 17:
			var board:=p+Vector3(2.51*side,.282,(i-8)*.208)
			kit.piece(board,Vector3(.048,.604,.201),OAK.darkened(.035*(i%4)),"timber",Basis.IDENTITY,"box",68)
	# A physical till on a trestle table for C09/C10. No parallel wallet.
	var desk:Vector3=world._ground_point(-32,8)
	for x in [-.75,.75]:
		for side in [-1,1]:
			kit.bar(desk+Vector3(x,0,side*.34),desk+Vector3(x,.8,-side*.34),.071,IRON)
	kit.piece(desk+Vector3.UP*.81,Vector3(1.96,.1,.86),OAK,"timber")
	till=Node3D.new()
	kit.add_child(till)
	till.position=desk+Vector3.UP*.96
	world.detail.shape(till,Vector3.ZERO,Vector3(.52,.22,.39),Color("#275e60"),false)
	world.detail.shape(till,Vector3.UP*.11,Vector3(.54,.035,.41),Color("#468988"),false)
	world.detail.shape(till,Vector3(0,.02,-.2),Vector3(.29,.04,.04),LINEN,false)
	world.detail.shape(till,Vector3(0,.02,.2),Vector3(.08,.085,.03),LIGHT,false)
	world.detail.shape(till,Vector3(0,.146,0),Vector3(.2,.034,.06),IRON,false)
	kit.piece(desk+Vector3(.55,.89,0),Vector3(.29,.05,.4),LINEN)

func install_ramp(p:Vector3):
	# Access from the left of the steps. Keep the stage interaction point free.
	# Align the top face (half the 90 mm slab above its axis) with
	# the gravel at the foot and the visible decking 628 mm up.
	var start:Vector3=world._ground_point(p.x-1.69,p.z-5.45)
	var end:=p+Vector3(-1.69,.583,-1.79)
	# Allow room to line up before the rails, and turn only on the deck.
	ramp_entry = Vector2(start.x, start.z - .71)
	turning_point = Vector2(end.x, end.z + 1.41)
	var axis:=(end-start).normalized()
	var rot:=Basis.looking_at(axis)
	var ramp:=StaticBody3D.new()
	var collision:=CollisionShape3D.new()
	var box:=BoxShape3D.new()
	box.size=Vector3(1.15,.09,start.distance_to(end))
	collision.shape=box
	ramp.add_child(collision)
	ramp.transform=Transform3D(rot,(start+end)*.5)
	world.add_child(ramp)
	for i in 24:
		var q:=start.lerp(end,(i+.5)/24.)
		kit.piece(q,Vector3(1.15,.085,start.distance_to(end)/24.-.006),OAK.lightened(.035*(i%4)),"ShowDeck",rot)
	for side in [-1,1]:
		var offset:=Vector3(side*.56,.8,0)
		kit.bar(start+offset,end+offset,.06,OAK)
		# Stop the capsule on the existing handrail before it rides the
		# outside edge of the ramp when approaching the steps sideways.
		var rail:=CollisionShape3D.new()
		var beam:=BoxShape3D.new()
		beam.size=Vector3(.06,.06,box.size.z)
		rail.shape=beam
		rail.position=rot.inverse()*offset
		ramp.add_child(rail)
		for i in 5:
			var q:=start.lerp(end,i*.25)+offset
			kit.bar(q,world._ground_point(q.x,q.z,-.07),.068,OAK)
			kit.piece(q+Vector3.UP*.06,Vector3(.09,.12,.09),LIGHT,"bulb",Basis.IDENTITY,"round")

func apron(p:Vector3,large:bool):
	for i in 23:
		kit.piece(p+Vector3((i-11)*.215,.295,-1.83),Vector3(.208,.59,.064),OAK.darkened(.045*(i%4)),"ShowDeck")
	if large:return
	for side in [-1,1]:
		for z in [-1.58,1.55]:
			var edge:=p+Vector3(side*2.35,2.18,z)
			kit.bar(edge,edge+Vector3(0,.86,-z*.57),.11,OAK)
	for i in 4:
		var q:=p+Vector3(1.72,2.28,-1.62+i*.83)
		kit.bar(q,q+Vector3.UP*.77,.018,IRON)
		kit.piece(q,Vector3(.26,.34,.26),LIGHT,"bulb",Basis.IDENTITY,"round")
		for j in 5:
			kit.piece(q+Vector3.UP*(j-2)*.055,Vector3(.268,.014,.268),OAK,"timber",Basis.IDENTITY,"drum")

# Add each earned layer once. None of this dressing blocks the ramp or stairs.
var program_tier:=0

func dress_show(p:Vector3,tier:int):
	if tier<=program_tier:return
	if program_tier<1:
		for i in 17:
			var x:=(i-8)*.31
			var point:=p+Vector3(x,3.09,-2.08)
			kit.piece(point,Vector3(.3,.49,.08),[LINEN,RED,Color("#13b1ae")][i%3],"lime",Basis(Vector3.RIGHT,PI),"pine")
	if program_tier<2 and tier>=2:
		for side in [-1,1]:
			for i in 12:
				kit.piece(p+Vector3(side*2.36,1.+.16*i,-1.72),Vector3(.105,.105,.105),LIGHT if i%2 else LINEN,"bulb",Basis.IDENTITY,"round")
	if tier==3:
		for i in 27:
			var height:=.35+1.1*absf(sin(i*1.05))+.38*sin(i*.45)
			kit.piece(p+Vector3((i-13)*.16,1.05+height*.5,1.52),Vector3(.1,height,.07),[Color("#67dfbf"),Color("#f57997"),LIGHT][i%3],"bulb")
	program_tier=tier
	kit.flush()

func tables(points:Array):
	var source:=preload("res://world/summer/Picnic.glb").instantiate()
	var timber:=ShaderMaterial.new()
	timber.shader=preload("res://world/summer/picnic.gdshader")
	timber.set_shader_parameter("boards",preload("res://world/homes/fir_colour.png"))
	timber.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
	kit.tree_materials["PicnicFir"]=timber
	for key in ["Trestle","Rivet","Stoneware","Glaze"]:
		var mat:=StandardMaterial3D.new()
		mat.vertex_color_use_as_albedo=true
		mat.metallic=.69 if key in ["Trestle","Rivet"] else 0.
		mat.roughness=.44 if key=="Trestle" else .24
		kit.tree_materials[key]=mat
	var palette:={"PicnicFir":Color.WHITE,"Rivet":Color("#b5ab90"),"Trestle":Color("#454341"),
		"Stoneware":Color("#c6b797"),"LampWick":LIGHT,"Glaze":RED}
	for part in source.get_children():
		var key:=String(part.name)
		kit.meshes[key]=part.mesh
		for i in points.size():
			var p:Vector3=world._ground_point(points[i].x,points[i].y)
			var colour:Color=[RED,Color("#367673"),Color("#97442c")][i%3] if key=="Glaze" else palette[key]
			var reach:=13 if key=="Rivet" else (24 if key in ["Stoneware","Glaze"] else 65)
			kit.piece(p,Vector3.ONE,colour,"bulb" if key=="LampWick" else key,Basis.IDENTITY,key,reach)
	source.free()
	for point in points:
		var p:Vector3=world._ground_point(point.x,point.y)
		var lamp:OmniLight3D=kit.light(p+Vector3(.49,1.03,.09),1.35)
		lamp.omni_attenuation=.74
		lamp.set_meta("diffuser",.19)
		# Adjustable lower tubes follow the local slope without tilting the dishes.
		for x in [-.8,.8]:
			for z in [-.82,-.39,.39,.82]:
				var foot:Vector3=world._ground_point(p.x+x,p.z+z)
				kit.bar(foot-Vector3.UP*.02,p+Vector3(x,.28,z),.045,Color("#454341"),"Trestle")
