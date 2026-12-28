extends RefCounted
## One multi-mesh instance passes from scoop to seller to visitor. The visitor
## uses the same carrying and departure code as at the apple stand.
const FLAVOURS:=[Color("#ffe3ac"),Color("#c6584b"),Color("#aab478"),Color("#855139"),Color("#f2bac1")]

static func cone(flavour:int)->MultiMeshInstance3D:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	shell(surface,0.,-.11,.054,.054,Color("#b17035"))
	shell(surface,.054,.044,.056,.059,Color("#f1bf6a"))
	for i in 9:
		var a:=PI*(float(i)/9.-.5)
		var b:=a+PI/9.
		shell(surface,.069*cos(a),.081+.069*sin(a),.069*cos(b),.081+.069*sin(b),FLAVOURS[flavour])
	var mesh:=surface.commit()
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	material.roughness=.85
	var node:=MultiMeshInstance3D.new()
	node.multimesh=MultiMesh.new()
	node.multimesh.transform_format=MultiMesh.TRANSFORM_3D
	node.multimesh.mesh=mesh
	node.multimesh.instance_count=1
	node.multimesh.set_instance_transform(0,Transform3D.IDENTITY)
	node.material_override=material
	return node

static func shell(st:SurfaceTool,r0:float,y0:float,r1:float,y1:float,tone:Color):
	for part in 18:
		for k in [0,1,2,1,3,2]:
			var angle:float=TAU*(part+k%2)/18.
			var normal:=Vector3(cos(angle),0,sin(angle))
			st.set_color(tone.srgb_to_linear())
			st.set_normal((normal*(y1-y0)+Vector3.UP*(r0-r1)).normalized())
			st.add_vertex(normal*(r1 if k>=2 else r0)+Vector3.UP*(y1 if k>=2 else y0))
