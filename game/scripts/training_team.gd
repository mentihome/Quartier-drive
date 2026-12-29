extends RefCounted

# Extras in the existing football arena. Player input always stays on the shared body.
const Avatar=preload("res://scripts/neighbor_avatar.gd")
var players:Array[Node3D]=[]
var slots:Array[Vector2]=[]
var roles:Array[int]=[]
var original:int
var receiver:=-1
var game
var pass_time:=0.0
var trapping:=false
const LANE_WARNING:=1.25
const PASS_REACH:=.4
const TOUCH_REACH:=.80
const STRIDE_TIME:=.16
var carry_direction:=Vector2.ZERO
var stride_left:=0.
var approach_left:=0.
var supporters:Array=[]
var cursor:MeshInstance3D

func setup(match_game):
	game=match_game
	original=game.world.selected
	# Respect the invitations, even if the player changed character since M02.
	# Old saves may have fewer than two invitations.
	for member in game.life.summer.state.team:
		var id:=int(member)
		if id!=original and id not in roles: roles.append(id)
		if roles.size()==2:break
	for i in range(1,6):
		if roles.size()==2:break
		var id:=(original+i)%6
		if id not in roles:roles.append(id)
	for i in 4:
		var actor=Avatar.new()
		actor.setup(game.world.profiles[roles[i]] if i<2 else {"shirt":"#ff9100","pants":"#343c47"})
		actor.field_role="adult"+str(roles[i]) if i<2 else "guest"+str(i-1)
		actor.visiting=i>=2
		game.arena.add_child(actor)
		game.indicator(actor,actor.visiting)
		players.append(actor)
	cursor=game.indicator(game.arena,false)
	cursor.material_override=game.world._material(Color("#ffed61"))
	if game.tournament:seat_supporters()
	reset()

# Reuse the nine neighbours who are not on the pitch. Keep the wheelchair
# space next to the aisle at ground level. Never change their home positions.
func seat_supporters():
	var w=game.world
	var places:=[-6.,-5.,-3.9,-2.7,-1.6,-.45,.7,2.,3.4]
	for i in w.npcs.size():
		if i==original or i in roles:continue
		var n:Dictionary=w.npcs[i]
		var actor:Node3D=n.node
		var seat:=supporters.size()
		var side:=1. if seat%2 else -1.
		supporters.append([actor,actor.transform,n.label,n.label.visible])
		n.label.hide()
		actor.position=game.CENTER+Vector3(side*9.04,.76*actor.scale.y-.02,places[seat])
		actor.rotation.y=side*PI*.5
		actor.pace=0.

func watch():
	for i in supporters.size():
		var actor=supporters[i][0]
		var to_ball:Vector3=game.ball.position-actor.position
		actor.rotation.y=atan2(-to_ball.x,-to_ball.z)
		if fmod(game.timer+i*.42,3.6)<1.5:actor.gesture(game.timer)

func loose_ball():
	carry_direction=Vector2.ZERO
	stride_left=0.

func cancel_pass():
	loose_ball()
	if game.drive:game.drive.cancel()
	receiver=-1
	approach_left=0.
	pass_time=0.
	trapping=false

func reset():
	cancel_pass()
	slots=[Vector2(-3,0),Vector2(3,1),Vector2(-3,-5),Vector2(0,-9.8)]
	for i in 4: place(i)

func place(i:int):
	players[i].position=game.CENTER+Vector3(slots[i].x,.76,slots[i].y)

func control(i:int):
	cancel_pass()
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
	previous.queue_free()
	place(i)
	w.camera.position=w.player.position+Vector3(0,2,5)

func nearest() -> int:
	return 0 if slots[0].distance_to(game.ball_pos)<slots[1].distance_to(game.ball_pos) else 1

# Resolve an early press by taking the last step with the shared
# CharacterBody. Never drag the ball into position or teleport the kicker.
func approach_velocity(dt:float)->Vector3:
	var offset:Vector3=game.world.player.position-game.CENTER
	var to_ball:Vector2=game.ball_pos-Vector2(offset.x,offset.z)
	var speed:=clampf((to_ball.length()-PASS_REACH)/dt,0.,5.5)
	return Vector3(to_ball.x,0,to_ball.y).normalized()*speed

# The shared body has already moved this tick. A touch changes velocity
# only. Between touches the ball runs free, including through a tackle.
func dribble(p:Vector2,dt:float):
	var rel:Vector2=game.ball_pos-p
	var carrying:=not carry_direction.is_zero_approx()
	# A sprint can push the ball slightly outside the initial contact
	# radius before the runner takes the next step.
	var reach:=TOUCH_REACH+.10 if carrying else TOUCH_REACH
	if approach_left>0. or trapping or receiver>=0 or game.cooldown>0. or rel.length()>reach:
		loose_ball()
		return
	var v:=Vector2(game.world.player.velocity.x,game.world.player.velocity.z)
	if v.length()<.35:
		if carrying:game.ball_velocity=Vector2.ZERO
		loose_ball()
		return
	var heading:=v.normalized()
	# A complete reversal leaves the ball behind. A burst of pace cannot
	# turn an opponent's fast clearance into a controlled touch.
	if rel.dot(heading)<-.24 or (not carrying and game.ball_velocity.length()>5.6):
		loose_ball()
		return
	stride_left=maxf(0.,stride_left-dt)
	if stride_left>0. and heading.dot(carry_direction)>.94:return
	# Let a cut break the stride early. Lead the front foot and account
	# for the drag on a free ball until the following step.
	var lead:=.60 if v.length()<4. else .72
	var interval:=ceilf(STRIDE_TIME/dt)*dt
	var ahead:=heading*lead-v*dt
	var correction:=(ahead-rel)/interval
	var drag:float=game.BALL_DRAG*(interval-dt)*.5
	game.ball_velocity=(v+correction+heading*drag).limit_length(7.2)
	carry_direction=heading
	stride_left=STRIDE_TIME

func pass_target()->int:
	# Prefer a teammate in the requested direction when both are available.
	var move:=Vector2(game.world.player.velocity.x,game.world.player.velocity.z)
	if move.length_squared()>.25:
		var direction:=move.normalized()
		var left:float=direction.dot((slots[0]-game.ball_pos).normalized())
		var right:float=direction.dot((slots[1]-game.ball_pos).normalized())
		if absf(left-right)>.2: return 0 if left>right else 1
	return nearest()

func can_pass()->bool:
	var offset:Vector3=game.world.player.position-game.CENTER
	return game.cooldown<=0. and Vector2(offset.x,offset.z).distance_to(game.ball_pos)<=1.65

func pass_hint()->int:
	# Keep the queued recipient during the final step and the flight.
	if receiver>=0:return receiver
	return pass_target() if can_pass() and not game.drive.pressing() else -1

# Check the current passing lane, not a prediction of the next tackle.
# A short step of warning beyond the 95 cm contact radius.
func under_pressure(target:int)->bool:
	var end:=slots[target]
	for rival:Vector2 in [game.cpu_pos,slots[2],slots[3]]:
		var nearest_point:=Geometry2D.get_closest_point_to_segment(rival,game.ball_pos,end)
		if rival.distance_squared_to(nearest_point)<=LANE_WARNING*LANE_WARNING:return true
	return false

func pass_ball():
	if approach_left>0.:return
	if not can_pass():
		game.life.notify("Lauf zuerst zum Ball.")
		return
	# Shorten the last dribble touch for the pass. Otherwise a sprint
	# sends the ball ahead as fast as the run-up and the pass times out.
	if not carry_direction.is_zero_approx():
		game.ball_velocity=game.ball_velocity.limit_length(1.8)
	loose_ball()
	receiver=pass_target()
	var p:Vector3=game.world.player.position-game.CENTER
	if Vector2(p.x,p.z).distance_to(game.ball_pos)>PASS_REACH+.01:
		approach_left=.26
		return
	release_pass()

func release_pass():
	approach_left=0.
	pass_time=1.4
	# A defender can win a loose ball during the run-up. Once played,
	# allow the ball to travel out of the kicker's own contact radius.
	game.ai_cooldown=maxf(game.ai_cooldown,.10)
	game.ball_velocity=(slots[receiver]-game.ball_pos).normalized()*12.
	game.cooldown=.35
	game.world.action_timer=.45

func tick(dt:float):
	if not supporters.is_empty():watch()
	var offset:Vector3=game.world.player.position-game.CENTER
	cursor.position=game.CENTER+Vector3(offset.x,.074,offset.z)
	# Guide the incoming ball onto the forward foot during the receiving
	# animation. Only the receiver can trap it, never a manual Tab switch.
	if trapping:
		var p:Vector3=game.world.player.position-game.CENTER
		var forward:=Vector2.UP.rotated(-game.world.avatar.rotation.y)
		# Turn a pass from behind around the feet instead of crossing both
		# shins. Spend the remaining control window, including this tick.
		var centre:=Vector2(p.x,p.z)
		var offset_to_ball:Vector2=game.ball_pos-centre
		var arc:=offset_to_ball.slerp(forward*.56,dt/(dt+game.cooldown))
		var foot:=centre+arc
		foot.x=clampf(foot.x,-game.HALF_WIDTH+.23,game.HALF_WIDTH-.23)
		foot.y=clampf(foot.y,-game.HALF_LENGTH+.23,game.HALF_LENGTH-.23)
		game.ball_pos=foot
		trapping=game.cooldown>0.
	if approach_left>0.:
		approach_left=maxf(0.,approach_left-dt)
		if receiver<0 or approach_left<=0.:
			cancel_pass()
		elif Vector2(offset.x,offset.z).distance_to(game.ball_pos)<=PASS_REACH+.01:
			release_pass()
	var ball:Vector2=game.ball_pos
	var rival:=int(game.fixture.get("rival",-1))
	pass_time-=dt
	if pass_time<0 and approach_left<=0.: receiver=-1
	for i in 4:
		var side:=1. if i%2 else -1.
		var target:=Vector2(side*3.5,clampf(ball.y-2.0,-9,8))
		if rival>=0 and i<2:
			# Offer a forward pass on one side and a return pass on the other.
			var attack:=side*ball.x<=0.
			target=Vector2(side*(4.1 if attack else 3.1),clampf(ball.y+(-2.6 if attack else 1.8),-9.,8.))
		if i==receiver:
			target=slots[i]
			if approach_left<=0. and ball.distance_to(slots[i])<.9:
				control(i)
				trapping=true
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
			if rival==1:
				# Cover the near touchline, giving up space in the centre.
				target=Vector2(3.8 if ball.x>0 else -3.8,clampf(ball.y-1.2,-8.,6.))
			elif rival==2:
				target=Vector2(clampf(ball.x*1.1,-4.5,4.5),clampf(ball.y-4.,-8.2,-5.))
			if slots[i].distance_to(ball)<.9 and game.ai_cooldown<=0:
				game.ball_velocity=(Vector2(0,11)-ball).normalized()*8.
				game.ai_cooldown=1.
				cancel_pass()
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
		cancel_pass()
		game.life.notify("Parade! Ziele in die Ecke.")
	elif game.ball_velocity.length()<2. and game.ai_cooldown<=0.:
		game.ball_velocity=(game.cpu_pos-game.ball_pos).normalized()*9.
		game.ai_cooldown=.6
		cancel_pass()

func restore():
	for spectator in supporters:
		spectator[0].transform=spectator[1]
		spectator[2].visible=spectator[3]
	supporters.clear()
	if game.world.selected!=original: game.world._select(original-game.world.selected)
	game=null
