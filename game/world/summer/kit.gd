extends Node3D
# Reuse meshes and group repeated details spatially for frustum and distance culling.
const SURFACE = preload("res://world/summer/surface.gdshader")
const DATA = {
	"lime":preload("res://world/summer/lime.png"),
	"meadow":preload("res://world/summer/meadow.png"),
	"timber":preload("res://world/summer/timber.png"),
	"gravel":preload("res://world/summer/gravel.png"),
	"clay":preload("res://world/summer/clay.png")
}
var materials := {}
var tree_materials := {}
var groups_pending := {}
var meshes := {}
var batches := []
var quality := 1
var lights := []

func _init():
	var sphere := SphereMesh.new()
	sphere.radial_segments = 8
	sphere.rings = 4
	var trunk := CylinderMesh.new()
	trunk.radial_segments = 10
	trunk.top_radius = .34
	trunk.height = 1
	var pine := CylinderMesh.new()
	pine.radial_segments = 9
	pine.top_radius = 0
	pine.height = 1
	meshes = {"box":BoxMesh.new(), "round":sphere, "pine":pine, "trunk":trunk}

func material(kind:String, color:Color = Color.WHITE) -> ShaderMaterial:
	var key := kind + color.to_html()
	if materials.has(key): return materials[key]
	var m := ShaderMaterial.new()
	if kind in ["gravel_lane","gravel_pavers","gravel_stand"]:
		m.shader=preload("res://world/homes/lane.gdshader") if kind=="gravel_lane" else preload("res://world/summer/pavers.gdshader")
		m.set_shader_parameter("aggregate",DATA.gravel)
		if kind in ["gravel_pavers","gravel_stand"]:
			m.set_shader_parameter("stone_color",preload("res://world/stone/rock023_alb_ht.png"))
			m.set_shader_parameter("stone_normal",preload("res://world/stone/rock023_nrm_rgh.png"))
		materials[key]=m
		return m
	if kind=="garage_fir":
		m.shader=preload("res://world/homes/boards.gdshader")
		m.set_shader_parameter("garage",true)
		m.set_shader_parameter("wood",preload("res://world/homes/fir_colour.png"))
		m.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
		materials[key]=m
		return m
	if kind=="reflective":
		m.shader=preload("res://world/homes/reflection.gdshader")
		materials[key]=m
		return m
	if kind in ["glass_house","glass_porch"]:
		m.shader=preload("res://world/homes/pane.gdshader")
		m.set_shader_parameter("terrace",kind=="glass_porch")
		materials[key]=m
		return m
	m.shader = SURFACE
	var texture_name := kind if DATA.has(kind) else "lime"
	if kind=="bark": texture_name="timber"
	if kind in ["leaf","grass"]: texture_name = "meadow"
	m.set_shader_parameter("surface_data",DATA[texture_name])
	m.set_shader_parameter("tint",color)
	m.set_shader_parameter("glass",kind=="glass")
	m.set_shader_parameter("boards",kind=="timber")
	m.set_shader_parameter("bark",kind=="bark")
	m.set_shader_parameter("lawn",kind=="meadow")
	if kind=="meadow":
		m.set_shader_parameter("sward",preload("res://world/oak/ground037_alb_ht.png"))
		m.set_shader_parameter("sward_normal",preload("res://world/oak/ground037_nrm_rgh.png"))
	m.set_shader_parameter("roof",kind=="clay")
	m.set_shader_parameter("windy",kind in ["grass","leaf"])
	m.set_shader_parameter("frequency",.31 if kind=="meadow" else .5)
	materials[key] = m
	return m

func piece(p:Vector3, size:Vector3, color:Color, kind:="lime", rot:=Basis.IDENTITY, shape:="box", reach:=65):
	# The existing 2.70 m footway and 2.25 m cross streets share the
	# same 23 mm surface. Leave kerbs, paths and concrete foundations alone.
	if kind=="gravel" and shape=="box" and is_equal_approx(size.y,.023) and (is_equal_approx(size.x,2.7) or is_equal_approx(size.x,2.25)):
		kind="gravel_lane"
	var span:=128. if reach>380 else (13. if shape in ["tuft","bough","bloom"] else 32.)
	var cell := Vector2i(floori(p.x/span),floori(p.z/span))
	var key := str([cell,kind,shape,reach])
	if not groups_pending.has(key):
		groups_pending[key] = [kind,shape,reach,[]]
	groups_pending[key][3].append([Transform3D(rot.scaled_local(size),p),color.srgb_to_linear()])

func bar(a:Vector3,b:Vector3,width:float,color:Color,kind:="timber",reach:=65):
	if a.is_equal_approx(b): return
	var dir := (b-a).normalized()
	var side := Vector3.FORWARD if absf(dir.y)>.98 else Vector3.UP
	var rot := Basis.looking_at(dir,side)
	piece((a+b)*.5,Vector3(width,width,a.distance_to(b)),color,kind,rot,"box",reach)

func flush():
	for group in groups_pending.values():
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.use_colors = true
		mm.mesh = meshes[group[1]]
		mm.instance_count = group[3].size()
		# Mobile draws a prefix. Interleave the route segments and root clusters
		# without disturbing any gameplay RNG or splitting the MultiMesh.
		if group[1] in ["DuskVerge","DuskOxeye"]:
			var order:=RandomNumberGenerator.new()
			order.seed=88241
			var instances:Array=group[3]
			for n in range(instances.size()-1,0,-1):
				var other:=order.randi_range(0,n)
				var previous=instances[n]
				instances[n]=instances[other]
				instances[other]=previous
		for i in mm.instance_count:
			mm.set_instance_transform(i,group[3][i][0])
			mm.set_instance_color(i,group[3][i][1])
		var node := MultiMeshInstance3D.new()
		node.multimesh = mm
		node.material_override = tree_materials[group[0]] if tree_materials.has(group[0]) else material(group[0])
		if group[0] in ["grass","bulb","webbing","porch_glass","CartGlass","FireCoal"] or group[1] in ["DuskVerge","DuskOxeye","DuskPane","DuskFlame","Flush","ShowNet","bloom","pantiles","EmmeTiles","EmmeUpperSlats"] or group[2]>300:
			node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(node)
		batches.append([node,group[2],group[1]])
	groups_pending.clear()
	set_quality(quality)

func set_quality(level:int):
	quality = level
	# Keep the same foliage geometry, alpha cutout and wind at every level.
	# Use trilinear filtering on the low preset without changing the renderer.
	if tree_materials.has("crown"):
		var crown:ShaderMaterial=tree_materials.crown
		var target:=preload("res://world/oak/canopy_mobile.gdshader") if level==0 else preload("res://world/oak/canopy.gdshader")
		if crown.shader!=target:
			crown.shader=target
			crown.set_shader_parameter("leaves",preload("res://world/oak/leaves.png"))
	for item in batches:
		# Shadow the row with its solid shell, never with thousands of individual tiles.
		if item[2] in ["EmmeClay","EmmeRender","EmmeRearRender","EmmeTallPanel","EmmeTallRender","EmmeTallTrim","EmmeUpperMasonry","EmmeCedar","EmmeRearCedar","EmmeTallCedar","EmmeUpperCedar"]:
			item[0].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_DOUBLE_SIDED if level>0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item[2] in ["ShowNet","ShowChrome","ShowRubber","Limbs","Flush","Trunk0","Trunk1","Sprays0","Sprays1","parkOak","parkBark","laneOak","laneBark"]:
			item[0].lod_bias=[.25,.65,1.][level]
		if item[2] in ["DuskPane","Flush","pantiles","EmmeTiles","EmmeUpperSlats","SeatWeave","JumpMark","CartFlute","PendantCane","Rivet"]: item[0].visible=level>0
		var reach:float=item[1]*[.55,1.,1.5][level] if item[1]<400 else item[1]
		# Keep the solid hedge behind the expensive leaf sprays.
		if item[2] in ["Fescue","Sedge","Privet","Salvia","Hydrangea"]:
			item[0].lod_bias=[.22,.5,.85][level]
			if item[2] in ["Sedge","Fescue","Privet"]: item[0].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item[2] in ["CartRose","CartTrim","Porch","Linen","Sage"]:
			item[0].lod_bias=[.23,.5,.92][level]
			item[0].visible=level>0 or item[2] in ["CartTrim","Porch"]
			if item[2] in ["Sage","CartRose"]:item[0].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item[2] in ["SeatLinen","SeatOchre"]:item[0].visible=level==0
		if item[2]=="Mophead":
			var spray:MultiMeshInstance3D=item[0]
			spray.multimesh.mesh=meshes.Hydrangea if level==0 else meshes.Mophead
			spray.material_override=material("leaf") if level==0 else tree_materials.Mophead
			spray.lod_bias=[.22,.45,.8][level]
			spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if item[2]=="bough": reach=minf(reach,[17.,32.,54.][level])
		if item[2]=="bloom": reach=minf(reach,[12.,25.,44.][level])
		item[0].visibility_range_end = reach
		item[0].visibility_range_end_margin = 2.
		if item[2] in ["DuskOxeye","DuskVerge","tuft","bough","bloom","Fescue"]:
			# The solid shrub directly behind each moving leaf spray already
			# casts the hedge silhouette. Keep the individual leaves visible.
			if item[2]=="bough": item[0].cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var mm:MultiMesh=item[0].multimesh
			mm.visible_instance_count=ceili(mm.instance_count*[.44,.78,1.][level])

func light(p:Vector3, radius:float, color:=Color("#ffbb69")) -> OmniLight3D:
	var lamp := OmniLight3D.new()
	lamp.position = p
	lamp.light_color = color
	lamp.omni_range = radius
	lamp.distance_fade_enabled = true
	lamp.distance_fade_begin = 32
	lamp.distance_fade_length = 10
	add_child(lamp)
	lights.append(lamp)
	return lamp
