extends RefCounted

# 0.49 m left of the surveyed footway centre. The twelve lamp posts
# are decorative meshes, so they cannot be found by a physics sweep.
static func lane(z:float)->float:
	return -13.35-.0512*z

static func pass_by(point:Vector2,hub:Vector2)->Vector2:
	if hub.y>6. or hub.y< -51. or absf(point.y-hub.y)>6.8:return point
	var axis:=lane(point.y)
	if absf(point.x-axis)>3. or point.y>0. or point.y< -46.:return point
	# Give the wheels and the operator room without resetting any walk phase.
	var amount:=1.-smoothstep(2.7,6.8,absf(point.y-hub.y))
	var clear:=axis+1.29+.19*(point.x-axis)
	point.x=lerpf(point.x,maxf(point.x,clear),amount)
	return point

static func path()->Curve2D:
	var c:=Curve2D.new()
	c.bake_interval=.02
	c.add_point(Vector2(-1,10),Vector2.ZERO,Vector2(-3,0))
	c.add_point(Vector2(-10,10),Vector2(3,0),Vector2(-2.6,0))
	c.add_point(Vector2(lane(5.),5.),Vector2(-.14,2.7),Vector2(.85,-16.6))
	c.add_point(Vector2(lane(-46.),-46.),Vector2(-.85,16.6),Vector2(.21,-4.1))
	c.add_point(Vector2(-10.5,-54.9),Vector2(-.5,4),Vector2(.5,-4))
	c.add_point(Vector2(-9.6,-66),Vector2(0,4),Vector2(0,-4))
	c.add_point(Vector2(-10,-76),Vector2(0,3),Vector2(0,-4))
	c.add_point(Vector2(-15.6,-76),Vector2(0,-4))
	return c
