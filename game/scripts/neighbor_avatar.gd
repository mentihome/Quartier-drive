extends Node3D
# Original low-poly prototype avatar. All dimensions are in metres.
var arms: Array[Node3D] = []
var legs: Array[Node3D] = []
var phase := 0.0
var body: Node3D
var wheel: Array[Node3D] = []
var chair := false
var sitting := false

func setup(profile: Dictionary) -> void:
	chair = profile.get("chair",false)
	sitting = chair
	var skin := Color(profile.get("skin","#c99272"))
	var shirt := Color(profile.get("shirt","#405877"))
	var hair := Color(profile.get("hair","#392c26"))
	var pants := Color(profile.get("pants","#37414b"))
	body = Node3D.new()
	add_child(body)
	var torso_y := 0.30 if chair else 0.10
	part(body,Vector3(0,torso_y,0),Vector3(.46,.54,.28),shirt)
	part(body,Vector3(0,torso_y+.37,0),Vector3(.32,.34,.31),skin,true)
	part(body,Vector3(0,torso_y+.49,.015),Vector3(.34,.15,.32),hair,true)
	if profile.get("long_hair",false):
		part(body,Vector3(0,torso_y+.25,.13),Vector3(.38,.44,.15),hair,true)
	if profile.get("beard",false):
		part(body,Vector3(0,torso_y+.27,-.12),Vector3(.23,.13,.11),hair,true)
	for side in [-1,1]:
		part(body,Vector3(side*.067,torso_y+.39,-.153),Vector3(.034,.035,.02),Color("#33383a"),true)
		var arm := Node3D.new()
		arm.position = Vector3(side*.32,torso_y+.17,0)
		body.add_child(arm)
		arms.append(arm)
		part(arm,Vector3(0,-.14,0),Vector3(.14,.31,.15),shirt)
		part(arm,Vector3(0,-.34,0),Vector3(.115,.19,.12),skin,true)
		var leg := Node3D.new()
		leg.position = Vector3(side*.13,torso_y-.28,0)
		body.add_child(leg)
		legs.append(leg)
		part(leg,Vector3(0,-.20,0),Vector3(.18,.41,.19),pants)
		part(leg,Vector3(0,-.45,-.04),Vector3(.21,.16,.30),Color("#423a34"))
		if chair:
			leg.rotation.x = -1.3
			var w := Node3D.new()
			w.position=Vector3(side*.34,-.43,.04)
			add_child(w)
			wheel.append(w)
			var mesh:=CylinderMesh.new()
			mesh.top_radius=.32
			mesh.bottom_radius=.32
			mesh.height=.10
			var m:=MeshInstance3D.new()
			m.mesh=mesh
			m.rotation.z=PI/2
			m.material_override=mat(Color("#22282a"))
			w.add_child(m)
			part(w,Vector3(side*.055,0,0),Vector3(.025,.50,.055),Color("#aab4b8"))
		if chair:
			part(self,Vector3(side*.23,-.22,.0),Vector3(.06,.08,.58),Color("#283640"))
	if chair:
		part(self,Vector3(0,-.17,.12),Vector3(.46,.09,.48),Color("#24303b"))
		part(self,Vector3(0,.11,.23),Vector3(.46,.50,.09),Color("#26323b"))
	var scale_value := float(profile.get("scale",1.0))
	scale = Vector3.ONE*scale_value

func mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = .85
	return m

func part(parent: Node3D,pos: Vector3,size: Vector3,color: Color,round_part:=false) -> void:
	var m := MeshInstance3D.new()
	if round_part:
		var s := SphereMesh.new()
		s.radius=.5
		s.height=1.0
		s.radial_segments=10
		s.rings=5
		m.mesh=s
		m.scale=size
	else:
		var b := BoxMesh.new()
		b.size=size
		m.mesh=b
	m.material_override=mat(color)
	m.position=pos
	parent.add_child(m)

func animate(delta: float,speed: float) -> void:
	if route and delta > 0:
		route.advance(self,world,delta)
		speed=route.speed
		if model:
			if route_started:
				model.get_meta("gaze").pivot+=angle_difference(previous_route_yaw,route.yaw)
			previous_route_yaw=route.yaw
			route_started=true
	if model:
		if controlled:
			pace=speed
		else:
			# Sample on world physics ticks. Rendering may be faster than the NPC update.
			var distance:=global_position.distance_to(last_point)
			last_point=global_position
			if distance>=1:
				pace=0.
			else:
				pace=lerpf(pace,distance/maxf(.001,delta),1.-exp(-16.*delta))
		return
	phase += delta*(2.2+speed*2.5)
	var power := clampf(speed/2.8,0,1)
	body.position.y = sin(phase*2)*.022*power
	for i in arms.size():
		arms[i].rotation.x = sin(phase+i*PI)*.65*power if not chair else -.55+sin(phase+i*PI)*.13*power
		if not chair:
			legs[i].rotation.x = -sin(phase+i*PI)*.58*power
	if chair:
		for w in wheel:
			w.rotate_x(delta*speed/0.32)


func gesture(time_left:float) -> void:
	if model:
		gesturing=true
		return
	for i in arms.size():
		arms[i].rotation.x=-.8+sin(time_left*9+i*1.7)*.45

const Library = preload("res://scripts/characters.gd")
const Preview = preload("res://scripts/cast_menu.gd")
const Grip = preload("res://scripts/grip.gd")
const ACTIVITIES := {
	"grill":"Grill", "garden":"Garden", "leaves":"Garden", "party":"Dance",
	"dance":"Dance", "band":"Gesture", "wash":"Craft", "cake":"Craft",
	"gelato":"Reach", "pass":"Football", "dribble":"Football", "shoot":"Football"
}
var role := ""
var field_role := ""
var uniform_on:=false
var visiting := false
var model: Node3D
var motion: AnimationPlayer
var skeleton: Skeleton3D
var world
var controlled := false
var pace := 0.0
var gesturing := false
var staged_clip := ""
var staged_partner: Skeleton3D
var shadow_parts:Array[MeshInstance3D]=[]
var casts_nearby:=true
const CrowdDetail=preload("res://scripts/crowd_detail.gd")
var crowd_detail:CrowdDetail

func stage_pose(clip:String) -> void:
	# StoryFilm supplies the same beats to the prototype and the active rig.
	staged_clip=clip
	if crowd_detail and not clip.is_empty():crowd_detail.select_far(false)
	staged_partner=null
	if not controlled and grip:
		grip.weight=0.
		grip.squat=0.
		grip.rings.clear()
		grip.mic_post=Vector3.INF
		grip.crate_transfer=false
	if not clip.is_empty():pace=0.
	if motion and clip.is_empty():
		motion.speed_scale=1.
		last_point=global_position

var last_point := Vector3.ZERO
var held_mesh: MeshInstance3D
var grip: SkeletonModifier3D
var previous_zone := ""
var transition := ""
var remaining := 0.0
var last_held := -1
var dropping := -1
var ground:RefCounted
var kitchen:Node3D
var lift:=0.0
var crawl_up := Vector3.UP
const TRANSFER := .70
var rest_positions := {}
var transfer_start := Vector3.ZERO
var last_centre := Vector3.ZERO
var last_yaw := 0.0
var route:RefCounted
var rim_grip: Grip
var previous_route_yaw := 0.
var route_started := false


func _ready() -> void:
	# Summer assigns the stable IDs after the avatars enter the scene.
	_bind.call_deferred()

func _bind() -> void:
	if not is_inside_tree() or is_queued_for_deletion():return
	controlled=get_parent() is CharacterBody3D
	world=get_parent().get_parent() if controlled else get_parent()
	if not field_role.is_empty():
		world=get_parent().get_parent()
		role=field_role
	if not world or not "npcs" in world:return
	if controlled:
		if world.avatar!=self:return
		role="adult"+str(world.selected)
		var panel=world.menu.get_node_or_null("CastPreview")
		if not panel:
			panel=Preview.new()
			panel.world=world
			world.menu.attach_preview(panel)
		panel.select(role)
	else:
		for npc in world.npcs:
			if npc.node==self:
				role=npc.get("id","")
				if role=="child0":
					route=preload("res://scripts/chair_route.gd").new(npc.base)
				break
	if role.is_empty():return
	last_yaw=rotation.y
	# Either home teammate can receive control. Load the playable rig once
	# at kick-off, including the shot animation and the full contact tracks.
	var outfield:=not visiting and not field_role.is_empty() and world.life.football.squad!=null
	model=Library.public_actor(role) if visiting else Library.load_id(role,not controlled and not outfield)
	if not model:return
	for part_node in get_children():
		if part_node is Node3D and not part_node is Label3D and not (part_node is MeshInstance3D and part_node.mesh is TorusMesh):part_node.hide()
	add_child(model)
	if not controlled and field_role.is_empty() and not visiting and model.has_meta("cast_source"):
		crowd_detail=CrowdDetail.new()
		# Prepare mobile assets while the cast loads, before the first walk.
		if world.detail.weather.preset==0:crowd_detail.prepare(model,role)
	# Keep all portrait details visible. Tiny buttons and eyes on the
	# bundled fixtures do not need a separate silhouette in the shadow pass.
	for part in model.find_children("*","MeshInstance3D",true,false):
		if part.cast_shadow!=GeometryInstance3D.SHADOW_CASTING_SETTING_ON:continue
		if model.has_meta("cast_source") and part.name in [&"EyeDetail",&"Fastening"]:
			part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif not controlled and field_role.is_empty():
			shadow_parts.append(part)
	kitchen=model.find_child("Kitchen",true,false)
	if kitchen:kitchen.hide()
	if not world.has_meta("cast_ground"):
		world.set_meta("cast_ground",preload("res://scripts/cast_ground.gd").new(world))
	ground=world.get_meta("cast_ground")
	# The old shell uses a scaled centre pivot. The GLB has a metric sole pivot.
	model.scale=Vector3.ONE/scale.y
	model.position.y=-.85 if controlled else -.76
	model.rotation.y=PI
	skeleton=model.find_children("*","Skeleton3D",true,false)[0]
	motion=model.get_meta("motion_player")
	last_point=global_position
	Library.animate(model,"Idle")
	if route:
		for modifier in skeleton.get_children():
			if modifier is Grip: rim_grip = modifier
		if skeleton.find_bone("WheelL") >= 0:
			var wheels := preload("res://scripts/chair_wheels.gd").new()
			if wheels.bind(skeleton):
				skeleton.add_child(wheels)
			else:
				wheels.free()
	if controlled:
		_bind_controls()

func pitch_control(take_ball:bool) -> void:
	controlled=take_ball
	field_role="" if controlled else role
	last_point=global_position
	last_yaw=rotation.y
	if not model:return
	model.position.y=-.85 if controlled else -.76
	if controlled:_bind_controls()

func _bind_controls() -> void:
	if not grip:
		grip=Grip.new()
		if Library.mobility(model) == "walk" and model.get_meta("profile").has("walk_cycle"):
			var stance := preload("res://scripts/stride_contact.gd").new()
			if stance.bind(self, skeleton):
				grip.split_crouch(skeleton)
				skeleton.add_child(stance)
			else:
				stance.free()
		skeleton.add_child(grip)
	previous_zone=world.life.zone
	last_held=world.life.held

func shake_hand(target:Vector3,amount:float) -> void:
	if not model:
		arms[1].rotation.x=amount*1.1
		return
	if not grip:
		grip=Grip.new()
		skeleton.add_child(grip)
	grip.targets={".R":target}
	grip.weight=amount

func hold_mic(post:Vector3):
	if not model or controlled:return
	# Keep the free arm on its Talk or Dance clip.
	shake_hand(post+Vector3(.043,0,.011),1.)
	grip.mic_post=post

func hold_trophy(cup,reach:float,lift:float):
	if not model or controlled:return
	if not grip:
		grip=Grip.new()
		skeleton.add_child(grip)
	grip.weight=reach
	grip.squat=1.12*reach*(1.-smoothstep(.08,.98,lift))
	for side in [".L",".R"]:
		var direction:=1 if side==".L" else -1
		var ring:Vector3=cup.handle(direction)
		grip.targets[side]=ring+Vector3(.032*direction,0,-.021)
		grip.rings[side]=ring

func stage_ball(centre:Vector3,amount:float,radius:=.125) -> void:
	if not model or controlled:return
	if not grip:
		grip=Grip.new()
		skeleton.add_child(grip)
	var lateral:=global_basis.x.normalized()*radius
	grip.targets={".L":centre-lateral,".R":centre+lateral}
	grip.weight=smoothstep(.0,.22,amount)
	grip.squat=.91*(1.-smoothstep(.12,.98,amount))*smoothstep(0.,.09,amount)

func _release() -> void:
	if is_instance_valid(held_mesh):
		held_mesh.position=Vector3.ZERO
		if is_instance_valid(grip) and grip.crate_transfer:
			held_mesh.basis=Basis.IDENTITY
	held_mesh=null
	if is_instance_valid(grip):
		grip.weight=0
		grip.squat=0
		grip.crate_transfer=false

func _exit_tree() -> void:
	_release()

func _transfer(item:Dictionary, picking:bool) -> void:
	# Life owns the transform used by missions and saves. Interpolate only the mesh.
	held_mesh=item.node.get_child(0)
	grip.crate_transfer = item.id == "crate"
	var angle:=float(item.get("angle",0.))
	var across: bool = grip.crate_transfer and absf(sin(angle))>.5
	var depth := .54 if grip.crate_transfer else .42
	if across:
		# Leave additional knee room at the long edge while keeping the handles in reach.
		depth += .055
	var centre := global_position + global_basis * Vector3(0, .19 + lift, -depth)
	var phase:=1.-remaining/TRANSFER
	if picking:
		if transition=="Pickup" and remaining>0:
			centre=transfer_start.lerp(centre,smoothstep(.43,.88,phase))
			grip.weight=smoothstep(.12,.45,phase)
		else:grip.weight=1.
	else:
		centre=transfer_start.lerp(item.node.global_position,smoothstep(.07,.53,phase))
		grip.weight=1.-smoothstep(.55,.84,phase)
	last_centre=centre
	held_mesh.global_position=centre
	var lateral:=global_basis.x
	var basis_item:Basis=item.node.global_basis
	var half:float=(absf(lateral.dot(basis_item.x))*item.size.x+absf(lateral.dot(basis_item.z))*item.size.z)*.5
	# Keep the torso down until the fingers start clearing the handles.
	var rise := .58 if grip.crate_transfer and not picking else .52
	grip.squat=smoothstep(.04,.44,phase)*(1.-smoothstep(rise,.94,phase)) if remaining>0 and transition in ["Pickup","PutDown"] and pace<.1 else 0.
	var handle:Vector3=centre+Vector3.UP*(item.size.y*.39)
	if grip.crate_transfer:
		# Preserve the player's quarter turns from the inventory. Align the
		# visible mesh before Life updates the parent later in the same tick.
		var yaw:=wrapf(global_rotation.y+angle-item.node.global_rotation.y,-PI/2,PI/2)
		held_mesh.rotation.y=0. if picking else yaw*grip.weight
		# As the long edge approaches the knees, bias the hips back.
		# Keep the hips back until the long edge has passed both knees.
		# Place the knuckles below the rail with space for a curled grasp.
		var forward := -global_basis.z.normalized()
		grip.box_depth = forward.dot(centre - global_position)
		if across:
			grip.box_depth -= (item.size.x - item.size.z) * .5 * (1. - smoothstep(.59, .815, grip.box_depth))
		handle -= Vector3.UP * .038 + forward * (.079 if across else .086)
		half = item.size.z * .5 + .0395 if across else item.size.x * .5 + .041
	if item.id=="ball":
		handle=centre
		half=item.size.x*.5
	grip.targets={".L":handle-lateral*half,".R":handle+lateral*half}

func _gait() -> String:
	# Keep the requested stride within the authored cycle's cadence range.
	if chair or Library.mobility(model)=="crawl":return "Walk"
	var cycle:=float(model.get_meta("profile").get("walk_cycle",1.1))
	var threshold:=cycle*1.7
	return "Run" if pace>threshold-(.22 if motion.current_animation=="Run" else 0.) else "Walk"

func _player_clip(dt:float, life) -> String:
	if life.course.riding:return "Idle"
	remaining=maxf(0,remaining-dt)
	if life.zone!=previous_zone:
		var doorway:bool=life.zone!="football" and previous_zone!="football"
		previous_zone=life.zone
		if doorway:
			transition="OpenDoor"
			remaining=.6
	if last_held!=life.held:
		_release()
		remaining=TRANSFER
		if life.held>=0:
			transition="Pickup"
			transfer_start=rest_positions.get(life.held,life.items[life.held].node.global_position)
		else:
			transition="PutDown"
			transfer_start=last_centre
			dropping=last_held
		last_held=life.held
	if life.held>=0:
		_transfer(life.items[life.held],true)
		if remaining>0 and transition=="Pickup" and pace<.1:return "Pickup"
		return _gait() if pace>.1 else "Carry"
	for i in life.items.size():
		rest_positions[i]=life.items[i].node.global_position
	if transition=="PutDown" and remaining>0:
		_transfer(life.items[dropping],false)
	elif held_mesh:_release()
	if life.activity.active and life.activity.kettle_walk<=0.:return ACTIVITIES.get(life.activity.kind,"Gesture")
	if life.football.active:
		if life.football.squad and life.football.squad.approach_left>0.:return "Football"
		if life.football.cooldown>.12 and life.football.ball_velocity.length()>0:return "Football"
	elif remaining>0 and (transition!="PutDown" or pace<.1):return transition
	if gesturing:return "Gesture"
	return ""

var returning_from_talk := false

func _dialogue(life,dt:float) -> bool:
	var gaze=model.get_meta("gaze")
	gaze.partner=null
	var speaker=life.conversation.speaker
	if not speaker or not speaker.visible or (not controlled and speaker!=self):return false
	var other=speaker if controlled else world.avatar
	var offset:Vector3=(other.global_position-global_position).slide(Vector3.UP)
	if offset.length_squared()>.01:
		var facing:=atan2(-offset.x,-offset.z)
		# Look towards a visitor, but don't swivel the chair into a rail.
		if route:
			if not route.on_ramp():
				var next:=rotate_toward(rotation.y,facing,dt*2.4)
				gaze.pivot+=angle_difference(rotation.y,next)
				rotation.y=next
				route.yaw=next
				previous_route_yaw=next
		elif not controlled or life.held<0:
			rotation.y=rotate_toward(rotation.y,facing,dt*4.)
			returning_from_talk=not controlled
	gaze.partner=other.skeleton
	return true

# Only bystanders change shadow range. Preserve full body shadows on
# players, the pitch and staged actors. Use the active camera in films.
func _update_shadows():
	if shadow_parts.is_empty():return
	var eye:=get_viewport().get_camera_3d()
	if not eye:return
	if crowd_detail:crowd_detail.update(self,eye)
	var reach:=30. if world.detail.weather.preset==2 else 22.
	if casts_nearby:reach+=3.
	var enabled:=not staged_clip.is_empty() or global_position.distance_squared_to(eye.global_position)<reach*reach
	if enabled==casts_nearby:return
	casts_nearby=enabled
	for part in shadow_parts:
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_ON if enabled else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func sync_kit(life):
	if not model:return
	var at_whistle:bool=life.summer.film.scene_id in ["C04",life.summer.film.RESULT]
	var home_player:bool=controlled or not field_role.is_empty() or (at_whistle and role=="adult"+str(world.selected))
	var match_kit:bool=not visiting and home_player and (life.football.active or at_whistle)
	if uniform_on!=match_kit and model.has_meta("jersey"):
		uniform_on=match_kit
		var tint:=Color("#e4b342") if life.summer.state.strip=="Gold" else Color("#267bd3")
		model.get_meta("jersey").set_shader_parameter("team_tint",tint if uniform_on else Color.TRANSPARENT)

# Only thin out pose sampling. Navigation, interactions, speech, field
# actors and the player keep their usual update cadence.
var pose_delta:=0.
var sparse_pose:=false

func _sample_bystander(dt:float):
	if controlled or visiting or not field_role.is_empty() or not model.has_meta("resident"):return
	var eye:=get_viewport().get_camera_3d()
	var far:bool=eye and eye==world.camera and not world.life.dialog_open and staged_clip.is_empty() \
			and global_position.distance_squared_to(eye.global_position)>(196. if sparse_pose else 289.)
	if far!=sparse_pose:
		sparse_pose=far
		if not far and pose_delta>0.:
			motion.advance(pose_delta)
			pose_delta=0.
		motion.callback_mode_process=AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL if far else AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_IDLE
	if far:
		pose_delta+=dt
		if pose_delta>=1./12.:
			motion.advance(pose_delta)
			pose_delta=0.

func _process(delta:float) -> void:
	if not model or not is_instance_valid(world.life):return
	motion.active=is_visible_in_tree() and world.playing
	if not motion.active:return
	_sample_bystander(delta)
	_update_shadows()
	var life=world.life
	sync_kit(life)
	if not staged_clip.is_empty() and (life.summer.film.scene_id!="" or life.activity.rehearsal.running):
		var take:=staged_clip if motion.has_animation(staged_clip) else "Idle"
		Library.animate(model,take,.16)
		motion.speed_scale=0. if life.summer.film.paused else 1.
		model.get_meta("gaze").partner=staged_partner
		model.get_meta("gaze").turn=0.
		if kitchen:kitchen.hide()
		if Library.mobility(model) == "crawl":
			crawl_up = Vector3.UP
			model.rotation = Vector3(0, PI, 0)
		var foot:=.76*scale.y
		lift=ground.lift(global_position,global_position.y-foot)
		model.position.y=(lift-foot)/scale.y
		return
	var pivot:=.85 if controlled else .76*scale.y
	var height:float=ground.lift(global_position,global_position.y-pivot) if life.zone=="outside" else 0.
	if route:
		height = maxf(height, route.rise)
		model.rotation.x = -route.grade
		if rim_grip:
			rim_grip.steer = route.angular_speed if not life.dialog_open and life.zone == "outside" else 0.
	lift=move_toward(lift,height,delta*2.8)
	model.position.y=(lift-pivot)/scale.y
	if not controlled and life.dialog_open:pace=0.
	var clip:=_player_clip(delta,life) if controlled else ""
	gesturing=false
	if _dialogue(life,delta) and clip=="" and life.conversation.speaking(controlled):clip="Talk"
	if clip=="" and life.greetings.partner and not life.dialog_open:
		clip=life.greetings.face(self,life,controlled,delta)
	if clip=="":
		clip="Idle" if pace<.05 else _gait()
	if not motion.has_animation(clip):clip="Idle"
	if Library.mobility(model) == "crawl":
		var up := Vector3.UP
		if life.zone == "outside" and clip in ["Walk", "Run"]:
			var centre := global_position + Vector3.UP * (height - pivot)
			up = ground.crawl_normal(world, centre)
		crawl_up = crawl_up.lerp(up, 1. - exp(-delta * 22.)).normalized()
		var local_up := global_basis.orthonormalized().inverse() * crawl_up
		model.quaternion = Quaternion(Vector3.UP, local_up.normalized()) * Quaternion(Vector3.UP, PI)
	if kitchen:kitchen.visible=clip=="Grill"
	var gaze=model.get_meta("gaze")
	gaze.turn=clampf(angle_difference(last_yaw,rotation.y)/maxf(delta,.001)*.055,-.42,.42) if pace>.1 else 0.
	last_yaw=rotation.y
	Library.animate(model,clip,.19 if clip=="Idle" else .13)
	motion.speed_scale=1
	if clip in ["Pickup","PutDown"]:
		motion.speed_scale=motion.current_animation_length/TRANSFER
	if clip in ["Walk","Run"]:
		if chair:
			motion.speed_scale=pace*motion.current_animation_length/(TAU*.325*skeleton.global_basis.get_scale().y)
		else:
			motion.speed_scale=Library.playback(model,clip,pace,1.)
