extends RefCounted

# Extras in the existing football arena. Player input always stays on the shared body.
const Avatar=preload("res://scripts/neighbor_avatar.gd")
var players:Array[Node3D]=[]
var slots:Array[Vector2]=[]
var roles:Array[int]=[]
var original:int
var labels:Array[Label3D]=[]
var receiver:=-1
var game
var pass_time:=0.0

func setup(match_game):
	game=match_game
	original=game.world.selected
	roles=[(original+1)%6,(original+2)%6]
	for i in 4:
		var actor=Avatar.new()
		actor.setup(game.world.profiles[roles[i]] if i<2 else {"shirt":"#ff9100","pants":"#343c47"})
		actor.field_role="adult"+str(roles[i]) if i<2 else "guest"+str(i-1)
		actor.visiting=i>=2
		game.arena.add_child(actor)
		game.indicator(actor,actor.visiting)
		players.append(actor)
		if i<2:
			var label:=Label3D.new()
			label.text="FC"
			label.modulate=Color.GOLD
			label.outline_size=9
			label.position.y=1.3
			label.billboard=BaseMaterial3D.BILLBOARD_ENABLED
			actor.add_child(label)
			labels.append(label)
	reset()

func reset():
	slots=[Vector2(-3,0),Vector2(3,1),Vector2(-3,-5),Vector2(0,-9.8)]
	receiver=-1
	for i in 4: place(i)

func place(i:int):
	players[i].position=game.CENTER+Vector3(slots[i].x,.76,slots[i].y)

func control(i:int):
	var w=game.world
	var current:int=w.selected
	var offset:Vector3=w.player.position-game.CENTER
	w.player.position=game.CENTER+Vector3(slots[i].x,.95,slots[i].y)
	w.player.velocity=Vector3.ZERO
	w._select(roles[i]-current)
	roles[i]=current
	slots[i]=Vector2(offset.x,offset.z)
	var previous:=players[i]
	players[i]=Avatar.new()
	players[i].setup(w.profiles[current])
	players[i].field_role="adult"+str(current)
	game.arena.add_child(players[i])
	game.indicator(players[i],false)
	var label:Label3D=labels[i]
	label.reparent(players[i],false)
	previous.queue_free()
	place(i)
	receiver=-1
	w.camera.position=w.player.position+Vector3(0,2,5)

func nearest() -> int:
	return 0 if slots[0].distance_to(game.ball_pos)<slots[1].distance_to(game.ball_pos) else 1

func pass_ball():
	var p:Vector3=game.world.player.position-game.CENTER
	if game.cooldown>0 or Vector2(p.x,p.z).distance_to(game.ball_pos)>1.65:
		game.life.notify("Lauf zuerst zum Ball.")
		return
	# Prefer a teammate in the requested direction when both are available.
	receiver=nearest()
	var move:=Vector2(game.world.player.velocity.x,game.world.player.velocity.z)
	if move.length_squared()>.25:
		var direction:=move.normalized()
		var left:float=direction.dot((slots[0]-game.ball_pos).normalized())
		var right:float=direction.dot((slots[1]-game.ball_pos).normalized())
		if absf(left-right)>.2: receiver=0 if left>right else 1
	pass_time=1.4
	game.ball_velocity=(slots[receiver]-game.ball_pos).normalized()*12.
	game.cooldown=.35
	game.world.action_timer=.45

func tick(dt:float):
	var ball:Vector2=game.ball_pos
	pass_time-=dt
	if pass_time<0: receiver=-1
	for i in 4:
		var side:=1. if i%2 else -1.
		var target:=Vector2(side*3.5,clampf(ball.y-2.0,-9,8))
		if i==receiver:
			target=slots[i]
			if ball.distance_to(slots[i])<.9:
				control(i)
				game.ball_velocity=Vector2.ZERO
				game.cooldown=.12
				game.life.notify("Pass angekommen")
				return
		elif i==3:
			# The last defender narrows the shooting angle. Stay on the feet
			# until the attacker commits, leaving either corner reachable.
			target=Vector2(clampf(ball.x*.48,-1.7,1.7),-9.8)
			if ball.y < -9.5 and absf(ball.x)<2.4: target=ball
		elif i==2:
			target=Vector2(clampf(ball.x*.72-1.6,-5,5),clampf(ball.y-3.,-8,3))
			if absf(ball.x)>2.: target=ball
			if slots[i].distance_to(ball)<.9 and game.ai_cooldown<=0:
				game.ball_velocity=(Vector2(0,11)-ball).normalized()*8.
				game.ai_cooldown=1.
				receiver=-1
		var distance:=target-slots[i]
		var speed:=2.8 if i<2 else (1.25 if i==3 else 2.2)
		slots[i]=slots[i].move_toward(target,speed*dt)
		if distance.length()>.05: players[i].rotation.y=atan2(-distance.x,-distance.y)
		players[i].animate(dt,speed if distance.length()>.05 else 0.)
		place(i)

# Test the whole swept segment, including low physics rates on mobile.
func defend(previous:Vector2) -> void:
	var keeper:=slots[3]
	var near:=Geometry2D.get_closest_point_to_segment(keeper,previous,game.ball_pos)
	if keeper.distance_to(near)>.74: return
	if game.ball_velocity.y<0.:
		var side:=1. if near.x>=keeper.x else -1.
		game.ball_pos=near+Vector2.DOWN*.21
		game.ball_velocity=Vector2(side*3.4,6.8)
		game.ai_cooldown=.48
		receiver=-1
		game.life.notify("Parade! Ziele in die Ecke.")
	elif game.ball_velocity.length()<2. and game.ai_cooldown<=0.:
		game.ball_velocity=(game.cpu_pos-game.ball_pos).normalized()*9.
		game.ai_cooldown=.6

func restore():
	if game.world.selected!=original: game.world._select(original-game.world.selected)
	game=null
