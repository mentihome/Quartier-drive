extends RefCounted

# All positions here are Godot canvas coordinates. A black bar already
# outside the viewport must not move the buttons a second time.
var focus:Label3D
var last_prompt:=""
var goal_left:=0.
var coach_left:=7.
var match_left:=0.
var inset:=Vector4.ZERO
var game

static func margins(safe:Rect2,screen_from_ui:Transform2D,canvas:Rect2)->Vector4:
	if not safe.has_area():return Vector4.ZERO
	var usable:Rect2=(screen_from_ui.affine_inverse()*safe).intersection(canvas)
	if not usable.has_area():return Vector4.ZERO
	# Ignore floating-point noise where the usable area meets a canvas edge.
	var a:=(usable.position-canvas.position) - Vector2.ONE*.001
	var b:=(canvas.end-usable.end) - Vector2.ONE*.001
	return Vector4(ceilf(a.x),ceilf(a.y),ceilf(b.x),ceilf(b.y))

func layout():
	var w=game.world
	var viewport:Viewport=w.get_viewport()
	if OS.has_feature("mobile"):
		inset=margins(DisplayServer.get_display_safe_area(),viewport.get_final_transform(),viewport.get_visible_rect())
	if game.conversation.speaker or game.conversation.detail:
		game.dialog.offset_left=-470-inset.z
		game.dialog.offset_right=-30-inset.z
	var controls:Control=w.action_button.get_parent()
	controls.offset_left=-280-inset.z
	controls.offset_right=-20-inset.z
	controls.offset_top=18+inset.y
	var actions:Control=game.journal_button.get_parent()
	actions.offset_left=-180-inset.z
	actions.offset_right=-15-inset.z
	actions.offset_top=-294-inset.w
	actions.offset_bottom=-95-inset.w
	var map:Control=game.map_view
	map.pivot_offset=Vector2(170,0)
	map.scale=Vector2.ONE*(.76 if w.compact_hud else 1.)
	map.offset_left=-190-inset.z
	map.offset_right=-20-inset.z
	map.offset_top=86+inset.y
	map.offset_bottom=256+inset.y
	w.status.position=Vector2(24+inset.x,14+inset.y)
	# Keep the caption above the bottom action even with the gesture bar
	# inset. Overflow wraps up into the field instead of down into the button.
	game.hint.grow_vertical=Control.GROW_DIRECTION_BEGIN
	game.hint.offset_top=-135.-inset.w
	game.hint.offset_bottom=-98.-inset.w
	game.objective.position=Vector2(24+inset.x,(46 if w.compact_hud else 88)+inset.y)
	game.score_label.position=Vector2(24+inset.x,142+inset.y)
	w.menu.leave.offset_left=-288-inset.z
	w.menu.leave.offset_right=-36-inset.z
	w.menu.leave.offset_top=36+inset.y
	w.menu.leave.offset_bottom=94+inset.y

func setup(owner_game):
	game=owner_game
	game.world.get_viewport().size_changed.connect(layout)
	layout()

func outdoor_action(button:Button):
	button.offset_top=-80.-inset.w
	button.offset_bottom=-20.-inset.w

func field(delta:float,c:Dictionary):
	var w=game.world
	focus=null
	if not c.is_empty():
		match c.kind:
			"npc":focus=w.npcs[c.index].label
			"door":focus=game.doors[c.index].label
			"destination":focus=game.destinations[c.index].label
			"item":focus=game.items[c.index].label
	var small:bool=w.compact_hud
	if not game.dialog_open and not game.activity.rehearsal.running:
		if last_prompt!=game.objective.text:
			last_prompt=game.objective.text
			goal_left=6.
		goal_left=maxf(0.,goal_left-delta)
		coach_left=maxf(0.,coach_left-delta)
		game.objective.visible=not small or goal_left>0. or game.activity.active
		w.status.visible=not small
		# The motor stays reachable even where there is no other world action.
		w.action_button.visible=(not small or not c.is_empty() or game.activity.active
			or game.held>=0 or game.blowing() or game.crate_approach.busy())
	if game.manual:game.manual.visible=not small
	if small and not game.activity.active and game.crate_approach.index<0:
		if game.notice_time>0.:game.hint.text=game.notice
		elif c.get("kind")=="linen":game.hint.text=c.name
		elif game.held>=0:game.hint.text=game.items[game.held].name
		elif c.get("kind")=="exit":game.hint.text=c.name
		else:game.hint.text=""
	_common(small,false)

func pitch(delta:float):
	var w=game.world
	var f=game.football
	w.action_button.show()
	if game.manual:game.manual.visible=not w.compact_hud
	if f.squad:
		match_left=maxf(0.,match_left-delta)
		f.strip.position=Vector2(24+inset.x,11+inset.y)
		if w.compact_hud and f.kickoff_left<=0.:
			if game.notice_time>0.:game.hint.text=game.notice
			elif match_left<=0.:game.hint.text=""
	else:
		game.objective.show()
	_common(w.compact_hud,true)

func _common(small:bool,on_pitch:bool):
	var w=game.world
	w.credit.position=Vector2(28+inset.x,(14 if small and not on_pitch else 57)+inset.y)
	for hint in w.movement_hints:
		hint.self_modulate.a=1. if not small else (0. if on_pitch else smoothstep(0.,1.,coach_left))
