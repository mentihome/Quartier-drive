extends RefCounted
## Fictional meadow in the playable map only. Match specific non-mission shells
## by footprint, never by array index. Keep the four homes and every door.
const MEADOW := [Vector2(-20.34,-97.79),Vector2(-21.11,-91.96),Vector2(-33.59,-70.4),Vector2(-23.79,-32.16)]
static func apply(data:Dictionary):
	if "survey-layout" in OS.get_cmdline_user_args(): return
	for b in data.get("buildings",[]).duplicate():
		var center:=Vector2.ZERO
		for point in b.points:
			center+=Vector2(point[0],point[1])
		center/=b.points.size()
		for site in MEADOW:
			if center.distance_to(site)<.02:
				data.buildings.erase(b)
				break
	# The survey also serves two driveways across the fictional meadow. End
	# them before the pasture. Preserve both outer roads and the junction to
	# the four garages. Apply only when both split vertices match this map.
	for road in data.get("roads",[]).duplicate():
		var pts:Array=road.points
		var first:Array=pts.front()
		if road.type=="service" and first==[-34.54,-102.24]:
			road.points=pts.slice(0,4)
			road.width=2.4
		if road.type!="residential": continue
		var fork:=pts.find([-12.59,-84.86])
		var edge:=pts.find([-54.47,-47.28])
		if fork<1 or edge<=fork or edge>=pts.size()-1: continue
		var west:Dictionary=road.duplicate()
		west.points=pts.slice(edge)
		data.roads.append(west)
		road.points=pts.slice(0,fork+1)
