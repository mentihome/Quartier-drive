extends RefCounted
## One open order shared by the six roles. Work is saved independently of
## picking up the lance. Only the returning customer can settle a clean car.
const FEE:=12
const WIDTH:=8
const CELLS:=2*WIDTH
const CLEAN:=(1<<CELLS)-1

static func read(g)->Dictionary:
	return g.summer.state.get("car_wash",{})

static func receipt(number:int)->String:
	return "car_wash/%d"%number

static func valid(s:Dictionary)->bool:
	var row=s.get("car_wash",{})
	if not row is Dictionary:return false
	var paid:=0
	if not row.is_empty():
		if row.size()!=5 or not row.get("paid") is bool:return false
		for key in ["number","day","worker","clean"]:
			var n=row.get(key)
			if not (n is int or n is float) or not is_finite(n) or n!=floor(n) or n<0 or n>2147483647:return false
		if row.number<1 or row.number>row.day or row.day>s.day:return false
		if row.worker>=6 or row.clean>CLEAN or (row.paid and row.clean!=CLEAN):return false
		paid=int(row.number)-int(not row.paid)
	var count:=0
	for id in s.rewarded:
		if not id is String or not id.begins_with("car_wash/"):continue
		var n:=int(id.get_slice("/",1))
		if n<1 or n>paid or id!=receipt(n) or s.rewarded[id]!=true:return false
		count+=1
	return count==paid

static func due(g)->bool:
	var row:=read(g)
	return row.is_empty() or (row.paid and g.summer.state.day>row.day)

static func assigned(g)->bool:
	var row:=read(g)
	return not row.is_empty() and not row.paid and row.worker==g.world.selected and not g.summer.dark()

static func store(g,row:Dictionary)->bool:
	if g.Saves.benchmark:return false
	var s:Dictionary=g.summer.state
	var previous=s.get("car_wash")
	var id:=receipt(row.number)
	var balance=s.wallet[row.worker]
	if row.paid and not g.summer.book(id,FEE,row.worker,"Autowäsche"):return false
	s.car_wash=row
	if g.save_progress():return true
	if previous==null:s.erase("car_wash")
	else:s.car_wash=previous
	if row.paid:
		s.wallet[row.worker]=balance
		s.rewarded.erase(id)
		s.ledger.pop_back()
	return false

static func accept(g)->bool:
	if not due(g) or g.summer.dark():return false
	return store(g,{"number":int(read(g).get("number",0))+1,"worker":g.world.selected,"day":int(g.summer.state.day),"clean":0,"paid":false})

static func rinse(g,cell:int)->bool:
	if not assigned(g) or cell<0 or cell>=CELLS:return false
	var row:=read(g).duplicate()
	var bit:=1<<cell
	if int(row.clean)&bit:return false
	row.clean=int(row.clean)|bit
	return store(g,row)

static func settle(g,number:int)->bool:
	if not assigned(g):return false
	var row:=read(g).duplicate()
	if row.number!=number or row.clean!=CLEAN:return false
	row.paid=true
	row.day=int(g.summer.state.day)
	return store(g,row)
