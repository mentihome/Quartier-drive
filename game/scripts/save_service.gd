extends RefCounted

# The exported benchmark must never read, migrate or overwrite a player's save.
static var tour:String="auto" if "--tour" in OS.get_cmdline_user_args() else ("play" if "--tour-play" in OS.get_cmdline_user_args() else "")
static var benchmark:bool=tour!="" or (not OS.has_feature("mobile") and "--benchmark" in OS.get_cmdline_user_args())
static var from_menu:=false
static var tour_role:=0

# Change the save guard only once the old scene has been detached. All nodes
# in that scene (including the save callback on exit) see their original mode.
static func change_tour(tree:SceneTree,mode:String,role:int=0)->bool:
	if not mode in ["auto","play",""] or tree.current_scene==null:return false
	if tree.reload_current_scene()!=OK:return false
	tour_role=role
	tour=mode
	benchmark=mode!=""
	from_menu=benchmark
	return true

static func scripted()->bool:
	return benchmark and tour!="play"

const PATH = "user://summer_v2.json"
const LEGACY = "neighbors_story_v1.json"
const ITEMS = ["crate","basket","decor","tool","snack","ball","kit","pot","bowl","linen"]

static func _number(x:Variant) -> bool:
	return (x is int or x is float) and is_finite(x)

static func _integer(x:Variant, low:int=0, high:int=2147483647) -> bool:
	return _number(x) and x >= low and x <= high and floor(x) == x

static func _counts(values:Variant) -> bool:
	if not values is Dictionary: return false
	for key in values:
		if not key is String or not _integer(values[key]): return false
	return true

static func _errands(v:Dictionary) -> bool:
	if not _integer(v.get("mission"),0,7): return false
	for key in ["matches","reputation","trophies"]:
		if not _integer(v.get(key,0)): return false
	if not _counts(v.get("skills",{})) or not v.get("side_done",[]) is Array: return false
	for id in v.get("side_done",[]):
		if not id in ["tool","snack"]: return false
	return true

const Cast=preload("res://scripts/characters.gd")

static func _bonds(bonds:Variant,day:int)->bool:
	if not bonds is Dictionary or bonds.size()>66:return false
	for id in bonds:
		if not id is String or id.count("/")!=1:return false
		var a:String=id.get_slice("/",0)
		var b:String=id.get_slice("/",1)
		if a==b or not a.begins_with("adult"):return false
		if a not in Cast.IDS or b not in Cast.IDS:return false
		var item=bonds[id]
		if not item is Dictionary:return false
		if item.has("hurt"):
			if not b.begins_with("adult") or not item.hurt is bool or not item.hurt:return false
			if not _integer(item.get("hurt_day"),1,day):return false
			if item.has("apology") and (not item.apology is bool or not item.apology):return false
			if item.size()!=(5 if item.has("apology") else 4):return false
		elif item.size()!=2:return false
		for field in ["trust","greeted"]:
			var value=item.get(field)
			if not _integer(value):return false
		if item.has("hurt") and item.hurt_day<item.greeted:return false
		if item.trust<0 or item.trust>100 or item.greeted<0 or item.greeted>day:return false
	return true

static func _summer(s:Dictionary) -> bool:
	if not _integer(s.get("step"),0,47) or not _integer(s.get("owned"),-1,5): return false
	if not _integer(s.get("day"),1) or not _integer(s.get("minutes"),0,1439): return false
	if not _bonds(s.get("bonds",{}),int(s.day)):return false
	if not s.get("night") in ["off","hint","called","done"]: return false
	# Older V2 reports use the saved selection until first load.
	if s.has("reporter") and (s.night!="called" or not _integer(s.reporter,0,5)):return false
	# Absent in older V2 saves. The patrol survives a morning or a change of role.
	if s.has("patrol"):
		var row=s.patrol
		if not row is Dictionary or s.step<14 or s.night=="off":return false
		if row.get("post") not in ["gate","line"] or not _integer(row.get("bands"),1,2):return false
		if row.get("phase") not in ["seek","marked","done"]:return false
		if row.phase=="done":
			if row.size()!=4 or not _integer(row.get("finished"),1,int(s.day)):return false
		elif row.size()!=3:return false
	for key in ["club","unity","rival"]:
		if not _integer(s.get(key)): return false
	for key in ["strip","badge"]:
		if not s.get(key) is String: return false
	if not s.get("help") is bool or not s.get("champion",false) is bool: return false
	if not _integer(s.get("rounds",0),0,3) or not _integer(s.get("wins",0),0,s.get("rounds",0)): return false
	# Between the first gate and the finish M05 reads the running clock.
	if s.step in [18,19] and not s.has("clock"): return false
	if s.step == 44 and not s.has("wins"): return false
	for key in ["best","clock"]:
		if not _number(s.get(key,0)) or s.get(key,0)<0: return false
	if not s.get("wallet") is Array or s.wallet.size()!=6: return false
	for amount in s.wallet:
		if not _integer(amount): return false
	if not s.get("ledger") is Array: return false
	for line in s.ledger:
		if not line is String: return false
	for key in ["team","seen"]:
		if not s.get(key) is Array: return false
		for member in s[key]:
			if not _integer(member,0,5) or s[key].count(member)!=1: return false
	for key in ["experience","friends","rewarded","choices"]:
		if not s.get(key) is Dictionary: return false
	for id in s.experience.keys()+s.friends.keys():
		if not id in ["0","1","2","3","4","5"]: return false
	if not _counts(s.friends): return false
	for stats in s.experience.values():
		if not _counts(stats): return false
	for paid in s.rewarded.values():
		if not paid is bool: return false
	for choice in s.choices.values():
		if choice!=null and not (choice is String or choice is bool or _number(choice)): return false
	return s.choices.get("M12-build","") is String

static func _position(d:Variant, length:int, carried:bool=false) -> bool:
	if not d is Array or d.size()!=length: return false
	for i in range(1,length):
		if not _number(d[i]) or abs(d[i])>1000000: return false
	if not d[0] in ["outside","room0","room1","room2","room3","room4","room5"]: return false
	# 0.4 carried objects retain their previous room until dropped.
	if carried: return true
	if d[0]=="outside": return abs(d[1])<=250 and abs(d[3])<=250 and abs(d[2])<150
	return abs(d[1]+90)<=5 and abs(d[3])<=6 and abs(d[2]-180)<=5

const Linen=preload("res://scripts/linen_order.gd")
const Wash=preload("res://scripts/wash_order.gd")
const Ice=preload("res://scripts/ice_till.gd")
const Leaves=preload("res://scripts/leaf_orders.gd")
const Care=preload("res://scripts/reel_care.gd")
const Trade=preload("res://scripts/orchard_orders.gd")

static func _orchard(v:Dictionary)->bool:
	var s:Dictionary=v.summer
	var data=s.get("orchard",{})
	if not data is Dictionary or data.size()>Trade.PLOTS.size():return false
	var hands:=false
	var table:=false
	var payments:=0
	for id in data:
		if not id is String or id not in Trade.PLOTS:return false
		var plot=data[id]
		if not plot is Dictionary or plot.size()!=5:return false
		if not _integer(plot.get("count"),0,Trade.LOAD) or not _integer(plot.get("served"),0,Trade.ORDERS.size()):return false
		if not _integer(plot.get("batch")) or not plot.get("picked") is Dictionary:return false
		if plot.picked.size()>18 or plot.picked.size()<plot.count:return false
		for i in plot.picked:
			if not i is String or not i.is_valid_int() or str(int(i))!=i or int(i)<0 or int(i)>17:return false
			if not _integer(plot.picked[i],1,int(s.day)):return false
		match plot.get("place"):
			"hands":
				if hands or v.held!=-1 or v.location[0]!="outside" or Trade.garden_for(int(v.selected))!=id:return false
				if not ((plot.count==Trade.LOAD and plot.served==0) or (plot.count==0 and plot.served==Trade.ORDERS.size())):return false
				hands=true
			"table":
				if table or plot.batch<1:return false
				var expected:=Trade.LOAD
				for i in int(plot.served):expected-=Trade.ORDERS[i]
				if plot.count!=expected:return false
				table=true
			"home":
				if plot.served!=0:return false
			_:return false
		# A home or carried basket may only refer to a finished batch.
		if plot.place=="hands" and plot.count==0 and plot.batch<1:return false
		if plot.batch>0:
			var sold:int=plot.served if plot.place=="table" else Trade.ORDERS.size()
			payments+=(int(plot.batch)-1)*Trade.ORDERS.size()+sold
	# Bound work by the receipts actually saved, never by a claimed batch number.
	var recorded:=0
	for key in s.rewarded:
		if not key is String or not key.begins_with("apple/"):continue
		var tokens=key.split("/")
		if tokens.size()!=4 or not data.has(tokens[1]) or not s.rewarded[key]:return false
		var plot:Dictionary=data[tokens[1]]
		var batch:=int(tokens[2])
		var customer:=int(tokens[3])
		if batch<1 or batch>plot.batch or customer<1 or customer>Trade.ORDERS.size():return false
		if key!=Trade.receipt(tokens[1],{"batch":batch,"served":customer-1}):return false
		if batch==plot.batch and plot.place=="table" and customer>plot.served:return false
		recorded+=1
	return recorded==payments

static func valid(v:Dictionary) -> bool:
	if v.has("ground_revision") and not _integer(v.ground_revision,1,1): return false
	if not _integer(v.get("version"),2,2) or not _errands(v): return false
	for key in ["matches","reputation","trophies","skills","side_done"]:
		if not v.has(key): return false
	if not v.get("summer") is Dictionary or not _summer(v.summer): return false
	if not _integer(v.get("selected"),0,5) or not _integer(v.get("held"),-1,ITEMS.size()-1): return false
	if not _position(v.get("location"),4) or not v.get("objects") is Dictionary: return false
	if not Leaves.valid(v.summer) or not Linen.valid(v):return false
	if v.has("cellar"):
		if not v.cellar is bool or not v.cellar or not v.location[0] in ["room0","room1","room2","room3"]:return false
		if int(v.held) not in [-1,Linen.SLOT]:return false
	if not Ice.valid(v.summer) or not Wash.valid(v.summer):return false
	if not _orchard(v) or not Care.valid(v.summer.get("care",{}),int(v.summer.day)):return false
	for i in ITEMS.size():
		var id:String=ITEMS[i]
		var d:Variant=v.objects.get(id)
		if id=="linen" and not v.objects.has(id) and not v.summer.get("laundry",{}).has("load"):continue
		if id=="bowl" and v.summer.owned==-1:
			if i==v.held or not d is Array or d.size()!=6 or d[0]!="stock": return false
			for n in d.slice(1):
				if not _number(n): return false
		elif not _position(d,6,i==v.held): return false
		if id=="linen" and v.summer.get("laundry",{}).has("load"):
			var row:Dictionary=v.summer.laundry.load
			if d[5]!=0:return false
			if row.place=="line":
				if d[0]!="outside" or absf(d[1]+.96)>.01 or absf(d[3]+12.47)>.01:return false
			elif d[0]!="room"+str(int(row.home)):return false
	if v.held>=0:
		var id:String=ITEMS[int(v.held)]
		if id in v.side_done or (v.held<3 and v.mission>v.held+1): return false
		if id=="ball" and v.summer.step>=4 or id=="kit" and v.summer.step>=6: return false
	return true

static func _parse(path:String) -> Dictionary:
	var j:=JSON.new()
	if FileAccess.file_exists(path) and j.parse(FileAccess.get_file_as_string(path))==OK and j.data is Dictionary:
		return j.data
	return {}

static func read_file(path:String) -> Dictionary:
	var data:=_parse(path)
	return data if valid(data) else {}

# Slot 0 keeps the historic filename, backup and importer. The selector
# contains a number only. An invalid selector must not redirect writes.
const ACTIVE:="user://summer_active"
const SLOTS:=6

static func active_slot()->int:
	if benchmark or not FileAccess.file_exists(ACTIVE):return 0
	var selected:=FileAccess.open(ACTIVE,FileAccess.READ)
	if not selected or selected.get_length()!=1:return -1
	var value:=selected.get_as_text()
	for i in SLOTS:
		if value==str(i):return i
	return -1

static func slot_path(i:int)->String:
	return PATH if i==0 else "user://summer_v2_%d.json"%i

static func occupied(i:int)->bool:
	if benchmark or i<0 or i>=SLOTS:return true
	for suffix in ["",".bak",".tmp",".prev"]:
		if FileAccess.file_exists(slot_path(i)+suffix):return true
	return i==0 and not original_legacy().is_empty()

static func read_slot(i:int)->Dictionary:
	if benchmark or i<0 or i>=SLOTS:return {}
	var path:=slot_path(i)
	var v:=read_file(path)
	return read_file(path+".bak") if v.is_empty() else v

static func restore()->Dictionary:
	return read_slot(active_slot())

static func select_slot(i:int,create:bool)->bool:
	if benchmark or i<0 or i>=SLOTS:return false
	if create:
		if occupied(i):return false
	elif read_slot(i).is_empty() and (i!=0 or original_legacy().is_empty()):return false
	var f:=FileAccess.open(ACTIVE+".tmp",FileAccess.WRITE)
	if not f:return false
	var ok:=f.store_string(str(i))
	f.close()
	if not ok or FileAccess.get_file_as_string(ACTIVE+".tmp")!=str(i):return false
	return DirAccess.rename_absolute(ACTIVE+".tmp",ACTIVE)==OK

static func legacy()->Dictionary:
	return original_legacy() if active_slot()==0 else {}

static func original_legacy() -> Dictionary:
	if benchmark:return {}
	var paths:=["user://"+LEGACY]
	if not OS.has_feature("mobile"):
		var parent:=ProjectSettings.globalize_path("user://").trim_suffix("/").get_base_dir()
		paths.append(parent.path_join("Quartier Drive").path_join(LEGACY))
	for path in paths:
		var v:=_parse(path)
		if _integer(v.get("version",1),1,1) and _errands(v): return v
	return {}

static func write(data:Dictionary,for_exit:=false) -> bool:
	if not valid(data): return false
	if benchmark:return true
	var slot:=active_slot()
	if slot<0:return false
	var path:=ProjectSettings.globalize_path(slot_path(slot))
	# Opening the pause menu already checkpoints a run. Keep the previous
	# generation intact if the same snapshot is still on disk.
	if for_exit and not read_file(path+".bak").is_empty() and not read_file(path).is_empty():
		if FileAccess.get_file_as_string(path)==JSON.stringify(data):return true
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	var encoded:=JSON.stringify(data)
	var stored:=f.store_string(encoded)
	f.flush()
	var ok:=stored and f.get_error()==OK
	f.close()
	if not ok or FileAccess.get_file_as_string(path+".tmp")!=encoded or read_file(path+".tmp").is_empty(): return false
	if FileAccess.file_exists(path):
		if read_file(path).is_empty():
			var archive:=path+".corrupt-"+str(int(Time.get_unix_time_from_system()))+"-"+str(Time.get_ticks_usec())
			if FileAccess.file_exists(archive) or DirAccess.copy_absolute(path,archive)!=OK: return false
		else:
			if DirAccess.copy_absolute(path,path+".prev")!=OK or read_file(path+".prev").is_empty(): return false
			if DirAccess.rename_absolute(path+".prev",path+".bak")!=OK: return false
	if DirAccess.rename_absolute(path+".tmp",path)!=OK:return false
	if not for_exit:return true
	if active_slot()!=slot or read_file(path).is_empty() or FileAccess.get_file_as_string(path)!=encoded:return false
	if not read_file(path+".bak").is_empty():return true
	# If a first save just became possible after running out of storage,
	# no previous generation exists. Verify the safety copy before leaving.
	if DirAccess.copy_absolute(path,path+".prev")!=OK or FileAccess.get_file_as_string(path+".prev")!=encoded:return false
	return DirAccess.rename_absolute(path+".prev",path+".bak")==OK and not read_file(path+".bak").is_empty()
