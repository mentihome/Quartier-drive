extends RefCounted

# Both Blender exports use the root as their pivot, one material per mesh.
static func prepare(kit):
	for species in ["park","lane"]:
		var packed:PackedScene=preload("res://world/oak/oak.glb") if species=="park" else preload("res://world/oak/grove.glb")
		var tree:=packed.instantiate()
		for part in ["Bark","Oak"]:
			kit.meshes[species+part]=tree.get_node(part).mesh
		tree.free()
	var leaves:=ShaderMaterial.new()
	leaves.shader=preload("res://world/oak/canopy.gdshader")
	leaves.set_shader_parameter("leaves",preload("res://world/oak/leaves.png"))
	var bark:=StandardMaterial3D.new()
	bark.albedo_texture=preload("res://world/oak/oak_color_1k.jpg")
	bark.roughness_texture=preload("res://world/oak/oak_roughness_1k.jpg")
	bark.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
	bark.normal_enabled=true
	bark.normal_texture=preload("res://world/oak/oak_normal_1k.jpg")
	bark.uv1_scale=Vector3(1.,.32,1.)
	var trunk:=ShaderMaterial.new()
	trunk.shader=preload("res://world/oak/moss.gdshader")
	trunk.set_shader_parameter("bark",bark.albedo_texture)
	trunk.set_shader_parameter("normal_tex",bark.normal_texture)
	trunk.set_shader_parameter("rough",bark.roughness_texture)
	trunk.set_shader_parameter("cavities",preload("res://world/oak/oak_ao_1k.jpg"))
	trunk.set_shader_parameter("moss",kit.DATA.meadow)
	kit.tree_materials={"crown":leaves,"rind":bark,"park_rind":trunk}

static func plant(kit,site:Vector2,ground:Vector3,height:float,copper:=false):
	var large:=site==preload("res://world/summer/terrace.gd").TREE
	var variation:=sin(site.x*42.+site.y*13.)
	var spin:=Basis(Vector3.UP,variation*PI)
	var size:=Vector3(.76+.08*variation,1.,.82)*height/9.3
	if large:
		size=Vector3(1.05,1.08,1.05)
		var lower:=preload("res://world/oak/Lower.glb").instantiate()
		var shoots:=ShaderMaterial.new()
		shoots.shader=preload("res://world/oak/shoots.gdshader")
		kit.tree_materials["shoots"]=shoots
		for part in lower.get_children():
			var limb:=String(part.name)=="Limbs"
			var key:=String(part.name)
			kit.meshes[key]=part.mesh
			kit.piece(ground,Vector3.ONE,Color.WHITE,"park_rind" if limb else "shoots",Basis.IDENTITY,key,34 if limb else 24)
		lower.free()
	var species:="park" if large else "lane"
	var tint:=Color("#fff6ce").lerp(Color("#bdd28d"),.37+variation*.3)
	if copper: tint=Color("#9b675f")
	var pivot:=ground-Vector3.UP*.15
	kit.piece(pivot,size,Color.WHITE,"park_rind" if large else "rind",spin,species+"Bark",190)
	kit.piece(pivot,size,tint,"crown",spin,species+"Oak",190)

# Three planes per tree at the forest edge. These are Blender bakes of the
# same assets, not a background panorama. Each instance follows the slope.
static func forest(kit):
	kit.meshes["edge"]=crossed_planes(1.21,1.16,1.4)
	# Blender camera centre 5 m, orthographic span 14 m, pine height 12.3 m.
	kit.meshes["fir"]=crossed_planes(1.13,.957,1.13)
	var maps:={
		"wide":preload("res://world/oak/oak_view.png"),
		"upright":preload("res://world/oak/grove_view.png"),
		"pine":preload("res://world/oak/pine_view.png"),
		"spire":preload("res://world/oak/spire_view.png")
	}
	for kind in maps:
		var m:=ShaderMaterial.new()
		m.shader=preload("res://world/oak/edge.gdshader")
		m.set_shader_parameter("silhouette",maps[kind])
		kit.tree_materials[kind]=m

static func crossed_planes(width:float,top:float,height:float)->ArrayMesh:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for angle in [0.,PI/3.,2.*PI/3.]:
		var across:=Vector3.RIGHT.rotated(Vector3.UP,angle)
		for uv in [Vector2.ZERO,Vector2.DOWN,Vector2.RIGHT,Vector2.RIGHT,Vector2.DOWN,Vector2.ONE]:
			st.set_uv(uv)
			st.set_normal(Vector3.UP)
			st.add_vertex(across*(uv.x-.5)*width+Vector3.UP*(top-height*uv.y))
	return st.commit()
