extends RefCounted

static var quality := 1 if OS.has_feature("mobile") else 2

static func playback(actor: Node3D, clip: String, speed: float, fallback: float) -> float:
	var cycle:=float(actor.get_meta("profile").get(clip.to_lower()+"_cycle",0))
	if cycle<=0:return fallback
	var player: AnimationPlayer=actor.get_meta("motion_player")
	return clampf(speed*player.current_animation_length/cycle,.22,2.0)


const IDS := ["adult0","adult1","adult2","adult3","adult4","adult5",
	"child0","child1","child2","child3","child4","child5"]
const BINDINGS := "user://atelier/bindings.json"

static func bindings() -> Dictionary:
	if not FileAccess.file_exists(BINDINGS):return {}
	var data = JSON.parse_string(FileAccess.get_file_as_string(BINDINGS))
	return data if data is Dictionary else {}

static func valid_profile(id: String, data: Dictionary) -> bool:
	if id not in IDS or data.is_empty():return false
	if not data.get("playable") is bool or id.begins_with("adult") != data.playable:return false
	if data.has("years"):
		var age=data.years
		if not (age is float or age is int) or age<0 or age>120 or (age>=18)!=data.playable:return false
	var mode: String = {"child0":"wheel", "child2":"crawl"}.get(id,"walk")
	return data.get("mobility","") == mode

# Only deterministic generic Blender outputs are bundled. Atelier bindings
# and explicitly supplied local packs retain priority on every platform.
const VISITORS:=["guest0","guest1","guest2"]

static func public_actor(id:String,reduced:=false) -> Node3D:
	if (id not in IDS and id not in VISITORS) or "--fallback" in OS.get_cmdline_user_args(): return null
	var path:="res://cast/"+id+".res"
	# The six public, synthetic residents are a reversible trial. Keep
	# both private binding paths above this fallback and reuse role IDs.
	if id.begins_with("adult") and (OS.has_feature("web") or "--residents" in OS.get_cmdline_user_args()):
		var detail:=clampi(quality,0,2)
		if reduced:detail=mini(detail,1)
		if OS.has_feature("web"):detail=mini(detail,0 if reduced else 1)
		var resident:String="res://cast/population/"+id+["_lod","_mid",""][detail]+".res"
		if ResourceLoader.exists(resident):path=resident
	if not ResourceLoader.exists(path): return null
	var asset:=load(path)
	var data:Dictionary=asset.get_meta("profile")
	if not valid_profile("adult0" if id in VISITORS else id,data): return null
	if asset is PackedScene:
		# Godot caches an open scene by path. Keep it alive only while a
		# player, NPC, preview or match instance is using that character.
		var actor=asset.instantiate()
		if not actor is Node3D:
			if actor:actor.free()
			return null
		actor.set_meta("cast_source",asset)
		if path.begins_with("res://cast/population/"):actor.set_meta("resident",true)
		return prepare_actor(actor,path,data)
	# Support earlier public packages and local development checkouts.
	if asset.has_meta("model"):return load_model(path,asset.get_meta("model"),data)
	return null

static func load_id(id: String, reduced: bool) -> Node3D:
	if id not in IDS:return null
	if preload("res://scripts/save_service.gd").benchmark:return public_actor(id,reduced)
	var suffix := "_lod" if reduced else ""
	var slot := str(bindings().get(id,""))
	if slot.is_valid_int() and not slot.begins_with("-") and not slot.begins_with("+") and slot.length()>=2 and slot.length()<=6:
		var base := "user://atelier/runtime/"+slot
		# Keep the complete interaction library for the controlled player.
		# PC residents also appear in close-ups during C00/C03.
		var path := base+suffix+".glb"
		if (reduced and quality>=2) or (not reduced and quality==1):
			if FileAccess.file_exists(base+"_mid.glb"):path=base+"_mid.glb"
		if not FileAccess.file_exists(path):path=base+".glb"
		if FileAccess.file_exists(path) and valid_profile(id,profile(path)):
			return load_model(path)
	# Only present in a local private export. Never import raw model files under res://.
	var pack := "res://world/private_actor_"+id+suffix+".json"
	if not FileAccess.file_exists(pack):return public_actor(id,reduced)
	var payload=JSON.parse_string(FileAccess.get_file_as_string(pack))
	if not payload is Dictionary or not payload.get("profile") is Dictionary:return null
	if not valid_profile(id,payload.profile) or not payload.get("glb") is String:return null
	return load_model(pack, Marshalls.base64_to_raw(payload.glb), payload.profile)

static func profile(path: String) -> Dictionary:
	var key := path.get_basename().trim_suffix("_lod").trim_suffix("_mid")
	if FileAccess.file_exists(key+".json"):
		var data = JSON.parse_string(FileAccess.get_file_as_string(key+".json"))
		if data is Dictionary:
			return data
	return {}

static func mobility(model: Node3D) -> String:
	return model.get_meta(&"profile").get("mobility","walk")


static func load_model(path: String, buffer:=PackedByteArray(), data:={}) -> Node3D:
	var doc := GLTFDocument.new()
	var state := GLTFState.new()
	var status := doc.append_from_file(path,state) if data.is_empty() else doc.append_from_buffer(buffer,"",state)
	if status != OK:
		return null
	# Retain constant channels to restore the rest pose after another clip.
	var model := doc.generate_scene(state, 24.0, true, false) as Node3D
	return prepare_actor(model,path,data)

# The portrait pushes the hands into the pockets. Clips without a shape
# track otherwise inherit that deformation after a direct transition.
static func _complete_pocket_tracks(player: AnimationPlayer) -> void:
	if not player.has_animation("Portrait"): return
	var idle := player.get_animation("Idle")
	var portrait := player.get_animation("Portrait")
	for index in idle.get_track_count():
		if idle.track_get_type(index) != Animation.TYPE_BLEND_SHAPE: continue
		var path := idle.track_get_path(index)
		if path.get_concatenated_subnames() != &"PocketFit": continue
		if portrait.find_track(path, Animation.TYPE_BLEND_SHAPE) < 0: continue
		if not idle.track_is_enabled(index) or idle.track_get_key_count(index) == 0: continue
		var rest := float(idle.track_get_key_value(index, 0))
		for name in player.get_animation_list():
			if name == "RESET": continue
			var clip := player.get_animation(name)
			if clip.find_track(path, Animation.TYPE_BLEND_SHAPE) >= 0: continue
			var added := clip.add_track(Animation.TYPE_BLEND_SHAPE)
			clip.track_set_path(added, path)
			clip.blend_shape_track_insert_key(added, 0., rest)

static func prepare_actor(model:Node3D,path:String,data:Dictionary) -> Node3D:
	if not model:
		return null
	var rigs := model.find_children("*", "Skeleton3D", true, false)
	var players := model.find_children("*", "AnimationPlayer", true, false)
	if players.is_empty() or rigs.is_empty():
		model.free()
		return null
	var metadata:Dictionary=profile(path) if data.is_empty() else data
	if (rigs[0].find_bone("WheelL")>=0) != (metadata.get("mobility")=="wheel"):
		model.free()
		return null
	if rigs[0].find_bone("Blink")>=0:
		var materials := {}
		for mesh in model.find_children("*","MeshInstance3D",true,false):
			for surface in mesh.mesh.get_surface_count():
				var source=mesh.mesh.surface_get_material(surface)
				if not source is StandardMaterial3D or not source.normal_texture:continue
				# Keep the pilot's face on native glTF PBR. The existing kit
				# switch only tints the fabric islands of the clothing atlas.
				if source.resource_name.begins_with("Rocketbox_head"):
					if quality>0 and source.albedo_texture:
						var skin:=ShaderMaterial.new()
						skin.shader=preload("res://scripts/face_surface.gdshader")
						skin.set_shader_parameter("pigment",source.albedo_texture)
						skin.set_shader_parameter("relief",source.normal_texture)
						skin.set_shader_parameter("finish_map",source.roughness_texture)
						skin.set_shader_parameter("strength",source.normal_scale)
						# Keep the face RID alive through teardown of all mesh surfaces.
						model.set_meta("face_surface",skin)
						mesh.set_surface_override_material(surface,skin)
					continue
				if source.resource_name.begins_with("Rocketbox_body"):
					var hoodie := ShaderMaterial.new()
					hoodie.shader = preload("res://scripts/rocketbox_hoodie.gdshader")
					hoodie.set_shader_parameter("diffuse_map", source.albedo_texture)
					hoodie.set_shader_parameter("bump_map", source.normal_texture)
					hoodie.set_shader_parameter("surface_map", source.roughness_texture)
					hoodie.set_shader_parameter("strength", source.normal_scale)
					model.set_meta("jersey", hoodie)
					mesh.set_surface_override_material(surface, hoodie)
					continue
				if not materials.has(source):
					var fabric:=ShaderMaterial.new()
					fabric.shader=preload("res://scripts/textile.gdshader")
					fabric.set_shader_parameter("weave",source.albedo_texture)
					fabric.set_shader_parameter("twill",source.normal_texture)
					fabric.set_shader_parameter("detail",quality>0)
					materials[source]=fabric
				if String(mesh.mesh.resource_name).begins_with("Henley") or String(mesh.name).begins_with("Henley"):
					var jersey:ShaderMaterial=materials[source].duplicate()
					model.set_meta("jersey",jersey)
					mesh.set_surface_override_material(surface,jersey)
				else:
					mesh.set_surface_override_material(surface,materials[source])
	var player: AnimationPlayer = players[0]
	for clip in ["Idle", "Walk", "Run"]:
		if not player.has_animation(clip):
			model.free()
			return null
	_complete_pocket_tracks(player)
	for clip in player.get_animation_list():
		var track:=player.get_animation(clip)
		if track.loop_mode!=Animation.LOOP_LINEAR:track.loop_mode=Animation.LOOP_LINEAR
	if rigs[0].find_bone("WheelL") >= 0 or (player.has_animation("Grill") and rigs[0].find_bone("Tongs") >= 0):
		var push := preload("res://scripts/grip.gd").new()
		push.motion = player
		push.tong_adjust = metadata.get("tongs_offset",Vector2.ZERO)
		rigs[0].add_child(push)
	model.set_meta(&"motion_player", player)
	model.set_meta(&"slot", path.get_file().get_basename().trim_suffix("_lod").trim_suffix("_mid"))
	model.set_meta(&"profile",metadata)
	var gaze := preload("res://scripts/gaze.gd").new()
	rigs[0].add_child(gaze)
	model.set_meta(&"gaze",gaze)
	return model

static func animate(model: Node3D, clip: String, blend := 0.0) -> void:
	var player: AnimationPlayer = model.get_meta(&"motion_player")
	if player.current_animation == clip or not player.has_animation(clip):
		return
	# Both gaits put right support at phase zero and left support at half a
	# cycle. Keep the supporting leg even when the two clips differ in length.
	var phase := 0.
	if blend > 0. and clip in ["Walk", "Run"] and player.current_animation in ["Walk", "Run"] \
			and mobility(model) == "walk" and player.current_animation_length > 0.:
		phase = fposmod(player.current_animation_position / player.current_animation_length, 1.)
	player.play(clip, blend)
	if phase > 0.:
		player.seek(phase * player.current_animation_length)
