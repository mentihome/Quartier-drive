extends ColorRect
# One modal on the live title view. Keep input and sound scoped to it.
const Saves=preload("res://scripts/save_service.gd")
const List=preload("res://scripts/setlist.gd")
var menu
var w
var s
var board:=Control.new()
var back:Button
var previous:Control
var note:Label
var cards:={}
var chosen:=0
var preview:Button
var confirm_exit:Button
var caption_button:Button
var speech_button:Button
var compact_button:Button
var title:Label

func setup(owner_menu,section:String):
	menu=owner_menu
	w=menu.world
	s=w.life.summer
	previous=get_viewport().gui_get_focus_owner()
	color=Color("041819d9")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_STOP
	for node in menu.get_children():
		if node!=self and node is Control:node.focus_behavior_recursive=FOCUS_BEHAVIOR_DISABLED
	add_child(board)
	board.set_anchors_preset(Control.PRESET_CENTER)
	board.offset_left=-468
	board.offset_right=468
	board.offset_top=-306
	board.offset_bottom=306
	var bg:=Panel.new()
	var box:=StyleBoxFlat.new()
	box.bg_color=Color("103334")
	box.set_corner_radius_all(24)
	bg.add_theme_stylebox_override("panel",box)
	board.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var headings:={"exit":"Spiel beenden?","options":"Einstellungen","new":"Neues Spiel","saves":"Spielstände","songs":"Musikbibliothek","guide":"Mein Quartier"}
	line(headings[section],36,26,34,menu.LIGHT,620,true)
	back=button("Zurück",744,26,154,50,menu.close_panel)
	note=line("",36,543,18,menu.GOLD,861)
	note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	note.size=Vector2(861,61)
	match section:
		"exit":exit_panel()
		"options":options()
		"guide":guide()
		"saves":slots()
		"new":new_game()
		"songs":songs()
	back.grab_focus()

func _exit_tree():
	if is_instance_valid(menu):
		for node in menu.get_children():
			if node!=self and node is Control:node.focus_behavior_recursive=FOCUS_BEHAVIOR_INHERITED

func line(words:String,x:int,y:int,pt:int,ink:Color,width:int,bold:=false)->Label:
	var label:Label=menu._text(board,"",y,pt,ink,bold)
	label.position.x=x
	label.size.x=width
	label.clip_text=true
	label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	label.text=words
	return label

func button(words:String,x:int,y:int,width:int,height:int,fn:Callable,gold:=false)->Button:
	return menu._action(board,words,Vector2(x,y),Vector2(width,height),fn,18,gold)

func warn():
	note.text="Speichern fehlgeschlagen. Bitte prüfe den freien Speicherplatz."

func exit_panel():
	if w.started:
		line("Sommer %02d    /    Tag %d"%[w.session_slot+1,s.state.day],36,153,29,menu.GOLD,860,true)
		line("Dein Fortschritt und die Sicherung werden vor dem Beenden geprüft.",36,225,22,menu.LIGHT,864)
	else:
		line("Deine bisherigen Spielstände bleiben unverändert.",36,204,23,menu.LIGHT,864)
	button("Abbrechen",36,388,269,66,menu.close_panel)
	confirm_exit=button("Speichern & Beenden" if w.started else "Spiel beenden",325,388,390,66,w.exit_game,true)
	note.text="Mit «Zurück» bleibst du im Menü."
	if OS.has_feature("android") and OS.is_debug_build():
		RenderingServer.frame_post_draw.connect(report_exit_button, CONNECT_ONE_SHOT)

func report_exit_button():
	if not confirm_exit.is_visible_in_tree():return
	var target:=get_viewport().get_final_transform()*confirm_exit.get_global_rect().get_center()
	print("NEIGHBORS exit target ",roundi(target.x)," ",roundi(target.y))

func new_game():
	var free:=-1
	for i in Saves.SLOTS:
		if not Saves.occupied(i):
			free=i
			break
	if free==-1:
		note.text="Alle Plätze belegt. Du kannst jeden vorhandenen Sommer weiterspielen."
		return
	line("Ein Brief am Zaun",36,155,29,menu.GOLD,850,true)
	line("Du beginnst an Tag 1 auf Platz %02d und wählst deine Figur neu."%(free+1),36,224,22,menu.LIGHT,864)
	line("Deine bisherigen Spielstände und Sicherungen bleiben erhalten.",36,267,22,menu.SOFT,864)
	button("Abbrechen",36,394,272,62,menu.close_panel)
	button("Neuen Sommer anlegen",325,394,362,62,switch.bind(free,true),true)
	note.text="Der erste Spielstand entsteht beim Betreten des Quartiers."

func slots():
	for i in Saves.SLOTS:
		var data:=Saves.read_slot(i)
		var caption:="Frei"
		var legacy:=i==0 and not Saves.original_legacy().is_empty()
		var current:=i==Saves.active_slot()
		if not data.is_empty():
			caption="Tag %d     /     %s     /     %d QF"%[data.summer.day,w.profiles[data.selected].name,data.summer.wallet[data.selected]]
		elif legacy:caption="Früheres Spiel"
		elif Saves.occupied(i):caption="Beschädigt oder unvollständig"
		var b:=button("%02d      %s%s"%[i+1,caption,"     ·     Aktiv" if current else ""],36,107+i*69,862,59,switch.bind(i,false),current)
		b.disabled=current or (data.is_empty() and not legacy)
		b.clip_text=true
	note.text="Wähle einen Sommer. Beim Wechsel öffnet sich seine Figurenauswahl."

func switch(i:int,create:bool):
	if not Saves.select_slot(i,create):
		warn()
		return
	if get_tree().reload_current_scene()!=OK:
		menu.enter.disabled=true
		warn()

func options():
	line("DETAILSTUFE    /    "+RenderingServer.get_current_rendering_method().to_upper(),36,107,17,menu.GOLD,800)
	for i in 3:
		cards[i]=button(["Mobil","Ausgewogen","Hoch"][i],36+i*292,147,278,60,quality.bind(i))
	refresh_quality()
	for i in menu.volumes.size():
		var y:int=236+i*56
		line(["Umgebung","Musik","Stimmen","Effekte"][i],36,y,22,menu.LIGHT,190)
		var display:=line("%d %%"%menu.volumes[i],801,y,21,menu.GOLD,110)
		var control:=HSlider.new()
		control.position=Vector2(235,y-14)
		control.size=Vector2(527,52)
		control.value=menu.volumes[i]
		control.value_changed.connect(volume.bind(i,display))
		board.add_child(control)
	caption_button=button("",36,459,315,58,voice_option.bind(true))
	speech_button=button("",361,459,243,58,voice_option.bind(false))
	compact_button=button("",614,459,284,58,toggle_display)
	refresh_voice()
	note.text="Gilt für den Turnierbrief und die Festkasse. Ohne Aufnahme bleibt der Text sichtbar."

func refresh_voice():
	var speech=w.speech
	caption_button.text="Untertitel   ·   "+["Bärndütsch","Hochdeutsch","Aus"][speech.mode]
	compact_button.text="Anzeige   ·   "+("Kompakt" if w.compact_hud else "Ausführlich")
	speech_button.text="Stimmen   ·   "+("Ein" if speech.enabled else "Aus")

func toggle_display():
	w.compact_hud=not w.compact_hud
	w.life.hud.layout()
	refresh_voice()
	note.text="Guthaben und Ruf findest du unter Aufträge. Unter Kasse kannst du speichern." if w.compact_hud else "Ziele, Kontostände und Steuerhinweise bleiben sichtbar."
	if not menu.save_options():warn()

func voice_option(captions:bool):
	var speech=w.speech
	if captions:speech.mode=(speech.mode+1)%3
	else:speech.enabled=not speech.enabled
	refresh_voice()
	if not menu.save_options():warn()

func quality(i:int):
	menu.profile=i
	w.detail.weather.set_quality(i)
	refresh_quality()
	if not menu.save_options():warn()

func refresh_quality():
	for i in 3:cards[i].disabled=i==w.detail.weather.preset

func volume(value:float,i:int,display:Label):
	display.text="%d %%"%value
	menu.set_volume(i,int(value))
	if not menu.save_options():warn()

func guide():
	var map:=preload("res://scripts/local_map.gd").new()
	map.setup(w,w.life)
	board.add_child(map)
	map.position=Vector2(36,116)
	map.size=Vector2(170,170)
	map.scale=Vector2(2.15,2.15)
	line("DU   ·   BLAU        ZIEL   ·   GOLD",36,496,16,menu.SOFT,365)
	line("TAG %d     /     "%s.state.day+s.clock_text().split("   ·   ")[0],438,113,17,menu.GOLD,440)
	var task:=line(s.prompt(),438,151,21,menu.LIGHT,459,true)
	task.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	task.max_lines_visible=3
	task.size=Vector2(459,103)
	var stock:String=w.life.items[w.life.held].name if w.life.held>=0 else "Hände frei"
	line("%s    ·    %d QF"%[stock,s.state.wallet[w.selected]],438,269,20,menu.SOFT,460)
	line("Quartierladen   ·   Zweite Querstrasse",438,307,19,menu.SOFT,460)
	line("Quartier-FC   ·   %d QF   ·   %d Pokale"%[s.state.club,w.life.trophies],438,362,20,menu.GOLD,462)
	var report:String=s.Cup.summary(s)
	line("Grümpelturnier   ·   Noch kein Spiel" if report=="" else report,438,400,18,menu.SOFT,460)
	line("Aufträge öffnet Journal, Inventar und Kasse.",438,475,19,menu.LIGHT,461)
	note.text="Laufen mit WASD oder links ziehen. Rechts ziehen zum Umschauen.\nE oder Aktion am Ziel. Mit Esc oder Menü pausierst du."

func songs():
	var tracks:=List.catalog()
	var n:=List.count(s)
	line("FRESCOFLOW     /     "+List.program(s).to_upper(),36,85,16,menu.GOLD,840)
	for i in range(1,11):
		var card:Dictionary=tracks.get(i,{})
		var unlocked:=i<=n
		var state:="Gesperrt" if i>n+1 else ("Nächste Probe" if not unlocked else "Frei")
		if card.get("path","")=="":state+="   ·   Datei fehlt"
		var b:=button("",36+438*int(i>5),125+((i-1)%5)*68,424,61,choose.bind(i))
		cards[i]=b
		var num:Label=menu._text(b,"%02d"%i,15,21,menu.GOLD if unlocked else menu.SOFT,true)
		num.position.x=15
		var heading:Label=menu._text(b,"",5,18,menu.LIGHT,true)
		var info:Label=menu._text(b,"",32,15,menu.SOFT)
		for l in [heading,info]:
			l.position.x=64
			l.size.x=345
			l.clip_text=true
			l.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
			l.mouse_filter=Control.MOUSE_FILTER_IGNORE
		heading.text=card.get("title","Probe %02d"%i)
		info.text="%s   ·   %d/8"%[state,List.best(s,i)]
	preview=button("Anhören",711,478,187,54,listen,true)
	title=line("",36,488,21,menu.LIGHT,650,true)
	choose(mini(n+1,10))
	w.life.activity.audio.player.finished.connect(ended)

func ended():
	preview.text="Anhören"

func choose(i:int):
	w.life.activity.audio.stop()
	ended()
	if chosen:cards[chosen].self_modulate=Color.WHITE
	chosen=i
	cards[i].self_modulate=Color(1.35,1.58,1.44)
	var card:Dictionary=List.catalog().get(i,{})
	title.text="%02d    /    %s    ·    %s"%[i,card.get("title","Probe %02d"%i),card.get("album","Frescoflow")]
	var n:=List.count(s)
	var missing:bool=card.get("path","")==""
	preview.disabled=i>n or missing or menu.volumes[1]==0
	note.text="Musik noch nicht bereitgestellt. " if missing else ""
	if i<=n:note.text+="Bestwert an der Tanzfläche verbessern."
	elif i==n+1:note.text+="Sechs Treffer bei der Bandprobe." if i==1 else "Sechs Treffer an der Tanzfläche."
	else:note.text+="Spiele zuerst Probe %02d frei."%(i-1)
	if menu.volumes[1]==0:note.text+=" Musik aus."

func listen():
	var audio=w.life.activity.audio
	if audio.player.playing:
		audio.stop()
		ended()
		return
	audio.play(s,chosen)
	if audio.player.playing:preview.text="Stopp"
	else:note.text="Diese Aufnahme kann nicht abgespielt werden."
