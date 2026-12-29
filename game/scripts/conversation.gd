extends RefCounted

# A two-shot uses the existing camera and both live actors. No scene doubles
# and no changes to the player's orbit, routes or saved transform.
var speaker: Node3D
var detail: Node3D
var speech
var _hidden: Array[Control] = []
var _viewport := Vector2.ZERO
var _framed := false
var _orbit := Transform3D.IDENTITY
var _fov := 0.

var elapsed := 0.
var _reply_end := 0.
var _room_for_gestures := false

# Alternate the greeting and the reply. Keep eye contact while the player
# reads, without looping the same hand motion on both characters.
func speaking(controlled:bool) -> bool:
	if not _room_for_gestures: return false
	if speech and speech.playing:
		return (speech.actor != speaker) == controlled
	return elapsed < .5 if controlled else elapsed >= .5 and elapsed < _reply_end

func begin(game, actor:Node3D, body:String, subject:Node3D=null) -> void:
	elapsed = 0.
	_reply_end = .5 + clampf(body.length() * .043, 1.1, 3.5)
	if actor == speaker and subject == detail: return
	end(game)
	if not actor and not subject: return
	detail = subject
	speaker = actor
	var w = game.world
	# A standing greeting can cross a seated partner's face at arm's length.
	var separation:Vector3 = actor.global_position - w.avatar.global_position if actor else Vector3.ZERO
	_room_for_gestures = separation.slide(Vector3.UP).length_squared() >= .85 * .85
	for item in [w.status, w.action_button.get_parent(), w.action_label, game.objective,
			game.journal_button.get_parent(), game.map_view, game.score_label] + w.movement_hints:
		if item.visible:
			_hidden.append(item)
			item.hide()

func end(game) -> void:
	if not speaker and not detail: return
	detail = null
	for item in _hidden: item.show()
	_hidden.clear()
	speaker = null
	_restore(game.world.camera)
	_viewport = Vector2.ZERO

func _restore(camera:Camera3D) -> void:
	if _framed:
		camera.global_transform = _orbit
		camera.fov = _fov
		_framed = false

func _eyes(actor) -> Vector3:
	var sk:Skeleton3D = actor.skeleton
	if sk:
		var head := sk.find_bone("head")
		if head >= 0:
			return sk.to_global(sk.get_bone_global_pose(head).origin) + Vector3.UP * .075
	return actor.global_position + Vector3.UP * .7 * actor.scale.y

func _clear(w, at:Vector3, faces:Array) -> bool:
	var sweep := PhysicsShapeQueryParameters3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = .12
	sweep.shape = sphere
	sweep.exclude = [w.player.get_rid()]
	sweep.transform.origin = at
	var space:PhysicsDirectSpaceState3D = w.get_world_3d().direct_space_state
	if not space.intersect_shape(sweep, 1).is_empty(): return false
	for face in faces:
		sweep.motion = face - at
		if space.cast_motion(sweep)[0] < 1.: return false
	return true

# Frame a visible clue beside its choices. Hold the camera steady while
# the object swings. Reuse the dialogue orbit, obstruction and resize rules.
func _insert(w) -> bool:
	var camera:Camera3D=w.camera
	var size:=camera.get_viewport().get_visible_rect().size
	if size==_viewport and _framed:return true
	_restore(camera)
	_viewport=size
	var centre:=detail.global_position
	var side:=1. if w.player.position.x<centre.x else -1.
	var views:Array[Vector3]=[Vector3(1.06*side,.12,1.32),Vector3(-1.06*side,.12,1.32),Vector3(0,.12,1.32)]
	if detail.has_method("insert_angles"):views=detail.insert_angles(w.player.position)
	for offset_3d in views:
		var eye:=centre+offset_3d
		if not _clear(w,eye,[centre]):continue
		_orbit=camera.global_transform
		_fov=camera.fov
		camera.global_position=eye
		camera.look_at(centre)
		camera.fov=45.
		var offset:float=(size.x-w.life.dialog.position.x)*.5
		camera.look_at(centre+camera.global_basis.x*(offset/size.y*2.*tan(deg_to_rad(22.5))*eye.distance_to(centre)))
		_framed=true
		return true
	return false

func frame(w) -> bool:
	if detail and w.camera.current:return _insert(w)
	if not speaker or not w.camera.current or not speaker.is_visible_in_tree(): return false
	var camera:Camera3D = w.camera
	var view := camera.get_viewport().get_visible_rect().size
	# Hold a fixed eyeline through idle animation and every answer in this exchange.
	if view == _viewport: return _framed
	_restore(camera)
	_viewport = view
	var a := _eyes(w.avatar)
	var b := _eyes(speaker)
	# When the actors lean in, frame the standing and seated positions
	# instead of rejecting the shot based on the head joints alone.
	var axis := (b - a).slide(Vector3.UP)
	if axis.length_squared() < .25:
		axis = (speaker.global_position - w.avatar.global_position).slide(Vector3.UP)
	var span := axis.length()
	if span < .3 or span > 3.: return false
	axis /= span
	var middle := (a + b) * .5 - Vector3.UP * .23
	# Leave the right side of the picture for the response panel.
	var aspect := view.aspect()
	var half_width := maxf((span + .87) / 1.12, aspect * (.66 + absf(a.y-b.y)*.5))
	var distance := half_width / (aspect * tan(deg_to_rad(21.)))
	var best_cover := INF
	var shot := Vector3.ZERO
	var focus := Vector3.ZERO
	for side:float in [1., -1.]:
		var back := (axis.cross(Vector3.UP) * side - axis * .18).normalized()
		var aim := middle + Vector3.UP.cross(back) * half_width * .38
		var eye := aim + back * distance + Vector3.UP * .28
		if not _clear(w, eye, [a,b]): continue
		var cover:int = w.detail.hedge_cover(eye, [a,b]) if w.detail else 0
		if cover < best_cover:
			best_cover = cover
			shot = eye
			focus = aim
		if cover == 0: break
	if best_cover == INF: return false
	_orbit = camera.global_transform
	_fov = camera.fov
	camera.fov = 42.
	camera.global_position = shot
	camera.look_at(focus)
	_framed = true
	return true
