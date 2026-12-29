extends RefCounted
## Blender meshes share stage-local coordinates. Keep the away stadium independent.
const FINISH := {
	"Chrome":["a6a6a2",.78,.23], "Brass":["d59445",.69,.29],
	"Rubber":["292929",.06,.74], "Graphite":["4c4c4a",.23,.39],
	"Vellum":["efdcb7",.0,.54], "Lacquer":["843522",.36,.26],
	"Enamel":["ebeae0",.26,.38], "Collar":["b42b19",.28,.42], "Net":["ece7ce",.0,.83]
}

static func prepare(k):
	if k.meshes.has("ShowNet"):return
	var scene:=preload("res://world/summer/Show.glb").instantiate()
	for part in scene.get_children():
		var key:=String(part.name)
		var spec:Array=FINISH[key]
		var mat:=StandardMaterial3D.new()
		mat.albedo_color=Color(spec[0])
		mat.metallic=spec[1]
		mat.roughness=spec[2]
		if key in ["Lacquer","Enamel"]:
			mat.clearcoat_enabled=true
			mat.clearcoat=.63
		if key in ["Rubber","Vellum","Graphite"]:
			mat.roughness_texture=k.DATA.gravel
			mat.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_RED
		k.meshes["Show"+key]=part.mesh
		k.tree_materials["Show"+key]=mat
	scene.free()

static func goal(k,p:Vector3,side:int):
	prepare(k)
	var orient:=Basis(Vector3.UP,PI if side<0 else 0.)
	for part in ["ShowEnamel","ShowNet","ShowCollar"]:
		k.piece(p,Vector3.ONE,Color.WHITE,part,orient,part,65 if part=="ShowEnamel" else 48)

static func backline(k,p:Vector3,left:Vector3,size:Vector3):
	prepare(k)
	for key in ["Chrome","Brass","Rubber","Graphite","Vellum","Lacquer"]:
		var part:String="Show"+key
		k.piece(p,Vector3.ONE,Color.WHITE,part,Basis.IDENTITY,part,46)
	var wood:=ShaderMaterial.new()
	wood.shader=preload("res://world/summer/deck.gdshader")
	wood.set_shader_parameter("fir",preload("res://world/homes/fir_colour.png"))
	wood.set_shader_parameter("relief",preload("res://world/homes/fir_relief.png"))
	wood.set_shader_parameter("origin",p)
	k.tree_materials["ShowDeck"]=wood
	var body:=StaticBody3D.new()
	body.name="Backline"
	k.add_child(body)
	body.position=p
	for item in [[Vector3(0,1.11,1.05),Vector3(1.82,.96,1.03)],
			[left,size],
			[Vector3(1.97,1.083,-1.37),size]]:
		var hit:=CollisionShape3D.new()
		var shape:=BoxShape3D.new()
		shape.size=item[1]
		hit.shape=shape
		hit.position=item[0]
		body.add_child(hit)
