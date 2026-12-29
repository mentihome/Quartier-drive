extends RefCounted
# Optional on the low preset only. Share the animation, skeleton, materials
# and the scene instance with the original actor at both distances.
var distant:=false
var prepared:=false
var parts:Array[Dictionary]=[]

func prepare(model:Node3D,role:String):
	prepared=true
	if not model.has_meta("cast_source"):return
	var path:="res://world/crowd/"+role+".res"
	if not ResourceLoader.exists(path):return
	var source:PackedScene=model.get_meta("cast_source")
	if source.resource_path!="res://cast/"+role+".res":return
	var cache:=load(path)
	# A newer delivery from the character branch must never inherit an
	# older character's geometry, even if all its node names still match.
	if not cache or not cache.has_meta("parts"):return
	var fingerprint:=FileAccess.get_sha256(source.resource_path)
	if fingerprint.is_empty() or fingerprint!=cache.get_meta("source",""):return
	var meshes:Dictionary=cache.get_meta("parts")
	for key in meshes:
		var part:=model.find_child(key,true,false) as MeshInstance3D
		if not part or part.mesh.get_surface_count()!=1:continue
		parts.append({"node":part,"full":part.mesh,"small":meshes[key],
			"material":part.get_surface_override_material(0),"active":part.get_active_material(0)})

func select_far(enabled:bool):
	if enabled==distant or parts.is_empty():return
	distant=enabled
	for pair in parts:
		var part:MeshInstance3D=pair.node
		part.mesh=pair.small if enabled else pair.full
		part.set_surface_override_material(0,pair.active if enabled else pair.material)

func update(actor,eye:Camera3D):
	var world=actor.world
	if world.detail.weather.preset!=0 or eye!=world.camera or world.life.dialog_open or not actor.staged_clip.is_empty():
		select_far(false)
		return
	if not prepared:prepare(actor.model,actor.role)
	if parts.is_empty():return
	# Limit the projected simplification error, including while sprinting
	# or zooming. Separate thresholds prevent toggling at the boundary.
	var depth:float=-eye.to_local(actor.global_position).z
	var height:=maxf(eye.get_viewport().get_visible_rect().size.y,eye.get_viewport().get_texture().get_height())
	var focal_pixels:=height*eye.get_camera_projection().y.y*.5
	select_far(depth>maxf(7. if distant else 8.5,focal_pixels/(88. if distant else 72.)))
