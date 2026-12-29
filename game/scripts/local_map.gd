extends Control
# Tiny offline map schematic of the playable core, independent of external map services.
var world:Node3D
var life:Node
func setup(w:Node3D,g:Node) -> void:
	world=w
	life=g
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	custom_minimum_size=Vector2(170,170)
func _process(_delta:float) -> void:
	if is_visible_in_tree(): queue_redraw()
func point(x:float,z:float) -> Vector2:
	return Vector2(82+(x+9)*1.35,85+(z+23)*1.25)
func _draw() -> void:
	if world==null or life==null: return
	draw_style_box(_bg(),Rect2(Vector2.ZERO,size))
	if life.zone!="outside":
		draw_string(ThemeDB.fallback_font,Vector2(15,26),"INNEN / ARENA",HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#f2d59a"))
		return
	var pts:=PackedVector2Array()
	for p in [Vector2(-10,-82),Vector2(-9,-63),Vector2(-11,-31),Vector2(-13,10),Vector2(-10,21)]:
		pts.append(point(p.x,p.y))
	draw_polyline(pts,Color("#b7b7a7"),4.0,true)
	for i in range(4):
		var d:Vector3=life.doors[i].pos
		var a:=point(d.x,d.z)
		draw_line(a+Vector2(-7,0),a+Vector2(14,-5),Color("#c9c9b8"),2.5,true)
		draw_rect(Rect2(a+Vector2(12,-10),Vector2(15,14)),Color("#d4bca0"))
	draw_rect(Rect2(point(0,-77)-Vector2(4,4),Vector2(12,21)),Color("#c4c6bd"))
	draw_circle(point(-25,-10),8,Color("#6fbc78"))
	draw_rect(Rect2(point(-52,-21),Vector2(18.9,27.5)),Color("#7fa773"),false,1.5)
	for n in world.npcs:
		if n.node.visible:
			var p:Vector3=n.node.position
			var m:=point(p.x,p.z)
			if Rect2(Vector2(4,4),size-Vector2(8,8)).has_point(m):
				draw_circle(m,2.4,Color("#d1c9aa"))
	if not world.playing and life.summer:
		var goal:Vector3=life.summer.target()
		draw_circle(point(goal.x,goal.z),5,Color("#ffcc49"))
	elif life.marker and life.marker.visible:
		var d:Vector3=life.marker.position
		draw_circle(point(d.x,d.z),5,Color("#ffcc49"))
	if life.orchard:
		var goal:Vector3=life.orchard.map_goal()
		var fruit:=point(goal.x,goal.z).clamp(Vector2.ONE*8.,size-Vector2.ONE*8.)
		draw_circle(fruit,5.,Color("#5c281a"))
		draw_circle(fruit,3.5,Color("#ff6a4f"))
		draw_line(fruit+Vector2(0,-3),fruit+Vector2(3,-6),Color("#a4e555"),2.,true)
	if life.care and life.care.Job.active(life):
		var mower:Vector2=life.care.approach()
		var location:=point(mower.x,mower.y)
		draw_rect(Rect2(location-Vector2.ONE*5.,Vector2.ONE*10.),Color("#00312a"))
		draw_rect(Rect2(location-Vector2.ONE*3.,Vector2.ONE*6.),Color("#88ef69"))
	if life.ice:
		var pin:Vector2=life.ice.map_goal()
		var stop:=point(pin.x,pin.y)
		draw_circle(stop,5.,Color("#430e34"))
		draw_circle(stop,3.5,Color("#ff8293"))
	if life.wash and (life.wash.Order.due(life) or life.wash.Order.assigned(life)):
		var bay:Vector2=life.wash.goal()
		var hose:=point(bay.x,bay.y)
		draw_circle(hose,5.,Color("#093545"))
		draw_circle(hose,3.5,life.wash.COLOUR)
	if life.linen and life.linen.Order.assigned(life):
		var laundry:Vector3=life.linen.goal()
		var destination:=point(laundry.x,laundry.z)
		draw_rect(Rect2(destination-Vector2(6,5),Vector2(12,10)),Color("#233849"))
		draw_rect(Rect2(destination-Vector2(4,3),Vector2(8,6)),Color("#acf0ff"))
		draw_line(destination+Vector2(-6,-3),destination+Vector2(6,-3),Color.WHITE,2.)
	if life.tips.target>=0:
		var loc:Vector3=world.npcs[life.tips.target].node.position
		var tip:=point(loc.x,loc.z).clamp(Vector2.ONE*10.,size-Vector2.ONE*10.)
		draw_arc(tip,8.,0.,TAU,32,Color("#092b25"),5.,true)
		draw_arc(tip,8.,0.,TAU,32,Color("#70ffc0"),3.,true)
	var p:Vector3=world.player.position
	var marker:=point(p.x,p.z)
	marker=marker.clamp(Vector2(7,7),size-Vector2(7,7))
	draw_circle(marker,5,Color("#6bd5fa"))
	var direction:=Vector3(0,0,-1).rotated(Vector3.UP,world.heading)
	draw_line(marker,marker+Vector2(direction.x,direction.z)*11,Color.WHITE,2.5,true)
	draw_string(ThemeDB.fallback_font,Vector2(9,19),"N",HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color.WHITE)
func _bg() -> StyleBoxFlat:
	var s:=StyleBoxFlat.new()
	s.bg_color=Color("#18342e")
	s.bg_color.a=.90
	s.corner_radius_top_left=12
	s.corner_radius_top_right=12
	s.corner_radius_bottom_left=12
	s.corner_radius_bottom_right=12
	return s
