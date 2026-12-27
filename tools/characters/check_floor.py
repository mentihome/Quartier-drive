"""Blender regression test for trainer contact on the standing reference rig."""
import bpy
import numpy as np

scene = bpy.context.scene
arm = bpy.data.objects["Biped"]
shoe = bpy.data.objects["Groom and trainers"]
for name in ["Walk", "Run"]:
    arm.animation_data.action = bpy.data.actions[name]
    values = []
    for index in range(1, int(arm.animation_data.action.frame_range[1])):
        scene.frame_set(index)
        obj = shoe.evaluated_get(bpy.context.evaluated_depsgraph_get())
        vertices = np.empty(len(obj.data.vertices) * 3, dtype=np.float32)
        obj.data.vertices.foreach_get("co", vertices)
        transform = np.array(obj.matrix_world)
        heights = vertices.reshape(-1, 3) @ transform[2, :3] + transform[2, 3]
        values.append(heights.min())
    print(name, len(values), "frames, min/max millimetres", min(values)*1000, max(values)*1000)
    assert min(values) > -0.001, "Sole penetrated the floor"
    assert min(values) < 0.003, "No ground contact"
    if name == "Walk":
        assert max(values) < 0.004, "Both feet lifted during walk"
