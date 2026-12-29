extends RefCounted
## Separate from the timed campaign drills. Local millimetres relative to
## the middle of the receiving mat. A bundle on the mat is represented by [].
const Orchard=preload("res://scripts/orchard_orders.gd")
const OFFSET:={
	"01a":Vector2(-.46,3.91),"02a":Vector2(-1.34,-.56),
	"03a":Vector2(-3.69,1.85),"04a":Vector2(-1.55,1.68),
	"01b":Vector2(-1.8,.45),"02b":Vector2(-2.1,.45)}
const TOTAL:=18
const WIDTH:=645
const DEPTH:=1420
const REGROW:=2

static func whole(n:Variant,lo:int,hi:int)->bool:
	return (n is int or n is float) and is_finite(n) and lo<=n and n<=hi and n==floor(n)

static func valid(s:Dictionary)->bool:
	var jobs=s.get("leaves",{})
	if not jobs is Dictionary:return false
	for id in jobs:
		if id not in OFFSET:return false
		var item=jobs[id]
		if not item is Dictionary or item.size()!=4:return false
		if not whole(item.get("role"),0,5) or item.role==Orchard.PLOTS.find(id):return false
		if not whole(item.get("day"),1,int(s.day)) or not whole(item.get("done"),0,int(s.day)):return false
		if item.done!=0 and item.done<item.day:return false
		var groups=item.get("groups")
		if not groups is Array or groups.size()!=TOTAL:return false
		for p in groups:
			if not p is Array:return false
			if p.is_empty():continue
			if p.size()!=2 or not whole(p[0],-WIDTH,WIDTH) or not whole(p[1],-DEPTH,-1):return false
		if (item.done>0)!=(groups.count([])==TOTAL):return false
	return true

static func read(g,id:String)->Dictionary:
	return g.summer.state.get("leaves",{}).get(id,{})

static func ready(g,person:int)->bool:
	var id:=Orchard.garden_for(person)
	if not OFFSET.has(id) or g.world.selected not in range(6) or person==g.world.selected or g.Saves.benchmark:return false
	if g.summer.dark() or g.held>=0 or g.basket_busy() or g.tips.bond(g,person).get("hurt",false):return false
	var info:=read(g,id)
	return info.is_empty() or (info.done>0 and g.summer.state.day-info.done>=REGROW)

static func active(g,id:String)->bool:
	var info:=read(g,id)
	return info.get("role",-1)==g.world.selected and info.get("done",-1)==0

static func accept(g,person:int)->bool:
	if not ready(g,person) or g.conversation.speaker!=g.world.npcs[person].node:return false
	var groups:=[]
	for i in TOTAL:
		groups.append([roundi((i%6-2.5)*221.+46.*sin(i*3.8)),-355-(i/6)*418+roundi(103.*cos(i*5.))])
	return store(g,Orchard.garden_for(person),{"day":int(g.summer.state.day),"done":0,
		"role":g.world.selected,"groups":groups})

static func store(g,id:String,next:Dictionary)->bool:
	var s:Dictionary=g.summer.state
	var before:Dictionary=s.get("leaves",{})
	var update:=before.duplicate()
	var done:bool=next.done>0
	if done and (not active(g,id) or next.groups.count([])!=TOTAL):return false
	update[id]=next
	s.leaves=update
	var ok:bool
	if done:
		var owner:=Orchard.PLOTS.find(id)
		var pair:String=g.greetings.pair(g.world.selected,owner)
		var bond:Dictionary=g.tips.bond(g,owner).duplicate()
		if bond.is_empty():bond={"trust":0,"greeted":0}
		bond.trust=mini(100,int(bond.trust)+1)
		ok=g.greetings.store_bond(g,pair,bond)
	else:
		ok=g.save_progress()
	if not ok:
		if before.is_empty():s.erase("leaves")
		else:s.leaves=before
	return ok

## Only bundles inside the fan ahead of the *actual* nozzle are pushed.
## The border stops lateral escape. Crossing the far edge banks that bundle.
static func gust(groups:Array,tip:Vector2,axis:Vector2,dt:float)->int:
	var moving:=0
	for i in TOTAL:
		if groups[i].is_empty():continue
		var p:=Vector2(groups[i][0],groups[i][1])*.001
		var offset:=p-tip
		var depth:=offset.dot(axis)
		if depth<0. or depth>1.60:continue
		var side:=axis.cross(offset)
		var width:=.155+depth*.32
		if absf(side)>width:continue
		var velocity:=(axis+axis.orthogonal()*side*.28)*(.96-.32*depth)*(.99-.33*absf(side)/width)
		p+=velocity*minf(dt,.05)
		var z:=maxi(-DEPTH,roundi(p.y*1000.))
		var next:=[] if z>=0 else [clampi(roundi(p.x*1000.),-WIDTH,WIDTH),z]
		if next.is_empty() or next[0]!=groups[i][0] or next[1]!=groups[i][1]:
			groups[i]=next
			moving|=1<<i
	return moving
