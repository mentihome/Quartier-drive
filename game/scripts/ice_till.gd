extends RefCounted
## One borrowed cart. Route is a fraction of the measured road, independent of
## coordinates in the user's save. Costs and receipts use the campaign ledger.
const COST:=3
const PRICE:=4
const MENU:=["Vanille","Erdbeere","Pistazie","Schoggi","Himbeere"]
const ORDERS:=[1,2,0]
const DOCKED:=10000

# The batch number fixes both the assortment and the requests. No extra
# save fields or random rerolls when reopening an order or switching roles.
static func flavour(batch:int,key:int)->int:
	return ((batch-1)*ORDERS.size()+key)%MENU.size()

static func order(batch:int,buyer:int)->int:
	return (ORDERS[buyer]+batch-1)%ORDERS.size()

static func request(batch:int,buyer:int)->int:
	return flavour(batch,order(batch,buyer))

static func initial()->Dictionary:
	return {"route":0,"seller":-1,"batch":0,"sold":0,"last":0}

static func read(g)->Dictionary:
	return g.summer.state.get("ice",initial())

static func receipt(batch:int,index:int)->String:
	return "ice/%d/%d"%[batch,index]

static func valid(s:Dictionary)->bool:
	var info=s.get("ice",initial())
	if not info is Dictionary or info.size()!=5:return false
	for key in ["route","seller","batch","sold","last"]:
		var value=info.get(key)
		if not (value is int or value is float) or not is_finite(value) or value!=floor(value) or value>2147483647:return false
	if info.route<0 or info.route>DOCKED or info.seller< -1 or info.seller>=6:return false
	if info.batch<0 or info.batch>s.day or info.sold<0 or info.sold>ORDERS.size():return false
	if info.batch==0:
		if info.seller!=-1 or info.sold!=0 or info.last!=0:return false
	elif info.route!=DOCKED or info.seller<0 or info.last<info.batch or info.last>s.day:return false
	var entries:=0
	for id in s.rewarded:
		if not id is String or not id.begins_with("ice/"):continue
		var parts:Array=id.split("/")
		if parts.size()!=3 or not s.rewarded[id]:return false
		var batch:=int(parts[1])
		var index:=int(parts[2])
		if batch<1 or batch>info.batch or index<0 or index>ORDERS.size() or id!=receipt(batch,index):return false
		if batch==info.batch and index>info.sold:return false
		entries+=1
	return entries==(0 if info.batch==0 else (int(info.batch)-1)*(1+ORDERS.size())+1+int(info.sold))

static func store(g,next:Dictionary,value:=0)->bool:
	if g.Saves.benchmark:return false
	var s:Dictionary=g.summer.state
	var previous=s.get("ice")
	var actor:int=g.world.selected
	var wallet=s.wallet[actor]
	var id:=receipt(next.batch,next.sold)
	if value:
		var label:="Glacevorrat" if value<0 else "Glace · "+str(MENU[request(next.batch,next.sold-1)])
		if not g.summer.book(id,value,actor,label):return false
	s.ice=next
	if g.save_progress():return true
	if previous==null:s.erase("ice")
	else:s.ice=previous
	if value:
		s.wallet[actor]=wallet
		s.rewarded.erase(id)
		s.ledger.pop_back()
	return false

static func advance(g,position:int)->bool:
	var state:=read(g).duplicate()
	if state.batch!=0 or position<=state.route or position>DOCKED:return false
	state.route=position
	return store(g,state)

static func may_open(g)->bool:
	var row:=read(g)
	return not g.summer.dark() and row.route==DOCKED and (row.batch==0 or (row.sold==ORDERS.size() and g.summer.state.day>row.last))

static func stock(g)->bool:
	if not may_open(g) or g.summer.state.wallet[g.world.selected]<COST:return false
	var next:=read(g).duplicate()
	next.seller=g.world.selected
	next.batch=int(next.batch)+1
	next.last=int(g.summer.state.day)
	next.sold=0
	return store(g,next,-COST)

static func ticket(g)->String:
	var row:=read(g)
	if row.seller!=g.world.selected or row.sold>=ORDERS.size() or g.summer.dark():return ""
	return receipt(row.batch,int(row.sold)+1)

static func sell(g,id:String,choice:int)->bool:
	if id.is_empty() or ticket(g)!=id:return false
	var row:=read(g).duplicate()
	if request(row.batch,row.sold)!=choice:return false
	row.sold=int(row.sold)+1
	row.last=int(g.summer.state.day)
	return store(g,row,PRICE)
