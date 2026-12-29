extends Node
# Local-only game state; original fictional story.
const Avatar = preload("res://scripts/neighbor_avatar.gd")
const Football = preload("res://scripts/football.gd")
const Activities = preload("res://scripts/activities.gd")
const LocalMap = preload("res://scripts/local_map.gd")
const Saves=preload("res://scripts/save_service.gd")
var course:=preload("res://scripts/garage_cup.gd").new()
var summer=preload("res://scripts/summer.gd").new()
var world: Node3D
var ui: CanvasLayer
var objective: Label
var hint: Label
var score_label: Label
var manual:Button
var hud:=preload("res://scripts/play_hud.gd").new()
var dialog: PanelContainer
var dialog_box: VBoxContainer
var dialog_open := false
var tips:=preload("res://scripts/neighbor_tips.gd").new()
var greetings:=preload("res://scripts/greetings.gd").new()
var conversation := preload("res://scripts/conversation.gd").new()
var mission := 0
var reputation := 0
var trophies := 0
var matches := 0
var items: Array[Dictionary] = []
var doors: Array[Dictionary] = []
var destinations: Array[Dictionary] = []
var care
var leaves
var ice
var wash
var linen
var cellar:=false
var orchard
var held := -1
var crate_approach:=preload("res://scripts/crate_approach.gd").new()
var zone := "outside"
var return_point := Vector3.ZERO
var room_root: Node3D
var football: Node
var activity: Node
var skills: Dictionary = {}
var marker: Label3D
var world_labels:Array[Label3D]=[]
var notice := ""
var map_view:Control
var notice_time := 0.0
var tournament_round := 0
var side_done: Array[String] = []
var sprint := false
var sprint_button:Button
var meter:=preload("res://scripts/frame_sample.gd").new()
var journal_button:Button
var drop_button:Button
var pass_button:Button
var swap_button:Button
var room_index := -1

func setup(w: Node3D) -> void:
	world=w
	add_child(meter)
	meter.life=self
	_build_doors()
	_build_items()
	_build_destinations()
	_make_ui()
	hud.setup(self)
	football=Football.new()
	add_child(football)
	football.setup(self,world)
	activity=Activities.new()
	add_child(activity)
	activity.setup(self,world)
	conversation.speech = world.speech
	add_child(summer)
	course.setup(self)
	summer.setup(self)
	var contact=preload("res://scripts/walk_shade.gd").new()
	world.add_child(contact)
	contact.setup(self)
	if not Saves.benchmark:
		linen=preload("res://scripts/linen_service.gd").new()
		linen.setup(self)
	_load_progress()
	if linen:linen.draw()
	if not Saves.benchmark:
		orchard=preload("res://scripts/orchard.gd").new()
		world.add_child(orchard)
		orchard.begin(world,false)
		care=preload("res://scripts/push_mower.gd").new()
		world.add_child(care)
		care.setup(self)
		leaves=preload("res://scripts/leaf_help.gd").new()
		world.add_child(leaves)
		leaves.setup(self)
		ice=preload("res://scripts/ice_cart.gd").new()
		world.add_child(ice)
		ice.setup(self)
		wash=preload("res://scripts/car_wash.gd").new()
		world.add_child(wash)
		wash.setup(self)
	_apply_progress()
	summer.refresh()
	_refresh()

func _label3(text_value:String,p:Vector3) -> Label3D:
	var l:=Label3D.new()
	# Godot's built-in Open Sans lacks both map symbols on systems without fallback fonts.
	if "⌂" in text_value or "◆" in text_value:l.font=preload("res://fonts/DejaVuSans.ttf")
	l.text=text_value
	l.position=p
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	world_labels.append(l)
	l.font_size=40
	l.outline_size=10
	l.modulate=Color("#fff4cf")
	l.no_depth_test=false
	world.add_child(l)
	return l

func _build_doors() -> void:
	for i in range(4):
		var coords := [Vector2(-5,-54),Vector2(-6,-32),Vector2(-8,-10),Vector2(-8,12)]
		var p:Vector3=world._ground_point(coords[i].x,coords[i].y)
		var name_value:String=["Haus 1 · Küche","Haus 2 · Wohnzimmer","Haus 3 · Werkstatt","Haus 4 · Familienzimmer"][i]
		var l:=_label3("⌂  "+name_value,p+Vector3.UP*2.3)
		doors.append({"name":name_value,"pos":p,"label":l})
	for i in range(world.npcs.size()):
		world.npcs[i]["name"]=str(world.profiles[i].name) if i<world.profiles.size() else ["Teenager","Kind 1","Kleinkind","Kind 2","Kind 3","Kind 4"][i-6]
		var l:=Label3D.new()
		l.position=Vector3.UP*1.25
		l.set_meta("resident",true)
		l.text=world.npcs[i].name
		l.font_size=32
		l.outline_size=8
		l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
		world_labels.append(l)
		world.npcs[i].node.add_child(l)
		world.npcs[i].label=l

func _build_items() -> void:
	_make_item("crate","Getränkekiste",world._ground_point(-8,-66,.28),Vector3(.62,.47,.43),Color("#bc8a42"),"outside")
	_make_item("basket","Wäschekorb",Vector3(-90,180.35,-3),Vector3(.55,.45,.45),Color("#d9dfce"),"room0")
	_make_item("decor","Festdekoration",world._ground_point(-9,-25,.24),Vector3(.54,.4,.54),Color("#9f72b0"),"outside")
	_make_item("tool","Werkzeugkiste",Vector3(-90,180.35,-3),Vector3(.52,.43,.32),Color("#506d8d"),"room2")
	_make_item("snack","Picknickkorb",world._ground_point(-24,-6,.26),Vector3(.48,.4,.38),Color("#cfa067"),"outside")

func _make_item(id:String,n:String,p:Vector3,size:Vector3,c:Color,z:String) -> void:
	var root:=Node3D.new()
	root.position=p
	world.add_child(root)
	var m:=MeshInstance3D.new()
	if id=="ball":
		m.mesh=preload("res://world/summer/football.tres")
		# The match camera uses an enlarged ball for visibility on a phone.
		m.scale=Vector3.ONE*(size.y/m.mesh.height)
	elif id in ["crate","snack"]:
		# Keep the mesh at child 0 for both grip rigs and child 1 for the label.
		# The four rails match the palm targets after a quarter turn.
		var scene:=preload("res://world/summer/orchard.glb") if id=="crate" else preload("res://world/summer/Hamper.glb")
		var source:=scene.instantiate()
		m.mesh=source.find_child("Orchard" if id=="crate" else "Hamper",true,false).mesh
		source.free()
		var paint:=StandardMaterial3D.new()
		paint.vertex_color_use_as_albedo=true
		paint.roughness=.52
		m.material_override=paint
		m.visibility_range_end=37.
	else:
		var b:=BoxMesh.new()
		b.size=size
		m.mesh=b
		m.material_override=world._material(c)
	root.add_child(m)
	if id=="kit": _dress_kit(m)
	var l:=Label3D.new()
	l.text=n
	l.position=Vector3.UP*.85
	l.font_size=30
	l.outline_size=7
	l.billboard=BaseMaterial3D.BILLBOARD_ENABLED
	world_labels.append(l)
	root.add_child(l)
	items.append({"id":id,"label":l,"name":n,"node":root,"home":p,"zone":z,"initial_zone":z,"size":size,"done":false})

func _kit_detail(parent:Node3D,at:Vector3,extent:Vector3,tint:Color) -> void:
	var part:=MeshInstance3D.new()
	var box:=BoxMesh.new()
	box.size=extent
	part.mesh=box
	part.material_override=world._material(tint)
	part.position=at
	parent.add_child(part)

func _dress_kit(mesh:MeshInstance3D) -> void:
	# Parent detail under the existing mesh so rig grip offsets move every part.
	var trim:=Color("#153c40")
	var tape:=Color("#efb24d")
	mesh.material_override=world._material(Color("#286567"))
	_kit_detail(mesh,Vector3(0,.25,0),Vector3(.724,.06,.504),trim)
	_kit_detail(mesh,Vector3(0,-.252,0),Vector3(.71,.05,.49),trim)
	for side in [-1.,1.]:
		_kit_detail(mesh,Vector3(.239*side,0,0),Vector3(.042,.57,.51),tape)
		_kit_detail(mesh,Vector3(.36*side,.04,0),Vector3(.03,.09,.2),trim)
		_kit_detail(mesh,Vector3(0,.02,.243*side),Vector3(.265,.123,.009),Color("#f4e8c7"))
		var label:=Label3D.new()
		label.text="FC  •  01"
		label.font_size=40
		label.pixel_size=.0012
		label.modulate=trim
		label.outline_size=0
		label.position=Vector3(0,.02,.25*side)
		label.rotation.y=PI if side<0 else 0.
		mesh.add_child(label)

func _build_destinations() -> void:
	for data in [
		["fest","Grosser Baum · Festplatz",Vector2(-24,-10)],
		["laundry","Wäscheplatz",Vector2(-4,-12)],
		["stage","Bühne · Dekoration abstellen",Vector2(-30,-2)],
		["pitch","Fussballplatz · Spielen",Vector2(-37,-10)],
		["bus","Treffpunkt · Trubschachen",Vector2(-10,-62)],
		["work","Werkbank · Werkzeug",Vector2(-7,12)],
		["picnic","Picknick · Korb abstellen",Vector2(-22,-3)],
		["grill","Grill · Flügeli",Vector2(-28,-13)],
		["wash","Wäsche sortieren",Vector2(-4,-15)],
		["garden","Garten · Rasenmähen",Vector2(-39,-7)],
		["gelato","Glacestand",Vector2(-1,10)],
		# The cake is served from the aisle in front of the solid bench.
		["cake","Tortenstation",Vector2(-26,-6.42)],
		# The large stage occupies the old meeting point inside its right wing.
		["party","Festdekoration",Vector2(-28,-1.85)]
	]:
		var p:Vector3=world._ground_point(data[2].x,data[2].y)
		# Keep the fest interaction and map anchor fixed. Set the sign clear
		# of the oak trunk on the return view from the pedestal.
		var sign:=p+Vector3.UP*2
		if data[0]=="fest":sign.x+=1.05
		destinations.append({"id":data[0],"name":data[1],"pos":p,"label":_label3(data[1],sign)})

func _make_ui() -> void:
	ui=CanvasLayer.new()
	ui.layer=4
	add_child(ui)
	objective=Label.new()
	objective.position=Vector2(24,88)
	objective.add_theme_stylebox_override("normal",world.hud_panel(Color("#102a2dea"),true))
	objective.size=Vector2(770,48)
	objective.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	objective.add_theme_font_size_override("font_size",22)
	objective.add_theme_color_override("font_color",Color("#fff1b4"))
	objective.add_theme_constant_override("outline_size",0)
	ui.add_child(objective)
	hint=Label.new()
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	hint.offset_top=-135
	hint.offset_bottom=-98
	hint.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	hint.add_theme_font_size_override("font_size",22)
	hint.add_theme_constant_override("outline_size",8)
	ui.add_child(hint)
	score_label=Label.new()
	score_label.position=Vector2(24,142)
	score_label.add_theme_stylebox_override("normal",world.hud_panel(Color("#102a2ddc")))
	score_label.add_theme_font_size_override("font_size",18)
	score_label.add_theme_constant_override("outline_size",0)
	ui.add_child(score_label)
	map_view=LocalMap.new()
	map_view.setup(world,self)
	map_view.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	map_view.offset_left=-190
	map_view.offset_right=-20
	map_view.offset_top=86
	map_view.offset_bottom=256
	ui.add_child(map_view)
	var actions:=VBoxContainer.new()
	actions.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	actions.offset_left=-180
	actions.offset_right=-15
	actions.offset_top=-294
	actions.offset_bottom=-95
	actions.grow_vertical=Control.GROW_DIRECTION_BEGIN
	ui.add_child(actions)
	drop_button=_button(actions,"Ablegen",drop_or_shoot)
	sprint_button=_button(actions,"Sprint",func(): sprint=not sprint)
	journal_button=_button(actions,"Aufträge",journal)
	if Saves.tour=="":
		manual=_button(actions,"Speichern",_manual_save)
	else:
		_button(actions,"Probe beenden",world._open_menu)
	greetings.setup(self,actions)
	pass_button=_button(actions,"Pass · Q",pass_ball)
	swap_button=_button(actions,"Wechsel · Tab",swap_control)
	pass_button.hide()
	swap_button.hide()
	dialog=PanelContainer.new()
	var panel_style:=StyleBoxFlat.new()
	panel_style.bg_color=Color("#162824")
	panel_style.corner_radius_top_left=14
	panel_style.corner_radius_top_right=14
	panel_style.corner_radius_bottom_left=14
	panel_style.corner_radius_bottom_right=14
	panel_style.content_margin_left=24
	panel_style.content_margin_right=24
	panel_style.content_margin_top=18
	panel_style.content_margin_bottom=18
	dialog.add_theme_stylebox_override("panel",panel_style)
	ui.add_child(dialog)
	dialog_box=VBoxContainer.new()
	dialog_box.add_theme_constant_override("separation",8)
	dialog.add_child(dialog_box)
	dialog.hide()

func _button(parent:Control,text_value:String,fn:Callable) -> Button:
	var b:=Button.new()
	if "★" in text_value or "◆" in text_value or "→" in text_value:
		b.add_theme_font_override("font",preload("res://fonts/DejaVuSans.ttf"))
	b.text=text_value
	world.style_action(b)
	b.add_theme_font_size_override("font_size",19)
	b.custom_minimum_size=Vector2(0,44)
	b.pressed.connect(fn)
	parent.add_child(b)
	return b

func watering() -> bool:
	return world.detail.gardens.pouring>0.

func can_move() -> bool:
	return not watering() and not course.riding and (not linen or linen.moving<0) and not crate_approach.busy() and not dialog_open and (not activity or not activity.active)

func _speak(i:int,body:String,choices:Array) -> void:
	_open_dialog(world.npcs[i].name,body,choices,world.npcs[i].node)

func _open_dialog(title:String,body:String,choices:Array,actor:Node3D=null,subject:Node3D=null) -> void:
	var side_panel:=actor!=null or subject!=null
	world.speech.cancel()
	greetings.clear(self)
	conversation.begin(self,actor,body,subject)
	if watering():world.detail.gardens.pour.stop(world.detail.gardens)
	crate_approach.cancel()
	for c in dialog_box.get_children():
		dialog_box.remove_child(c)
		c.queue_free()
	if side_panel:
		dialog.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
		dialog.grow_vertical=Control.GROW_DIRECTION_BOTH
		dialog.offset_left=-470-hud.inset.z
		dialog.offset_right=-30-hud.inset.z
		dialog.offset_top=0
		dialog.offset_bottom=0
	else:
		dialog.grow_vertical=Control.GROW_DIRECTION_END
		dialog.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		dialog.offset_left=-350
		dialog.offset_right=350
		dialog.offset_top=-480
		dialog.offset_bottom=-25
	var head:=Label.new()
	if side_panel: head.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	head.text=title
	head.add_theme_font_size_override("font_size",27)
	head.add_theme_color_override("font_color",Color("#edc579"))
	dialog_box.add_child(head)
	var msg:=Label.new()
	msg.text=body
	msg.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	msg.custom_minimum_size=Vector2(0 if side_panel else 600,64 if side_panel else 48)
	msg.add_theme_font_size_override("font_size",20)
	dialog_box.add_child(msg)
	for i in choices.size():
		var c=choices[i]
		var button:=_button(dialog_box,c[0],c[1])
		if side_panel:
			button.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
			button.custom_minimum_size.y=54
			button.text="%d   %s"%[i+1,c[0]]
			button.alignment=HORIZONTAL_ALIGNMENT_LEFT
			button.add_theme_stylebox_override("normal",world.hud_panel(Color("#25504e")))
	_button(dialog_box,"Schliessen",close_dialog)
	dialog.show()
	dialog_open=true
	hint.hide()
	world.move_touch=Vector2.ZERO
	world.move_id=-1
	world.look_id=-1

func close_dialog() -> void:
	world.speech.cancel()
	conversation.end(self)
	dialog.hide()
	dialog_open=false
	hint.show()

func talk(i:int,extra:=false) -> void:
	if i==summer.patrol.volunteer:
		if held>=0:notify("Lege zuerst den Gegenstand ab.")
		else:summer.patrol.interact()
		return
	if not extra and summer.talk(i): return
	if i>=6:
		_speak(i,["Ich zeichne unsere Laufwege auf.","Ich male Wimpel!","Das Baby winkt.","Ich helfe beim Schmücken.","Ich bin schneller mit dem Trotti!","Tock, tock!"][i-6],[])
		return
	var small_talk:=["Hesch scho Gluscht uf Pouletflügeli?","Heute gibt es noch viel zu erledigen.","Wir bringen das Quartier zusammen.","Wir planen ein Fest mit Musik und Glace.","Komm, wir spielen eine Runde Fussball.","Ich habe Ideen für die Dekoration."]
	var response:String=small_talk[i%6] if i<6 else "Hoi! Heute spielen wir draussen."
	if tips.bond(self,i).get("hurt",false):
		response="I bruuche no chli Zyt." if tips.bond(self,i).get("apology",false) else "Vorhär bisch du ganz schön grob gsi."
	elif greetings.score(summer,world.selected,i)>0:
		response="Schön, gsehni di wieder! Wöue mer zäme öppis aapacke?"
	_speak(i,response,[
		["Was läuft heute im Quartier?",func(): _answer(_mission_text(),i)],
		["Kann ich dir helfen?",func():
			if care:care.discuss(i)
			else:_offer_help(i)],
		["Wie geht es dir?",tips.open.bind(self,i)],
		["Spielen wir Fussball?",func(): _answer("Komm zum Fussballplatz. Dort kannst du ein Trainingsspiel gegen einen Nachbarn starten.",i)]
	])

func _answer(answer:String,i:int) -> void:
	_speak(i,answer,[["Weitere Fragen",func(): talk(i)]])

func _offer_help(i:int) -> void:
	if mission==0:
		advance("Das Quartierfest ist geplant! Hol die Getränkekiste.")
		_answer("Unser Sommerfest steht bevor. Hol die Getränkekiste bei den Garagen und stell sie beim Baum ab.",i)
	else:
		var extra:String=["Hilf am Grill, bring die Werkzeugkiste oder nimm den Picknickkorb mit.","Wäsche sortieren und an den Feststationen helfen.","Spiele eine Runde Fussball oder hilf am Glacestand."][i%3]
		_answer(_mission_text()+"\nNebenauftrag: "+extra,i)

func _legacy_text() -> String:
	return [
		"01 · Das Sommerfest: Sprich einen Nachbarn an und frage, ob du helfen kannst.",
		"02 · Getränke holen: Kiste bei den Garagen nehmen und am Festplatz abstellen.",
		"03 · Wäschekorb: Betritt Haus 1 und bring den Korb zum Wäscheplatz.",
		"04 · Bühne vorbereiten: Dekoration beim zweiten Haus holen und zur Bühne bringen.",
		"05 · Training: Spiele ein Fussballmatch gegen einen Nachbarn. Gewinne, um weiterzukommen.",
		"06 · Grümpelturnier: Geh zum Treffpunkt und gewinne in Trubschachen drei Runden.",
		"07 · Sommerfest: Kehre zurück zum Festplatz und feiere den Pokal.",
		"Freies Spiel · Weitere Gespräche, Nebenaufträge und Fussballmatches."
	][clampi(mission,0,7)]

func _mission_text() -> String:
	return summer.prompt()

func ledger() -> void:
	var buttons:=[["Zurück",journal]]
	if manual:buttons.append(["Jetzt speichern",func(): close_dialog();_manual_save()])
	buttons.append(["Sympathie und Kontakte",tips.journal.bind(self)])
	_open_dialog("Buchungen", "\n".join(summer.state.ledger.slice(-7)) if summer.state.ledger else "Noch keine Buchungen.",buttons)

func journal() -> void:
	if course.riding:return
	if not world.playing or football.active or activity.active:
		return
	var choices:Array=[["Kasse und Buchungen",ledger],["Nebenaufträge",func(): _open_dialog("Sommerfest",_legacy_text()+"\nLaden bei der zweiten Querstrasse · Grill, Wäsche und Picknick",[])]]
	if summer.handover_pending:
		choices.append(["Übergabe erneut speichern",summer.handover])
	elif summer.state.night!="called" and summer.state.step>=14 and zone=="outside" and summer.current()[0]!="M19":
		choices.append(["Bis morgen schlafen" if summer.dark() else "Nachtwache starten",summer.time_jump])
	if held>=0 and items[held].id!="linen": choices.append(["Gegenstand drehen",func(): items[held].angle=float(items[held].get("angle",0))+PI/2; close_dialog()])
	choices.append(["Inventar und Ausrüstung",summer.inventory])
	if summer.state.step>=18:choices.append(["Verein und Spuren",club_log])
	choices.append(["Bildrate im Spiel",meter.display])
	var stats:="Ruf %d    ·    Pokale %d    ·    Spiele %d"%[reputation,trophies,matches]
	_open_dialog("Tag %d · "%summer.state.day+summer.clock_text(),stats+"\n"+_mission_text(),choices)

func club_log():
	var details:="Quartier-FC · "+str(summer.state.club)+" QF"
	if summer.state.step>=31:details+="\n"+activity.Setlist.program(summer)
	if summer.state.has("best"): details+="\nGarage-Cup · %.1f s" % summer.state.best
	if summer.state.choices.get("M05-times") is String:
		details+="\nTore 1–4 · "+summer.state.choices["M05-times"]
	if summer.state.choices.has("derby_result"): details+="\nDerby · "+str(summer.state.choices.derby_result)
	var report:String=summer.Cup.summary(summer)
	if not report.is_empty():details+="\n"+report
	var income=summer.state.choices.get("M11-net")
	if income is float or income is int:
		details+="\nGrillabend · beide Teams eingeladen · +%s QF"%str(int(income))
		if summer.state.choices.get("M11-quiz",false):details+=" · Rätsel gelöst"
	if summer.state.step>=37:details+="\n"+summer.Case.summary(summer)
	elif summer.state.step>=22: details+="\nSpur · Blauer Stoffpfeil"
	if summer.state.step>=24 and summer.state.step<37: details+=" · Festwimpel"
	if summer.state.step>=25 and summer.state.step<37: details+=" · Schuppen"
	_open_dialog("Verein und Spuren",details,[["Zurück",journal]])

func advance(message:String) -> void:
	mission=mini(mission+1,7)
	reputation+=10
	save_progress()
	notify(message)
	_refresh()

func notify(s:String) -> void:
	notice=s
	notice_time=4.5

func _distance(p:Vector3) -> float:
	return world.player.global_position.distance_to(p)

func nearest() -> Dictionary:
	if summer.patrol.guard:
		var watch:Dictionary=summer.patrol.action()
		if not watch.is_empty():return watch
	if linen and not football.active:
		var special:Dictionary=linen.action()
		if not special.is_empty():return special
	var list:Array[Dictionary]=[]
	if zone=="outside":
		for i in range(world.npcs.size()):
			var n:Dictionary=world.npcs[i]
			if n.node.visible:
				list.append({"kind":"npc","index":i,"pos":n.node.global_position,"name":"Mit "+str(n.name)+" reden"})
		for i in range(doors.size()):
			var access:Vector3=doors[i].pos
			if i==2:
				# The original approach and the new physical door open the same workshop.
				var threshold:Vector3=world.detail.workshop_threshold
				if threshold.is_finite() and _distance(threshold)<_distance(access):
					access=threshold
			list.append({"kind":"door","index":i,"pos":access,"name":doors[i].name+" betreten"})
		for i in range(destinations.size()):
			if not course.active_marker(destinations[i].id): continue
			list.append({"kind":"destination","index":i,"pos":destinations[i].pos,"name":destinations[i].name})
	else:
		list.append({"kind":"exit","index":0,"pos":Vector3(-90,180.7,4.5),"name":"Zurück in die Wohnung" if cellar else "Haus verlassen"})
	for i in range(items.size()):
		var it:Dictionary=items[i]
		if not cellar and it.id!="linen" and it.zone==zone and not it.done and i!=held:
			list.append({"kind":"item","index":i,"pos":it.node.global_position,"name":it.name+" nehmen"})
	var best:Dictionary={}
	var distance:=3.2
	for c in list:
		var d:=_distance(c.pos)
		# The speaker and the clue should agree even near another resident.
		if c.kind=="npc" and held<0 and d<1.75 and world.npcs[c.index].id==summer.objective_id():
			return c
		# An adult walking past the decoration must remain the interaction target
		# while the player reaches for the conversation button.
		if c.kind=="npc" and d<1.8 and held<0 and summer.objective_id()=="adult":
			if c.pos.is_equal_approx(summer.target()):return c
			# A second conversation should win a near tie with a pickup.
			d-=.25
		if (c.kind=="door" and summer.current()[2]=="kit" and c.index==4 or c.kind=="destination" and destinations[c.index].id==summer.objective_id()) and d<1.65 and held<0: return c
		if d<distance:
			distance=d
			best=c
	if zone=="outside" and held<0 and distance>1.65 and not football.active and not activity.active:
		var garden:Dictionary=world.detail.gardens.nearby(world.player.position)
		if not garden.is_empty():return garden
	return best

func pass_ball():
	if football.squad:
		football.drive.cancel()
		football.squad.pass_ball()

func swap_control():
	if football.squad: football.squad.control(football.squad.nearest())

func blowing()->bool:
	return leaves!=null and leaves.held!=""

func tending()->bool:
	return mowing() or blowing()

func mowing()->bool:
	return care!=null and care.pushing

func basket_busy()->bool:
	return orchard!=null and orchard.busy()

func vending()->bool:
	return ice!=null and ice.busy()

func washing()->bool:
	return wash!=null and wash.holding

func interact() -> void:
	if watering():
		if world.detail.gardens.pour.approach>0.:world.detail.gardens.pour.stop(world.detail.gardens)
		return
	if course.riding:
		course.leave()
		return
	if blowing():
		leaves.power()
		return
	if linen and linen.moving>=0:return
	if washing():
		wash.release()
		return
	if vending():
		ice.pause()
		return
	if mowing():
		care.release()
		return
	if basket_busy():
		notify("H · Korb zuerst am Stand oder am eigenen Baum abstellen.")
		return
	if crate_approach.index>=0:
		crate_approach.cancel()
		notify("Aufheben abgebrochen.")
		return
	if dialog_open or not world.playing:
		return
	if football.active:
		football.kick()
		return
	if activity.active:
		activity.action()
		return
	var c:=nearest()
	if c.is_empty():
		notify("Gehe näher zu einer Person, einem Haus oder Gegenstand.")
		return
	match c.kind:
		"watch":summer.patrol.interact()
		"garden":world.detail.gardens.act(c.index)
		"linen":linen.act(c.index)
		"npc": talk(c.index)
		"door":
			if c.index==5 and summer.current()[1]=="knock":
				_open_dialog("Am Schuppen","«Ja, ihr dürft nachschauen!»",[["Anklopfen und eintreten",func(): close_dialog(); summer.event("knock"); enter_room(5)]])
			else: enter_room(c.index)
		"exit": leave_room()
		"item":
			if c.index==summer.grill_index:
				if summer.current()[0]=="M11":
					_open_dialog("Grillschale","Die Teams treffen sich am grossen Grill unter dem Festbaum.",[["Mitnehmen",func(): close_dialog(); pick(c.index)]])
					return
				_open_dialog("Grillschale","Bereit zum Grillieren.",[["Grillieren",func(): close_dialog(); activity.start("grill")],["Mitnehmen",func(): close_dialog(); pick(c.index)]])
			elif held<0 and items[c.index].id=="crate":
				crate_approach.start(c.index)
			else: pick(c.index)
		"destination": destination(c.index)

func pick(i:int) -> void:
	if held!=-1:
		notify("Du trägst bereits etwas. Lege es zuerst ab.")
		return
	if items[i].id in ["kit","ball","pot"] and not (summer.current()[2]==items[i].id or (summer.current()[1]=="bring" and summer.STEPS[int(summer.state.step)-1][2]==items[i].id)):
		notify("Das brauchen wir später.")
		return
	if items[i].id=="pot" and summer.current()[1]=="pot":
		summer.event("pot")
		_open_dialog("Falsche Spur","Nur ein Blumentopf! Der Pfeil am Boden zeigt zum Baum hinter der Bühne.",[])
		return
	held=i
	summer.event("pick",items[i].id)
	items[i].node.get_child(1).hide()
	notify(str(items[i].name)+" aufgenommen.")

# The forecourt sits above the terrain collider. The hands follow the item
# to rest, so its base must meet the same visible asphalt as the shoes.
func _on_apron(p:Vector3,item:Dictionary)->Vector3:
	var surface:float=world.detail.arrival.surface_y(p)
	p.y=maxf(p.y,surface+item.size.y*.5)
	return p

func drop_or_shoot() -> void:
	if course.riding:return
	if dialog_open or not world.playing:
		return
	if football.active:
		football.kick()
		return
	if activity.active:
		activity.action()
		return
	if linen and held==linen.Order.SLOT:
		var where:Dictionary=linen.action()
		if where.get("index",0) in [-3,-2]:linen.act(where.index)
		else:notify(linen.inventory())
		return
	if held<0:
		notify("Du trägst keinen Gegenstand.")
		return
	var it:Dictionary=items[held]
	var p:Vector3=world.player.global_position+Vector3(0,0,-1).rotated(Vector3.UP,world.avatar.rotation.y)
	p.y=world._height(p.x,p.z)+float(it.size.y)/2+.04 if zone=="outside" else 180.0+float(it.size.y)/2+.04
	if zone!="outside":
		p.x=clampf(p.x,-94, -86)
		p.z=clampf(p.z,-4.6,4.6)
	else:p=_on_apron(p,it)
	it.node.position=p
	it.zone=zone
	it.node.get_child(1).show()
	var id:String=it.id
	held=-1
	notify(str(it.name)+" abgestellt.")
	if zone=="outside":
		var required:Dictionary={"crate":"fest","basket":"laundry","decor":"stage","tool":"work","snack":"picnic"}
		for d in destinations:
			if d.id==required.get(id,"") and p.distance_to(d.pos)<4.0:
				if (id=="crate" and mission==1) or (id=="basket" and mission==2) or (id=="decor" and mission==3):
					it.done=true
					it.node.get_child(1).hide()
					advance("Auftrag erledigt! Weiter zum nächsten.")
				elif id in ["tool","snack"] and not id in side_done:
					side_done.append(id)
					it.done=true
					reputation+=5
					save_progress()
					notify("Nebenauftrag erfüllt! +5 Ruf")
				break

		if id in ["ball","kit"] and p.distance_to(destinations[0].pos)<4:
			summer.event("bring",id)
	save_progress()

func destination(i:int) -> void:
	var id:String=destinations[i].id
	if summer.interact(id): return
	if id in football.INSTRUCTIONS:
		if held!=-1:
			notify("Lege zuerst deinen Gegenstand ab.")
			return
		_open_dialog(activity.names[id],football.INSTRUCTIONS[id],[["Training starten",func(): close_dialog(); football.start(false,0,id)]])
		return
	if id in activity.names:
		if held>=0:
			notify("Lege zuerst deinen Gegenstand ab.")
			return
		if id=="grill":
			if summer.current()[0]=="M11":activity.grill.invite()
			else:_open_dialog(activity.names[id],activity.instructions[id],[["Aufgabe beginnen",activity.practice_at_kettle]])
			return
		if id in ["band","dance","party"]:
			activity.program_dialog(id)
			return
		_open_dialog(str(activity.names[id]),str(activity.instructions[id]),[["Aufgabe beginnen",func(): close_dialog(); activity.start(id)]])
		return
	match id:
		"pitch":
			if held!=-1: notify("Lege zuerst den Gegenstand ab."); return
			_open_dialog("Quartier-Fussball","Im 3 gegen 3 Schuss oder E halten und loslassen. Q passt, Tab wechselt die Figur. Wer zuerst drei Tore erzielt, gewinnt.",[["1 gegen 1",func(): close_dialog(); football.start(false,0)],["3 gegen 3",func(): close_dialog(); football.start(false,0,"",true)]])
		"bus":
			if held!=-1: notify("Lege zuerst den Gegenstand ab."); return
			if mission<5 and summer.current()[1]!="free":
				notify("Trainiere zuerst auf dem Quartier-Fussballplatz.")
				return
			_open_dialog("Grümpelturnier Trubschachen","Drei Runden gegen fiktive Quartierteams. Du reist direkt zum Turnierplatz.",[["Zum Turnier",func(): close_dialog(); tournament_round=0; football.start(true,0)]])
		"fest":
			if mission==6:
				advance("Sommerfest gewonnen! Der Pokal gehört dem Quartier.")
				_open_dialog("Ein Abend am grossen Baum","Alle Nachbarn kommen zusammen. Getränke, Grill und der Turnierpokal stehen bereit. Du kannst jetzt frei weiterspielen.",[])
			elif held>=0: drop_or_shoot()
			else: notify("Hier treffen sich alle zum Fest.")
		_:
			if held>=0: drop_or_shoot()
			else: notify(str(destinations[i].name))

func _room_box(pos:Vector3,size:Vector3,color:Color,solid:=false) -> void:
	# Make room objects parented under one root, including physics.
	var m:=MeshInstance3D.new()
	var b:=BoxMesh.new()
	b.size=size
	m.mesh=b
	m.material_override=world._material(color)
	m.position=pos
	room_root.add_child(m)
	if solid:
		var body:=StaticBody3D.new()
		body.position=pos
		var c:=CollisionShape3D.new()
		var sh:=BoxShape3D.new()
		sh.size=size
		c.shape=sh
		body.add_child(c)
		room_root.add_child(body)

func enter_room(i:int,lower:=false) -> void:
	cellar=lower
	return_point=world.player.position
	room_index=i
	zone="room"+str(i)
	room_root=Node3D.new()
	world.add_child(room_root)
	var p:=Vector3(-90,180,0)
	_room_box(p+Vector3(0,-.15,0),Vector3(10,.3,11),Color("#ab9276"),true)
	_room_box(p+Vector3(-5,1.3,0),Vector3(.2,2.6,11),Color("#e3d8c6"),true)
	_room_box(p+Vector3(5,1.3,0),Vector3(.2,2.6,11),Color("#e3d8c6"),true)
	_room_box(p+Vector3(0,1.3,-5.5),Vector3(10,2.6,.2),Color("#e3d8c6"),true)
	_room_box(p+Vector3(0,1.3,5.5),Vector3(10,2.6,.2),Color("#e3d8c6"),true)
	_room_box(p+Vector3(0,1.0,5.35),Vector3(1.5,2,.15),Color("#6c5441"))
	if not cellar:_furnish(i,p)
	if linen:linen.room(i,p)
	var l:=OmniLight3D.new()
	l.position=p+Vector3(0,2.25,0)
	l.light_energy=2.0
	l.omni_range=12
	room_root.add_child(l)
	world.player.position=p+Vector3(0,1.0,3.5)
	world.player.velocity=Vector3.ZERO
	world.heading=0
	world.camera.position=world.player.position+Vector3(0,2,2)
	_refresh_visibility()
	notify("Keller · Haus %d"%(i+1) if cellar else doors[i].name)

func _furnish(i:int,p:Vector3):
	_room_box(p+Vector3(-3,.55,-3.4),Vector3(2.5,1.1,1),Color("#9a6e4b"),true)
	_room_box(p+Vector3(2,.42,-2.2),Vector3(2.4,.8,1.2),Color("#657b78"),true)
	_room_box(p+Vector3(2,.68,-2.7),Vector3(2.4,.9,.25),Color("#798d86"))
	_room_box(p+Vector3(0,.35,.1),Vector3(1.5,.7,.8),Color("#d1b88d"),true)
	_room_box(p+Vector3(-3,1.4,-5.36),Vector3(2.4,1.1,.06),Color("#88a9b4"))
	match i:
		0:
			# Kitchen, washing machine and open shelving.
			_room_box(p+Vector3(3.8,.93,-3.6),Vector3(1.6,1.86,.8),Color("#e8e9e5"),true)
			_room_box(p+Vector3(-3,.6,1.4),Vector3(.9,1.2,.95),Color("#e4e4dc"),true)
			_room_box(p+Vector3(-2.52,.67,1.4),Vector3(.02,.55,.55),Color("#55696d"))
			_room_box(p+Vector3(3,1.04,-3.5),Vector3(2.2,.12,.85),Color("#ddd0b4"))
		1:
			# Lounge with TV, carpet and low cabinet.
			_room_box(p+Vector3(.4,.6,-4.8),Vector3(2.8,1.2,.5),Color("#896b51"),true)
			_room_box(p+Vector3(.4,1.65,-4.8),Vector3(2.0,1.05,.13),Color("#273336"))
			_room_box(p+Vector3(0,.018,1.4),Vector3(3.6,.035,2.9),Color("#ad7967"))
		2:
			# Workshop, pegboard and tools.
			_room_box(p+Vector3(3.7,.55,-3.3),Vector3(2.0,1.1,1.2),Color("#63726a"),true)
			_room_box(p+Vector3(3.7,1.6,-5.3),Vector3(2.5,1.2,.12),Color("#9b7958"))
			for j in range(5):
				_room_box(p+Vector3(2.7+j*.48,1.62,-5.15),Vector3(.08,.52,.08),Color("#c1c7c5"))
		3:
			# Family room with bed and toy chest.
			_room_box(p+Vector3(3,.3,-3.4),Vector3(1.5,.6,2.2),Color("#a88769"),true)
			_room_box(p+Vector3(3,.66,-3.4),Vector3(1.45,.15,2.05),Color("#bdaccd"))
			_room_box(p+Vector3(3,.82,-4.1),Vector3(.9,.2,.45),Color("#e8dfdf"))
			_room_box(p+Vector3(-3,.4,1.4),Vector3(1.4,.8,.65),Color("#bc9864"),true)

func leave_room() -> void:
	if cellar:
		linen.floor_change()
		return
	zone="outside"
	if room_root: room_root.queue_free()
	world.player.position=return_point+Vector3.UP*.5
	world.player.velocity=Vector3.ZERO
	world.camera.position=world.player.position+Vector3(0,2,3)
	_refresh_visibility()

func _refresh_visibility() -> void:
	for i in items.size():
		items[i].node.visible=((items[i].zone==zone and not cellar) or held==i) and not items[i].done
	for d in doors: d.label.visible=zone=="outside"
	course.refresh_flags()
	for d in destinations: d.label.visible=zone=="outside" and course.active_marker(d.id)

# Project after the camera sweep. Keep the label's visibility state under
# the control of rooms, items and films. The HUD uses logical canvas units.
func _size_world_labels() -> void:
	var camera:Camera3D=world.camera
	var view:=camera.global_transform.affine_inverse()
	var canvas:=get_viewport().get_visible_rect()
	var focal:=.5*canvas.size.y/tan(deg_to_rad(camera.fov*.5))
	var usable:=canvas.grow_individual(-10.,-82.,-10.,hint.position.y-canvas.end.y-8.)
	var controls:Rect2=pass_button.get_parent().get_global_rect().grow(7.)
	var map_box:Rect2=map_view.get_global_rect().grow(7.)
	var task_box:Rect2=objective.get_global_rect().grow(6.)
	var status_box:Rect2=score_label.get_global_rect().grow(6.)
	# Reserve the mission marker first, then keep readable labels in stable order.
	var used:Array[Rect2]=[]
	for label in world_labels:
		if not label.is_visible_in_tree():continue
		if course.riding and label!=marker:
			label.scale=Vector3.ONE*.001
			continue
		if world.compact_hud and label!=hud.focus and (label!=marker or _distance(marker.position-Vector3.UP*3)<3.2):
			label.scale=Vector3.ONE*.001
			continue
		if label.has_meta("resident"):
			var actor=label.get_parent_node_3d()
			if actor==greetings.partner:
				label.scale=Vector3.ONE*.001
				continue
			if camera.global_position.distance_squared_to(actor.global_position)<18.*18.:
				label.global_position=conversation._eyes(actor)+Vector3.UP*.32
		var at:=label.global_position
		var depth:=-(view*at).z
		var factor:=clampf(depth/6.0,0.0,1.0)*smoothstep(1.2,2.5,depth)
		if label!=marker:
			factor*=1.-smoothstep(10.,16.,depth)
		if dialog_open or football.active or activity.rehearsal.running:
			factor=0.
		if factor>0.:
			# Billboard AABBs are cubes. Use the actual line height for Y.
			var pixels:=factor*focal/depth*label.get_parent_node_3d().global_basis.get_scale().y
			var extent:=Vector2(label.get_aabb().size.x,(label.font_size*1.4+label.outline_size*2)*label.pixel_size)*pixels
			var rect:=Rect2(camera.unproject_position(at)-extent*.5,extent)
			if not usable.encloses(rect) or rect.intersects(controls) or (objective.visible and rect.intersects(task_box)) \
					or (map_view.visible and rect.intersects(map_box)) or (score_label.visible and rect.intersects(status_box)):
				factor=0.
			if factor>0.:
				for prior in used:
					if rect.intersects(prior):
						factor=0.
						break
				if factor>0.:used.append(rect.grow(4.))
		label.scale=Vector3.ONE*maxf(.001,factor)

func tick(delta:float) -> void:
	greetings.tick(self,delta)
	tips.tick(self,delta)
	if not world.playing:
		ui.hide()
		return
	if activity.grill.running:
		activity.grill.tick(delta)
		return
	ui.show()
	if conversation.detail:return
	if conversation.speaker: conversation.elapsed+=delta
	summer.tick(delta)
	if conversation.detail:return # Handover opened during this tick.
	if course.riding:course.advance(delta)
	if linen:linen.tick(delta)
	activity.leave_stage()
	_refresh_controls()
	if held>=0:
		var p:Vector3=world.player.global_position
		var offset:=Vector3(0,.12,-.72)
		if items[held].id=="kit" and not world.avatar.model:
			offset=Vector3(0,.07+world.avatar.body.position.y,-.425)
		items[held].node.position=p+offset.rotated(Vector3.UP,world.avatar.rotation.y)
		items[held].node.rotation.y=world.avatar.rotation.y+float(items[held].get("angle",0))
		if items[held].id=="kit" and not world.avatar.model:
			for arm in world.avatar.arms: arm.rotation.x=1.06
		else:
			world.avatar.gesture(Time.get_ticks_msec()*.0003)
	if football.active:
		world.action_button.text={"pass":"Pass","dribble":"Führen"}.get(football.drill,"Schuss")
		football.tick(delta)
		if not football.active: return
		if football.squad:
			football.strip.update_match(football)
		else:
			objective.size.x=770
			objective.text=football.title_text()
		hint.text="E   Schuss halten und loslassen     Q   Pass     Tab   Wechsel" if football.squad else "Aktion / E   Schuss"
		if football.kickoff_left>0:
			hint.text="Anstoss · Lauf zum Ball oder warte %d s"%ceili(football.kickoff_left)
		if football.drill!="": hint.text="Links bewegen  •  Rechts Kamera  •  Menü zum Abbrechen"
		if notice_time>0: hint.text=notice+"  |  "+hint.text
		hud.pitch(delta)
		notice_time=maxf(0,notice_time-delta)
	else:
		_field_hud(delta)

# Film playback suspends physics. Rebuild the controls for the very
# first frame back on the street, without advancing the game clock.
func return_from_match():
	_refresh_controls()
	_field_hud(0.)
	_size_world_labels()

func _refresh_controls():
	drop_button.visible=held>=0 and not football.active
	if drop_button.visible:drop_button.text="Ziel" if items[held].id=="linen" else "Ablegen"
	journal_button.visible=not football.active
	map_view.visible=not cellar and not conversation.speaker and not football.active and not activity.rehearsal.running
	score_label.visible=map_view.visible and not world.compact_hud
	pass_button.visible=football.squad!=null
	swap_button.visible=football.squad!=null

func _field_hud(delta:float):
	objective.size.x=770
	if course.riding:
		_update_objective_marker()
		course.hud()
		notice_time=maxf(0.,notice_time-delta)
		return
	objective.text=_mission_text()
	var c:=nearest()
	hint.text=("Aktion / E: "+str(c.name)) if not c.is_empty() else "Entdecke das Quartier"
	if held>=0: hint.text+="  |  Du trägst: "+str(items[held].name)
	if notice_time>0: hint.text=notice+"  |  "+hint.text
	notice_time=maxf(0,notice_time-delta)
	score_label.text=summer.clock_text()+"  ·  Ruf "+str(reputation)+"  •  Pokale "+str(trophies)+"  •  Spiele "+str(matches)
	if activity.active and delta>0.: activity.tick(delta)
	world.action_button.visible=not activity.rehearsal.running
	if activity.active:world.action_button.text="Treffen"
	elif c.is_empty():world.action_button.text="Aktion"
	elif c.kind in ["garden","watch"]:world.action_button.text=c.name
	elif c.kind=="linen":world.action_button.text=linen.button(c)
	else:world.action_button.text={"npc":"Reden","item":"Nehmen","door":"Tür","exit":"Raus","destination":"Benutzen"}[c.kind]
	if crate_approach.index>=0:
		world.action_button.text="Abbrechen"
		hint.text="Zur Getränkekiste · E bricht ab"
	_update_objective_marker()
	hud.field(delta,c)
	if watering():
		var approaching:bool=world.detail.gardens.pour.approach>0.
		world.action_button.visible=approaching
		world.action_button.text="Abbrechen"
		hint.text="Zum Beet · E bricht ab" if approaching else "Giessen"
	if washing():
		world.action_button.hide()
		journal_button.hide()
		hint.text=notice if notice_time>0. else "Gedrückt halten und ziehen · %d von %d sauber"%[wash.progress(),wash.Order.CELLS]
	if vending():
		world.action_button.hide()
		hint.text="Vorwärts schieben · T zum Loslassen" if ice.rolling else "Glace überreichen"
	if blowing():
		world.action_button.text="Aus · E" if leaves.running else "Blasen · E"
		journal_button.hide()
		hint.text=notice if notice_time>0. else "Mit der Kamera zielen · Laub aufs grüne Tuch blasen"
	if mowing():
		world.action_button.hide()
		hint.text=notice if notice_time>0. else "Vorwärts mähen · Zurückziehen · Seitlich lenken"

func _update_objective_marker() -> void:
	var p:Vector3=summer.target()
	var active:bool=not activity.rehearsal.running
	if marker==null:
		marker=_label3("◆ ZIEL",Vector3.ZERO)
		marker.modulate=Color("#ffd44d")
		world_labels.erase(marker)
		world_labels.push_front(marker)
	marker.text="◆" if world.compact_hud else "◆ ZIEL"
	marker.position=p+Vector3.UP*3
	marker.visible=active
	if active:
		score_label.text+="  •  Ziel "+str(roundi(_distance(p)))+" m"

func match_finished(won:bool,tournament:bool,draw:=false,fixture:Dictionary={},friendly:=false) -> void:
	var score:=Vector2i(football.goals,football.cpu_goals)
	if not fixture.is_empty() or (tournament and summer.current()[1] in ["cup","final"]):
		if not tournament or draw or not summer.Cup.valid(summer,fixture,won,score):return
	matches+=1
	var reputation_gain:=5 if won else 0
	reputation+=reputation_gain
	if not fixture.is_empty():
		summer.event(summer.current()[1],won,fixture,score)
		if not summer.state.choices.has(fixture.id+"-score"):return
		_open_dialog(fixture.title+" · "+("Sieg" if won else "Niederlage"),summer.Cup.result(summer,fixture),[])
		return
	if not tournament and summer.current()[1]=="match":
		if won and mission==4:
			mission=5
			reputation+=10
		var derby:bool=summer.current()[0]=="M06"
		if derby:
			summer.state.choices["derby_result"]="Remis" if draw else ("Sieg" if won else "Niederlage")
		summer.event("match",won)
		if derby: summer.film.play("C04")
		else: _open_dialog("Derby","Sieg!" if won else "Niederlage",[])
		return
	if tournament and won:
		tournament_round+=1
		if tournament_round<3:
			_open_dialog("Runde gewonnen!","Nächste Runde: "+["Vorrunde","Halbfinal","Final"][tournament_round],[["Weiter",func(): close_dialog(); football.start(true,tournament_round)]])
		else:
			trophies+=1
			if mission==5: advance("Gratulation zum Grümpelturnier! Zurück zum Baum.")
			_open_dialog("Turniersieg!","Du hast drei Spiele gewonnen. Der Pokal gehört eurem Quartier.",[])
	elif tournament:
		_open_dialog("Turnier beendet","Dieses Mal hat der Gegner gewonnen. Du kannst am Treffpunkt erneut antreten.",[])
	elif won and mission==4:
		advance("Training geschafft. Das Grümpelturnier wartet!")
		_open_dialog("Training gewonnen","Triff dich jetzt am Quartiereingang für das Turnier.",[])
	elif friendly:
		# Only the free three-a-side match uses this result. M06, training
		# progression and tournament settlements keep their own branches.
		summer.film.show_result(score,reputation_gain)
	else:
		_open_dialog("Match beendet","Sieg!" if won else "Gut gespielt. Versuche es erneut.",[])
	save_progress()

func _manual_save() -> void:
	if save_progress(): notify("Spielstand gespeichert.")

func save_progress(for_exit:=false) -> bool:
	var data:Dictionary={"mission":mission,"reputation":reputation,"trophies":trophies,"matches":matches,"side_done":side_done,"skills":skills}
	data.version=2
	data.ground_revision=1
	data.summer=summer.state
	data.selected=football.squad.original if football.squad else world.selected
	data.held=held
	if cellar:data.cellar=true
	data.objects={}
	for it in items:
		var p:Vector3=it.node.position
		data.objects[it.id]=[it.zone,p.x,p.y,p.z,it.node.rotation.y,it.get("angle",0)]
	var pos:Vector3=football.return_pos if football.active else world.player.position
	data.location=[zone if zone!="football" else "outside",pos.x,pos.y,pos.z]
	if world.session_slot==Saves.active_slot() and Saves.write(data,for_exit): return true
	notify("Speichern fehlgeschlagen!")
	return false

# V2 saves made before the terrace moved may be underground. Keep x/z and
# mission ownership intact. Indoor coordinates are independent of terrain.
func _restore_point(save:Dictionary,record:Array,lift:float) -> Vector3:
	var p:=Vector3(record[1],record[2],record[3])
	if record[0]=="outside" and not save.has("ground_revision"):
		if p.x>=-70 and p.x<=-10 and p.z>=-40 and p.z<=50:
			p.y=world._height(p.x,p.z)+lift
	return p

func _load_progress() -> void:
	var v:Variant=Saves.restore()
	if not v.is_empty():
		summer.state.merge(v.summer,true)
		if summer.state.night=="called" and not summer.state.has("reporter"):
			summer.state.reporter=int(v.selected)
		for key in ["seen","team"]:
			for i in summer.state[key].size(): summer.state[key][i]=int(summer.state[key][i])
		world._select(int(v.selected)-world.selected)
		for index in items.size():
			var it:Dictionary=items[index]
			if not v.objects.has(it.id): continue
			var d:Array=v.objects[it.id]
			it.zone=d[0]
			var restored:=_restore_point(v,d,it.size.y*.5)
			if it.zone=="outside" and int(v.held)!=index:
				restored=_on_apron(restored,it)
			it.node.position=restored
			it.node.rotation.y=d[4]
			it.angle=d[5]
		held=int(v.held)
		if held>=0: items[held].node.get_child(1).hide()
		var loc:Array=v.location
		if loc[0].begins_with("room"):
			var index:=int(loc[0].right(1))
			world.player.position=doors[index].pos+Vector3.UP
			enter_room(index,v.get("cellar",false))
		var loaded:=_restore_point(v,loc,.9)
		world.player.position=world.detail.solids.restore_position(loaded) if loc[0]=="outside" else loaded
	else:
		v=Saves.legacy()
	if v is Dictionary:
		mission=clampi(int(v.get("mission",0)),0,7)
		reputation=maxi(0,int(v.get("reputation",0)))
		trophies=maxi(0,int(v.get("trophies",0)))
		matches=maxi(0,int(v.get("matches",0)))
		if v.get("skills",{}) is Dictionary: skills=v.get("skills",{})
		for id in v.get("side_done",[]): side_done.append(str(id))

func _apply_progress() -> void:
	for i in range(3):
		if mission>i+1: items[i].done=true
	for it in items:
		if (it.id=="ball" and summer.state.step>=4) or (it.id=="kit" and summer.state.step>=6): it.done=true
		if it.id in side_done: it.done=true
	for i in items.size():
		if items[i].done: items[i].node.hide()

func _refresh() -> void:
	_refresh_visibility()
	objective.text=_mission_text()
