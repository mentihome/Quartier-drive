extends RefCounted

static func path()->Curve2D:
	var c:=Curve2D.new()
	c.bake_interval=.02
	c.add_point(Vector2(-1,10),Vector2.ZERO,Vector2(-3,0))
	c.add_point(Vector2(-10,10),Vector2(3,0),Vector2(-2.6,0))
	c.add_point(Vector2(-14.86,5),Vector2(0,2.7),Vector2(0,-3))
	c.add_point(Vector2(-14.86,-9),Vector2(0,4),Vector2(0,-5))
	c.add_point(Vector2(-13.87,-22),Vector2(0,5),Vector2(0,-3))
	c.add_point(Vector2(-13.87,-27),Vector2(0,1.5),Vector2(0,-4))
	c.add_point(Vector2(-12.65,-37),Vector2(0,4),Vector2(0,-3))
	c.add_point(Vector2(-12.65,-43),Vector2(0,2),Vector2(0,-3))
	c.add_point(Vector2(-10.5,-54.9),Vector2(-.5,4),Vector2(.5,-4))
	c.add_point(Vector2(-9.6,-66),Vector2(0,4),Vector2(0,-4))
	c.add_point(Vector2(-10,-76),Vector2(0,3),Vector2(0,-4))
	c.add_point(Vector2(-15.6,-76),Vector2(0,-4))
	return c
