extends RefCounted
# The six generic playable adults have one home plot each. The other two
# gardens stay private until a household grants a specific request.
const PLOTS:=["01a","02a","03a","04a","01b","02b"]
const LOAD:=6
const PRICE:=2
const ORDERS:=[1,2,3]
const COOLDOWN_DAYS:=2

static func garden_for(role:int)->String:
	return PLOTS[role] if role>=0 and role<PLOTS.size() else ""

static func current(s,id:String)->Dictionary:
	return s.state.get("orchard",{}).get(id,{"picked":{},"count":0,"place":"home","batch":0,"served":0})

static func state_of(plot:Dictionary,index:int,day:int)->String:
	var picked:=int(plot.picked.get(str(index),0))
	if not picked or day-picked>=COOLDOWN_DAYS:return "ripe"
	return "picked" if day==picked else "growing"

static func at_table(s)->String:
	for id in s.state.get("orchard",{}):
		if current(s,id).place=="table":return id
	return ""

static func receipt(id:String,plot:Dictionary)->String:
	return "apple/%s/%d/%d"%[id,int(plot.batch),int(plot.served)+1]

# The candidate fruit, basket and order only become visible as committed
# changes after the normal slot, including the existing ledger, was written.
static func commit(g,id:String,next:Dictionary,payment:=0,order:="")->bool:
	if g.Saves.benchmark or id!=garden_for(g.world.selected) or id.is_empty():return false
	var s=g.summer
	var state:Dictionary=s.state
	var previous:Dictionary=state.get("orchard",{})
	var had_garden:=state.has("orchard")
	var update:=previous.duplicate()
	update[id]=next
	var role:int=g.world.selected
	var wallet=state.wallet[role]
	var lines:int=state.ledger.size()
	if payment>0 and (order.is_empty() or not s.book(order,payment,role,"Apfelverkauf %s · Korb %d · Kunde %d"%[id,next.batch,next.served])):return false
	state.orchard=update
	if g.save_progress():return true
	if had_garden:state.orchard=previous
	else:state.erase("orchard")
	if payment>0:
		state.wallet[role]=wallet
		state.rewarded.erase(order)
		state.ledger.resize(lines)
	return false

static func harvest(g,id:String,index:int)->bool:
	var s=g.summer
	var next:=current(s,id).duplicate(true)
	if g.held>=0 or index<0 or index>=18 or next.place!="home" or next.count>=LOAD or s.dark():return false
	if state_of(next,index,int(s.state.day))!="ripe":return false
	next.picked[str(index)]=int(s.state.day)
	next.count=int(next.count)+1
	return commit(g,id,next)

static func move(g,id:String,destination:String)->bool:
	var s=g.summer
	var next:=current(s,id).duplicate(true)
	match destination:
		"hands":
			if g.held>=0:return false
			if not ((next.place=="home" and next.count==LOAD) or (next.place=="table" and next.count==0)):return false
		"table":
			if next.place!="hands" or next.count!=LOAD or at_table(s)!="":return false
			next.batch=int(next.batch)+1
			next.served=0
		"home":
			if next.place!="hands":return false
			next.served=0
		_:return false
	next.place=destination
	return commit(g,id,next)

static func sell(g,id:String,expected:String,buyer:int)->bool:
	var s=g.summer
	var next:=current(s,id).duplicate(true)
	if not g.orchard or g.orchard.phase!="serve" or not g.orchard.can_serve():return false
	if s.dark() or next.place!="table" or buyer!=int(next.served) or buyer<0 or buyer>=ORDERS.size():return false
	if receipt(id,next)!=expected or next.count<ORDERS[buyer]:return false
	next.count=int(next.count)-ORDERS[buyer]
	next.served=buyer+1
	return commit(g,id,next,PRICE*ORDERS[buyer],expected)
