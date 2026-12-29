extends CanvasLayer
## A single borrowed cart moves from the house to the market. The original
## festival objective follows the cart. Ice sales never settle that mission.
const Till=preload("res://scripts/ice_till.gd")
const Portion=preload("res://scripts/ice_cone.gd")
const STALL:=Vector2(-14.83,-76.88)
var road=preload("res://scripts/gelato_roll.gd").new()
const Visitor=preload("res://scripts/market_customer.gd")
var guest=Visitor.new()
var following=Visitor.new()
var settled:=0.
var castors:=AudioStreamPlayer3D.new()
var g
var w
var m
var control:=Button.new()
const FEST_TICKET:="M16/gelato"
var fest_counter:=false
var pans:Dictionary={}
var trays:=HBoxContainer.new()
var rolling:=false
var remaining:=0.
var moving:MultiMeshInstance3D
var selected:=-1
var source:Vector3
var actor:=-1
var sale:=""
var spot:=MeshInstance3D.new()
var tap:=AudioStreamPlayer3D.new()

func setup(game):
	g=game
	w=g.world
	m=w.detail.market
	road.setup(w)
	w.add_child(spot)
	var rim:=TorusMesh.new()
	rim.outer_radius=.36
	rim.inner_radius=.31
	rim.rings=32
	rim.ring_segments=6
	spot.mesh=rim
	spot.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var coat:=StandardMaterial3D.new()
	coat.albedo_color=Color("#ff8293")
	coat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	spot.material_override=coat
	spot.hide()
	w.add_child(guest)
	w.add_child(following)
	castors.bus=&"Effekte"
	w.add_child(castors)
	castors.stream=wheel_noise()
	castors.unit_size=2.5
	castors.max_distance=16.
	tap.bus=&"Effekte"
	w.add_child(tap)
	tap.stream=g.orchard.rustle()
	tap.unit_size=2.
	tap.max_distance=13.
	layer=12
	add_child(control)
	control.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	control.offset_left=-221
	control.offset_right=221
	control.focus_mode=Control.FOCUS_NONE
	control.add_theme_font_size_override("font_size",18)
	control.add_theme_stylebox_override("normal",w.hud_panel(Color("#264452")))
	control.pressed.connect(toggle)
	control.hide()
	add_child(trays)
	trays.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	trays.offset_left=-258
	trays.offset_right=258
	for batch in m.k.batches:
		if String(batch[2]).begins_with("CartFlavour"):
			pans[int(String(batch[2]).trim_prefix("CartFlavour"))]=batch[0]
	for i in Till.ORDERS.size():
		var button:Button=g._button(trays,"",scoop.bind(i))
		button.focus_mode=Control.FOCUS_NONE
		button.custom_minimum_size=Vector2(169.,60.)
		button.add_theme_color_override("font_color",Color("#132923"))
	trays.hide()
	display_stock()

func festival()->bool:
	return road.stopped and not g.summer.dark() and g.summer.current()[0]=="M16" and g.summer.current()[2]=="gelato"

func active_ticket()->String:
	return FEST_TICKET if festival() else Till.ticket(g)

func active_batch()->int:
	return 1 if festival() else int(Till.read(g).batch)

# The five pans are part of the existing GLB. At the market only actual
# portions are on display. While a cone is in transit the sale is provisional.
func display_stock():
	fest_counter=festival()
	var row:=Till.read(g)
	var batch:=active_batch()
	for pan in pans.values():pan.visible=not road.stopped
	if not road.stopped or batch==0:return
	var first:=(0 if fest_counter else int(row.sold))+(1 if moving and moving.visible else 0)
	for key in Till.ORDERS.size():
		var flavour:=Till.flavour(batch,key)
		var available_portion:=false
		for buyer in range(first,Till.ORDERS.size()):
			if Till.order(batch,buyer)==key:available_portion=true
		if pans.has(flavour):pans[flavour].visible=available_portion
		var button:Button=trays.get_child(key)
		button.disabled=not available_portion
		button.text="%d · %s"%[key+1,Till.MENU[flavour] if available_portion else "Ausverkauft"]
		button.add_theme_stylebox_override("normal",w.hud_panel(Portion.FLAVOURS[flavour].lightened(.35)))

func player()->Vector2:
	return Vector2(w.player.position.x,w.player.position.z)

func busy()->bool:
	return rolling or remaining>0.

func available()->bool:
	return w.playing and g.zone=="outside" and g.can_move() and g.held<0 and not g.football.active and not g.basket_busy() and not g.tending() and not g.washing() and not g.greetings.partner and g.summer.film.scene_id=="" and not g.summer.dark()

func close_to_cart()->bool:
	return road.stopped and player().distance_to(STALL)<.58

func in_line()->bool:
	return guest.actor!=null and close_to_cart() and available()

func counter_view()->Vector3:
	return m.ground(STALL+Vector2(.24,.43),1.26)

func waiting()->bool:
	return available() and not busy() and close_to_cart() and settled>=.44 and guest.ready_to_serve() and guest.ticket==active_ticket()

func _unhandled_key_input(event:InputEvent):
	if not event is InputEventKey or not event.pressed or event.echo:return
	if event.keycode==KEY_T and control.visible:toggle()
	elif trays.visible and event.keycode>=KEY_1 and event.keycode<=KEY_3:scoop(event.keycode-KEY_1)
	else:return
	get_viewport().set_input_as_handled()

func toggle():
	if rolling:
		pause()
		return
	if not available() or busy():return
	if not road.stopped:
		if player().distance_to(road.rear(road.progress))>.32:return
		actor=w.selected
		rolling=true
		road.command=0.
		road.steps=0.
		g.sprint_button.hide()
		g.notify("Vorwärts schieben · Loslassen mit T")
		return
	if not close_to_cart():return
	if Till.read(g).route!=Till.DOCKED:
		if save_road():g.notify("Standplatz gespeichert · Vorrat jetzt öffnen")
		return
	if festival() or not Till.may_open(g):return
	if g.summer.state.wallet[w.selected]<Till.COST:
		g.notify("Du brauchst 3 QF für den Vorrat.")
		return
	if Till.stock(g):
		display_stock()
		g.notify("Glace geöffnet · 3 Portionen · −3 QF")

func save_road()->bool:
	if road.code()<=Till.read(g).route:return true
	return Till.advance(g,road.code())

func pause(save:=true):
	control.hide()
	trays.hide()
	if rolling:
		if save:save_road()
		g.sprint_button.show()
	if busy() and w.avatar.grip:
		w.avatar.grip.weight=0.
		w.avatar.grip.rings.clear()
	if moving:
		moving.queue_free()
		moving=null
	display_stock()
	rolling=false
	remaining=0.
	settled=0.
	castors.stop()
	if guest.actor:guest.dismiss()
	if following.actor:following.dismiss()

func drive(desired:Vector2,delta:float)->Vector2:
	if not available() or w.selected!=actor:
		pause()
		return Vector2.ZERO
	var old:float=road.progress
	var velocity:Vector2=road.push(delta,clampf(-desired.y,0.,1.))
	var speed:float=(road.progress-old)/delta
	if speed>.04:
		castors.position=road.station.pos
		castors.pitch_scale=clampf(speed*.65,.35,1.25)
		if not castors.playing:castors.play()
	else:castors.stop()
	if road.stopped:
		pause()
		if Till.read(g).route==Till.DOCKED:g.notify("Markt erreicht · Zum rosa Ring an der Theke")
	elif road.code()-int(Till.read(g).route)>=500 and not save_road():
		pause(false)
		return Vector2.ZERO
	return velocity

func follow(delta:float):
	if not rolling:return
	road.turn(delta)
	var yaw:=atan2(-road.tangent.x,-road.tangent.y)
	w.heading=lerp_angle(w.heading,yaw,1.-exp(-delta*4.))

# Turn during the approach so a stationary seller sees the guest before
# the first reply. Walking away and reaching for a cone take priority.
func face_guest(delta:float):
	if remaining>0. or not guest.actor or guest.departing or not close_to_cart():return
	if Vector2(w.player.velocity.x,w.player.velocity.z).length()>.1:return
	var offset:Vector3=guest.actor.global_position-w.avatar.global_position
	if offset.length_squared()>9.:return
	w.avatar.rotation.y=rotate_toward(w.avatar.rotation.y,atan2(-offset.x,-offset.z),4.8*delta)

func scoop(key:int):
	if not waiting():return
	var batch:=active_batch()
	var flavour:=Till.flavour(batch,key)
	if key!=Till.order(batch,guest.buyer):
		g.notify("Für mich bitte "+str(Till.MENU[Till.request(batch,guest.buyer)])+".")
		return
	trays.hide()
	selected=flavour
	actor=w.selected
	sale=guest.ticket
	remaining=1.35
	source=m.anchors["market/ice/dock"].global_position+m.SIDE*Vector3(.70,1.32,.46)
	moving=Portion.cone(flavour)
	w.add_child(moving)
	moving.position=source
	moving.hide()

func serve(dt:float):
	if not close_to_cart() or not guest.ready_to_serve() or sale!=active_ticket() or w.selected!=actor:
		pause()
		return
	remaining=maxf(0.,remaining-dt)
	var t:=1.-remaining/1.35
	# The fingers of both hands meet on opposite sides of the cone.
	# Keep a short overlap before releasing it into the visitor's hand.
	var shoulder:Vector3=w.avatar.global_position+Vector3.UP*.36
	var exchange:=shoulder.lerp(guest.actor.global_position+Vector3.UP*.36,.5)
	var contact:Vector3=exchange.lerp(guest.palm(),smoothstep(.74,.96,t))
	var goal:=source.lerp(exchange,smoothstep(.23,.61,t))+Vector3.UP*.086*sin(PI*smoothstep(.23,.61,t))
	if t>.74:goal=contact
	var palm:=goal+Vector3(.0,-.025,-.018)
	w.avatar.rotation.y=rotate_toward(w.avatar.rotation.y,atan2(shoulder.x-palm.x,shoulder.z-palm.z),dt*6.)
	w.avatar.shake_hand(palm,smoothstep(.0,.21,t)*(1.-smoothstep(.68,.84,t)))
	guest.actor.shake_hand(contact+Vector3(0.,.012,.024)*(1.-smoothstep(.74,.96,t)),smoothstep(.32,.60,t))
	if not moving.visible and t>=.20:
		moving.show()
		display_stock()
	moving.position=goal
	if remaining>0.:return
	var served:bool=g.summer.festival_portion() if sale==FEST_TICKET else Till.sell(g,sale,selected)
	if not served:
		pause()
		return
	tap.position=goal
	tap.pitch_scale=1.66
	tap.play()
	guest.finish(moving)
	moving=null
	display_stock()
	if sale==FEST_TICKET:return
	g.notify("Glace verkauft · +4 QF · neu %d QF"%g.summer.state.wallet[actor])

func prompt(label:String):
	g.hud.outdoor_action(control)
	control.text=label+"   [T]"
	control.show()

func _process(delta:float):
	control.hide()
	trays.hide()
	spot.hide()
	if not available():
		if busy() or guest.actor or following.actor:pause()
		return
	if rolling:
		prompt("Loslassen · %d m zum Markt"%ceili(road.ends-road.progress))
		return
	var pin:=map_goal()
	if player().distance_to(pin)<6.:
		spot.position=m.ground(pin,.138 if road.stopped else .048)
		spot.visible=not busy()
	if not road.stopped:
		if player().distance_to(road.rear(road.progress))<=.32:prompt("Glacewagen zum Markt schieben")
		return
	if Till.read(g).route!=Till.DOCKED:
		if close_to_cart():prompt("Standplatz erneut speichern")
		return
	if fest_counter!=festival():display_stock()
	var state:=Till.read(g)
	var ticket:=active_ticket()
	if guest.actor and (player().distance_to(STALL)>6. or (not guest.departing and guest.ticket!=ticket)):
		pause()
		return
	if not guest.actor:
		settled=0.
		if following.actor:
			if following.ticket==ticket:
				var free=guest
				guest=following
				following=free
			else:following.dismiss()
		if not guest.actor and not ticket.is_empty() and player().distance_to(STALL)<4.:
			guest.approach(w,m.ROUTES.ice,0 if fest_counter else int(state.sold),ticket)
	guest.walk(delta)
	face_guest(delta)
	if guest.ready_to_serve():
		settled+=delta
		if not fest_counter and not following.actor and state.sold+1<Till.ORDERS.size():
			var next:=int(state.sold)+1
			following.approach(w,m.ROUTES.ice,next,Till.receipt(int(state.batch),next+1))
	else:settled=0.
	following.walk(delta,true)
	if remaining>0.:
		serve(delta)
		return
	if not close_to_cart():
		if player().distance_to(STALL)<2.7 and g.notice_time<=0.:g.hint.text="Zur rosa Markierung an der Theke"
		return
	if not fest_counter and Till.may_open(g):prompt("3 Portionen kaufen und öffnen · 3 QF")
	elif waiting():
		var choice:=Till.request(active_batch(),guest.buyer)
		g.hint.text="Bitte eine Kugel "+str(Till.MENU[choice])+(" · M16 · Einladung" if fest_counter else " · 4 QF")
		trays.offset_top=-80.-g.hud.inset.w
		trays.offset_bottom=-20.-g.hud.inset.w
		trays.show()
	elif g.notice_time<=0.:
		if fest_counter:g.hint.text="M16 · Festgast unterwegs · die Glace ist offeriert"
		elif state.sold==Till.ORDERS.size():g.hint.text="Ausverkauft · morgen wieder öffnen"
		elif state.seller!=w.selected:g.hint.text="Vorrat von "+str(w.profiles[state.seller].name)
		else:g.hint.text="Gast unterwegs · %d Portionen übrig"%(Till.ORDERS.size()-state.sold)

func map_goal()->Vector2:
	return STALL if road.stopped else road.rear(road.progress)

func inventory()->String:
	var row:=Till.read(g)
	if not road.stopped:return "Glacewagen · rosa Punkt · %d m zum Markt"%ceili(road.ends-road.progress)
	if row.batch==0:return "Glace · am Markt für 3 QF öffnen"
	return "Glace · %s · %d Portionen"%[w.profiles[row.seller].name,Till.ORDERS.size()-row.sold]

# Low rolling noise with short, uneven caster rattles. Driven by distance.
static func wheel_noise()->AudioStreamWAV:
	var sound:=AudioStreamWAV.new()
	var bytes:=PackedByteArray()
	var rng:=RandomNumberGenerator.new()
	rng.seed=7291
	bytes.resize(22050)
	var noise:=0.
	for i in 11025:
		var impulse:=exp(-float(i%2205)*.01)+.7*exp(-float((i+870)%3675)*.019)
		noise=lerpf(noise,rng.randf_range(-1.,1.),.11)
		var envelope:=smoothstep(0.,80.,minf(i,11024-i))
		bytes.encode_s16(i*2,roundi(noise*(2600.+8400.*impulse)*envelope))
	sound.mix_rate=22050
	sound.format=AudioStreamWAV.FORMAT_16_BITS
	sound.data=bytes
	sound.loop_mode=AudioStreamWAV.LOOP_FORWARD
	sound.loop_end=11025
	return sound
