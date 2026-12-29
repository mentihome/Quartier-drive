extends RefCounted
## The regular action button serves the cellar and each individual peg.
const Order=preload("res://scripts/linen_order.gd")
const Rack=preload("res://world/summer/wash_line.gd")
const DOOR:=Vector3(-85.25,181.,2.45)
const LAUNDRY:=Vector3(-90.,180.86,-1.9)
var g
var w
var line
var stack:Array
var shelf:MeshInstance3D
var moving:=-1
var side:=1.
var approach:=0.
var facing:=false
var elapsed:=0.
var taking:=false
var drawn:=-1
var item:Dictionary

func setup(game):
	g=game
	w=g.world
	line=w.detail.clothes
	assert(g.items.size()==Order.SLOT)
	g._make_item("linen","Korb mit Tüchern",LAUNDRY,Vector3(.45,.36,.34),Color.WHITE,"room0")
	item=g.items.back()
	item.done=true
	stack=Rack.load_basket(item.node.get_child(0),w.detail.kit)
	Rack.load_basket(g.items[1].node.get_child(0),w.detail.kit)
	g.items[1].size=item.size

func draw():
	var row:=Order.current(g)
	drawn=Order.now(g.summer.state)
	line.set_load(row,drawn,Order.DRY_MINUTES)
	item.done=row.is_empty()
	item.label.hide()
	for i in stack.size():
		stack[i].visible=not row.is_empty() and row.towels[i]<=0
	if is_instance_valid(shelf):shelf.visible=row.is_empty() or g.room_index!=row.home

func framing()->bool:
	return Order.assigned(g) and Order.current(g).place=="line" and near(line.position,1.92)

func goal()->Vector3:
	var row:=Order.current(g)
	return g.doors[row.home].pos if row.place=="back" else base()

func inventory()->String:
	var row:=Order.current(g)
	if row.is_empty():return "Wäsche · in den vier Häusern rechts zum Keller"
	var status:="zur Leine neben der Werkstatt"
	if row.place=="back":status="zurück in den Keller"
	if row.place=="line":
		var count:=0
		for n in row.towels:
			if n<0:count+=1
		var wet:=Order.remaining(row)
		status="Korb abholen" if count==4 else "%d/4 Tücher abgenommen"%count
		if wet>0:status="%d/4 Tücher aufgehängt"%(4-wet)
	return "Haus %d · %s · %s"%[row.home+1,w.profiles[row.role].name,status]

func room(home:int,p:Vector3):
	if home<0 or home>=Order.HOMES:return
	if not g.cellar:
		g._room_box(DOOR,Vector3(.11,2.,1.37),Color("#346768"))
		g._room_box(DOOR+Vector3(-.09,0,.45),Vector3(.12,.07,.18),Color("#d7bc70"))
		label(DOOR+Vector3(-.16,.53,0.),"Keller")
		return
	furnish(p)
	shelf=MeshInstance3D.new()
	g.room_root.add_child(shelf)
	shelf.position=LAUNDRY
	Rack.load_basket(shelf,w.detail.kit)
	label(LAUNDRY+Vector3.UP*.84,"Wäsche · Haus %d"%(home+1))
	draw()

# Reuse the neighbourhood materials and instanced meshes. Only the active
# cellar exists. Furniture collisions are the full size of each worktop.
func furnish(p:Vector3):
	var kit=w.detail.kit
	var root=g.room_root
	var steel:=Color("#8a9896")
	var mint:=Color("#426460")
	var ivory:=Color("#d9dacf")
	g._room_box(p+Vector3.UP*2.72,Vector3(10.2,.24,11.2),Color("#c2c6bf"),true)
	for x in [-2.8,0.,2.8]:
		g._room_box(p+Vector3(x,2.51,0.),Vector3(.12,.18,10.8),Color("#665d55"))
	for z in [-5.36,5.36]:
		g._room_box(p+Vector3(0,.067,z),Vector3(9.8,.134,.05),mint)
	for side in [-1.,1.]:
		g._room_box(p+Vector3(4.87*side,.49,0),Vector3(.04,.98,10.8),mint)
		g._room_box(p+Vector3(4.85*side,1.,0.),Vector3(.06,.042,10.8),ivory)
		var pipe=Rack.shape(root,p+Vector3(side*4.73,2.29,0.),Vector3(.08,10.8,.08),steel,kit,"drum")
		pipe.rotation.x=PI/2.
	var floor_panel=Rack.shape(root,p+Vector3.UP*.002,Vector3(9.8,.005,10.8),Color.WHITE,kit)
	var tiles:=ShaderMaterial.new()
	tiles.shader=preload("res://world/summer/linen_floor.gdshader")
	floor_panel.material_override=tiles
	for x in [-2.,0.,2.]:
		g._room_box(p+Vector3(x,1.87,-5.32),Vector3(1.35,.67,.08),mint)
		g._room_box(p+Vector3(x,1.87,-5.26),Vector3(1.26,.58,.046),Color("#aac7d2"))
		g._room_box(p+Vector3(x,1.87,-5.21),Vector3(.042,.58,.066),ivory)
		g._room_box(p+Vector3(x,1.55,-5.24),Vector3(1.46,.06,.34),ivory)
	var bench:=LAUNDRY-Vector3.UP*.52
	g._room_box(bench,Vector3(2.1,.67,.88),mint,true)
	var top=Rack.shape(root,bench+Vector3.UP*.34,Vector3(2.18,.08,.95),ivory,kit)
	top.material_override=kit.material("timber",Color("#bb8650"))
	for i in 4:
		var face:=bench+Vector3((i-1.5)*.515,.018,.445)
		g._room_box(face,Vector3(.498,.55,.03),Color("#69948d"))
		g._room_box(face+Vector3(0,.19,.034),Vector3(.22,.022,.046),Color("#d5b478"))
	for i in 3:
		var bottle:=bench+Vector3(.64+i*.142,.522,-.18+.048*(i%2))
		Rack.shape(root,bottle,Vector3(.109,.263,.109),[ivory,mint,Color("#d89c45")][i],kit,"drum")
		Rack.shape(root,bottle+Vector3.UP*.152,Vector3(.06,.055,.06),ivory,kit,"drum")
		Rack.shape(root,bottle,Vector3(.111,.096,.111),Color("#f5d8ae"),kit,"drum")
	var centre:=p+Vector3(-1.66,.55,-1.92)
	g._room_box(centre,Vector3(1.06,1.10,1.),ivory,true)
	g._room_box(centre+Vector3.UP*.55,Vector3(1.1,.06,1.04),steel)
	g._room_box(centre+Vector3(0,.40,.50),Vector3(.97,.125,.04),mint)
	g._room_box(centre+Vector3(-.22,.40,.528),Vector3(.39,.065,.024),ivory)
	for i in 3:
		var dial=Rack.shape(root,centre+Vector3(.085+.146*i,.4,.53),Vector3(.088,.063,.088),ivory,kit,"drum")
		dial.rotation.x=PI/2.
	for i in 3:
		var width:=.73-.08*i
		var rim=Rack.shape(root,centre+Vector3(0,-.085,.5+.025*i),Vector3(width,.04,width),[steel,ivory,mint][i],kit,"drum")
		rim.rotation.x=PI/2.
	Rack.shape(root,centre+Vector3(0,-.085,.562),Vector3(.52,.52,.092),Color("#577486"),kit,"round")

func label(at:Vector3,title:String):
	var l:=Label3D.new()
	l.position=at
	l.text=title
	l.font_size=37
	l.outline_size=9
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	g.room_root.add_child(l)

func floor_change():
	if g.held>=0 and g.held!=Order.SLOT:
		g.notify("Lege den Gegenstand zuerst im Zimmer ab.")
		return
	var outside:Vector3=g.return_point
	g.room_root.queue_free()
	g.enter_room(g.room_index,not g.cellar)
	g.return_point=outside
	if not g.cellar:w.player.position=DOOR+Vector3.LEFT*1.22

func choice(index:int,title:String)->Dictionary:
	return {"kind":"linen","index":index,"name":title}

func near(at:Vector3,reach:float)->bool:
	var delta:Vector3=w.player.global_position-at
	return Vector2(delta.x,delta.z).length()<reach

func action()->Dictionary:
	if g.zone!="outside":
		if g.room_index>=Order.HOMES:return {}
		if g.cellar:
			if near(LAUNDRY,1.25):return choice(-2,"Korb abgeben" if g.held==Order.SLOT else "Korb ansehen")
		elif near(DOOR,1.6):return choice(-1,"In den Keller")
		return {}
	if not Order.assigned(g) or not near(line.position,3.):return {}
	var row:=Order.current(g)
	if row.place=="out" and near(base(),1.1):return choice(-3,"Korb an die Leine stellen")
	if row.place!="line" or g.held>=0:return {}
	if Order.complete(row) and near(base(),1.1):return choice(-4,"Trockene Wäsche holen")
	var point:Vector3=w.player.position
	var i:=clampi(roundi((point.x+.1)/.7),0,3)
	if not near(line.point(i),.99):return {}
	var stamp:int=row.towels[i]
	if stamp<0:return {}
	if stamp==0:return choice(i,"Tuch %d aufhängen"%(i+1))
	var remain:=stamp-Order.now(g.summer.state)
	if remain>0:return choice(i,"Noch %d Spielmin. trocknen"%remain)
	return choice(i,"Tuch %d abnehmen"%(i+1))

func button(c:Dictionary)->String:
	if c.index==-1:return "Keller"
	if c.index<0:return "Korb"
	if moving>=0:return "…"
	var row:=Order.current(g)
	var stamp:int=row.towels[c.index]
	var wait:=stamp-Order.now(g.summer.state)
	if stamp==0:return "Hängen"
	return "%d Min."%wait if wait>0 else "Falten"

func base()->Vector3:
	return w._ground_point(-.96,-12.47,.21)

func accept():
	g.close_dialog()
	if not g.cellar or not Order.start(g,g.room_index,LAUNDRY):return
	draw()
	g.notify("Mit dem nassen Korb an die Leine neben der Werkstatt.")

func leave_at_home():
	g.close_dialog()
	if g.cellar and Order.leave_at_home(g,g.room_index,LAUNDRY):
		draw()
		g.notify("Der Korb steht wieder im Keller.")

func counter():
	var row:=Order.current(g)
	if row.is_empty():
		if not Order.ready(g,g.room_index):
			g.notify("Heute ist kein neuer Korb bereit.")
			return
		var note:="Häng vier Tücher neben der Werkstatt auf und bring sie trocken zurück. Bei Regen und nachts dauert es doppelt so lang."
		if g.room_index!=w.selected:note+=" Die Familie freut sich über deine Hilfe."
		g._open_dialog("Keller · Haus %d"%(g.room_index+1),note,[["Korb mitnehmen",accept]])
	elif row.home==g.room_index and row.place=="out" and g.held==Order.SLOT:
		g._open_dialog("Korb zurückstellen","Du kannst die Wäsche später wieder holen.",[["Korb hierlassen",leave_at_home]])
	elif row.home==g.room_index and Order.deliver(g,g.room_index,LAUNDRY):
		draw()
		g.notify("Alle vier Tücher sind zurück!" if row.role==row.home else "Merci für die trockene Wäsche! Die Nachbarn freuen sich.")
	else:g.notify(inventory())

func act(index:int):
	if moving>=0 or action().get("index",-99)!=index:return
	match index:
		-1:floor_change()
		-2:counter()
		-3:
			if Order.line(g,base()):
				draw()
				g.notify("Geh zu den vier Klammerpaaren und häng die Tücher einzeln auf.")
		-4:
			if Order.collect(g,base()):
				draw()
				g.notify(inventory())
		_:
			var stamp:int=Order.current(g).towels[index]
			if stamp>Order.now(g.summer.state):
				g.notify("Noch feucht · %d Spielminuten bis zum Abnehmen."%(stamp-Order.now(g.summer.state)))
				return
			moving=index
			side=-1. if w.player.position.z<line.position.z else 1.
			facing=false
			approach=0.
			elapsed=0.
			taking=stamp>0

func cancel():
	if moving<0:return
	moving=-1
	if w.avatar.grip:
		w.avatar.grip.weight=0.
		w.avatar.grip.rings.clear()
	draw()

# Enter arm's reach from either side via the ordinary character collider.
# Don't animate a successful contact through an obstruction.
func step(dt:float)->Vector3:
	var pin:Vector3=line.point(moving)
	var offset:Vector3=pin+Vector3.BACK*side*.305-w.player.position
	offset.y=0.
	var actor=w.avatar
	actor.rotation.y=rotate_toward(actor.rotation.y,0. if side>0 else PI,dt*9.)
	approach+=dt
	if offset.length()<.018 and actor.global_basis.z.z*side>.999:
		facing=true
	if facing:return Vector3.ZERO
	if approach>1.45:
		cancel()
		g.notify("Geh näher an die Leine und versuch es erneut.")
		return Vector3.ZERO
	return (offset/dt).limit_length(1.45)

func tick(dt:float):
	if moving<0:
		if drawn!=Order.now(g.summer.state):draw()
		return
	if not w.playing or g.dialog_open or not Order.assigned(g) or g.zone!="outside":
		cancel()
		return
	if not facing:return
	elapsed+=dt
	var pin:Vector3=line.point(moving)
	var actor=w.avatar
	var amount:=smoothstep(0.,.26,elapsed)*(1.-smoothstep(.88,1.15,elapsed))
	var lift:=smoothstep(.18,.55,elapsed) if not taking else 1.-smoothstep(.72,1.02,elapsed)
	var top:=pin+Vector3(0,-.58,.08*side)*(1.-lift)
	var span:=lerpf(.55,1.,lift)
	var offset:=Vector3.RIGHT*.189*side*span
	if actor.grip:
		actor.grip.targets={".R":top+offset,".L":top-offset}
		actor.grip.weight=amount
		actor.grip.rings=actor.grip.targets.duplicate()
	else:actor.shake_hand(top,amount)
	if elapsed>=.16 and elapsed<1.03:
		stack[moving].visible=false
		line.towels[moving].visible=true
		if not taking:line.towels[moving].material_override.set_shader_parameter("dry",0.)
		line.drape(moving,top,span,lerpf(.28,1.,lift))
	if elapsed>=.59 and elapsed-dt<.59:
		line.sound.global_position=pin
		line.sound.play()
	if elapsed>=1.03 and taking:
		line.towels[moving].visible=false
		stack[moving].visible=true
	if elapsed<1.16:return
	if Order.peg(g,moving,base()):
		var row:=Order.current(g)
		if Order.complete(row):g.notify("Vier trockene Tücher! Nimm den Korb an der Leine mit.")
		elif Order.remaining(row)==0 and not taking:g.notify("Alles hängt. Wenn die Tücher hell sind, kannst du sie abnehmen.")
		else:g.notify("Tuch abgenommen." if taking else "Tuch hängt.")
	else:g.notify("Speichern fehlgeschlagen. Das Tuch bleibt am alten Platz.")
	cancel()
