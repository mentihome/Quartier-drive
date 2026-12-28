extends "res://world/market/practice.gd"
## Persistent activity in the shared world. The optional tour never creates this node.
const Orders=preload("res://scripts/orchard_orders.gd")
var guest=preload("res://scripts/market_customer.gd").new()
var s
var g
var day:=-1
var chosen:=-1
var drop_at:=""
var stand:Vector3
var handling:=false
var returning:=false

func begin(world,tour:=false):
	super.begin(world,tour)
	g=w.life
	s=g.summer
	w.add_child(guest)
	m.small_baskets()
	stand=m.anchors["market/apple/table"].global_position
	button.hide()
	button.add_theme_font_size_override("font_size",18)
	sync()

func plot()->Dictionary:
	return Orders.current(s,garden)

func carrying()->bool:
	return phase in ["carry","placing"]

func busy()->bool:
	return carrying() or handling

func sync():
	day=int(s.state.day)
	garden=Orders.garden_for(w.selected)
	target=garden
	for id in m.GARDENS:
		var info:=Orders.current(s,id)
		var prefix:="garden/"+str(id)+"/"
		var node:Marker3D=m.anchors[prefix+"basket"]
		match info.place:
			"table":node.global_transform=Transform3D(m.SIDE,stand)
			"hands":node.global_transform=held_pose()
			_:node.global_transform=m.anchors[prefix+"ground"].global_transform
		m.fill(id,int(info.count))
		for i in 18:
			var state:=Orders.state_of(info,i,day)
			if m.states[id][i]!=state:m.set_fruit(id,i,state)
	set_phase()

func set_phase():
	var stock:=plot()
	count=int(stock.count)
	match stock.place:
		"home":phase="lift" if count==Orders.LOAD else "pick"
		"table":phase="lift" if count==0 else "shop"
		"hands":phase="carry"
	returning=stock.place=="hands" and count==0

func pause():
	button.hide()
	if not handling:return
	if phase=="serve" and guest.actor and guest.actor.grip:guest.actor.grip.weight=0.
	if is_instance_valid(moving) and not moving.is_queued_for_deletion():moving.queue_free()
	if w.avatar.grip:
		w.avatar.grip.weight=0.
		w.avatar.grip.rings.clear()
		w.avatar.grip.squat=0.
	handling=false
	time=0.
	sync()

func inventory()->String:
	var stock:=plot()
	var place:String={"hands":"unterwegs","table":"am Markt","home":"im Garten"}[stock.place]
	return "Garten %s · %d/6 Äpfel · Korb %s\nRoter Apfel auf der Karte · Baum oder Markt"%[garden,stock.count,place]

func map_goal()->Vector3:
	if (carrying() and not returning) or phase=="shop" or (phase=="lift" and count==0):return stand
	return anchor("approach").global_position

func fruit_index()->int:
	return chosen

func reach_fruit()->bool:
	return chosen>=0 and near(anchor("pick/"+str(chosen)).global_position,1.04)

func ripe_in_reach()->int:
	var stock:=plot()
	var best:=-1
	var distance:=1.04
	for i in 18:
		if Orders.state_of(stock,i,day)!="ripe":continue
		var offset:Vector3=anchor("pick/"+str(i)).global_position-w.player.position
		var radius:=Vector2(offset.x,offset.z).length()
		if radius<distance:
			distance=radius
			best=i
	return best

func place_pose()->Transform3D:
	return anchor("ground").global_transform if drop_at=="home" else Transform3D(m.SIDE,stand)

func available()->bool:
	return w.playing and not g.mowing() and g.zone=="outside" and g.held<0 and g.can_move() and not g.football.active and s.film.scene_id=="" and not g.greetings.partner

func can_serve()->bool:
	return not s.dark() and guest.ready_to_serve() and near(stand,1.38) and near(guest.actor.position,1.53) and guest.ticket==Orders.receipt(garden,plot())

func activate():
	if handling or button.disabled or not button.visible or not available():return
	if phase=="shop":
		if not can_serve():return
		phase="serve"
		face(guest.actor.position)
		time=.88
		var apples:=[]
		for i in Orders.ORDERS[guest.buyer]:
			apples.append(Transform3D(Basis.IDENTITY,Vector3((i-guest.buyer*.5)*.085,.035*(i%2),0)))
		moving=m.batch(m,"Apple",m.skin,apples,[Color("#e13217")])
		moving.position=stand+Vector3.UP*.23
		button.disabled=true
	else:
		super.activate()
	handling=time>0.

func serve(delta:float):
	if not can_serve():
		pause()
		return
	time=maxf(0.,time-delta)
	var t:=1.-time/.88
	var hand:Vector3=guest.palm()
	var u:=smoothstep(.25,.87,t)
	moving.position=(stand+Vector3.UP*.23).lerp(hand,u)+Vector3.UP*.17*sin(PI*u)
	var grip=w.avatar.grip
	if grip:
		grip.targets={".R":moving.position}
		grip.weight=smoothstep(0.,.24,t)*(1.-smoothstep(.77,1.,t))
	guest.actor.shake_hand(hand,smoothstep(.22,.72,t))
	var amount:int=Orders.ORDERS[guest.buyer]
	if t>.25:m.fill(garden,count-amount)
	if time>0.:return
	if not Orders.sell(g,garden,guest.ticket,guest.buyer):
		pause()
		return
	g.notify("Verkauft · +%d QF · neu %d QF"%[amount*Orders.PRICE,s.state.wallet[w.selected]])
	sound.position=stand
	sound.pitch_scale=1.8
	sound.play()
	guest.finish(moving)
	moving=null
	handling=false
	set_phase()

func exchange(delta:float):
	if phase=="serve":
		serve(delta)
		return
	var before:=phase
	transfer(delta)
	if time>0. or not handling:return
	handling=false
	var stored:=true
	if before=="pluck" and count>plot().count:stored=Orders.harvest(g,garden,chosen)
	elif before=="lifting" and phase=="carry":stored=Orders.move(g,garden,"hands")
	elif before=="placing" and phase=="done":stored=Orders.move(g,garden,drop_at)
	if not stored:
		if w.avatar.grip:
			w.avatar.grip.weight=0.
			w.avatar.grip.rings.clear()
		sync()
	else:set_phase()

func customers(delta:float):
	if s.dark() or not near(stand,10.) or plot().place!="table":
		if guest.actor:guest.dismiss()
		return
	if not guest.actor and phase=="shop":
		guest.approach(w,m.ROUTES.apple,int(plot().served),Orders.receipt(garden,plot()))
	guest.walk(delta)

func hint(label:String,enabled:=false):
	button.visible=true
	button.disabled=not enabled
	button.text=label+("   [H]" if enabled else "")

func offer():
	if handling:
		hint({"serve":"Bestellung übergeben …","pluck":"Apfel pflücken …","lifting":"Anheben …","placing":"Abstellen …"}[phase])
	elif phase=="carry":
		if near(anchor("ground").position,1.1):
			drop_at="home"
			hint("Korb am Baum abstellen",true)
		elif not returning and near(stand,1.16):
			drop_at="table"
			var empty:=Orders.at_table(s)==""
			hint("Korb auf den Tisch stellen" if empty else "Stand besetzt · Korb zurückbringen",empty)
		else:
			var distance:Vector3=map_goal()-w.player.position
			hint("%s · %d m"%["Zurück zum Baum" if returning else "Apfelstand am Parkplatz",roundi(Vector2(distance.x,distance.z).length())])
	elif phase=="shop" and near(stand,3.):
		if s.dark():hint("Verkauf morgen früh")
		elif guest.ready_to_serve():
			var amount:int=Orders.ORDERS[guest.buyer]
			var order:="1 Apfel" if amount==1 else "%d Äpfel"%amount
			hint("%s bitte · %d QF"%[order,amount*Orders.PRICE] if can_serve() else "Neben den Kunden stellen",can_serve())
		else:hint("Kundschaft unterwegs · noch %d Äpfel"%count)
	elif phase=="lift" and near(anchor("basket").position,1.1):
		hint("Leeren Korb mitnehmen" if count==0 else "Vollen Korb aufnehmen",true)
	elif phase=="pick" and near(anchor("approach").position,3.4):
		chosen=ripe_in_reach()
		if s.dark():hint("Morgen bei Licht pflücken")
		elif chosen>=0:hint("Pflücken · %d / 6"%count,true)
		elif "ripe" in m.states[garden]:hint("Näher zu einem reifen Apfel")
		else:hint("Die Äpfel wachsen nach")
	elif near(stand,1.8):
		hint("Verkauf · 6 Äpfel aus Garten "+garden)
	else:
		for id in m.GARDENS:
			if id!=garden and near(m.anchors["garden/"+id+"/approach"].position,1.18):
				hint("Privat · dein Garten ist "+garden)
				break

func _process(delta:float):
	button.visible=false
	if day!=s.state.day or garden!=Orders.garden_for(w.selected):
		pause()
		guest.dismiss()
		sync()
	if not available():
		if handling:pause()
		if guest.actor and (g.zone!="outside" or s.dark()):guest.dismiss()
		return
	exchange(delta)
	customers(delta)
	button.offset_top=-139-g.hud.inset.w
	button.offset_bottom=-81-g.hud.inset.w
	offer()
