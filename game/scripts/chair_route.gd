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
	var front := surface + forward * .32
	floor_query.exclude = [world.player.get_rid()]
	floor_query.collision_mask = 1
	var axle := _height_at(world, surface, rise)
	# A wheel starts climbing a lip before the axle reaches it. Probe the
	# leading tyre arc and compensate for its height above the bottom.
	var radius := .325 * actor_scale
	var reach := .36 * radius
	var lip := _height_at(world, surface + forward * reach, rise)
	var tyre := lip - (radius - sqrt(radius * radius - reach * reach))
	axle += clampf(tyre - axle, 0., .045)
	rise = move_toward(rise, maxf(0., axle - surface.y), dt * 1.85)
	var bow := _height_at(world, front, rise)
	grade = move_toward(grade, clampf(atan2(bow - axle, .32), -.22, .22), dt * .95)

func _height_at(world, point_on_ground: Vector3, elevation: float) -> float:
	# A short look-up admits ramp seams but rejects tabletops and roofs.
	floor_query.from = point_on_ground + Vector3.UP * (elevation + .155)
	floor_query.to = point_on_ground - Vector3.UP * .26
	var hit: Dictionary = world.get_world_3d().direct_space_state.intersect_ray(floor_query)
	if hit.is_empty() or hit.normal.y < .95:
		return point_on_ground.y
	return hit.position.y
