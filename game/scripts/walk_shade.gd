extends "res://scripts/ground_shade.gd"
# On the low preset there is no sun shadow map. Use a single batch under
# the controlled figure, shoes and crate, outside the level football pitches.
var life
var crate:MeshInstance3D

func setup(game):
	life=game
	name="WalkShade"
	crate=game.items[0].node.get_child(0)
	prepare(4)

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
	used=0
	var w=life.world
	var a=w.avatar
	var sun:DirectionalLight3D=w.detail.weather.sun
	if not w.playing or sun.shadow_enabled or life.zone!="outside" or life.football.active or not a.is_visible_in_tree():
		multimesh.visible_instance_count=0
		return
	var pos:Vector3=a.global_position
	# Contact planes follow the road triangles. Do not draw them through a
	# raised stage or over the terrain below a jump.
	if w.player.is_on_floor() and absf(pos.y-.85-_surface(pos))<.38:
		var light:=sun.global_basis.z
		var trail:=-Vector3(light.x,0,light.z)*smoothstep(.15,.75,sun.light_energy)*.84
		_mark(pos+trail*.41,Vector2(1.17,1.04+trail.length()),atan2(trail.x,trail.z),.46)
		var sk:Skeleton3D=a.skeleton
		if sk:
			for bone in [&"foot.L",&"foot.R"]:
				var idx:=sk.find_bone(bone)
				if idx<0:continue
				var foot:=sk.to_global(sk.get_bone_global_pose(idx).origin)
				var strength:=1.-smoothstep(.13,.36,foot.y-_surface(foot))
				if strength>0.:_mark(foot,Vector2(.34,.53),a.rotation.y,.58*strength)
	if crate.is_visible_in_tree() and pos.distance_squared_to(crate.global_position)<144.:
		var p:=crate.global_position
		var raised:=smoothstep(.31,1.14,p.y-_surface(p))
		_mark(p,Vector2(1.29,1.03),crate.global_rotation.y,lerpf(.86,.19,raised))
	multimesh.visible_instance_count=used
