extends MultiMeshInstance3D
# M19 has no separate save state. The source follows the existing grill
# beside the festival tree, away from the stage and its selectable lights.
var seconds := 0.
var story

func setup(s):
	story=s
	position=story.w._ground_point(-28,-13,.86)
	hide()
	set_process(false)

func alert(active:bool):
	if active==visible:return
	if active and not multimesh:
		_prepare()
	seconds=0.
	if material_override: material_override.set_shader_parameter("seconds",0.)
	visible=active
	set_process(active)

func _prepare():
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	custom_aabb=AABB(Vector3(-4.,-.6,-3.),Vector3(7.,9.,6.))
	multimesh=MultiMesh.new()
	multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.mesh=QuadMesh.new()
	multimesh.instance_count=12
	for i in multimesh.instance_count:
		multimesh.set_instance_transform(i,Transform3D.IDENTITY)
	var noise:=FastNoiseLite.new()
	noise.seed=19
	noise.frequency=.031
	noise.fractal_octaves=4
	var image:=noise.get_seamless_image(192,192)
	image.generate_mipmaps()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://scripts/festival_smoke.gdshader")
	mat.set_shader_parameter("eddies",ImageTexture.create_from_image(image))
	material_override=mat

func _process(delta:float):
	if not story.w.playing or story.film.paused or story.g.dialog_open:return
	seconds=fmod(seconds+delta,6.)
	material_override.set_shader_parameter("seconds",seconds)
