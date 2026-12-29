extends Node
# Arcade football: player-controlled shooting, ball friction, CPU opponent,
# goals, match timer, and three distinct knockout rounds.
const Drive=preload("res://scripts/match_input.gd")
var drive:Drive
const MatchStrip=preload("res://scripts/match_strip.gd")
const Avatar=preload("res://scripts/neighbor_avatar.gd")
var life: Node
var world: Node3D
var arena: Node3D
var ball: MeshInstance3D
var opponent: Node3D
var active:=false
var drill:=""
var squad
var strip:MatchStrip
var fixture:Dictionary={}
var gate:=0
var struck:=false
const GATES=[Vector2(0,-2),Vector2(1.7,-5),Vector2(0,-8)]
const INSTRUCTIONS={
	"pass":"Pass · Lauf zum Ball und spiele ihn mit E zum Mitspieler.",
	"dribble":"Dribbling · Führe den Ball zwischen den gelben Pfosten hindurch.",
	"shoot":"Schuss · Ziele mit der Laufrichtung und schiesse mit E aufs Tor."
}
var tournament:=false
var round_index:=0
var ball_pos:=Vector2.ZERO
var ball_velocity:=Vector2.ZERO
var cpu_pos:=Vector2.ZERO
var goals:=0
var cpu_goals:=0
var timer:=90.0
const KICKOFF_WAIT:=2.5
const BALL_DRAG:=2.6
var kickoff_left:=0.
var cooldown:=0.0
var touch_cooldown:=0.0
var ai_cooldown:=0.0
var return_pos:=Vector3.ZERO
var return_heading:=0.0
var return_status:=""
const Site=preload("res://world/summer/terrace.gd")
const AWAY=Vector3(70,155,0)
const HOME=Vector3(Site.CENTER.x,Site.LEVEL,Site.CENTER.y)
const HALF_WIDTH=Site.HALF.x
const HALF_LENGTH=Site.HALF.y
const GOAL_WIDTH=Site.GOAL
var CENTER:=HOME
var return_pitch:=0.
var return_yaw:=0.

func setup(g:Node,w:Node3D) -> void:
	life=g
	world=w

func _box(p:Vector3,size:Vector3,col:Color,solid:=false) -> void:
	var m:=MeshInstance3D.new()
	var b:=BoxMesh.new()
	b.size=size
	m.mesh=b
	m.material_override=world._material(col)
	m.position=CENTER+p
	arena.add_child(m)
	if solid:
		var body:=StaticBody3D.new()
		body.position=m.position
		var collision:=CollisionShape3D.new()
		var sh:=BoxShape3D.new()
		sh.size=size
		collision.shape=sh
		body.add_child(collision)
		arena.add_child(body)

func start(is_tournament:bool,r:int,exercise:="",teams:=false) -> void:
	if active: return
	active=true
	drill=exercise
	tournament=is_tournament
	round_index=r
	goals=0
	cpu_goals=0
	timer=90 if drill=="" else 45
	return_pos=world.player.position
	return_heading=world.heading
	return_status=world.status.text
	arena=Node3D.new()
	world.add_child(arena)
	return_pitch=world.pitch
	return_yaw=world.avatar.rotation.y
	CENTER=AWAY if tournament else HOME
	if tournament:
		_build_away()
	else:
		world.detail.pitch()
		if life.marker: life.marker.hide()
		life.summer.signboard.hide()
		for n in world.npcs: n.label.hide()
	ball=MeshInstance3D.new()
	ball.mesh=preload("res://world/summer/football.tres")
	arena.add_child(ball)
	opponent=Avatar.new()
	opponent.setup({"shirt":"#ff9100","pants":"#343c47","hair":"#594330"})
	opponent.field_role="adult"+str((world.selected+1)%6) if drill=="pass" else "guest0"
	opponent.visiting=drill!="pass"
	arena.add_child(opponent)
	indicator(opponent,opponent.visiting)
	if drill!="":
		opponent.visible=drill=="pass"
		opponent.position=CENTER+Vector3(0,.76,-5)
		opponent.rotation.y=PI
		if drill=="dribble":
			for point in GATES:
				for side in [-1,1]:
					_box(Vector3(point.x+1.25*side,.36,point.y),Vector3(.16,.72,.16),Color.GOLD)
	fixture=life.summer.Cup.fixture(life.summer) if teams and tournament else {}
	if teams and drill=="":
		# Only this match instance. The world and story films share its mesh.
		var silhouette:=ShaderMaterial.new()
		silhouette.shader=preload("res://world/summer/ball_silhouette.gdshader")
		ball.material_overlay=silhouette
		squad=preload("res://scripts/training_team.gd").new()
		squad.setup(self)
		strip=MatchStrip.new()
		life.ui.add_child(strip)
		strip.setup(self)
		drive=Drive.new()
		life.ui.add_child(drive)
		drive.setup(self)
		life.hud.match_left=6.
	var shade:=preload("res://scripts/pitch_shade.gd").new()
	shade.setup(self)
	arena.add_child(shade)
	life.zone="football"
	life._refresh_visibility()
	world.heading=0
	world.pitch=-.38
	reset_positions()
	world.camera.position=world.player.position+Vector3(0,2,5)

func indicator(actor:Node3D,visiting:bool)->MeshInstance3D:
	var ring:=MeshInstance3D.new()
	var shape:=TorusMesh.new()
	shape.inner_radius=.37
	shape.outer_radius=.43
	shape.rings=24
	shape.ring_segments=6
	ring.mesh=shape
	ring.position.y=-.705
	ring.material_override=world._material(Color("#f04c28") if visiting else Color("#32e9e9"))
	actor.add_child(ring)
	return ring

func _build_away():
	world.status.text="NEIGHBORS  •  Trubschachen"
	_box(Vector3(0,-.2,0),Vector3(17,.4,26),Color("#51924d"),true)
	for side in [-1,1]:
		_box(Vector3(side*8.3,.55,0),Vector3(.25,1.1,25),Color("#374e4f"),true)
		_box(Vector3(0,.55,side*12.9),Vector3(17,1.1,.25),Color("#374e4f"),true)

func reset_positions() -> void:
	if squad: squad.reset()
	gate=0
	struck=false
	ball_pos=Vector2.ZERO
	ball_velocity=Vector2.ZERO
	cpu_pos=Vector2(0,-4)
	world.player.position=CENTER+Vector3(0,.9,4)
	world.avatar.rotation.y=0.
	world.player.velocity=Vector3.ZERO
	cooldown=.5
	# Give every 3v3 kick-off the same short reading time. Otherwise the
	# home side can already lose possession while reading the controls.
	kickoff_left=KICKOFF_WAIT if squad else 0.
	if kickoff_left>0:
		opponent.position=CENTER+Vector3(cpu_pos.x,.76,cpu_pos.y)
		opponent.rotation.y=PI
		squad.cursor.position=CENTER+Vector3(0,.074,4)
	touch_cooldown=0.
	ai_cooldown=1.0
	_move_ball(0.0)

func title_text() -> String:
	if drill!="":
		var progress:="" if drill!="dribble" else "  %d/3" % gate
		return INSTRUCTIONS[drill]+progress+"  ·  %d s" % ceili(timer)
	if not fixture.is_empty():
		return "%s · FC  %d : %d  %s · %d s"%[fixture.title,goals,cpu_goals,fixture.name,ceili(timer)]
	var team:String=["Tal-Kicker","Dorf-Elf","Emmental-Freunde"][clampi(round_index,0,2)] if tournament else ("Tal-Kicker 3v3" if squad else "Nachbar")
	if squad: return "Quartier-FC   %d  :  %d   Tal-Kicker     ·     %d s"%[goals,cpu_goals,ceili(timer)]
	return ("Trubschachen · "+["Vorrunde","Halbfinal","Final"][clampi(round_index,0,2)] if tournament else "Quartier-Fussball")+"  |  DU "+str(goals)+" : "+str(cpu_goals)+" "+team+"  |  "+str(ceili(timer))+" s"

func kick(hold_seconds:=0.) -> void:
	if not active or cooldown>0 or (squad and squad.approach_left>0.): return
	var p:=Vector2(world.player.position.x-CENTER.x,world.player.position.z-CENTER.z)
	var distance:=p.distance_to(ball_pos)
	if distance>1.65:
		life.notify("Gehe näher zum Ball.")
		return
	if drill=="dribble":
		life.notify("Führe den Ball mit kurzen Schritten.")
		return
	if drive and drive.pressing():drive.cancel()
	var pace:=8. if drill=="pass" else 12.5
	if squad:
		pace+=6.*smoothstep(.1,Drive.WIND_UP,hold_seconds)
	var launch:=direction(p)*pace
	if squad:
		var offset:=ball_pos-p
		var fast:bool=squad.carry_direction.is_zero_approx() and ball_velocity.length()>squad.CONTROL_SPEED
		if fast and (offset.dot(ball_velocity)>=0. or distance<squad.SHOT_REACH):
			return
		if fast or distance>squad.SHOT_REACH+squad.INSTEP_OFFSET:
			squad.queue_shot(launch,offset)
			return
		squad.cancel_play()
	strike(launch)

func contact_sound(carry:=false):
	world.sound.touch(CENTER+Vector3(ball_pos.x,.22,ball_pos.y),ball_velocity.length(),carry)

func strike(launch:Vector2):
	struck=true
	ball_velocity=launch
	contact_sound()
	world.action_timer=.5
	cooldown=.45
	ai_cooldown=maxf(ai_cooldown,.45)

func direction(p:Vector2)->Vector2:
	var distance:=p.distance_to(ball_pos)
	var face:=Vector3(0,0,-1).rotated(Vector3.UP,world.avatar.rotation.y)
	var dir:=Vector2(face.x,face.z).normalized()
	if distance>.25:
		var radial:Vector2=(ball_pos-p).normalized()
		dir=(dir*.7+radial*.3).normalized()
	# Slight goal assist only when already facing the correct half.
	if dir.y<-.5:
		dir=(dir*.65+(Vector2(0,-HALF_LENGTH)-ball_pos).normalized()*.35).normalized()
	return dir

func tick(delta:float) -> void:
	if not active: return
	# Use the same playing rectangle as the chalk lines, with a short run-off.
	var offset:Vector3=world.player.position-CENTER
	world.player.position.x=CENTER.x+clampf(offset.x,-HALF_WIDTH-.55,HALF_WIDTH+.55)
	world.player.position.z=CENTER.z+clampf(offset.z,-HALF_LENGTH-.55,HALF_LENGTH+.55)
	# Waiting is bounded so a passive player can still lose the match.
	if kickoff_left>0.:
		var moving:=Vector2(world.player.velocity.x,world.player.velocity.z).length_squared()>.001
		kickoff_left=0. if moving or not ball_velocity.is_zero_approx() else maxf(0.,kickoff_left-delta)
		if kickoff_left>0.:
			var at:Vector3=world.player.position-CENTER
			squad.cursor.position=CENTER+Vector3(at.x,.074,at.z)
			return
	timer=maxf(0,timer-delta)
	cooldown=maxf(0,cooldown-delta)
	touch_cooldown=maxf(0,touch_cooldown-delta)
	ai_cooldown=maxf(0,ai_cooldown-delta)
	var p:=Vector2(world.player.position.x-CENTER.x,world.player.position.z-CENTER.z)
	if drill=="dribble" and p.distance_to(ball_pos)<.95:
		var speed:=Vector2(world.player.velocity.x,world.player.velocity.z)
		ball_velocity=speed+(p+speed.normalized()*.58-ball_pos)*5.0
		contact_sound(true)
	# Keep the legacy single-opponent nudge separate from team play.
	if squad:
		squad.dribble(p,delta)
	elif drill=="" and p.distance_to(ball_pos)<.78 and cooldown<=0 and touch_cooldown<=0 and Vector2(world.player.velocity.x,world.player.velocity.z).length()>.5:
		ball_velocity=Vector2(world.player.velocity.x,world.player.velocity.z)*.75
		contact_sound(true)
		# A soft touch must not swallow a deliberate shot or pass.
		touch_cooldown=.12
	if drill!="":
		_train(p,delta)
		return
	var just_struck:bool=squad!=null and squad.tick(delta)
	var target:=ball_pos
	var to_ball:=target-cpu_pos
	var cpu_speed:=2.45+float(round_index)*.38
	if not fixture.is_empty():
		cpu_speed=[3.55,3.05,2.7][fixture.rival]
	if to_ball.length()>.60:
		cpu_pos+=to_ball.normalized()*minf(cpu_speed*delta,to_ball.length())
	cpu_pos.x=clampf(cpu_pos.x,-6.8,6.8)
	cpu_pos.y=clampf(cpu_pos.y,-10.8,10.8)
	opponent.position=CENTER+Vector3(cpu_pos.x,.76,cpu_pos.y)
	if to_ball.length()>.05:
		opponent.rotation.y=atan2(-to_ball.x,-to_ball.y)
	opponent.animate(delta,cpu_speed if to_ball.length()>.6 else 0.0)
	if cpu_pos.distance_to(ball_pos)<.95 and ai_cooldown<=0:
		if squad:squad.cancel_play()
		var aim:=Vector2(sin(Time.get_ticks_msec()*.002)*1.6,HALF_LENGTH+.5)
		ball_velocity=(aim-ball_pos).normalized()*(7.5+round_index*.8)
		contact_sound()
		ai_cooldown=1.15
	var previous:=ball_pos
	# The final step has just reached the ball. The impulse belongs to
	# the end of this physics tick, not to the full interval just elapsed.
	if not just_struck:
		ball_pos+=ball_velocity*delta
		if squad: squad.defend(previous)
		ball_velocity=ball_velocity.move_toward(Vector2.ZERO,BALL_DRAG*delta)
	if absf(ball_pos.x)>HALF_WIDTH:
		ball_pos.x=clampf(ball_pos.x,-HALF_WIDTH,HALF_WIDTH)
		ball_velocity.x*=-.65
	if ball_pos.y<-HALF_LENGTH:
		if _inside_goal(previous):
			goals+=1
			if goals>=3: finish(true); return
			reset_positions()
		else:
			ball_pos.y=-HALF_LENGTH
			ball_velocity.y=absf(ball_velocity.y)*.65
	elif ball_pos.y>HALF_LENGTH:
		if _inside_goal(previous):
			cpu_goals+=1
			if cpu_goals>=3: finish(false); return
			reset_positions()
		else:
			ball_pos.y=HALF_LENGTH
			ball_velocity.y=-absf(ball_velocity.y)*.65
	_move_ball(0. if just_struck else delta)
	if timer<=0:
		if goals==cpu_goals and squad and life.summer.current()[0]=="M06":
			abandon()
			life.match_finished(false,false,true)
		elif goals==cpu_goals: timer=30.0
		else: finish(goals>cpu_goals)

# Evaluate at the goal line, not at the end of the simulation step.
func _inside_goal(previous:Vector2) -> bool:
	var dz:=ball_pos.y-previous.y
	var fraction:=clampf((signf(ball_pos.y)*HALF_LENGTH-previous.y)/dz,0.,1.) if absf(dz)>.00001 else 1.
	return absf(lerpf(previous.x,ball_pos.x,fraction))<GOAL_WIDTH-.22

func _train(player_pos:Vector2,delta:float) -> void:
	var previous:=ball_pos
	ball_pos+=ball_velocity*delta
	ball_velocity=ball_velocity.move_toward(Vector2.ZERO,BALL_DRAG*delta)
	_move_ball(delta)
	var complete:=false
	match drill:
		"pass":
			complete=struck and ball_pos.distance_to(Vector2(0,-5))<.85
		"shoot":
			complete=struck and ball_pos.y < -HALF_LENGTH and _inside_goal(previous)
		"dribble":
			var point:Vector2=GATES[gate]
			if previous.y>=point.y and ball_pos.y<point.y:
				if absf(ball_pos.x-point.x)<1.25 and player_pos.distance_to(ball_pos)<1.3:
					gate+=1
					complete=gate==GATES.size()
				else:
					life.notify("Am Tor vorbei. Geh mit dem Ball zurück oder starte neu.")
	if complete:
		var result:=drill
		abandon()
		life.summer.skill(result)
		life.notify(life.activity.names[result]+" geschafft!")
	elif timer<=0 or absf(ball_pos.x)>HALF_WIDTH or absf(ball_pos.y)>HALF_LENGTH:
		reset_positions()
		timer=45
		life.notify("Noch ein Versuch · Richte dich vor dem Ball zum Ziel aus.")

func _move_ball(delta:float) -> void:
	ball.position=CENTER+Vector3(ball_pos.x,.23,ball_pos.y)
	if ball_velocity.length()>.1:
		ball.rotate_x(ball_velocity.y*delta/.22)
		ball.rotate_z(-ball_velocity.x*delta/.22)

func finish(won:bool) -> void:
	if not active: return
	var played:=fixture
	var friendly:=not tournament and squad!=null
	abandon()
	life.match_finished(won,tournament,false,played,friendly)

func abandon() -> void:
	if not active: return
	if squad:
		drive.close()
		drive=null
		strip.close()
		strip=null
		squad.restore()
		squad=null
	active=false
	kickoff_left=0.
	fixture={}
	drill=""
	arena.queue_free()
	world.player.position=return_pos
	world.player.velocity=Vector3.ZERO
	world.heading=return_heading
	world.status.text=return_status
	world.pitch=return_pitch
	world.avatar.rotation.y=return_yaw
	world.camera.position=world.player.position+Vector3(0,2,3)
	life.zone="outside"
	if not tournament:
		for n in world.npcs: n.label.show()
		life.summer.signboard.show()
		world.detail.field_score.text="FC   %d : %d   GÄSTE"%[goals,cpu_goals]
	life.summer.refresh()
	world._update_camera(1.)
