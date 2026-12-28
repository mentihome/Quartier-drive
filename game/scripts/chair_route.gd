extends RefCounted

# A short out-and-back trip from the story anchor. Choose a clear, gentle
# segment on the actual terrain. Never relocate the quest's home marker.
var home:Vector2
var point:Vector2
var end:Vector2
var returning:=false
var arrivals:=0
var yaw:=0.
var speed:=0.
var pause:=0.
var planned:=false
var rise := 0.
var grade := 0.
var angular_speed := 0.
var floor_query := PhysicsRayQueryParameters3D.new()

func _init(origin:Vector2) -> void:
	home=origin
	point=home
	end=home

func _plan(world) -> void:
	var space=world.get_world_3d().direct_space_state
	for i in 16:
		var direction:=Vector2.RIGHT.rotated(i*TAU/16.)
		var valid:=true
		for side in [-.42,0.,.42]:
			var start:Vector2=home+direction.orthogonal()*side
			var a:Vector3=world._ground_point(start.x,start.y,.42)
			for j in range(1,7):
				var p:=start+direction*j*.4
				var b:Vector3=world._ground_point(p.x,p.y,.42)
				var query:=PhysicsRayQueryParameters3D.create(a,b)
				query.exclude=[world.player.get_rid()]
				if absf(b.y-a.y)>.032 or not space.intersect_ray(query).is_empty():
					valid=false
					break
				a=b
			if not valid:break
		if valid:
			end=home+direction*2.4
			yaw=atan2(-direction.x,-direction.y)
			planned=true
			return
	pause=2.

func advance(actor:Node3D,world,dt:float) -> void:
	var target:=home if returning else end
	var before:=point
	var previous := yaw
	var already_planned := planned
	var player:Vector3=world.player.global_position
	var nearby:bool=world.life.zone=="outside" and point.distance_to(Vector2(player.x,player.z))<1.6
	if not planned and pause<=0:
		_plan(world)
	elif pause>0:
		pause-=dt
	elif planned and world.playing and actor.visible and not nearby:
		var delta:=target-point
		var heading:=atan2(-delta.x,-delta.y)
		yaw=rotate_toward(yaw,heading,dt*2.8)
		if absf(angle_difference(yaw,heading))<.03:
			point=point.move_toward(target,dt*.85)
			if point==target:
				arrivals+=1
				returning=not returning
				pause=.65
	speed=before.distance_to(point)/dt
	actor.position=world._ground_point(point.x,point.y,.76*actor.scale.y)
	actor.rotation.y=yaw
	angular_speed = angle_difference(previous, yaw) / dt if before == point and already_planned else 0.
	if actor.model and world.playing and actor.visible and (point != before or not is_zero_approx(angular_speed) or rise > 0.):
		_follow_surface(world, dt, actor.skeleton.global_basis.get_scale().x)

# The terrain sampler knows nothing about raised decking. Follow continuous
# solid surfaces under the axle and front casters without moving quest anchors.
func _follow_surface(world, dt: float, actor_scale: float) -> void:
	var surface: Vector3 = world._ground_point(point.x, point.y)
	var forward := Vector3.FORWARD.rotated(Vector3.UP, yaw)
	floor_query.exclude = [world.player.get_rid()]
	floor_query.collision_mask = 1
	var axle := _height_at(world, surface, rise)
	# A wheel starts climbing a lip before the axle reaches it. Probe the
	# leading tyre arc and compensate for its height above the bottom.
	var radius := .325 * actor_scale
	var reach := .36 * radius
	var lip := _height_at(world, surface + forward * reach, rise)
	# Extra samples only at the two ends of the small stage ramp.
	var steps = world.detail.stage_stairs
	var landing := false
	if is_instance_valid(steps):
		var offset: Vector3 = surface - steps.base
		landing = absf(offset.x + 1.69) < .575 and (absf(offset.z + 1.8) < .75 or absf(offset.z + 5.45) < .6)
	var wheelbase := .403 * actor_scale if landing else .32
	var front := surface + forward * wheelbase
	var tyre := lip - _arc_height(radius, reach)
	# A discrete arc sample can straddle the narrow end face on both
	# sides. Test the crest itself while a tyre can still touch it.
	var crest := Vector3.ZERO
	if landing:
		# The ramp ends just past the deck edge. On the way down the
		# rear tyre can still be resting on the first board at the bottom.
		crest = surface
		crest.z = steps.base.z - (1.81 if surface.z > steps.base.z - 3. else 5.43)
		crest.y = _height_at(world, crest, rise)
		var hub := surface - forward * (.016 * actor_scale)
		tyre = maxf(tyre, _support(crest, hub, radius))
	axle += clampf(tyre - axle, 0., .095 if landing else .045)
	rise = move_toward(rise, maxf(0., axle - surface.y), dt * (2.6 if landing else 1.85))
	var bow := _height_at(world, front, rise)
	if landing:
		# During a turn one caster may be on the ramp with the other on the deck.
		var side := forward.cross(Vector3.UP) * (.234 * actor_scale)
		for caster: Vector3 in [front + side, front - side]:
			bow = maxf(bow, _support(crest, caster, .08 * actor_scale))
			bow = maxf(bow, _height_at(world, caster, rise))
	var limit := 5.2 if landing else .95
	var grade_limit := .27 if landing else .22
	grade = move_toward(grade, clampf(atan2(bow - axle, wheelbase), -grade_limit, grade_limit), dt * limit)

func _support(crest: Vector3, hub: Vector3, radius: float) -> float:
	# Account for the tilted end face of the 85 mm ramp boards.
	var distance := maxf(0., absf(crest.z - hub.z) - .007)
	if distance >= radius: return -INF
	return crest.y - _arc_height(radius, distance)

func _arc_height(radius: float, distance: float) -> float:
	return radius - sqrt(radius * radius - distance * distance)

func _height_at(world, point_on_ground: Vector3, elevation: float) -> float:
	# A short look-up admits ramp seams but rejects tabletops and roofs.
	floor_query.from = point_on_ground + Vector3.UP * (elevation + .155)
	floor_query.to = point_on_ground - Vector3.UP * .26
	var hit: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(floor_query)
	# At the seam the end face of the ramp can mask the deck from
	# the ray. The boards are at 608 mm plus half their 40 mm thickness.
	var ground: float = hit.position.y if not hit.is_empty() and hit.normal.y >= .95 else point_on_ground.y
	var steps = world.detail.stage_stairs
	if is_instance_valid(steps):
		var offset: Vector3 = point_on_ground - steps.base
		if absf(offset.x) <= 2.5 and absf(offset.z) <= 1.8 and offset.y + elevation > .46:
			ground = maxf(ground, steps.base.y + .628)
	return ground
