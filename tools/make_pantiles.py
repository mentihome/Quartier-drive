"""Generate the original four by four pantile patch with Blender in background mode.

blender -b --factory-startup --python tools/make_pantiles.py
The OBJ is unit width and depth. Its +Z axis points down the roof.
"""
from pathlib import Path
import bpy

vertices = []
faces = []
# Overlapping nose and rain channel. Heights in metres, not scaled by roof pitch.
profile = [(0, .011), (.13, .004), (.45, .001), (.68, .01), (.82, .033), (.91, .038), (1, .011)]
for row in range(4):
    for col in range(4):
        base = len(vertices)
        for t, lift in [(0, 0), (1.035, .023), (1.035, .004)]:
            for u, h in profile:
                vertices.append(((col + u)/4 - .5, .5 - (row+t)/4, lift+h))
        for band in range(2):
            for i in range(len(profile)-1):
                a = base + band*len(profile)+i
                b = a + len(profile)
                faces.append((a, b, b+1, a+1))
mesh = bpy.data.meshes.new("Pantiles")
mesh.from_pydata(vertices, [], faces)
mesh.update()
obj = bpy.data.objects.new("Pantiles", mesh)
bpy.context.collection.objects.link(obj)
bpy.ops.object.select_all(action="DESELECT")
obj.select_set(True)
out = Path(__file__).resolve().parents[1] / "game/world/summer/pantiles.obj"
bpy.ops.wm.obj_export(filepath=str(out), export_selected_objects=True, export_materials=False,
                      export_uv=False, export_normals=True, forward_axis='NEGATIVE_Z', up_axis='Y')
