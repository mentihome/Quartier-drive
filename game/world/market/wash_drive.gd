extends RefCounted
## Low-speed entry along the residential road, across the junction and
## straight into the wash bay. The car countersteers its rear wheels in the tight turn.
const PIVOT:=.41
const RADIUS:=4.3
const LEAD:=4.36
const ANGLE:=PI*.5+.245
const ARC:=RADIUS*ANGLE
const LANE:=LEAD+ARC+2.50

static func pose(world,destination:Vector3,distance:float)->Transform3D:
	# Drive the steering pivot along the road, tangent to the bend and final bay.
	var curve:=clampf(distance-LEAD,0.,ARC)
	var angle:=curve/RADIUS
	var ahead:=Vector3(cos(angle),0.,sin(angle))
	var pivot:=destination-Vector3(PIVOT+minf(distance,LEAD),0.,0.)
	pivot+=Vector3(-sin(angle),0.,cos(angle)-1.)*RADIUS
	pivot-=ahead*maxf(0.,distance-LEAD-ARC)
	var centre:=pivot+ahead*PIVOT
	var tip:=centre+ahead*2.
	var tail:=centre-ahead*2.
	var slope:=atan2(world._height(tip.x,tip.z)-world._height(tail.x,tail.z),4.)
	var basis:=Basis(Vector3.UP,-angle)*Basis(Vector3.BACK,slope)
	var side:=centre+basis.z*.86
	var opposite:=centre-basis.z*.86
	var bank:=atan2(world._height(side.x,side.z)-world._height(opposite.x,opposite.z),1.72)
	# Level the body on the apron. The independent wheels absorb the
	# remaining crossfall without leaning the cabin against the reel.
	basis*=Basis(Vector3.RIGHT,-bank*lerpf(.44,1.,smoothstep(LEAD,LEAD+2.2,distance)))
	return Transform3D(basis,world._ground_point(centre.x,centre.z,.18))

static func wheels(car):
	var distance:float=car.left
	var curve:=clampf(distance-LEAD,0.,ARC)
	var steer:=smoothstep(LEAD-.4,LEAD+.4,distance)*(1.-smoothstep(LEAD+ARC-.4,LEAD+ARC+.4,distance))
	var lift:=lerpf(.18,.15,smoothstep(3.,5.,distance))
	car.shade.used=0
	car.shade.place(Vector3(0.,.017,0.),Basis.from_scale(Vector3(5.9,1.,3.28)),.79)
	for wheel:Node3D in car.wheels:
		# The four wheels steer about a common turn centre. Each tyre spins
		# through the actual length of its own concentric arc.
		var hub:=wheel.position
		var axle:=hub.x+PIVOT
		var radius:=Vector2(axle,RADIUS+hub.z)
		var roll:float=(distance+curve*(radius.length()/RADIUS-1.))/car.WHEEL
		var yaw:=atan2(axle,RADIUS+hub.z)*steer
		wheel.basis=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,roll)
		hub.y=car.WHEEL
		for i in 2:
			var point:Vector3=car.transform*hub
			hub.y+=car.world._height(point.x,point.z)+lift+car.WHEEL-point.y
		wheel.position=hub
		var foot:Vector3=hub-Vector3.UP*(car.WHEEL-.017)
		car.shade.place(foot,Basis(Vector3.UP,yaw)*Basis.from_scale(Vector3(1.,1.,.75)),.91)
