"""Handheld cordless garden blower. Run blender -b -t 2 -P tools/leaf_blower.py."""
from pathlib import Path
from math import tau, sin, cos
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'game/world/market/Blower.glb'


def paint(name, color, rough=.37):
    mat = bpy.data.materials.new(name)
    mat.diffuse_color = tuple((c/255)**2.2 for c in bytes.fromhex(color)) + (1.,)
    mat.roughness = rough
    return mat


shell = paint("Citrus", "fba63d")
rim = paint("Cuff", "146863")
nylon = paint("Tube", "29323a", .64)
rubber = paint("Soft grip", "151921", .77)
trim = paint("Latch", "e84b25")


def block(at, size, radius, material):
    bpy.ops.mesh.primitive_cube_add(size=1., location=at)
    obj = bpy.context.object
    obj.dimensions = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    mod = obj.modifiers.new('Rounded edges', 'BEVEL')
    mod.width = radius
    mod.segments = 2
    obj.modifiers.new('Normals', 'WEIGHTED_NORMAL')
    obj.data.materials.append(material)


def lathe(start, axis, profile, material, n=20):
    # Reversing the profile at the mouth leaves a hollow tapered outlet.
    u = Vector(axis).normalized()
    v = u.orthogonal().normalized()
    w = u.cross(v)
    verts, faces = [], []
    for distance, radius in profile:
        for j in range(n):
            a = tau*j/n
            verts.append(Vector(start)+distance*u+radius*(cos(a)*v+sin(a)*w))
    for i in range(len(profile)-1):
        for j in range(n):
            a, b = i*n+j, i*n+(j+1)%n
            faces.append((a, b, b+n, a+n))
    data = bpy.data.meshes.new("Shell")
    data.from_pydata(verts, [], faces)
    for face in data.polygons:
        face.use_smooth = True
    obj = bpy.data.objects.new("Part", data)
    bpy.context.collection.objects.link(obj)
    data.materials.append(material)


# +Y is forward. The hollow bail's grip centre is the IK socket.
block((0, 0, -.164), (.169, .274, .177), .051, shell)
block((0, -.117, -.209), (.145, .139, .109), .019, nylon)
block((0, -.18, -.207), (.105, .022, .052), .009, rim)
block((0, -.195, -.191), (.055, .014, .013), .004, trim)
for sign in (-1, 1):
    block((0, sign*.094, -.055), (.057, .038, .142), .015, shell)
    vent = (0, -.015, -.16)
    axis = (sign, 0, 0)
    lathe(vent, axis, [(.077,.067),(.091,.064),(.095,.058),(.093,.052)], rim)
    lathe(vent, axis, [(.088,.056),(.091,.055),(.091,0.)], rubber)
    for j in range(-3, 4):
        block((sign*.094, -.015+j*.013, -.16), (.007, .006, .104-j*j*.005), .002, nylon)
block((0, 0, 0), (.042, .194, .041), .016, rubber)
block((0, .056, -.026), (.032, .049, .019), .008, trim)
block((0, .094, .012), (.034, .027, .019), .006, rim)
outlet = (0, .074, -.17)
axis = (0, .81, -.586)
lathe(outlet, axis, [(0.,.081),(.117,.072),(.14,.063),(.159,.063)], rim)
lathe(outlet, axis, [(.141,.065),(.18,.065),(.2,.054),(.494,.039),
                     (.499,.044),(.526,.044),(.526,.034),(.409,.031),(.409,0.)], nylon)
for offset in [.16, .478]:
    r = .065 if offset < .2 else .04
    lathe(outlet, axis, [(offset,r),(offset+.003,r+.003),(offset+.014,r+.003),
                          (offset+.017,r)], shell)
for obj in bpy.context.scene.objects:
    bpy.context.view_layer.objects.active = obj
    for mod in list(obj.modifiers):
        bpy.ops.object.modifier_apply(modifier=mod.name)
bpy.ops.object.select_all(action='SELECT')
bpy.ops.object.join()
bpy.context.object.name = 'GardenBlower'
bpy.ops.object.origin_set(type='ORIGIN_CURSOR')
bpy.ops.export_scene.gltf(filepath=str(out), export_format='GLB', export_apply=True,
                          export_materials='EXPORT', export_yup=True)
