extends "res://scripts/ground_shade.gd"
# On the low preset there is no sun shadow map. Use a single batch under
# the controlled figure, shoes and crate, outside the level football pitches.
var life
var crate:MeshInstance3D
var rig:Skeleton3D

func setup(game):
	life=game
	name="WalkShade"
	crate=game.items[0].node.get_child(0)
	prepare(7)

func _surface(p:Vector3)->float:
	var y:float=life.world._height(p.x,p.z)
	var ground=life.world.avatar.ground
	return y+ground.lift(p,y) if ground else y

func _mark(p:Vector3,dimensions:Vector2,yaw:float,opacity:float):
	var y:=_surface(p)
	var dx:=clampf((_surface(p+Vector3.RIGHT*.22)-y)/.22,-.27,.27)
	var dz:=clampf((_surface(p+Vector3.BACK*.22)-y)/.22,-.27,.27)
	var slope:=Basis(Vector3(1,dx,0),Vector3.UP,Vector3(0,dz,1))
	var turn:=Basis(Vector3.UP,yaw).scaled_local(Vector3(dimensions.x,1.,dimensions.y))
	place(Vector3(p.x,y+.021,p.z),slope*turn,opacity)

func _process(_dt:float):
	var w=life.world
	var a=w.avatar
	var enabled:bool=w.playing and not w.detail.weather.sun.shadow_enabled \
			and life.zone=="outside" and not life.football.active and a.is_visible_in_tree()
	# The player's rig changes on selection. Godot restores the unmodified
	# animation after SkeletonModifier3D runs, so use the final-pose signal.
	var next:Skeleton3D=a.skeleton if enabled else null
	if rig!=next:
		if is_instance_valid(rig):rig.skeleton_updated.disconnect(_place_shadows)
		rig=next
		if rig:rig.skeleton_updated.connect(_place_shadows)
	var film=life.summer.film
	if film.scene_id=="C10" and not w.detail.weather.sun.shadow_enabled and not a.visible:
		used=0
		for id in ["adult1","adult4"]:
			var actor=film.actors[id]
			if not actor.visible:continue
			_mark(actor.global_position,Vector2(.99,1.14),actor.rotation.y,.46)
			if actor.skeleton:_soles(actor.skeleton)
		_mark(w._ground_point(-32,8),Vector2(2.89,1.49),0.,.61)
		multimesh.visible_instance_count=used
	elif not enabled:
		used=0
		multimesh.visible_instance_count=0
	elif not rig:
		_place_shadows()

func _place_shadows():
	var w=life.world
	var a=w.avatar
	if a.skeleton!=rig:return
	var sun:DirectionalLight3D=w.detail.weather.sun
	used=0
	var pos:Vector3=a.global_position
	# Contact planes follow the road triangles. Do not draw them through a
	# raised stage or over the terrain below a jump.
	if w.player.is_on_floor() and absf(pos.y-.85-_surface(pos))<.38:
		var light:=sun.global_basis.z
		var trail:=-Vector3(light.x,0,light.z)*smoothstep(.15,.75,sun.light_energy)*.84
		_mark(pos+trail*.41,Vector2(1.17,1.04+trail.length()),atan2(trail.x,trail.z),.46)
		if rig:_soles(rig)
	if crate.is_visible_in_tree() and pos.distance_squared_to(crate.global_position)<144.:
		var p:=crate.global_position
		var raised:=smoothstep(.31,1.14,p.y-_surface(p))
		_mark(p,Vector2(1.29,1.03),crate.global_rotation.y,lerpf(.86,.19,raised))
	multimesh.visible_instance_count=used

func _soles(skeleton:Skeleton3D):
	for bone in [&"foot.L",&"foot.R"]:
		var idx:=skeleton.find_bone(bone)
		if idx<0:continue
		var pose:=skeleton.get_bone_global_pose(idx)
		var foot:=skeleton.to_global(pose.origin)
		var strength:=1.-smoothstep(.13,.36,foot.y-_surface(foot))
		if strength>0.:
			var sole:=skeleton.global_basis*pose.basis*skeleton.get_bone_global_rest(idx).basis.inverse()*Vector3.BACK
			_mark(foot,Vector2(.34,.53),atan2(sole.x,sole.z),.58*strength)
