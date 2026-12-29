extends RefCounted

# Extras in the existing football arena. Player input always stays on the shared body.
const Avatar=preload("res://scripts/neighbor_avatar.gd")
var players:Array[Node3D]=[]
var home_markers:Array[MeshInstance3D]=[]
var slots:Array[Vector2]=[]
var keeper_start:=Vector2.ZERO
var roles:Array[int]=[]
var original:int
var receiver:=-1
var game
var pass_time:=0.0
var trapping:=false
const LANE_WARNING:=1.25
const PASS_REACH:=.4
# Distances in metres from the shared capsule to the ball centre.
const SHOT_REACH:=.285
const CONTROL_SPEED:=5.6
const SHOT_WINDOW:=.37
const INSTEP_OFFSET:=.045
const TOUCH_REACH:=.80
const STRIDE_TIME:=.16
var carry_direction:=Vector2.ZERO
var stride_left:=0.
var approach_left:=0.
var pending_shot:=Vector2.ZERO
var foot_reach:=SHOT_REACH
var plant:=0.
var from_dribble:=false
var cushioning:=false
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
	# The pitch actors represent these three residents until the final whistle.
	for id in [original,roles[0],roles[1]]:
		game.world.npcs[id].node.hide()
	for i in 4:
		var actor=Avatar.new()
		actor.setup(game.world.profiles[roles[i]] if i<2 else {"shirt":"#ff9100","pants":"#343c47"})
		actor.field_role="adult"+str(roles[i]) if i<2 else "guest"+str(i-1)
		actor.visiting=i>=2
		game.arena.add_child(actor)
		var marker:MeshInstance3D=game.indicator(actor,actor.visiting)
		if i<2:home_markers.append(marker)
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

func cancel_play():
	from_dribble=false
	plant=0.
	pending_shot=Vector2.ZERO
	cushioning=false
	loose_ball()
	if game.drive:game.drive.cancel()
	receiver=-1
	approach_left=0.
	pass_time=0.
	trapping=false

func reset():
	cancel_play()
	slots=[Vector2(-3,0),Vector2(3,1),Vector2(-3,-5),Vector2(0,-9.8)]
	keeper_start=slots[3]
	players[3].rotation.y=PI
	for i in 4: place(i)

func place(i:int):
	players[i].position=game.CENTER+Vector3(slots[i].x,.76,slots[i].y)

func control(i:int):
	# The avatar binds on the next idle tick. A second input during
	# kick-off must not move an unbound player into the other role.
	if players[i].role.is_empty() or game.world.avatar.role.is_empty():return
	cancel_play()
	var w=game.world
	var current:int=w.selected
	var offset:Vector3=w.player.position-game.CENTER
	var target:=slots[i]
	w.player.position=game.CENTER+Vector3(target.x,.95,target.y)
	w.player.velocity=Vector3.ZERO
	# Keep all three rigs and their animation players alive for the whole
	# match. Only the player capsule, marker and input ownership change.
	var passer:Node3D=w.avatar
	var receiver_actor:=players[i]
	w.selected=roles[i]
	roles[i]=current
	slots[i]=Vector2(offset.x,offset.z)
	players[i]=passer
	w.avatar=receiver_actor
	home_markers[i].reparent(passer,false)
	passer.reparent(game.arena,false)
	place(i)
	passer.pitch_control(false)
	receiver_actor.reparent(w.player,false)
	receiver_actor.position=Vector3.ZERO
	receiver_actor.rotation.y=0.
	receiver_actor.pitch_control(true)
	cursor.position=game.CENTER+Vector3(target.x,.074,target.y)
	w.camera.position=w.player.position+Vector3(0,2,5)

func nearest() -> int:
	return 0 if slots[0].distance_to(game.ball_pos)<slots[1].distance_to(game.ball_pos) else 1

# Resolve an early press by taking the last step with the shared
# CharacterBody. Never drag the ball into position or teleport the kicker.
func strike_reach()->float:
	return PASS_REACH if pending_shot.is_zero_approx() else foot_reach

func approach_velocity(dt:float)->Vector3:
	var offset:Vector3=game.world.player.position-game.CENTER
	var to_ball:Vector2=game.ball_pos-Vector2(offset.x,offset.z)
	var pace:=5.5
	if not pending_shot.is_zero_approx() and not from_dribble and to_ball.length()<1.1:
		# Slow the final step on a stationary ball. When it rolls away,
		# limit closing speed instead of slowing the runner twice.
		var rolling:float=game.ball_velocity.dot(to_ball.normalized())
		pace=clampf(4.5+rolling,4.5,5.5)
	var speed:=clampf((to_ball.length()-strike_reach())/dt,0.,pace)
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
	if rel.dot(heading)<-.24 or (not carrying and game.ball_velocity.length()>CONTROL_SPEED):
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
	game.contact_sound(true)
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
	if not pending_shot.is_zero_approx():return -1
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

func shorten_touch(limit:=1.8):
	# Let the runner catch up to a controlled sprint touch. Leave free
	# balls and opposition clearances at their actual velocity.
	if not carry_direction.is_zero_approx():
		game.ball_velocity=game.ball_velocity.limit_length(limit)
	loose_ball()

# Freeze the requested direction and power at release. The shared body
# still moves through collisions. Nothing reserves this ball for us.
func queue_shot(launch:Vector2, offset:Vector2):
	var carrying:=not carry_direction.is_zero_approx()
	shorten_touch(.25)
	cancel_play()
	from_dribble=carrying
	if (carrying or game.ball_velocity.length()>CONTROL_SPEED) and game.world.avatar.model:
		# A dribble or a fast return leaves only a short step for the blend.
		Avatar.Library.animate(game.world.avatar.model,"Football",.065)
	foot_reach=SHOT_REACH+INSTEP_OFFSET*offset.normalized().cross(launch.normalized())
	pending_shot=launch
	approach_left=SHOT_WINDOW

# A clearance can cross both feet within the duration of the plant.
# Stop it only where its path reaches the instep. A ball that has
# already gone past keeps rolling and cannot be kicked from behind.
func cushion_incoming(p:Vector2,dt:float):
	var velocity:Vector2=game.ball_velocity
	var ball:Vector2=game.ball_pos
	if (p-ball).dot(velocity)<=0.:
		cancel_play()
		return
	if p.distance_to(ball)>foot_reach:
		var hit:=Geometry2D.segment_intersects_circle(ball,ball+velocity*dt,p,foot_reach)
		if hit<0.:return
		var contact:=ball+velocity*dt*hit
		# A goal or side-line bounce must be resolved before a touch
		# outside the field. Leave that segment to the match integrator.
		if absf(contact.x)>game.HALF_WIDTH or absf(contact.y)>game.HALF_LENGTH:
			cancel_play()
			return
		game.ball_pos=contact
	game.ball_velocity=Vector2.ZERO
	cushioning=true

# Return true only on the tick that ends with the shoe striking the ball.
func finish_step(p:Vector2,dt:float)->bool:
	approach_left=maxf(0.,approach_left-dt)
	if approach_left<=0.:
		cancel_play()
		return false
	if receiver>=0:
		if p.distance_to(game.ball_pos)<=PASS_REACH+.01:release_pass()
		return false
	if game.ball_velocity.length()>CONTROL_SPEED:
		cushion_incoming(p,dt)
		if approach_left<=0.:return false
	if p.distance_to(game.ball_pos)>foot_reach+.01:
		plant=0.
		return false
	plant+=dt
	if plant<(.033 if from_dribble else .060):return false
	var strike:=pending_shot
	cancel_play()
	game.strike(strike)
	return true

func pass_ball():
	if approach_left>0.:return
	if not can_pass():
		game.life.notify("Lauf zuerst zum Ball.")
		return
	shorten_touch()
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
	game.contact_sound()
	game.cooldown=.35
	game.world.action_timer=.45

func tick(dt:float)->bool:
	keeper_start=slots[3]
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
	var shot_now:=approach_left>0. and finish_step(Vector2(offset.x,offset.z),dt)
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
				return false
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
				game.contact_sound()
				game.ai_cooldown=1.
				cancel_play()
		var distance:=target-slots[i]
		var speed:=2.8 if i<2 else (1.25 if i==3 else 2.2)
		slots[i]=slots[i].move_toward(target,speed*dt)
		# The keeper shuffles across the line facing the pitch.
		if i!=3 and distance.length()>.05: players[i].rotation.y=atan2(-distance.x,-distance.y)
		players[i].animate(dt,speed if distance.length()>.05 else 0.)
		place(i)
	return shot_now

# Ball-centre contact envelope at y=.23 for the two grounded trainers.
# Sweep relative to the keeper so a fast shot cannot skip a toe in one tick.
const TOE := Vector2(.15,.16)
const TOE_REACH := .196

func block_point(previous: Vector2, current: Vector2) -> Vector2:
	var start := previous - keeper_start
	var end := current - slots[3]
	if minf(start.y,end.y) > TOE.y + TOE_REACH: return Vector2.INF
	var first := INF
	for toe in [TOE, Vector2(-TOE.x, TOE.y)]:
		if start.distance_squared_to(toe) <= TOE_REACH * TOE_REACH: return previous
		if start.is_equal_approx(end): continue
		var t := Geometry2D.segment_intersects_circle(start, end, toe, TOE_REACH)
		if t >= 0.: first = minf(first, t)
	return previous.lerp(current, first) if is_finite(first) else Vector2.INF

func defend(previous:Vector2) -> void:
	var keeper:=slots[3]
	var hit:=block_point(previous,game.ball_pos)
	if not hit.is_finite():return
	if game.ball_velocity.y<0.:
		var side:=1. if hit.x>=keeper.x else -1.
		game.ball_pos=hit
		game.ball_velocity=Vector2(side*3.4,6.8)
		game.contact_sound()
		game.ai_cooldown=.48
		cancel_play()
		game.life.notify("Parade! Ziele in die Ecke.")
	elif game.ball_velocity.length()<2. and game.ai_cooldown<=0.:
		game.ball_velocity=(game.cpu_pos-game.ball_pos).normalized()*9.
		game.contact_sound()
		game.ai_cooldown=.6
		cancel_play()

func restore():
	for spectator in supporters:
		spectator[0].transform=spectator[1]
		spectator[2].visible=spectator[3]
	supporters.clear()
	if game.world.selected!=original: control(roles.find(original))
	game=null
