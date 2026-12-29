"""Original hand reel mower. Run blender -b -t 2 -P tools/hand_mower.py."""
from pathlib import Path
from math import sin, cos, tau
import sys

import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'game/world/market/HandMower.glb'
if '--' in sys.argv:
    out = Path(sys.argv[-1])
materials = []
for name, hexcode, metal, rough in [
        ('Petrol', '146860', .35, .32), ('Rubber', '242b2e', .02, .75),
        ('Nickel', 'c6c7bf', .7, .33), ('Ivory', 'f6e2ba', .1, .38),
        ('Copper', 'df6137', .28, .31), ('Grip', '513931', .05, .72)]:
    paint = bpy.data.materials.new(name)
    paint.diffuse_color = tuple((c / 255) ** 2.2 for c in bytes.fromhex(hexcode)) + (1.,)
    paint.metallic = metal
    paint.roughness = rough
    materials.append(paint)
verts, faces, colors = [], [], []


def mesh(name, shift):
    data = bpy.data.meshes.new(name)
    data.from_pydata(verts, [], faces)
    for paint in materials:
        data.materials.append(paint)
    for poly, tone in zip(data.polygons, colors):
        poly.material_index = tone
        poly.use_smooth = True
    obj = bpy.data.objects.new(name, data)
    bpy.context.collection.objects.link(obj)
    obj.location = shift
    verts.clear()
    faces.clear()
    colors.clear()


def strip(points, width, color, segments=10):
    # Rings follow the bend of the handles. Blender +Y points towards the grass.
    path = list(map(Vector, points))
    ref = Vector((0, 1, 0))
    for j, point in enumerate(path):
        axis = (path[min(j+1, len(path)-1)]-path[max(0, j-1)]).normalized()
        if abs(axis.dot(ref)) > .98:
            ref = Vector((1, 0, 0))
        v = axis.cross(ref).normalized()
        ref = v.cross(axis).normalized()
        radius = width[j] if isinstance(width, list) else width
        start = len(verts)
        for i in range(segments):
            a = i*tau/segments
            verts.append(point + (ref*cos(a) + v*sin(a))*radius)
        if j == 0:
            faces.append(tuple(reversed(range(start, start+segments))))
            colors.append(color)
            continue
        for i in range(segments):
            a, b = start+i, start+(i+1)%segments
            faces.append((a-segments, b-segments, b, a))
            colors.append(color)
    faces.append(tuple(range(start, start+segments)))
    colors.append(color)


def axle(x, width, radius, color, y=0., z=0., segments=24):
    strip([(x-width*.5, y, z), (x+width*.5, y, z)], radius, color, segments)


# Crossbar and thumb-rest grips are 920 mm behind the axle, 990 mm high.
for sign in (-1, 1):
    side = sign * .219
    strip([(side, 0., .15), (side, -.13, .29), (sign*.136, -.35, .49),
           (sign*.136, -.79, .94), (sign*.14, -.89, .99),
           (sign*.19, -.92, .99), (sign*.31, -.92, .99)], .013, 2)
    strip([(side, -.065, .219), (sign*.137, -.345, .49)], .019, 0)
    axle(sign*.249, .134, .022, 5, -.92, .99, 12)
    for i in range(6):
        axle(sign*(.199+i*.019), .004, .023, 1, -.92, .99, 12)
    axle(sign*.318, .012, .024, 3, -.92, .99, 12)
    strip([(side, .008, .17), (side, -.13, .16), (side, -.245, .066)], .021, 0)
    axle(side, .025, .052, 0, 0., .15)
strip([(-.16, -.92, .99), (.16, -.92, .99)], .013, 2)
axle(0., .287, .015, 0, -.465, .61)
axle(0., .454, .042, 1, -.245, .066)
axle(0., .444, .011, 2, -.087, .04)
# Curved enamel blade guard with two narrow ridges.
for j in range(10):
    a = -.19+j*.16
    axle(0., .444, .016, 0, -.145*sin(a), .124+.145*cos(a))
for j in [-1, 1]:
    strip([(j*.188, -.162*sin(i*.13), .124+.162*cos(i*.13)) for i in range(10)], .004, 3, 6)
axle(0., .16, .009, 4, -.155, .152, 8)
mesh("Frame", (0, 0, 0))

for sign in (-1, 1):
    axle(.263*sign, .063, .15, 1, segments=36)
    axle(.266*sign, .066, .112, 3, segments=28)
    axle(.272*sign, .063, .097, 0)
    axle(.3*sign, .036, .044, 2)
    axle(.319*sign, .009, .029, 4)
    for i in range(22):
        a = tau*i/22
        axle(.263*sign, .055, .007, 1, .145*cos(a), .145*sin(a), 6)
        if i%2==0:
            axle(.303*sign, .012, .009, 2, .073*cos(a), .073*sin(a), 6)
mesh("Wheels", (0, 0, .151))

axle(0., .45, .018, 2)
for i in range(5):
    a = tau*i/5
    for s in [-1, 1]:
        u = a+s*.69
        strip([(s*.202, 0., 0.), (s*.202, .101*cos(u), .101*sin(u))], .009, 0, 6)
    strip([(.202*j/9, .101*cos(a+j*.69/9), .101*sin(a+j*.69/9))
           for j in range(-9, 10)], .012, 4, 6)
mesh("Reel", (0, 0, .124))
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_apply=True,
                          export_materials='EXPORT', export_yup=True)
