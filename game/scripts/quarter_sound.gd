extends Node
## World-space emitters. Menu indices 0 and 1 also identify pre-0.5 preferences.
signal played(cue:String, point:Vector3)
const BUSES:=[&"Umgebung",&"Musik",&"Stimmen",&"Effekte"]
const DUCK:=[-9.,-9.,0.,-5.]
const BANKS:={"grass":3,"asphalt":3,"planks":3,"bird":3,"ball":3,"leaves":1,"play":1,"sizzle":1}
var world
var levels:=[100,100,100,100]
var attenuation:=0.
var samples:Dictionary={}
var last:Dictionary={}
var rng:=RandomNumberGenerator.new()
var sources:Array[Dictionary]=[]
var feet:Array[AudioStreamPlayer3D]=[]
var kicks:Array[AudioStreamPlayer3D]=[]
var kettle:AudioStreamPlayer3D
var stride_left:=.16
var last_touch:=Vector3.INF
var touch_wait:=0.
var live:=false
var sizzling:=false
var output:=false

func setup(w):
	world=w
	output=AudioServer.get_driver_name()!="Dummy"
	for i in BUSES.size():set_level(i,100)
	for cue in BANKS:
		var bank:Array[AudioStreamWAV]=[]
		for n in BANKS[cue]:
			var suffix:=str(n) if BANKS[cue]>1 else ""
			bank.append(load("res://audio/effects/"+cue+suffix+".wav"))
		samples[cue]=bank
	for i in 3:
		feet.append(emitter(3,17.,6.))
		kicks.append(emitter(3,32.,8.))
	kettle=emitter(3,18.,6.)
	for point in [Vector2(-10,-63),Vector2(-14,-38),Vector2(-25,-10)]:
		place("bird",point,3.8,23.,-8.,4.,10.)
		place("leaves",point,3.,27.,-5.,14.,20.)
	place("play",Vector2(-26,-1),1.2,29.,-7.,12.,23.)
	world.ambience.stream_paused=true

func emitter(bus:int,radius:float,near:float)->AudioStreamPlayer3D:
	var source:=AudioStreamPlayer3D.new()
	source.bus=BUSES[bus]
	source.max_distance=radius
	source.unit_size=near
	source.max_db=0.
	add_child(source)
	return source

func place(cue:String,p:Vector2,height:float,radius:float,db:float,low:float,high:float):
	var source:=emitter(0,radius,8.)
	source.global_position=world._ground_point(p.x,p.y)+Vector3.UP*height
	sources.append({"source":source,"cue":cue,"db":db,"low":low,"high":high,
		"wait":rng.randf_range(.3,1.9)})

func set_level(index:int,percent:int):
	levels[index]=clampi(percent,0,100)
	var bus:=AudioServer.get_bus_index(BUSES[index])
	AudioServer.set_bus_mute(bus,levels[index]==0)
	gain(index)

func gain(index:int):
	var level:=maxf(.001,levels[index]*.01)
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index(BUSES[index]),linear_to_db(level)+DUCK[index]*attenuation)

func trigger(source:AudioStreamPlayer3D,cue:String,point:Vector3,db:float):
	var count:int=BANKS[cue]
	var index:=0
	if count>1:
		index=(int(last.get(cue,0))+rng.randi_range(1,count-1))%count
		last[cue]=index
	source.stream=samples[cue][index]
	source.global_position=point
	source.volume_db=db
	source.pitch_scale=rng.randf_range(.94,1.06)
	# The dummy mixer cannot be heard and may outlive a fixed-step scene.
	# Still resolve the real bus, stream, position and gain for headless checks.
	if output:source.play()
	played.emit(cue,point)

func stop_world():
	if live:
		for child in get_children():child.stop()
		world.ambience.stream_paused=true
	sizzling=false
	live=false
	stride_left=.16
	last_touch=Vector3.INF
	touch_wait=0.

func _exit_tree():
	stop_world()

func _process(dt:float):
	if not world.life or world.quitting:return
	var life=world.life
	var active:bool=world.playing and not life.summer.film.paused
	var speaking:bool=active and (world.speech.playing or life.dialog_open)
	var mix:=move_toward(attenuation,1. if speaking else 0.,dt*(5. if speaking else 1.6))
	if mix!=attenuation:
		attenuation=mix
		for i in BUSES.size():gain(i)
	if not active:
		stop_world()
		return
	live=true
	touch_wait=maxf(0.,touch_wait-dt)
	var outdoors:bool=life.zone=="outside" or life.football.active
	if world.ambience.stream_paused==outdoors:world.ambience.stream_paused=not outdoors
	var camera:=get_viewport().get_camera_3d()
	var listener:Vector3=camera.global_position if camera else world.camera.global_position
	for spot in sources:
		var source:AudioStreamPlayer3D=spot.source
		if not outdoors or (life.summer.dark() and spot.cue!="leaves"):
			if source.playing:source.stop()
			continue
		if listener.distance_to(source.global_position)>source.max_distance*.86:continue
		spot.wait-=dt
		if spot.wait<=0.:
			trigger(source,spot.cue,source.global_position,spot.db)
			spot.wait=rng.randf_range(spot.low,spot.high)
	var grill=life.activity.grill
	var cooking:bool=grill.running and (grill.FIRST in grill.phase or grill.SECOND in grill.phase)
	if cooking!=sizzling:
		sizzling=cooking
		if cooking:trigger(kettle,"sizzle",grill.table.global_position,0.)
		else:kettle.stop()

func surface(position:Vector3)->String:
	if world.life.football.active:return "grass"
	if world.life.zone!="outside":return "planks"
	var steps=world.detail.stage_stairs
	if steps:
		var d:Vector3=position-steps.base
		if absf(d.x)<=2.5 and absf(d.z)<=1.8:return "planks"
		if absf(d.x)<=steps.WIDTH*.5 and d.z>=steps.FIRST-steps.RUN*.5 and d.z< -1.8:return "planks"
	var p:=Vector2(position.x,position.z)
	if world.detail.corridor.on_path(p) or is_finite(world.detail.arrival.surface_y(position)):return "asphalt"
	for road in world.map_data.get("roads",[]):
		for i in range(1,road.points.size()):
			var a=road.points[i-1]
			var b=road.points[i]
			var nearest:=Geometry2D.get_closest_point_to_segment(p,Vector2(a[0],a[1]),Vector2(b[0],b[1]))
			if p.distance_to(nearest)<=road.width*.5:return "asphalt"
	return "grass"

func stride(displacement:Vector3,dt:float):
	var distance:=Vector2(displacement.x,displacement.z).length()
	var actor=world.avatar
	if not live or not world.player.is_on_floor() or actor.chair or distance<.12*dt or distance>8.*dt:
		stride_left=.16
		return
	stride_left-=distance
	if stride_left>0.:return
	# One contact per half gait cycle. Use the rig's own stride length where available.
	var running:=distance>2.3*dt
	if actor.motion and actor.motion.current_animation in ["Walk","Run"]:
		running=actor.motion.current_animation=="Run"
	var cycle:=2.5 if running else 1.65
	if actor.model:
		var profile:Dictionary=actor.model.get_meta("profile",{})
		cycle=float(profile.get("run_cycle" if running else "walk_cycle",cycle))
	stride_left+=clampf(cycle*.5,.52,1.65)
	var point:Vector3=world.player.global_position-Vector3.UP*.65
	var source:=feet.pop_front() as AudioStreamPlayer3D
	trigger(source,surface(point),point,-2. if running else -4.)
	feet.append(source)

func touch(point:Vector3,speed:float,carry:bool):
	if not live or speed<.4:return
	# Possession steering is continuous. Sound only successive dribble taps.
	if carry and (touch_wait>0. or point.distance_to(last_touch)<1.25):return
	last_touch=point
	touch_wait=.23
	var source:=kicks.pop_front() as AudioStreamPlayer3D
	trigger(source,"ball",point,-12. if carry else clampf(speed-12.,-6.,0.))
	kicks.append(source)
