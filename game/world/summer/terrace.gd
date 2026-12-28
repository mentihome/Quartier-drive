extends RefCounted
## One metre triangles only on the earthworks. Sample exactly the same diagonal
## as the render and collision mesh. Outer edges interpolate the old 10 m grid.
const MIN_X := -70
const MIN_Z := -40
const SIZE := 60
# The third house is at z=-10. Keep the playing surface and the festival
# forecourt on the same cross-street without moving any source buildings.
const CENTER := Vector2(-45,-10)
const HALF := Vector2(7,11)
const GOAL := 2.25
const RUNOFF := HALF + Vector2(2,2)
const LEVEL := -2.0
const STAGE := Vector2(-31,1)
const TREE := Vector2(-25,-10)
const LANDING := Vector2(-23.5,-1)
var rows:Array[PackedFloat32Array]=[]

func build(source:Callable):
	rows.clear()
	for z in range(MIN_Z,MIN_Z+SIZE+1):
		var row:=PackedFloat32Array()
		for x in range(MIN_X,MIN_X+SIZE+1):
			var point:=Vector2(x,z)
			var distance:=((point-CENTER).abs()-RUNOFF).max(Vector2.ZERO)
			var blend:=1.-smoothstep(0.,1.,(distance/Vector2(15,14)).length())
			var y:=lerpf(source.call(x,z),LEVEL,blend)
			# A level apron includes the full ramp and both stage sizes.
			var patio:=((point-STAGE).abs()-Vector2(5,6)).max(Vector2.ZERO)
			y=lerpf(y,-1.25,1.-smoothstep(0.,1.,(patio/Vector2(2,4)).length()))
			var landing:=((point-LANDING).abs()-Vector2(3.5,2)).max(Vector2.ZERO)
			y=lerpf(y,source.call(LANDING.x,LANDING.y),1.-smoothstep(0.,3.,landing.length()))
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
