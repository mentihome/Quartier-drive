extends RefCounted
## Bake soft contact shading from the same world positions as the decoration.
## Alpha brushes are reused. The result is a single 8-bit texture on the GPU.
const ORIGIN:=Vector2(-56,-104)
const SIZE:=Vector2i(448,576)
const SCALE:=4.
var image:=Image.create(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
var brushes:Dictionary={}

func stamp(point:Vector3,radius:Vector2):
	var center:=Vector2i(((Vector2(point.x,point.z)-ORIGIN)*SCALE).round())
	var extent:=Vector2i((radius*SCALE).ceil())
	if not Rect2i(Vector2i.ZERO,SIZE).grow(16).has_point(center): return
	if not brushes.has(extent):
		var brush:=Image.create(2*extent.x+1,2*extent.y+1,false,Image.FORMAT_RGBA8)
		for y in brush.get_height():
			for x in brush.get_width():
				var offset:=Vector2(Vector2i(x,y)-extent)/Vector2(extent)
				brush.set_pixel(x,y,Color(1.,1.,1.,.51*(1.-smoothstep(.24,1.,offset.length()))))
		brushes[extent]=brush
	var src:Image=brushes[extent]
	image.blend_rect(src,Rect2i(Vector2i.ZERO,src.get_size()),center-extent)

func bake(world,kit):
	image.fill(Color.BLACK)
	for p in world.detail.market.GARDENS.values(): stamp(world._ground_point(p.x,p.y),Vector2(1.68,1.63))
	stamp(world._ground_point(-15.6,-71.6),Vector2(1.34,2.1))
	var footprints:={"shrub":Vector2(.94,.94),"parkBark":Vector2(4.8,4.5),"laneBark":Vector2(2.25,2.12),"RockA":Vector2(.6,.55),"RockB":Vector2(.5,.45),"RockC":Vector2(.58,.48)}
	for group in kit.groups_pending.values():
		if group[1]=="PicnicFir":
			for item in group[3]:
				var p:Vector3=item[0].origin
				stamp(p,Vector2(1.75,1.24))
				for side in [-1,1]:
					stamp(p+Vector3.BACK*side*.82,Vector2(1.59,.52))
					for x in [-.8,.8]:
						for z in [.39,.82]:
							stamp(p+Vector3(x,0,z*side),Vector2(.32,.32))
		if not footprints.has(group[1]): continue
		for item in group[3]: stamp(item[0].origin,footprints[group[1]])
	for key in ["CartEnamel","FireIron","SeatCane"]:
		for group in kit.groups_pending.values():
			if group[1]!=key: continue
			for item in group[3]:
				stamp(item[0].origin,Vector2(1.63,.94) if key=="CartEnamel" else Vector2(.94,.94))
	for site in [Vector3(-3.87,0,-82.425),Vector3(-3.87,0,-75.325)]:
		stamp(site,Vector2(3.2,1.59))
	for b in world.map_data.buildings:
		for i in b.points.size():
			var a:=Vector2(b.points[i][0],b.points[i][1])
			var end:=Vector2(b.points[i-1][0],b.points[i-1][1])
			if a.length()>128.: continue
			var count:=ceili(a.distance_to(end))
			for j in count:
				var p:=a.lerp(end,float(j)/count)
				stamp(Vector3(p.x,0,p.y),Vector2(1.75,1.75))
	image.convert(Image.FORMAT_R8)
	image.generate_mipmaps()
	var map:=ImageTexture.create_from_image(image)
	for key in kit.materials:
		if key.begins_with("meadow") or key.begins_with("gravel"):
			var mat:ShaderMaterial=kit.materials[key]
			mat.set_shader_parameter("contacts",map)
			mat.set_shader_parameter("contact_transform",Vector4(ORIGIN.x,ORIGIN.y,SCALE/SIZE.x,SCALE/SIZE.y))
