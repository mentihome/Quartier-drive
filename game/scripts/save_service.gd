extends RefCounted
const PATH="user://summer_v2.json"

static func read_file(path:String) -> Dictionary:
	if FileAccess.file_exists(path):
		var j:=JSON.new()
		if j.parse(FileAccess.get_file_as_string(path))==OK and j.data is Dictionary:
			var v:Dictionary=j.data
			if v.get("version")==2 and v.get("summer") is Dictionary and v.get("objects") is Dictionary and v.summer.get("wallet") is Array and v.summer.wallet.size()==6 and v.summer.get("step") is float:
				return v
	return {}

static func restore() -> Dictionary:
	var v:=read_file(PATH)
	return read_file(PATH+".bak") if v.is_empty() else v

static func write(data:Dictionary) -> bool:
	var path:=ProjectSettings.globalize_path(PATH)
	var f:=FileAccess.open(path+".tmp",FileAccess.WRITE)
	if not f: return false
	f.store_string(JSON.stringify(data))
	f.flush()
	f.close()
	if read_file(path+".tmp").is_empty(): return false
	if not read_file(path).is_empty():
		if DirAccess.copy_absolute(path,path+".prev")!=OK: return false
		if DirAccess.rename_absolute(path+".prev",path+".bak")!=OK: return false
	return DirAccess.rename_absolute(path+".tmp",path)==OK
