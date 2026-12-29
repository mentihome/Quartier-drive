extends SkeletonModifier3D
# Shared geometry sampler for the stairs and home pitch. Read the
# bundled trainers after the animation and all contact modifiers.
const Stride = preload("res://scripts/stride_contact.gd")
var stance: Stride
var soles: Array[PackedVector3Array] = []

# Both trainers are rigidly skinned. Convert the actual vertices to
# ankle space once so the measurement is independent of the IK outline.
func bind_trainers(rig: Skeleton3D, shoes: MeshInstance3D):
	var surface := shoes.mesh.surface_get_arrays(0)
	var vertices: PackedVector3Array = surface[Mesh.ARRAY_VERTEX]
	var weights: PackedFloat32Array = surface[Mesh.ARRAY_WEIGHTS]
	var joints: PackedInt32Array = surface[Mesh.ARRAY_BONES]
	assert(joints.size() == vertices.size() * 4)
	var skin := shoes.skin
	for leg in stance.legs:
		var points := PackedVector3Array()
		for i in skin.get_bind_count():
			var bone := skin.get_bind_bone(i)
			if bone < 0: bone = rig.find_bone(skin.get_bind_name(i))
			if bone != leg.ankle: continue
			var bind := skin.get_bind_pose(i)
			for j in vertices.size():
				if joints[j * 4] != i: continue
				assert(is_equal_approx(weights[j * 4], 1.))
				points.append(bind * vertices[j])
		assert(points.size() > 50)
		soles.append(points)
