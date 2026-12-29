"""Blender 4.3. A 390 mm Swiss timber shutter with overlapping weather slats."""
from pathlib import Path
import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
vertices, faces = [], []

def mill(x, span, section):
    base = len(vertices)
    count = len(section)
    for end in (x - span/2, x + span/2):
        vertices.extend((end, depth, height) for depth, height in section)
    faces.append(tuple(reversed(range(base, base+count))))
    faces.append(tuple(range(base+count, base+2*count)))
    for i in range(count):
        a, b = base+i, base+(i+1)%count
        faces.append((a,b,b+count,a+count))

def rail(x, z, width, height):
    a,b = z-height/2, z+height/2
    mill(x,width,[(-.037,a),(.037,a),(.037,b),(-.037,b)])

for side in (-1,1):
    rail(side*.171,0,.048,1.13)
    rail(0,side*.531,.294,.068)
rail(0,0,.294,.044)
for side in (-1,1):
    for i in range(9):
        z = side*(.048+i*.0525)
        mill(0,.294,[(-.032,z-.022),(-.023,z-.032),(.027,z+.02),
                     (.023,z+.032),(.013,z+.029)])
mesh=bpy.data.meshes.new("Louvre")
mesh.from_pydata(vertices,[],faces)
mesh.update()
obj=bpy.data.objects.new("Louvre",mesh)
bpy.context.collection.objects.link(obj)
bevel=obj.modifiers.new("Edge radius","BEVEL")
bevel.width=.002
bevel.segments=1
target=Path(__file__).resolve().parents[1]/"game/world/summer/louvre.glb"
bpy.ops.export_scene.gltf(filepath=str(target),export_apply=True,export_materials='NONE')
