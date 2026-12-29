extends HBoxContainer

# Keep the space below the source credit free for the far goal. The
# tournament fixture, score and clock still belong to the football game.
var score:Label
var clock:Label
var _restore:Array[Control]=[]
var _pair:=Vector2i(-1,-1)
var _seconds:=-1

func _cell(words:String,width:int,ink:Color,fill:Color,edge:Color=Color.TRANSPARENT,side:=0)->Label:
	var bg:=StyleBoxFlat.new()
	bg.bg_color=fill
	bg.content_margin_left=12
	bg.content_margin_right=12
	bg.border_color=edge
	if side<0:
		bg.border_width_left=5
		bg.corner_radius_top_left=8
		bg.corner_radius_bottom_left=8
	elif side>0:
		bg.border_width_right=5
	var label:=Label.new()
	label.mouse_filter=Control.MOUSE_FILTER_IGNORE
	label.text=words
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	label.custom_minimum_size=Vector2(width,40)
	label.add_theme_stylebox_override("normal",bg)
	label.add_theme_color_override("font_color",ink)
	label.add_theme_font_size_override("font_size",19)
	add_child(label)
	return label

func setup(match_game):
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	position=Vector2(24,11)
	add_theme_constant_override("separation",0)
	for item in [match_game.world.status,match_game.life.objective]:
		if item.visible:
			_restore.append(item)
			item.hide()
	var navy:=Color("102a2df5")
	var gold:=Color("ffdf91")
	_cell("Quartier-FC",0,Color.WHITE,navy,Color("32dfea"),-1)
	score=_cell("",78,navy,gold)
	score.add_theme_font_size_override("font_size",23)
	var opponent:String=match_game.fixture.get("name","Tal-Kicker")
	_cell(opponent,0,Color.WHITE,navy,Color("ff653b"),1)
	clock=_cell("",77,gold,Color("06191cf8"))
	if not match_game.fixture.is_empty():
		_cell(match_game.fixture.title,0,Color.WHITE,navy)
	update_match(match_game)

func update_match(match_game):
	var tally:=Vector2i(match_game.goals,match_game.cpu_goals)
	if tally!=_pair:
		_pair=tally
		score.text="%d : %d"%[_pair.x,_pair.y]
	var remaining:=maxi(0,ceili(match_game.timer))
	if remaining!=_seconds:
		_seconds=remaining
		clock.text="%d:%02d"%[floori(remaining/60.),remaining%60]
		clock.add_theme_color_override("font_color",Color("ff9d7e") if remaining<=10 else Color("ffdf91"))

func close():
	hide()
	for item in _restore:
		if is_instance_valid(item):item.show()
	queue_free()
