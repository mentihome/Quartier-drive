extends RefCounted

# Optional stop alongside N03. The existing resident keeps their daylight
# route and phase. There is no second instance of a character or a save.
var summer
var guard:Node3D
var volunteer:=-1
var lamp
var anchor:Vector3

func refresh(s):
	summer=s
	guard=null
	volunteer=-1
	if lamp:lamp.hide()
	if not s.dark() or s.state.step<14 or s.state.night in ["off","called"]:return
	var w=s.w
	var row:Dictionary=s.state.get("patrol",{})
	var done:bool=row.get("phase")=="done"
	if done and row.finished!=s.state.day:return
	if not row.is_empty():
		if not lamp:
			lamp=preload("res://world/summer/watch_lantern.gd").new()
			w.add_child(lamp)
			lamp.build()
		var gate:bool=row.post=="gate"
		var pole:Vector3=s.destination("gate1")+Vector3.UP*2. if gate else w.detail.clothes.position+Vector3(-1.5,1.8,0.)
		lamp.place(pole,int(row.bands),row.phase!="seek")
		anchor=lamp.position+lamp.swing.position+Vector3.DOWN*.46
	if done:return
	# A change of playable adult hands over the lookout duty as well.
	volunteer=(w.selected+1)%6
	guard=w.npcs[volunteer].node
	guard.position=w._ground_point(-22.4,-10.73,.76*guard.scale.y)
	guard.rotation.y=-2.2
	guard.visible=true
	guard.pace=0.

func prompt()->String:
	if not guard:return ""
	var data:Dictionary=summer.registry.patrol
	var row:Dictionary=summer.state.get("patrol",{})
	match row.get("phase"):
		"seek":return "N02 · "+data.replies[row.post]
		"marked":return "N02 · "+data["return"]
	if summer.state.night=="done":return "N02 · "+data.title+" · Freiwillig am Festbaum."
	if summer.g._distance(guard.position)<5.:return "N02 · "+data.prompt
	return ""

func target()->Vector3:
	if not guard:return Vector3.INF
	var phase=summer.state.get("patrol",{}).get("phase")
	if phase=="seek":return anchor
	if phase=="marked" or summer.state.night=="done":return guard.position
	return Vector3.INF

func action()->Dictionary:
	var g=summer.g
	if not guard or g.zone!="outside" or g.held>=0 or g.football.active or g.activity.active:return {}
	var phase=summer.state.get("patrol",{}).get("phase")
	if phase=="seek" and g._distance(anchor)<3.15:
		return {"kind":"watch","name":"Prüfen","pos":anchor}
	if g._distance(guard.position)<2.7:
		return {"kind":"watch","name":"Wache","pos":guard.position}
	return {}

func interact():
	var nearby:=action()
	if nearby.is_empty():return
	var data:Dictionary=summer.registry.patrol
	var g=summer.g
	var row:Dictionary=summer.state.get("patrol",{})
	match row.get("phase"):
		"seek":
			if nearby.pos!=anchor:
				g._speak(volunteer,data.replies[row.post],[])
				return
			if not in_view():
				g.notify("Drehe die Kamera zur leuchtenden Laterne.")
				return
			g._open_dialog("N02 · "+data.title,data.question,[
				[data.answers.one,identify.bind(1)],[data.answers.two,identify.bind(2)]],null,lamp.light)
		"marked":
			g._speak(volunteer,data.debrief,[[data.choice,finish]])
		_:
			g._speak(volunteer,data.dialog,[[data.choices.gate,begin.bind("gate")],[data.choices.line,begin.bind("line")]])

func in_view()->bool:
	var w=summer.w
	var eye:Vector3=w.player.position+Vector3.UP*.55
	var camera:Camera3D=w.camera
	var direction:Vector3=(anchor-eye).slide(Vector3.UP)
	if direction.length()>.5 and direction.normalized().dot(Vector3.FORWARD.rotated(Vector3.UP,w.heading))<.65:return false
	if not camera.is_position_in_frustum(anchor):return false
	var space:PhysicsDirectSpaceState3D=w.get_world_3d().direct_space_state
	for origin in [eye,camera.global_position]:
		var ray:=PhysicsRayQueryParameters3D.create(origin,anchor)
		ray.exclude=[w.player.get_rid()]
		if not space.intersect_ray(ray).is_empty():return false
	return true

# Only accept the visible step. Failed writes leave the previous objective,
# marker and unity untouched. N03 owns its own reporter, reward and clock.
func commit(expected:String,next:Dictionary)->bool:
	var g=summer.g
	var state:Dictionary=summer.state
	var old:Dictionary=state.get("patrol",{})
	if not guard or not g.dialog_open or old.get("phase","")!=expected:return false
	g.close_dialog()
	var credit:=int(next.phase=="done")
	state.unity+=credit
	state.patrol=next
	if not g.save_progress():
		state.unity-=credit
		if old.is_empty():state.erase("patrol")
		else:state.patrol=old
		return false
	summer.refresh()
	return true

func begin(post:String):
	var bands:=1+posmod(int(summer.state.day)+int(post=="line"),2)
	commit("",{"phase":"seek","post":post,"bands":bands})

func identify(bands:int):
	var row:Dictionary=summer.state.get("patrol",{})
	if row.get("phase")!="seek" or not summer.g.dialog_open:return
	if bands!=row.bands:
		summer.g.close_dialog()
		summer.g.notify(summer.registry.patrol.retry)
		return
	var next:=row.duplicate()
	next.phase="marked"
	if commit("seek",next):summer.g.notify(summer.registry.patrol.reply)

func finish():
	var next:Dictionary=summer.state.get("patrol",{}).duplicate()
	next.phase="done"
	next.finished=summer.state.day
	if commit("marked",next):
		var data:Dictionary=summer.registry.patrol
		summer.g._open_dialog("N02 · "+data.title,data.outro,[])
