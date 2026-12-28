extends MultiMeshInstance3D
# The two pitches are level. Batch the ball, six soft body shadows and
# twelve small foot contacts into one transparent draw, even on mobile.
const MATERIAL=preload("res://scripts/pitch_shade.gdshader")
var game
var used:=0

func setup(football):
	game=football
	name="PitchShade"
	position=game.CENTER
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	var plane:=PlaneMesh.new()
	plane.size=Vector2.ONE
	multimesh.mesh=plane
	multimesh.instance_count=19
	multimesh.visible_instance_count=0
	material_override=ShaderMaterial.new()
	material_override.shader=MATERIAL
	process_priority=10

func _stamp(point:Vector3,width:float,length:float,yaw:float,opacity:float):
	var basis:=Basis(Vector3.UP,yaw).scaled_local(Vector3(width,1.,length))
	var center:=Vector3(point.x,.042,point.z)
	multimesh.set_instance_transform(used,Transform3D(basis,center))
	multimesh.set_instance_color(used,Color(1,1,1,opacity))
	used+=1

func _actor(actor,trail:Vector3):
	if not actor or not actor.is_visible_in_tree():return
	var origin:Vector3=actor.global_position-global_position
	var span:=trail.length()
	_stamp(origin+trail*.5,1.18,.97+span,atan2(trail.x,trail.z),.36)
	var sk:Skeleton3D=actor.skeleton
	if not sk:return
	for bone in [&"foot.L",&"foot.R"]:
		var index:=sk.find_bone(bone)
		if index<0:continue
		var foot:Vector3=sk.to_global(sk.get_bone_global_pose(index).origin)-global_position
		if foot.distance_squared_to(origin)>2.25:continue
		var weight:=1.-smoothstep(.12,.42,foot.y)
		if weight>0.:
			_stamp(foot,.37,.55,actor.rotation.y,.56*weight)

func _process(_delta:float):
	if not game.active or game.arena!=get_parent():return
	used=0
	var sun:DirectionalLight3D=game.world.detail.weather.sun
	var trail:=Vector3.ZERO
	if not sun.shadow_enabled:
		# Low preset keeps the light direction without a shadow map.
		var dir:Vector3=-sun.global_basis.z
		trail=Vector3(dir.x,0,dir.z)*smoothstep(.15,.75,sun.light_energy)*1.32
	_stamp(game.ball.position-game.CENTER+trail*.09,.72,.67,.0,.75)
	_actor(game.world.avatar,trail)
	_actor(game.opponent,trail)
	if game.squad:
		for actor in game.squad.players:_actor(actor,trail)
	multimesh.visible_instance_count=used
