extends CanvasLayer

# Cutscenes and the friendly match result. No changes to the save schema, rewards or item ownership.
const DURATIONS := {"C00":30.0,"C03":10.0,"C04":12.0,"C05":14.0,"C06":15.0,"C08":14.0,"C09":18.0,"C10":20.0,"C16":29.0}
const Songs=preload("res://scripts/setlist.gd")
const RESULT:="friendly_result"
var result_label:=Label.new()
var result_reply:=""
var scene_id := ""
var elapsed := 0.0
var paused := false
var world
var story
var camera := Camera3D.new()
var caption := Label.new()
var title := Label.new()
var pause_button := Button.new()
var skip_button := Button.new()
var veil := ColorRect.new()
var hidden: Array[Node] = []
var poses := {}
var actors := {}
var ball: Node3D
var props := Node3D.new()
var blower := Node3D.new()
var displaced: Array[Node3D] = []
var return_view: Transform3D
var previous_focus: Control
var input_enabled := true
var physics_enabled := true

func setup(owner_story: Node) -> void:
	story = owner_story
	world = story.w
	layer = 32
	visible = false
	world.add_child(camera)
	world.add_child(props)
	props.hide()
	world.add_child(blower)
	blower.hide()
	for npc in world.npcs:
		actors[npc.id] = npc.node
	var visitors:=Node3D.new()
	world.add_child(visitors)
	var captain=preload("res://scripts/neighbor_avatar.gd").new()
	captain.field_role="guest0"
	captain.visiting=true
	captain.setup({"shirt":"#ef5428","hair":"#392324"})
	visitors.add_child(captain)
	captain.hide()
	actors.captain=captain
	for item in story.g.items:
		if item.id=="ball": ball=item.node
	# Connect after the existing entry callback. A new game is persisted by
	# that callback, even when playback is interrupted before the first goal.
	if story.g.Saves.restore().is_empty() and story.g.Saves.legacy().is_empty():
		for button in world.menu.find_children("*","Button",true,false):
			if button.pressed.is_connected(world._start_play):
				button.pressed.connect(_enter,CONNECT_ONE_SHOT)
	_build_overlay()
	_build_tools()

func _enter() -> void:
	if not world.playing or world.menu.visible: return
	if story.state.step==0: play("C00")

func _label(label: Label, size: int, y: float) -> void:
	add_child(label)
	label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	label.anchor_top=y
	label.anchor_bottom=y
	label.offset_top=-55
	label.offset_bottom=55
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",size)
	label.add_theme_constant_override("outline_size",6)
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE

func _build_overlay() -> void:
	for y in [0.0,0.87]:
		var bar:=ColorRect.new()
		add_child(bar)
		bar.color=Color("101819")
		bar.anchor_right=1
		bar.anchor_top=y
		bar.anchor_bottom=0.1 if y==0 else 1.0
	add_child(result_label)
	result_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	result_label.position=Vector2(28,0)
	result_label.anchor_bottom=.1
	result_label.offset_bottom=0
	result_label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	result_label.add_theme_font_size_override("font_size",25)
	result_label.modulate=Color("#ffdf92")
	result_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	result_label.hide()
	_label(caption,24,0.933)
	_label(title,42,0.32)
	title.modulate=Color("ffdf92")
	add_child(veil)
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	veil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for button in [pause_button,skip_button]:
		add_child(button)
		button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		button.offset_left=-364 if button==pause_button else -216
		button.offset_right=button.offset_left+(134 if button==pause_button else 196)
		button.offset_top=8
		button.offset_bottom=62
		button.focus_mode=Control.FOCUS_NONE
	pause_button.pressed.connect(toggle_pause)
	skip_button.text="Überspringen   Esc"
	skip_button.pressed.connect(finish)

func _build_tools() -> void:
	var kit=world.detail
	kit.shape(props,Vector3(0,.15,-.68),Vector3(.58,.24,.68),Color("b64126"),false)
	for side in [-1,1]:
		for z in [-.45,-.91]:
			kit.shape(props,Vector3(.3*side,.12,z),Vector3(.12,.24,.24),Color("202728"),true)
		kit.shape(props,Vector3(side*.27,.54,-.48),Vector3(.035,.97,.035),Color("496163"),false)
		props.get_child(-1).rotation.x=.52

	kit.shape(blower,Vector3.ZERO,Vector3(.24,.23,.27),Color("eb7025"),false)
	kit.shape(blower,Vector3(0,-.1,-.38),Vector3(.13,.13,.68),Color("293836"),false)
	for i in 12:
		var leaf:=Node3D.new()
		world.add_child(leaf)
		kit.shape(leaf,Vector3.ZERO,Vector3(.15,.024,.1),Color("cc7132") if i%2 else Color("f5c338"),false)
		leaf.hide()
		displaced.append(leaf)

func _hide_tools() -> void:
	props.hide()
	blower.hide()
	for leaf in displaced: leaf.hide()

func _input(event: InputEvent) -> void:
	if scene_id=="" or not event is InputEventKey: return
	get_viewport().set_input_as_handled()
	if not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE: finish()
		KEY_E,KEY_ENTER:
			if scene_id==RESULT and elapsed>.25:finish()
		KEY_SPACE,KEY_P: toggle_pause()

func toggle_pause() -> void:
	if scene_id=="": return
	paused=not paused
	if scene_id in ["C10","C16"]: world.speech.stream_paused = paused
	pause_button.text="Weiter" if paused else "Pause"
	if scene_id in ["C09","C16"]:story.g.activity.audio.player.stream_paused=paused
	if scene_id=="C16":story.finale.pause_title(self,paused)

func show_result(score:Vector2i,gain:int) -> void:
	result_label.text="Quartier-FC     %d   :   %d     Tal-Kicker       ·       "%[score.x,score.y]
	result_label.text+="Sieg    +%d Ruf"%gain if gain>0 else "Niederlage"
	result_reply="Guet gspielt! Morn git’s Revanche." if gain>0 else "Morn probiere mir’s nomau!"
	play(RESULT)

func play(id: String) -> void:
	if scene_id!="" or (id!=RESULT and not DURATIONS.has(id)): return
	result_label.visible=id==RESULT
	skip_button.text="Weiter    E" if id==RESULT else "Überspringen   Esc"
	scene_id=id
	elapsed=0
	paused=false
	pause_button.text="Pause"
	previous_focus=get_viewport().gui_get_focus_owner()
	if previous_focus: previous_focus.release_focus()
	physics_enabled=world.is_physics_processing()
	input_enabled=world.is_processing_unhandled_input()
	world.set_physics_process(false)
	world.set_process_unhandled_input(false)
	world.move_id=-1
	world.look_id=-1
	world.move_touch=Vector2.ZERO
	world.player.velocity=Vector3.ZERO
	for child in world.get_children():
		if child is CanvasLayer and child.visible:
			hidden.append(child)
			child.hide()
	for node in world.find_children("*","Label3D",true,false):
		if id in ["C04",RESULT] and node==world.detail.field_score: continue
		if node.visible and not story.letter.is_ancestor_of(node):
			hidden.append(node)
			node.hide()
	# Also hide the life UI, which is a child of the life node.
	if story.g.ui.visible:
		hidden.append(story.g.ui)
		story.g.ui.hide()
	for actor in actors.values()+[ball,world.avatar,story.cup]:
		poses[actor]=[actor.transform,actor.visible]
		actor.hide()
	if id=="C00": world.avatar.rotation.y=world.heading
	if id=="C09":story.g.activity.audio.play(story,0,Songs.Mode.FILM)
	if id=="C10":story.g.activity.audio.play(story,-1,Songs.Mode.FILM)
	return_view=world.camera.global_transform
	camera.current=true
	visible=true
	_sample()

func finish() -> void:
	if scene_id=="": return
	var match_ended:=scene_id in ["C04",RESULT]
	if scene_id in ["C10","C16"]: world.speech.cancel()
	if scene_id=="C16":
		story.finale.pause_title(self,false)
		story.finale.clear()
	if scene_id in ["C09","C10","C16"]:
		story.g.activity.audio.player.stream_paused=false
		story.g.activity.audio.stop()
	scene_id=""
	result_label.hide()
	visible=false
	paused=false
	_hide_tools()
	for actor in poses:
		actor.transform=poses[actor][0]
		actor.visible=poses[actor][1]
		if actor.has_method("animate"):
			actor.body.rotation.x=0
			for arm in actor.arms: arm.rotation.z=0
			actor.animate(0,0)
			actor.stage_pose("")
			if match_ended:actor.sync_kit(story.g)
	poses.clear()
	for node in hidden:
		if is_instance_valid(node): node.show()
	hidden.clear()
	world.camera.current=true
	world.set_physics_process(physics_enabled)
	world.set_process_unhandled_input(input_enabled)
	if is_instance_valid(previous_focus) and previous_focus.is_visible_in_tree(): previous_focus.grab_focus()
	story.g._refresh()
	if match_ended and world.playing: story.g.return_from_match()

func _process(delta: float) -> void:
	if scene_id=="": return
	if not world.playing:
		finish()
		return
	if paused: return
	elapsed+=delta
	if scene_id==RESULT:
		# Like the usual dialogue this stays open until the player confirms.
		# Stop sampling the camera when the handshake has finished.
		if elapsed-delta<3.0:_sample()
		return
	if elapsed>=DURATIONS[scene_id]:
		finish()
		return
	_sample()

func _p(x: float,z: float,y:=0.0) -> Vector3:
	return world._ground_point(x,z,y)

func _beat(start: float, length: float) -> float:
	return smoothstep(start,start+length,elapsed)

func _shot(eye: Vector3,focus: Vector3,fov:=47.0) -> void:
	camera.global_position=eye
	camera.look_at(focus)
	camera.fov=fov

func _pose(id: String,x: float,z: float,look: Vector3,gesture:=0.0,clip:="Idle") -> Node3D:
	var actor=actors[id]
	actor.show()
	actor.position=_p(x,z,.76*actor.scale.y)
	actor.look_at(Vector3(look.x,actor.position.y,look.z))
	actor.animate(0,0)
	actor.body.position.y=.008*sin(elapsed*3.0)
	actor.arms[1].rotation.x=gesture
	actor.stage_pose(clip)
	return actor

func _sample() -> void:
	for actor in actors.values(): actor.hide()
	world.avatar.hide()
	ball.hide()
	_hide_tools()
	title.text=""
	caption.text=""
	actors.adult4.body.rotation.x=0
	for arm in actors.adult4.arms: arm.rotation.z=0
	veil.color=Color(0,0,0,1.0-_beat(0,.45))
	if scene_id==RESULT:
		_result()
		return
	var duration: float=DURATIONS[scene_id]
	match scene_id:
		"C00": _morning()
		"C03": _pitch()
		"C04": _derby()
		"C05": _missing()
		"C06": _found()
		"C08": _rehearsal()
		"C09": _opening_night()
		"C10": _empty_till()
		"C16": story.finale.sample(self)
	if scene_id in ["C04","C05","C06","C08","C09","C10","C16"] and elapsed>=duration-2.0:
		# A flight to the touchline would travel through the cast and show
		# the selected player twice. Change cameras under a short fade.
		var cut:=duration-1.42
		veil.color.a=_beat(duration-2.0,.48)*(1.-_beat(cut,.6))
		if elapsed>=cut:
			for actor in actors.values(): actor.hide()
			if scene_id in ["C06","C16"]:story.cup.hide()
			title.text=""
			world.avatar.show()
			caption.text=""
			camera.global_transform=return_view
			camera.fov=world.camera.fov
	elif elapsed>duration-2.0:
		world.avatar.show()
		var weight:=_beat(duration-2.0,2.0)
		camera.global_transform=camera.global_transform.interpolate_with(return_view,weight)
		camera.fov=lerpf(camera.fov,world.camera.fov,weight)

func _morning() -> void:
	var opening:float=world.detail.corridor.ESTABLISHING_SECONDS["C00"]
	if elapsed<opening:
		camera.global_transform=world.detail.corridor.shot("C00",elapsed/opening)
		camera.fov=57
		if elapsed>.45:
			title.text="N E I G H B O R S"
			caption.text="UNITED BY THE FENCE   /   Der Sommer, der alles verändert"
	elif elapsed<13:
		var t:=_beat(6,7)
		var mower:=_pose("adult2",-45,-12-2*t,_p(-45,-16),0.,"Garden")
		mower.arms[0].rotation.x=1.18
		mower.arms[1].rotation.x=1.18
		for i in 2: mower.legs[i].rotation.x=sin(elapsed*4+PI*i)*.22
		props.show()
		props.position=_p(-45,-12-2*t)
		props.rotation.x=atan2(world._height(-45,-13-2*t)-props.position.y,1.0)
		blower.show()
		blower.position=_p(-46.75,-13.55,.73)
		blower.rotation=Vector3(-.39,-2.1+.36*sin(elapsed*3),0)
		for i in displaced.size():
			var leaf:=displaced[i]
			leaf.show()
			var f:=fmod(elapsed*.65+i*.37,1.0)
			leaf.rotation=Vector3(7*f,i+6*f,4*f)
			leaf.position=_p(-46.1+f*1.6,-13.3-f*(1.2+i*.08),.09+.55*sin(PI*f))
		_pose("adult5",-47,-14,_p(-45,-13),1.1+.1*sin(elapsed*3),"Garden")
		_pose("adult0",-42,-11,_p(-28,-13))
		for i in [1,3]:
			_pose("child"+str(i),-42-i,-8,_p(-43,-9),.7,"Gesture")
		ball.show()
		ball.position=_p(-44+.65*sin(2*elapsed),-8.35,.135)
		ball.rotation.z=-3*sin(2*elapsed)
		_shot(_p(-42-3*t,-17,2.0),_p(-45.7,-13-t,1),50)
		caption.text="I ha nume chli wöue mähe." if elapsed<9.5 else "De muesch aber zersch ds Loub wäg näh!"
	elif elapsed<18:
		var lift:=_beat(14.5,1.6)
		var hand:=_pose("adult4",-23,0,_p(-21,0),1.2*lift,"Idle")
		hand.body.rotation.x=-.58*sin(lift*PI)
		hand.arms[0].rotation.x=hand.arms[1].rotation.x
		hand.arms[0].rotation.z=.24*lift
		hand.arms[1].rotation.z=-.24*lift
		_pose("child0",-21,0,hand.position,.6+.4*sin(elapsed*4),"Talk")
		ball.show()
		ball.position=_p(-22.45,-2.2+2.2*_beat(13,1.7),.135+.815*lift)
		var catch_offset:=Vector3(.38,.22,0) if hand.model else Vector3(.43,.11,0)
		ball.position=ball.position.lerp(hand.position+catch_offset,lift)
		hand.stage_ball(ball.global_position,lift)
		ball.rotation.x=9*_beat(13,1.7)
		_shot(_p(-22,-3.15+.22*lift,1.52+.1*lift),_p(-22,0,.85),45)
		caption.text="Mir spiele über d Syte. I zeige öich d freie Rüüm."
	elif elapsed<21:
		var t:=_beat(18,3)
		_pose("adult1",-26,-9,_p(-25,-10),1.45,"Talk")
		_pose("adult3",-24,-9,_p(-26,-9),1+.45*sin(elapsed*5),"Gesture")
		_shot(_p(-25.2,-5.5-t*.55,1.55),_p(-25,-9.3,1.12),46)
		caption.text="Wenn mir scho mitmache, denn mache mir ou es Fescht!"
	elif elapsed<25:
		_shot(story.letter.position+Vector3(0,0,1.60-.16*_beat(21,4)),story.letter.position,42)
		caption.text="Grümpelturnier z Trubschache   ·   No eini Wuche bis zum Wanderpokal!"
	else:
		var focus: Vector3=world.player.position+Vector3.UP*.8
		# Descend above the playable shoulder view. The former wide angle
		# crossed the tree at the entrance and hid the figure behind leaves.
		var lift:=lerpf(2.15,1.12,_beat(25.,3.))
		_shot(return_view.origin+Vector3.UP*lift,focus,58)
		world.avatar.show()
		caption.text="Gah zum grosse Boum und lies dr Turnierbrief."

func _pitch() -> void:
	var opening:float=world.detail.corridor.ESTABLISHING_SECONDS["C03"]
	if elapsed<opening:
		camera.global_transform=world.detail.corridor.shot("C03",elapsed/opening)
		camera.fov=58
		_pose("adult4",-46,-11,_p(-44,-9),.8,"Talk")
		_pose("child0",-44,-9,_p(-46,-11),.5,"Gesture")
		caption.text="Zäme hei mir das gschafft." if story.state.help else "Vier Bahne. U ke Blättli meh."
	elif elapsed<8:
		_pose("adult4",-49.9,-11,_p(-48,-12),1.15+.45*sin(elapsed*4),"Talk")
		_shot(_p(-47,-12,1.42),_p(-50,-10.75,1),43)
		caption.text="So. Itz chöi mir ändlech tschutte."
	else:
		_shot(return_view.origin+Vector3.UP*1.5,world.player.position+Vector3.UP*.8,60)
		caption.text="Ab is Training   ·   Dr erscht Pass"

func _handshake(t:float,weight:float,reply:bool):
	var helper:String="adult"+str(world.selected)
	var greeting:="Smile" if reply else "Talk"
	# From the touchline the captain's left-hand Talk gesture would
	# cover the two right hands at the moment of contact.
	if scene_id==RESULT and not reply:greeting="Idle"
	var captain:=_pose("captain",-43.4-1.18*t,-10,_p(-46,-10),0.,"Walk" if t<1. else greeting)
	var player:=_pose(helper,-46.6+1.18*t,-10,captain.position,0.,"Walk" if t<1. else ("Talk" if reply else "Smile"))
	captain.staged_partner=player.skeleton
	player.staged_partner=captain.skeleton
	var palm:=_p(-45,-10,1.08)+Vector3.UP*.035*sin(8.*elapsed)
	captain.shake_hand(palm+Vector3.BACK*.018,weight)
	player.shake_hand(palm-Vector3.BACK*.018,weight)

func _result():
	var reach:=_beat(.36,.63)*(1.-_beat(1.66,.65))
	_handshake(1.,reach,elapsed>1.85)
	var centre:=_p(-45,-10,1.08)
	var t:=_beat(.1,2.75)
	_shot(centre+Vector3(2.54-.32*t,.39,1.92-.22*t),centre+Vector3.UP*.23,35.)
	caption.text=result_reply

func _derby():
	var result:String=story.state.choices.get("derby_result","")
	var t:=_beat(.25,2.7)
	# The player faces the camera for "Guet gspielt!". Let the captain
	# answer on the reverse shot, once her free arm has cleared the clasp.
	var player_speaks:=elapsed<5.4 or elapsed>=7.7
	_handshake(t,_beat(2.74,.61)*(1.-_beat(4.85,.56)),player_speaks)
	var centre:=_p(-45,-10,1.08)
	if elapsed<3.:
		_shot(_p(-45,-3-3*t,3.8-t*2.),_p(-45,-10,1.),51)
		caption.text="Quartierderby   ·   "+result+("   ·   +25 QF" if result=="Sieg" else "")
	elif elapsed<5.4:
		# Stay on the near side of the eyeline. The score is readable in
		# the wide shot and clear of both faces here. Do not follow the hands.
		var move:=_beat(3.,2.4)
		_shot(centre+Vector3(2.12-.12*move,.37,1.81-.1*move),centre+Vector3.UP*.24,34.)
		caption.text="Guet gspielt!"
	elif elapsed<7.7:
		var close:=_beat(5.4,2.3)
		_shot(centre+Vector3(-1.41,.5,1.52-.1*close),centre+Vector3(.22,.44,0),33.)
		caption.text="Itz wüsse mir, wo mir dran si."
	else:
		var close:=_beat(7.7,2.3)
		_shot(centre+Vector3(1.6,.5,1.17-.15*close),centre+Vector3(-.22,.44,0),33.)
		caption.text="Am Grümpeli gseh mir üs wieder."

func _missing():
	var p:Vector3=story.stand.position
	var t:=_beat(0.,5.)
	_pose("adult1",-22.8,-11.6,p,.87,"Talk")
	_pose("adult5",-23.3,-9.6,p,.5,"Concern")
	if elapsed<5.:
		_shot(p+Vector3(1.2,.82+t*.31,.57-t*.82),p+Vector3(.22,.72,0),37)
		caption.text="Dr Socku isch läär. Was isch das Blaue?"
	elif elapsed<8.5:
		_shot(_p(-24.4,-10.1,1.5),_p(-22.8,-11.6,1.42),40)
		caption.text="Vorhär isch er no do gsi!"
	else:
		_shot(_p(-24,-11,1.28),_p(-23.3,-9.6,1.5),48)
		caption.text="Das isch sicher nid nume dr Wind."

func _found():
	var p:Vector3=story.destination("tree2")+Vector3.UP*.04
	var lift:=_beat(1.65,2.55)
	story.cup.show()
	story.cup.position=p+Vector3.UP*lift*.83
	var captain:=_pose("captain",p.x,p.z-.41,p,1.1,"Talk" if elapsed<6. else "Smile")
	captain.hold_trophy(story.cup,_beat(.22,1.18),lift)
	var partner:=_pose("adult"+str(world.selected),p.x+.85,p.z+.65,p,.6,"Smile")
	captain.staged_partner=partner.skeleton
	partner.staged_partner=captain.skeleton
	if elapsed<5.:
		_shot(p+Vector3(1.,.86+lift,2.28),story.cup.position+Vector3.UP*.44,40)
		caption.text="Da isch er. Kei Chratzer!"
	else:
		var t:=_beat(5.,8.)
		_shot(p+Vector3(-1.6+t*.9,1.34,2.4),p+Vector3(.42,1.15,0),46)
		caption.text="Es isch doch nume e Schatzsuechi gsi!" if elapsed<8. else story.captain_line("M10")

# Both characters perform at the two actual microphones on the constructed deck.
# Scoring has already been saved. Seeking, skipping and replaying are cosmetic.
func stage_duet(lead:=-1,second:=-2):
	if lead<0:lead=world.selected
	if second==-2:second=(lead+1)%6
	var centre:=_p(-31,1)
	var face:=centre+Vector3(0,0,-6)
	# Stay close enough for the shortest arm throughout the dance sway.
	# Keep the same marks for the rehearsal and all three films.
	var singer:=_pose("adult"+str(lead),-32.04,.85,face,1.,"Talk")
	singer.position.y=centre.y+.63+.76*singer.scale.y
	singer.hold_mic(world.detail.dressing.mic_base(centre,-1)+Vector3.UP*1.22)
	if second>=0:
		var partner:=_pose("adult"+str(second),-30.25,.875,face,.8,"Dance")
		partner.position.y=centre.y+.63+.76*partner.scale.y
		partner.hold_mic(world.detail.dressing.mic_base(centre,1)+Vector3.UP*1.22)

func _rehearsal():
	var centre:=_p(-31,1)
	stage_duet()
	for i in 3:
		_pose("child"+str(i),-32.8+i*1.65,-3.,centre,.8,"Gesture")
	if elapsed<4.8:
		var t:=_beat(.2,4.4)
		_shot(centre+Vector3(1.14-.59*t,2.6,-8.2+t),centre+Vector3(0,1.59,0),48)
		caption.text="Hörsch, wie s ganze Quartier mitmacht?"
	elif elapsed<9.:
		_shot(centre+Vector3(-1.18,2.12,-2.3+.22*_beat(5.,4.)),centre+Vector3(-1.07,1.98,0),39)
		caption.text="Am Fescht ghört d Bühni üs aune."
	else:
		# Stay on the stage side of the trampoline and in front of the crowd.
		# This is a two-shot, between the solo close-up and the return to play.
		var drift:=_beat(9.,3.)
		_shot(centre+Vector3(-1.46+.26*drift,1.94,-3.72-.35*drift),centre+Vector3(0,1.56,0),49)
		caption.text=Songs.program(story)

func stage_guests(guests:int,previous:Variant=null):
	var centre:=_p(-31,1)
	# Use the four walking youngsters and non-performing neighbours. The
	# wheelchair and crawling residents keep their independent terrain routes.
	var marks:=[Vector2(-.51,-2.75),Vector2(.44,-2.45),Vector2(1.38,-2.66),Vector2(2.32,-2.4),
			Vector2(3.29,-3.25),Vector2(-.92,-3.93),Vector2(.17,-3.91),Vector2(1.29,-4.12)]
	for i in guests:
		var id:String=["child1","child3","child4","child5"][i] if i<4 else "adult"+str((world.selected+i-2)%6)
		var actor=actors[id]
		if previous!=null:previous[actor]=[actor.transform,actor.visible]
		_pose(id,-31+marks[i].x,marks[i].y,centre,.8,"Dance" if i%2==0 else "Gesture")

func _opening_night():
	var centre:=_p(-31,1)
	if elapsed<5.:
		var table:=_p(-32,8)
		_shot(table+Vector3(1.08-.45*_beat(.2,4.7),1.52,2.21),table+Vector3(0,.92,0),40)
		caption.text="D Iinahme vom Stand chöme i d Feschtkasse."
		return
	stage_duet()
	var tier:int=Songs.tier(story)
	stage_guests([1,2,5,8][tier])
	if elapsed<11.:
		var t:=_beat(5.,6.)
		_shot(centre+Vector3(1.2-.85*t,3.42,-9.97+.54*t),centre+Vector3(0,.78,0),47)
		caption.text=Songs.program(story)
	else:
		var t:=_beat(11.,5.)
		_shot(centre+Vector3(-1.43+.46*t,2.12,-3.2),centre+Vector3(-.21,1.78,0),44)
		caption.text="Lueg, sogar d Tal-Kicker mache mit!"

func _line(key:String):
	var voice=world.speech
	if elapsed >= DURATIONS.C10-1.42:
		voice.cancel()
		return
	if voice.cue == key:
		caption.text = voice.subtitle
		return
	if not voice.lines.has(key) or not actors.has(voice.lines[key].role):
		caption.text="Die Festkasse fehlt. Beim Baum steigt Rauch auf."
		return
	var row:Dictionary=voice.lines[key]
	voice.show_line(key,actors[row.role],caption,row.gsw)

func _empty_till():
	var desk:=_p(-32,8)
	var witness:=_pose("adult1",-32.98,7.26,desk,.8,"Talk" if elapsed<9. else "Idle")
	var host:=_pose("adult4",-31.12,7.19,witness.position,.6,"Gesture" if elapsed>8. else "Idle")
	witness.staged_partner=host.skeleton
	host.staged_partner=witness.skeleton
	if elapsed<4.6:
		var t:=_beat(.2,4.5)
		_shot(desk+Vector3(.88-.72*t,1.77-.12*t,3.28-.28*t),desk+Vector3(0,1.2,0),39)
		_line("C10.till")
	elif elapsed<9.:
		_shot(desk+Vector3(.07,1.61,1.23),witness.position+Vector3.UP*.68,37)
		_line("C10.witness")
	elif elapsed<14.:
		_shot(desk+Vector3(-.51,1.62,1.24),host.position+Vector3.UP*.71,37)
		_line("C10.caution")
	else:
		if elapsed<15.75:
			_shot(desk+Vector3(.14,1.69,3.18),desk+Vector3.UP*1.21,45)
		else:
			# Look past the grill to the tree and the speakers by the till.
			var t:=_beat(15.75,2.36)
			_shot(_p(-25.89-.39*t,-17.55+.23*t,1.79),_p(-27.31,-12.45,1.61+.22*t),42)
		_line("C10.smoke")
