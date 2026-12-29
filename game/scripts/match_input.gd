extends Control
# This overlay only lives for one three-a-side fixture. The main controller
# still owns all player motion and Football resolves ball contacts and goals.
enum Source { NONE, KEY, BUTTON, CANCELLED }
const MOUSE_POINTER:=-2
const WIND_UP:=.8
const SPRINT_SECONDS:=6.
const REST_SECONDS:=8.
const RECOVER:=.32

var game
var source:=Source.NONE
var held:=0.
var energy:=PackedFloat32Array()
var tired:Dictionary={}
var was_sprinting:bool
var run_button:Button
var shot_button:Button
var pass_marker:PassMarker
var shot_pointer:=-1

class PassMarker extends Control:
	var blocked:=false
	func _draw():
		var edge:=Color("092328")
		var ink:=Color("ffc452") if blocked else Color("53f7db")
		var v:=PackedVector2Array([Vector2(-9,-11),Vector2(0,-4),Vector2(9,-11)])
		draw_polyline(v,edge,9.,true)
		draw_polyline(v,ink,4.,true)
		if blocked:
			draw_circle(Vector2(0,-24),11.,edge,true,-1.,true)
			draw_circle(Vector2(0,-24),9.,ink,true,-1.,true)
			draw_line(Vector2(0,-30),Vector2(0,-23),edge,3.,true)
			draw_circle(Vector2(0,-19),1.7,edge,true,-1.,true)

func setup(f):
	game=f
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	energy.resize(game.world.profiles.size())
	energy.fill(1.)
	run_button=game.life.sprint_button
	shot_button=game.world.action_button
	shot_button.button_down.connect(press.bind(Source.BUTTON))
	shot_button.button_up.connect(button_up)
	was_sprinting=game.life.sprint
	game.life.sprint=false
	# A single chevron replaces both static FC labels. Project after
	# physics so a turn, swap or intercept is visible on the next frame.
	pass_marker=PassMarker.new()
	pass_marker.mouse_filter=Control.MOUSE_FILTER_IGNORE
	pass_marker.hide()
	add_child(pass_marker)

func _process(_dt:float):
	if not game or not game.squad:return
	var target:int=game.squad.pass_hint()
	if target<0:
		pass_marker.hide()
		return
	var camera:Camera3D=game.world.camera
	var head:Vector3=game.squad.players[target].global_position+Vector3.UP*1.14
	if not camera.is_position_in_frustum(head):
		pass_marker.hide()
		return
	var point:=camera.unproject_position(head)
	pass_marker.position=point.round()
	pass_marker.visible=point.y>96. and point.x>15. and point.x<size.x-15.
	var blocked:bool=game.squad.under_pressure(target)
	if blocked!=pass_marker.blocked:
		pass_marker.blocked=blocked
		pass_marker.queue_redraw()

func close():
	shot_button.button_down.disconnect(press.bind(Source.BUTTON))
	shot_button.button_up.disconnect(button_up)
	game.life.sprint=was_sprinting
	game=null
	hide()
	queue_free()

func pressing()->bool:
	return source==Source.BUTTON or source==Source.KEY

func cancel():
	source=Source.CANCELLED if source in [Source.BUTTON,Source.CANCELLED] else Source.NONE
	held=0.
	queue_redraw()

func _input(event:InputEvent):
	if not game or not game.world.playing or game.life.dialog_open:return
	# During a fixture Tab swaps players. A focused touch button would
	# otherwise consume it as keyboard navigation before _unhandled_input.
	if event is InputEventKey and event.keycode==KEY_TAB and event.pressed:
		get_viewport().set_input_as_handled()
		if not event.echo:game.life.swap_control()
		return
	# A touch release can trigger BaseButton.pressed outside the control
	# when no drag arrived. Only the finger that began the shot can cancel it.
	var pointer:int
	if event is InputEventScreenTouch:pointer=event.index
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:pointer=MOUSE_POINTER
	else:return
	var inside:=shot_button.get_global_rect().has_point(event.position)
	if event.pressed:
		if inside and source==Source.NONE:shot_pointer=pointer
	elif shot_pointer==pointer:
		shot_pointer=-1
		if source==Source.BUTTON and (event.canceled or not inside):cancel()

func _notification(what:int):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and game:
		cancel()
		if game.squad and game.squad.approach_left>0.:game.squad.cancel_play()
		game.life.sprint=false

func press(device:int):
	if not game or pressing() or not game.active:return
	if source==Source.CANCELLED:return
	if game.squad.approach_left>0.:return
	source=device
	held=0.

func release(device:int):
	if source!=device or not game:return
	var seconds:=held
	held=0.
	source=Source.NONE
	queue_redraw()
	game.kick(seconds)

func button_up():
	# Allow a valid click to run first, then discard any unconsumed press.
	_clear_button.call_deferred()

func _clear_button():
	if source==Source.BUTTON or source==Source.CANCELLED:
		source=Source.NONE
		held=0.
		queue_redraw()

func movement(dt:float,speed:float,moving:bool)->float:
	var owner_id:int=game.world.selected
	var fast:=speed>3.5 and moving and not tired.has(owner_id)
	var previous:=energy[owner_id]
	for i in energy.size():
		if fast and i==owner_id:
			energy[i]=maxf(0.,energy[i]-dt/SPRINT_SECONDS)
			if energy[i]<=.0001:
				tired[i]=true
				game.life.sprint=false
		elif energy[i]<1.:
			var rate:=.6 if i==owner_id and moving else 1.
			energy[i]=minf(1.,energy[i]+rate*dt/REST_SECONDS)
			if energy[i]>=RECOVER:tired.erase(i)
	if pressing():
		held=minf(WIND_UP,held+dt)
	if pressing() or previous<1. or energy[owner_id]<1.:
		queue_redraw()
	return speed if fast else minf(speed,3.5)

func _draw():
	if not game or not game.squad:return
	var id:int=game.world.selected
	if energy[id]<1.:
		var r:=run_button.get_global_rect().grow(-9)
		var begin:=Vector2(r.position.x,r.end.y+3.)
		draw_line(begin,begin+Vector2.RIGHT*r.size.x,Color("#071c20"),5.,true)
		var colour:=Color("#ff9463") if tired.has(id) else Color("#61edcc")
		draw_line(begin,begin+Vector2.RIGHT*r.size.x*energy[id],colour,4.,true)
	if not pressing():return
	# The action button lives on the menu layer above us. Keep this bar
	# outside its rectangle, even when the ball is still out of reach.
	var strength:=smoothstep(.1,WIND_UP,held)
	var fill:=Color("#57efda").lerp(Color("#ffd36b"),strength)
	var rect:=shot_button.get_global_rect()
	var left:=Vector2(rect.position.x+5.,rect.end.y+8.)
	var right:=Vector2(rect.end.x-5.,left.y)
	draw_line(left,right,Color("#071c20"),9.,true)
	draw_line(left,left.lerp(right,maxf(strength,.04)),fill,6.,true)
	var rel:Vector3=game.world.player.position-game.CENTER
	var p:=Vector2(rel.x,rel.z)
	if p.distance_to(game.ball_pos)>1.65:return
	var aim:Vector2=game.direction(p)
	var start:Vector3=game.ball.global_position
	var end:=start+Vector3(aim.x,0,aim.y)*(1.25+2.*strength)
	var cam:Camera3D=game.world.camera
	if cam.is_position_behind(start) or cam.is_position_behind(end):return
	var foot:=cam.unproject_position(start)
	var point:=cam.unproject_position(end)
	var axis:=(point-foot).normalized()
	var side:=axis.orthogonal()
	var path:=PackedVector2Array([foot+axis*9.,point])
	draw_polyline(path,Color("#0b282dda"),8.,true)
	draw_polyline(path,fill,4.,true)
	draw_colored_polygon(PackedVector2Array([point+axis*10.,point-axis*4.+side*8.,point-axis*4.-side*8.]),fill)
