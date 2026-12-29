extends Node3D
## One visitor per active order. The seller owns the stock, payment and save.
const Avatar=preload("res://scripts/neighbor_avatar.gd")
const COLOURS:=["#985735","#396596","#2f6a53"]
const ORDER_STOP:=2
var actor
var purchase:MultiMeshInstance3D
var w
var path:Array
var stop:=0
var buyer:=-1
var ticket:=""
var departing:=false
var delay:=0.

func approach(world,route:Array,index:int,id:String):
	w=world
	path=route
	stop=1
	buyer=index
	ticket=id
	departing=false
	actor=Avatar.new()
	actor.setup({"shirt":COLOURS[index],"pants":"#343c47"})
	actor.field_role="guest"+str(index)
	actor.visiting=true
	add_child(actor)
	actor.position=ground(path[0])
	actor.look_at(ground(path[1]))
	delay=.5 if w.detail.weather.wet else .1

func ground(point:Vector2)->Vector3:
	return w._ground_point(point.x,point.y,.87)

func ready_to_serve()->bool:
	return actor!=null and not departing and stop==ORDER_STOP and actor.position.distance_to(ground(path[ORDER_STOP]))<.04

func palm()->Vector3:
	return actor.global_position+actor.global_basis*Vector3(-.12,.34,-.37)

func finish(fruit:MultiMeshInstance3D):
	purchase=fruit
	purchase.reparent(actor,true)
	departing=true
	stop=ORDER_STOP+1
	delay=.32

func dismiss():
	if actor:actor.queue_free()
	actor=null
	purchase=null
	buyer=-1
	ticket=""

func walk(delta:float,queue:=false):
	if not actor:return
	if departing and purchase:
		var hand:=palm()
		actor.shake_hand(hand,1.)
		purchase.global_position=hand
	if delay>0.:
		delay-=delta
		actor.animate(delta,0.)
		return
	var point:=Vector2(actor.position.x,actor.position.z)
	var goal:Vector2=path[stop]
	var player:=Vector2(w.player.position.x,w.player.position.z)
	var pace:=1.18 if w.detail.weather.wet else 1.43
	var next:=point.move_toward(goal,delta*pace)
	# Walk around the seller on the way off the apron. Wait if they
	# occupy the order point itself, so both sets of feet remain clear.
	if next.distance_to(player)<.68 and next.distance_to(player)<point.distance_to(player):
		if goal.distance_to(player)<.68:
			next=point
		else:
			var tangent:=(point-player).normalized().orthogonal()
			if tangent.dot(goal-point)<0.:tangent=-tangent
			next=point+tangent*delta*pace
	var facing:=next-point if point.distance_to(goal)>.03 else player-point
	if facing.length()>.01:
		actor.rotation.y=lerp_angle(actor.rotation.y,atan2(-facing.x,-facing.y),1.-exp(-10.*delta))
	actor.position=ground(next)
	actor.animate(delta,point.distance_to(next)/maxf(.001,delta))
	if departing and purchase:
		actor.shake_hand(palm(),1.)
		purchase.global_position=palm()
	if not queue and next.distance_to(goal)<.012 and (departing or stop!=ORDER_STOP):
		stop+=1
		if stop==path.size():dismiss()
