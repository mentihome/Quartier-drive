extends RefCounted
## The physical job is separate from the paid story drill on the pitch.
const VERSION:="cut/01a"
const OWNER:=0
const NEXT_GROWTH:=2
const CELLS:=Vector2i(8,14)
const TILE:=.21
const FIRST:=Vector2(-7.53,-48.47)
const PARK:=FIRST-Vector2(0,.3)
const HANDLE:=1.27
const PAD:=Rect2(-8.37,-49.78,3.0,4.99)
const TOTAL:=CELLS.x*CELLS.y

static func owner_for(g)->bool:
	return g.world.selected>OWNER and g.world.selected<6 and not g.Saves.benchmark and not g.summer.dark()

static func valid(data:Variant,today:int)->bool:
	if not data is Dictionary:return false
	if data.is_empty():return true
	if data.size()!=5 or data.get("id")!=VERSION:return false
	var helper=data.get("role")
	var accepted=data.get("accepted")
	var finished=data.get("finished")
	for n in [helper,accepted,finished]:
		if not (n is float or n is int) or not is_finite(n) or floor(n)!=n:return false
	if helper<=OWNER or helper>=6 or accepted<1 or accepted>today:return false
	if finished!=0 and (finished<accepted or finished>today):return false
	var cuts=data.get("cuts")
	if not cuts is String or cuts.length()!=TOTAL or cuts.count("0")+cuts.count("1")!=TOTAL:return false
	return (finished>0)==(cuts.count("1")==TOTAL)

static func active(g)->bool:
	var info:Dictionary=g.summer.state.get("care",{})
	return info.get("role",-1)==g.world.selected and info.get("finished",-1)==0

static func ready(g)->bool:
	if not owner_for(g) or g.held>=0 or g.basket_busy():return false
	if g.tips.bond(g,OWNER).get("hurt",false):return false
	var info:Dictionary=g.summer.state.get("care",{})
	return info.is_empty() or (info.finished>0 and g.summer.state.day-info.finished>=NEXT_GROWTH)

static func accept(g)->bool:
	if not ready(g) or g.conversation.speaker!=g.world.npcs[OWNER].node:return false
	return store(g,{"id":VERSION,"role":g.world.selected,"accepted":int(g.summer.state.day),"finished":0,"cuts":"0".repeat(TOTAL)})

static func store(g,info:Dictionary)->bool:
	var s:Dictionary=g.summer.state
	var former:Dictionary=s.get("care",{})
	s.care=info
	var ok:bool
	if info.finished>0:
		if former.is_empty() or former.finished>0 or former.role!=g.world.selected:
			s.care=former
			return false
		var pair:String=g.greetings.pair(g.world.selected,OWNER)
		var bond:Dictionary=g.tips.bond(g,OWNER).duplicate()
		if bond.is_empty():bond={"trust":0,"greeted":0}
		bond.trust=mini(100,int(bond.trust)+1)
		ok=g.greetings.store_bond(g,pair,bond)
	else:
		ok=g.save_progress()
	if not ok:
		if former.is_empty():s.erase("care")
		else:s.care=former
	return ok

static func position(i:int)->Vector2:
	return FIRST+Vector2(i%CELLS.x,floori(float(i)/CELLS.x))*TILE

# Sweep a 42 cm reel across the actual displacement. A turn, reverse stroke
# or brush with the fence must not clear a stripe through the whole yard.
static func cut(g,old:Vector2,now:Vector2,axis:Vector2)->int:
	if not active(g) or not owner_for(g):return 0
	var distance:=(now-old).dot(axis)
	if distance<.001 or now.distance_to(old)>.45:return 0
	var info:Dictionary=g.summer.state.care.duplicate()
	var added:=0
	for i in TOTAL:
		if info.cuts[i]=="1":continue
		var cell:=position(i)
		var gap:=cell-Geometry2D.get_closest_point_to_segment(cell,old,now)
		if absf(gap.dot(axis.orthogonal()))>TILE or absf(gap.dot(axis))>TILE*.55:continue
		info.cuts[i]="1"
		added+=1
	if added==0:return 0
	if "0" not in info.cuts:info.finished=int(g.summer.state.day)
	return added if store(g,info) else -1
