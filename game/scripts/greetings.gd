extends RefCounted
# Daily social contact between two roles. The shared M01/M02 contact list
# and its existing rewards stay independent of personal relationships.
const Cast=preload("res://scripts/characters.gd")
const REACH:=2.65
const RESPONSE:=2.1
var button:Button
var partner:Node3D
var left:=0.
var candidate:=-1
var visitor:=-1

func setup(g,actions):
	button=g._button(actions,"Grüssen · G",greet.bind(g))
	button.hide()

static func pair(role:int,other:int)->String:
	return Cast.IDS[role]+"/"+Cast.IDS[other]

static func score(s,role:int,other:int)->int:
	return int(s.state.get("bonds",{}).get(pair(role,other),{}).get("trust",0))

func available(g)->bool:
	return g.world.playing and g.zone=="outside" and g.held<0 and not g.basket_busy() and not g.tending() and not g.washing() and not g.vending() and g.can_move() and not g.football.active and g.summer.film.scene_id=="" and not g.summer.dark()

func find_neighbor(g)->int:
	if not available(g):return -1
	var nearest:=-1
	var limit:=REACH
	var origin:Vector3=g.world.player.global_position
	for i in g.world.npcs.size():
		var actor=g.world.npcs[i].node
		if i==g.world.selected or not actor.is_visible_in_tree():continue
		var to:Vector3=actor.global_position
		var distance:=origin.distance_to(to)
		if distance>=limit:continue
		# The shortest path must not cross a wall, doorway or tall hedge.
		var query:=PhysicsRayQueryParameters3D.create(origin+Vector3.UP*.33,to+Vector3.UP*.33)
		query.exclude=[g.world.player.get_rid()]
		if not actor.get_world_3d().direct_space_state.intersect_ray(query).is_empty():continue
		limit=distance
		nearest=i
	return nearest

func clear(g):
	if partner and g.world.speech.cue.begins_with("hello."):g.world.speech.cancel()
	partner=null
	visitor=-1
	candidate=-1
	left=0.
	button.hide()

func tick(g,dt:float):
	if partner:
		left-=dt
		if left<=0. or not available(g) or visitor!=g.world.selected or not partner.visible or g._distance(partner.global_position)>4.5:
			clear(g)
	candidate=find_neighbor(g) if not partner else -1
	button.visible=candidate>=0

# Commit the exact pair before giving feedback. Keep the old value intact
# if a save fails so retries cannot lose the daily opportunity.
func store_bond(g,id:String,bond:Dictionary)->bool:
	var state:Dictionary=g.summer.state
	var had_bonds:=state.has("bonds")
	var previous:Dictionary=state.get("bonds",{})
	var updated:=previous.duplicate()
	updated[id]=bond
	state.bonds=updated
	if g.save_progress():return true
	if had_bonds:state.bonds=previous
	else:state.erase("bonds")
	return false

func greet(g):
	if partner or candidate<0 or candidate!=find_neighbor(g):return
	var w=g.world
	var s=g.summer
	var who:=candidate
	var id:=pair(w.selected,who)
	var state:Dictionary=s.state
	var bond:Dictionary=state.get("bonds",{}).get(id,{"trust":0,"greeted":0})
	var gained:=0
	if int(bond.greeted)<int(state.day) and int(bond.get("hurt_day",0))<int(state.day):
		var old:=int(bond.trust)
		var level:=mini(100,old+1)
		gained=level-old
		if not store_bond(g,id,{"trust":level,"greeted":int(state.day)}):return
	partner=w.npcs[who].node
	visitor=w.selected
	left=RESPONSE
	candidate=-1
	button.hide()
	var key:String="hello."+Cast.IDS[who]
	if bond.get("hurt_day",0)==state.day:
		g.hint.text="Bis morn." if bond.get("apology",false) else "I bruuche chli Rueh."
	else:
		w.speech.show_line(key,partner,g.hint,"")
	var points:=score(s,visitor,who)
	var reason:="  +1 Sympathie" if gained else "  Sympathie"
	g.notify(w.npcs[who].name+" · "+g.hint.text+reason+"  ·  "+str(points))
	g.notice_time=RESPONSE+1.

func face(actor,life,controlled:bool,dt:float)->String:
	if not partner or visitor!=life.world.selected or not (controlled or actor==partner):return ""
	var other=partner if controlled else life.world.avatar
	var gaze=actor.model.get_meta("gaze")
	gaze.partner=other.skeleton
	# A passing player keeps the gait and heading. Wheelchairs retain
	# their route orientation, with gaze and arm movement only.
	if controlled and actor.pace>.05:return ""
	if not actor.route:
		var dir:Vector3=(other.global_position-actor.global_position).slide(Vector3.UP)
		if dir.length_squared()>.01:
			actor.rotation.y=rotate_toward(actor.rotation.y,atan2(-dir.x,-dir.z),4.*dt)
			actor.returning_from_talk=not controlled
	if controlled:return "Gesture" if left>1.15 else "Idle"
	if left>1.6:return "Idle"
	if actor.motion.has_animation("Gesture") and left>.65:return "Gesture"
	return "Talk"
