extends RefCounted
## Project the real advance of the handle onto the surveyed route.
const Route=preload("res://scripts/ice_route.gd")
const Till=preload("res://scripts/ice_till.gd")
const REAR:=1.50
var w
var m
var path:=Route.path()
var ends:=path.get_baked_length()
var poses:Array[Transform3D]=[]
var awning:Array[int]=[]
var spokes:=ShaderMaterial.new()
var last_hub:Vector2
var last_yaw:=0.
var turns:=Vector2.ZERO
var loaded:=false
var steps:=0.
var progress:=0.
var tangent:=Vector2.LEFT
var stopped:=false
var station:Dictionary
var command:=0.

func setup(world):
	w=world
	m=w.detail.market
	for part in m.cart_parts:poses.append(part.transform)
	for batch in m.k.batches:
		match batch[2]:
			"CartArch","CartLight":awning.append(m.cart_parts.find(batch[0]))
			"CartSteel":
				spokes.shader=preload("res://world/market/spokes.gdshader")
				batch[0].material_override=spokes
	for dest in w.life.destinations:
		if dest.id=="gelato":station=dest
	reload_stop()

func reload_stop():
	var code:=int(Till.read(w.life).route)
	progress=ends*(float(code)/Till.DOCKED)
	stopped=code==Till.DOCKED
	if code>0:pose(false)

func code()->int:
	return Till.DOCKED if stopped else clampi(roundi(progress/ends*Till.DOCKED),0,Till.DOCKED-1)

func turn(delta:float):
	var player=w.avatar
	player.rotation.y=rotate_toward(player.rotation.y,atan2(-tangent.x,-tangent.y),delta*8.4)

func rear(at:float)->Vector2:
	var route:=path.sample_baked_with_rotation(at,true)
	return route.origin-route.x*REAR

func pose(hands_on:bool):
	var curve:=path.sample_baked_with_rotation(progress,true)
	var distance:=minf(progress,ends-progress)
	var base:Vector3=m.ground(curve.origin,.03*smoothstep(0.,.75,progress)+.088*smoothstep(ends-1.8,ends,progress))
	tangent=curve.x
	var front:Vector3=m.ground(curve.origin+tangent*.7)
	var back:Vector3=m.ground(curve.origin-tangent*.5)
	var grade:=atan2(front.y-back.y,1.2)*smoothstep(0.,1.,distance)
	var basis:=Basis(Vector3.UP,PI-curve.get_rotation())*Basis(Vector3.BACK,-grade)
	var frame:=Transform3D(basis,base)
	var shift:=frame*Transform3D(Basis.IDENTITY,-m.cart_home)
	for i in poses.size():m.cart_parts[i].transform=shift*poses[i]
	# Fold the trellis against the case and lift its feet off the road.
	# Both sockets and lamp strip return to their original pose at the dock.
	var folded:=smoothstep(0.,.75,distance)
	var roof:=Transform3D(Basis.from_scale(Vector3(1.-.214*folded,1.-.08*folded,1.)),Vector3.UP*.135*folded)
	for i in awning:
		m.cart_parts[i].transform=frame*roof*Transform3D(Basis.IDENTITY,-m.cart_home)*poses[i]
	var hub:=curve.origin-tangent*.52
	if loaded:
		var travel:=hub.distance_to(last_hub)
		var swing:=.51*angle_difference(last_yaw,curve.get_rotation())
		turns+=Vector2(travel+swing,travel-swing)/.414
		spokes.set_shader_parameter("turns",turns)
	loaded=true
	last_hub=hub
	last_yaw=curve.get_rotation()
	station.pos=base
	station.label.position=base+Vector3.UP*2.7
	m.cart_at_market=progress>=ends
	if not hands_on:return
	var player=w.avatar
	var hands=player.grip
	if hands:
		hands.weight=smoothstep(0.,.3,steps)
		hands.targets={".L":frame*Vector3(1.12,1.19,.23),".R":frame*Vector3(1.12,1.19,-.23)}
		hands.rings=hands.targets.duplicate()

func push(delta:float,amount:float)->Vector2:
	if stopped:return Vector2.ZERO
	steps+=delta
	var player:=Vector2(w.player.position.x,w.player.position.z)
	var at:=rear(progress)
	var diff:=player-at
	var sample:=minf(progress+.04,ends)
	var along:=(rear(sample)-at)/maxf(.0001,sample-progress)
	var moved:=clampf(diff.dot(along)/maxf(.001,along.length_squared()),0.,.135)
	if moved>.0001:
		progress=minf(ends,progress+moved)
		if ends-progress<.006:progress=ends
	pose(true)
	if progress==ends:
		stopped=true
		return Vector2.ZERO
	command=move_toward(command,amount,delta*3.1)
	var speed:=smoothstep(.30,.92,steps)*command*1.66
	var next:=rear(minf(ends,progress+speed*delta))
	return (next-player).limit_length(delta*1.86)/delta
