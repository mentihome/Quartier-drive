extends Node3D

var world
var kit
var env:Environment
var sun:DirectionalLight3D
var sky:=ShaderMaterial.new()
var rain:=CPUParticles3D.new()
var mode:=0
var minute:=-1
var day_number:=-1
var wet:=false
var preset:=1
var energy:=-1.
var last_clock:=-1
var transition:=0.
var transition_start:=0

func setup(w,k):
	world=w
	kit=k
	env=w.find_children("*","WorldEnvironment",false,false)[0].environment
	sun=w.find_children("*","DirectionalLight3D",false,false)[0]
	sky.shader=preload("res://world/summer/sky.gdshader")
	sky.set_shader_parameter("linear_output",RenderingServer.get_current_rendering_method()!="gl_compatibility")
	env.sky=Sky.new()
	env.sky.sky_material=sky
	env.sky.radiance_size=Sky.RADIANCE_SIZE_64
	env.background_mode=Environment.BG_SKY
	env.fog_enabled=true
	env.fog_density=.00185
	env.fog_sky_affect=.08
	env.fog_aerial_perspective=.11
	add_child(rain)
	rain.emitting=false
	rain.amount=850
	rain.lifetime=1
	rain.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	rain.emission_box_extents=Vector3(8,2,8)
	rain.direction=Vector3(.1,-1,0)
	rain.spread=3
	rain.initial_velocity_min=10
	rain.initial_velocity_max=12
	var drop:=BoxMesh.new()
	drop.size=Vector3(.011,.25,.011)
	drop.material=kit.material("lime",Color("#afc6cd"))
	rain.mesh=drop
	set_quality(0 if OS.has_feature("mobile") or OS.has_feature("web") else (2 if RenderingServer.get_current_rendering_method()=="forward_plus" else 1))

func set_quality(level:int):
	preset=clampi(level,0,2)
	kit.set_quality(preset)
	sun.shadow_enabled=preset>0
	# Two cascades keep the first 9–12 m sharp around the shoulder camera.
	# Fade out distant shadows gradually before the far end of the street.
	sun.directional_shadow_max_distance=[24.,36.,47.][preset]
	sun.directional_shadow_split_1=.25
	sun.directional_shadow_fade_start=.78
	var high:=preset==2
	# Avoid multisampled software rasterization on CPU-only review hosts.
	var adapter:=RenderingServer.get_video_adapter_name().to_lower()
	var software:bool="llvmpipe" in adapter or "lavapipe" in adapter or "swiftshader" in adapter
	sun.directional_shadow_mode=DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	sun.directional_shadow_blend_splits=high
	sun.shadow_bias=.045 if high else .1
	sun.shadow_normal_bias=.85 if high else 2.
	var forward:=RenderingServer.get_current_rendering_method()=="forward_plus"
	if forward:
		env.ssao_enabled=high
		env.glow_enabled=high
		env.glow_intensity=.42
		env.glow_bloom=.008
		env.glow_hdr_threshold=1.18
		env.ssao_radius=1.2
		env.ssao_intensity=1.45
		env.ssao_detail=.5
	env.tonemap_mode=Environment.TONE_MAPPER_ACES if high else Environment.TONE_MAPPER_LINEAR
	env.tonemap_exposure=.95 if high and forward else (1.12 if high else 1.)
	env.tonemap_white=5.
	world.get_viewport().msaa_3d=Viewport.MSAA_4X if high and not software else Viewport.MSAA_DISABLED
	rain.amount=[300,850,1400][preset]
	minute=-1

func _unhandled_key_input(event:InputEvent):
	if event.pressed and not event.is_echo():
		if event.keycode==KEY_F7: set_quality((preset+1)%3)
		if event.keycode==KEY_F8:
			mode=(mode+1)%3
			minute=-1

func _process(dt:float):
	var summer=world.life.summer
	var state:Dictionary=summer.state
	var inside:bool=world.life.zone!="outside"
	# The story clock jumps between night watch and morning. Animate light only.
	var clock:=int(state.minutes)
	if last_clock>=1200 and clock<600:
		transition_start=328
		transition=5.
	elif last_clock>=0 and last_clock<1200 and clock>=1200:
		transition_start=maxi(last_clock,1110)
		transition=5.
	last_clock=clock
	transition=maxf(transition-dt,0.)
	var shown:=roundi(lerpf(transition_start,clock,1.-smoothstep(0.,5.,transition))) if transition>0 else clock
	if summer.film.scene_id=="C16" and summer.film.elapsed<27.58:shown=1135
	if minute!=shown or day_number!=state.day or not is_equal_approx(sun.light_energy,energy):
		update_sky(shown,state.day)
	rain.position=world.camera.position+Vector3.UP*7
	rain.emitting=wet and not inside

func update_sky(minutes:int,number:int):
	minute=minutes
	day_number=number
	var phase:float=(minute-360.)/840.*PI
	var direction:=Vector3(cos(phase)*.34,sin(phase)*.6,.28-cos(phase)*.86).normalized()
	var day:=smoothstep(-.14,.19,direction.y)
	var evening:=1.-smoothstep(.07,.39,absf(direction.y))
	wet=mode==2 or (mode==0 and (number*7+int(minute/90.))%13==0)
	var cloud:=.8 if wet else .0
	sky.set_shader_parameter("sun_dir",direction)
	sky.set_shader_parameter("day",day)
	sky.set_shader_parameter("evening",evening)
	sky.set_shader_parameter("storm",cloud)
	sun.look_at(sun.global_position-direction if direction.y>0 else sun.global_position+direction)
	sun.light_color=Color("#9eb7ff").lerp(Color("#fff0d6").lerp(Color("#ffb376"),evening),day)
	# The directional source reverses below the horizon. Cross zero before
	# switching sides so neither direct light nor long shadows snap across the path.
	var horizon:=smoothstep(0.,.05,absf(direction.y))
	# The night fill stays diffuse. Avoid two full shadow cascades for moonlight.
	sun.shadow_enabled=preset>0 and direction.y>0.
	sun.shadow_opacity=horizon if direction.y>0. else 0.
	energy=lerpf(.15,.73+evening*.30,day)*(1.-cloud)*horizon
	sun.light_energy=energy
	env.ambient_light_color=Color("#93abef").lerp(Color("#cad8eb").lerp(Color("#ebdcd5"),evening),day)
	env.ambient_light_energy=lerpf(.34,.64-evening*.05,day)-cloud*.11
	env.fog_light_color=Color("#15254a").lerp(Color("#bccddc").lerp(Color("#c4a59b"),evening),day)
	env.fog_density=(.00096 if RenderingServer.get_current_rendering_method()=="forward_plus" else .00121)+cloud*.003+evening*.00038
	preload("res://world/summer/dusk.gd").light_level(kit,clampf(1.-day+evening*.74,0.,1.))
	for lamp in kit.lights:
		lamp.light_energy=((1.-day)*3.4+evening*2.02)*float(lamp.get_meta("diffuser",1.))
		if lamp is OmniLight3D and lamp.position.distance_to(Vector3(-1,lamp.position.y,10))<9.:
			# Protect the wood highlights and avoid lighting behind the counter.
			lamp.light_energy*=.56
			lamp.omni_attenuation=1.24
		lamp.visible=lamp.light_energy>.1
	for key in kit.materials:
		var m:ShaderMaterial=kit.materials[key]
		if key.begins_with("glass"): m.set_shader_parameter("glow",.86*(1.-day)+.24*evening)
		if key.begins_with("bulb"): m.set_shader_parameter("glow",1.6-day)
		if key.begins_with("gravel"): m.set_shader_parameter("wet",cloud)
