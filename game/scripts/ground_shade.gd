extends MultiMeshInstance3D
const MATERIAL=preload("res://scripts/pitch_shade.gdshader")
var used:=0

func prepare(capacity:int):
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_colors=true
	var plane:=PlaneMesh.new()
	plane.size=Vector2.ONE
	multimesh.mesh=plane
	multimesh.instance_count=capacity
	multimesh.visible_instance_count=0
	material_override=ShaderMaterial.new()
	material_override.shader=MATERIAL
	process_priority=10

func place(center:Vector3,basis:Basis,opacity:float):
	multimesh.set_instance_transform(used,Transform3D(basis,center))
	multimesh.set_instance_color(used,Color(1,1,1,opacity))
	used+=1
