extends RefCounted
## One shared line, four household loads. A timestamp is the minute when
## the towel is ready. Its sign flips when the towel is folded.
const PIECES:=4
const HOMES:=4
const DRY_MINUTES:=2
const DAMP_MINUTES:=4
const INTERVAL:=2
const SLOT:=9

static func now(s:Dictionary)->int:
	return int(s.day)*1440+int(s.minutes)

static func integer(n:Variant,lo:int,hi:int)->bool:
	return (n is float or n is int) and is_finite(n) and floor(n)==n and n>=lo and n<=hi

static func valid(v:Dictionary)->bool:
	var s:Dictionary=v.summer
	if not s.has("laundry"):return v.held!=SLOT
	var page=s.laundry
	if not page is Dictionary or not page.get("last") is Array or page.last.size()!=HOMES:return false
	for date in page.last:
		if not integer(date,0,int(s.day)):return false
	if not page.has("load"):return page.size()==1 and v.held!=SLOT
	var row=page.load
	if page.size()!=2 or not row is Dictionary or row.size()!=5:return false
	if not integer(row.get("home"),0,HOMES-1) or not integer(row.get("role"),0,5):return false
	if not integer(row.get("day"),1,int(s.day)):return false
	var last:int=page.last[int(row.home)]
	if last and row.day-last<INTERVAL:return false
	if not row.get("towels") is Array or row.towels.size()!=PIECES or not row.get("place") in ["out","line","back"]:return false
	for stamp in row.towels:
		if not integer(stamp,-now(s),now(s)+DAMP_MINUTES):return false
		if stamp!=0 and absi(int(stamp))<int(row.day)*1440+DRY_MINUTES:return false
		if row.place=="out" and stamp!=0 or row.place=="back" and stamp>=0:return false
	if row.place=="line":return v.held!=SLOT
	return v.held==SLOT and v.selected==row.role

# Story time stops before nightfall and midnight. Continue drying at the
# normal rate at these boundaries without advancing any story clock.
static func capped_minute(state:Dictionary):
	var load:Dictionary=state.get("laundry",{}).get("load",{})
	if load.get("place")!="line":return
	for i in PIECES:
		var stamp:int=load.towels[i]
		if stamp>now(state):load.towels[i]=stamp-1

static func current(g)->Dictionary:
	return g.summer.state.get("laundry",{}).get("load",{})

static func ready(g,home:int)->bool:
	if home<0 or home>=HOMES or not current(g).is_empty() or g.held>=0 or g.summer.dark():return false
	var s:Dictionary=g.summer.state
	var last:int=s.get("laundry",{}).get("last",[0,0,0,0])[home]
	return not last or s.day-last>=INTERVAL

static func assigned(g)->bool:
	return current(g).get("role",-1)==g.world.selected

static func remaining(row:Dictionary)->int:
	# JSON restores numbers as floats. Array.count(0) misses 0.0.
	var total:=0
	for stamp in row.towels:
		if stamp==0:total+=1
	return total

static func complete(row:Dictionary)->bool:
	for stamp in row.towels:
		if stamp>=0:return false
	return true

# Commit the basket, household credit and progress together, including
# the visible drop position. Roll back every changed field on write failure.
static func store(g,row:Dictionary,point:Vector3,done:=false,withdraw:=false)->bool:
	if g.Saves.benchmark:return false
	var s:Dictionary=g.summer.state
	var previous=s.get("laundry")
	var page:Dictionary=previous.duplicate(true) if previous!=null else {"last":[0,0,0,0]}
	var home:int=row.home
	var item:Dictionary=g.items[SLOT]
	var held:int=g.held
	var before:=[item.zone,item.node.position,item.done]
	if done or withdraw:
		if done:page.last[home]=int(s.day)
		page.erase("load")
	else:
		page.load=row
	s.laundry=page
	item.done=done or withdraw
	item.zone="outside" if row.place=="line" else "room"+str(home)
	item.node.position=point
	g.held=-1 if done or withdraw or row.place=="line" else SLOT
	var ok:bool
	if done and row.role!=home:
		var pair:String=g.greetings.pair(row.role,home)
		var bond:Dictionary=g.tips.bond(g,home).duplicate()
		if bond.is_empty():bond={"trust":0,"greeted":0}
		bond.trust=mini(100,int(bond.trust)+1)
		ok=g.greetings.store_bond(g,pair,bond)
	else:
		ok=g.save_progress()
	if ok:
		g._refresh_visibility()
		item.label.hide()
		return true
	if previous==null:s.erase("laundry")
	else:s.laundry=previous
	g.held=held
	item.zone=before[0]
	item.node.position=before[1]
	item.done=before[2]
	return false

static func start(g,home:int,at:Vector3)->bool:
	if not ready(g,home):return false
	return store(g,{"home":home,"role":g.world.selected,"day":int(g.summer.state.day),"place":"out","towels":[0,0,0,0]},at)

static func line(g,at:Vector3)->bool:
	if not assigned(g) or g.held!=SLOT or current(g).place!="out":return false
	var row:=current(g).duplicate(true)
	row.place="line"
	return store(g,row,at)

static func peg(g,index:int,at:Vector3)->bool:
	if not assigned(g) or g.held>=0 or index<0 or index>=PIECES or current(g).place!="line":return false
	var row:=current(g).duplicate(true)
	var time:=now(g.summer.state)
	var stamp:int=row.towels[index]
	if stamp<0 or stamp>time:return false
	var duration:=DAMP_MINUTES if g.world.detail.weather.wet or g.summer.dark() else DRY_MINUTES
	row.towels[index]=time+duration if stamp==0 else -stamp
	return store(g,row,at)

static func collect(g,at:Vector3)->bool:
	if not assigned(g) or g.held>=0 or current(g).place!="line" or not complete(current(g)):return false
	var row:=current(g).duplicate(true)
	row.place="back"
	return store(g,row,at)

static func deliver(g,home:int,at:Vector3)->bool:
	if not assigned(g) or g.held!=SLOT:return false
	var row:=current(g)
	if row.home!=home or row.place!="back" or not complete(row):return false
	return store(g,row,at,true)

static func leave_at_home(g,home:int,at:Vector3)->bool:
	if not assigned(g) or g.held!=SLOT:return false
	var row:=current(g)
	if row.home!=home or row.place!="out":return false
	return store(g,row,at,false,true)
