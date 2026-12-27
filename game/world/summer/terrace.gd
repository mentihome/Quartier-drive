extends RefCounted
## One metre triangles only on the earthworks. Sample exactly the same diagonal
## as the render and collision mesh. Outer edges interpolate the old 10 m grid.
const MIN_X := -60
const MIN_Z := 0
const SIZE := 50
const CENTER := Vector2(-35,26)
const RUNOFF := Vector2(8,6)
const LEVEL := -4.65
var rows:Array[PackedFloat32Array]=[]

func build(source:Callable):
	rows.clear()
	for z in range(MIN_Z,MIN_Z+SIZE+1):
		var row:=PackedFloat32Array()
		for x in range(MIN_X,MIN_X+SIZE+1):
			var point:=Vector2(x,z)
			var distance:=((point-CENTER).abs()-RUNOFF).max(Vector2.ZERO)
			var blend:=1.-smoothstep(0.,1.,(distance/Vector2(16,14)).length())
			var y:=lerpf(source.call(x,z),LEVEL,blend)
			var patio:=((point-Vector2(-31,14)).abs()-Vector2(3,3)).max(Vector2.ZERO)
			y=lerpf(y,-1.95,1.-smoothstep(0.,1.,(patio/Vector2(7,3)).length()))
			# Grade the footpath continuously from the turning area to the apron.
			var near:=Geometry2D.get_closest_point_to_segment(point,Vector2(-23.5,13),Vector2(-30,20))
			var amount:=1.-smoothstep(1.,4.,near.distance_to(point))
			var along:=(near.y-13.)/7.
			if z<20:
				y=lerpf(y,lerpf(source.call(-23.5,13),LEVEL,along),amount*smoothstep(9.,13.,z))
			# Preserve the 2.4 m independent trip, both wheel tracks and the
			# turning circle. Blend beyond the level landing, before the run-off.
			var landing:=((point-Vector2(-23,13)).abs()-Vector2(3,2)).max(Vector2.ZERO)
			var apron:=1.-smoothstep(0.,3.5,landing.length())
			y=lerpf(y,source.call(-23.5,13),apron)
			row.append(y)
		rows.append(row)

func contains(x:float,z:float) -> bool:
	return x>=MIN_X and z>=MIN_Z and x<MIN_X+SIZE and z<MIN_Z+SIZE

func sample(x:float,z:float) -> float:
	var i:=floori(x)-MIN_X
	var j:=floori(z)-MIN_Z
	var u:=x-floorf(x)
	var v:=z-floorf(z)
	var b:=rows[j][i+1]
	var c:=rows[j+1][i]
	if u+v<=1.:
		return rows[j][i]*(1.-u-v)+b*u+c*v
	return rows[j+1][i+1]*(u+v-1.)+c*(1.-u)+b*(1.-v)
