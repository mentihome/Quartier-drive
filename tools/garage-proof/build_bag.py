"""Rebuild the fictional FC bag with Blender 4.3 in background mode.

blender -b --factory-startup -P tools/garage-proof/build_bag.py -- /tmp/ClubBag.glb
The origin is the grip. Units are metres. No external textures or fonts.
"""
from math import pi, sin, cos
from pathlib import Path
import sys
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
dest = Path(sys.argv[sys.argv.index("--")+1]).resolve()
assert dest.suffix == ".glb" and not dest.exists()
def material(name, col, metal=0, rough=.74):
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    bsdf = m.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value = (*col, 1.)
    bsdf.inputs["Metallic"].default_value = metal
    bsdf.inputs["Roughness"].default_value = rough
    return m

navy = material("Twill", (.013, .044, .10))
teal = material("Canvas", (.01, .255, .285))
edge = material("Rubber", (.004, .009, .024), 0, .5)
cream = material("Cotton", (.98, .86, .55))
ochre = material("Binding", (.95, .285, .045))
brass = material("Clasps", (.96, .57, .19), .72, .26)

def tint(ob, mat):
    ob.data.materials.append(mat)
    return ob

def box(pos, size, mat, bevel=0, steps=2):
    bpy.ops.mesh.primitive_cube_add(size=1, location=pos)
    ob = tint(bpy.context.object, mat)
    ob.scale = size
    bpy.ops.object.transform_apply(location=False, rotation=False, scale=True)
    if bevel:
        mod = ob.modifiers.new("Edge", 'BEVEL')
        mod.width = bevel
        mod.segments = steps
        ob.modifiers.new("Normals", 'WEIGHTED_NORMAL')
    return ob

def seam(points, radius, mat, loop=False):
    data = bpy.data.curves.new("Piping", "CURVE")
    data.dimensions = '3D'
    data.bevel_depth = radius
    data.bevel_resolution = 1
    data.use_fill_caps = True
    path = data.splines.new("POLY")
    path.points.add(len(points)-1)
    for v, xyz in zip(path.points, points):
        v.co = (*xyz, 1)
    path.use_cyclic_u = loop
    ob = bpy.data.objects.new("Piping", data)
    bpy.context.collection.objects.link(ob)
    return tint(ob, mat)

def ring(x, radius, mat):
    seam([(x, .134*cos(pi*i/18), -.318+.134*sin(pi*i/18)) for i in range(36)], radius, mat, True)

def webbing(pts):
    # Follow the fabric up from the foot to the hand. The inner layer
    # stops below the padded grip and carries a stitched contrast band.
    for width, depth, mat in [(.037, .003, navy), (.007, .005, ochre)]:
        verts = []
        for i, pos in enumerate(pts):
            line = Vector(pts[min(i+1, len(pts)-1)])-Vector(pts[max(i-1, 0)])
            across = line.cross(Vector((0, 1, 0))).normalized()*width*.5
            for k in [-1, 1]:
                verts.append(Vector(pos)+across*k+Vector((0, depth if pos[1]>0 else -depth, 0)))
        faces = [(i, i+1, i+3, i+2) for i in range(0, len(verts)-2, 2)]
        me = bpy.data.meshes.new("Webbing")
        me.from_pydata(verts, [], faces)
        ob = bpy.data.objects.new("Webbing", me)
        bpy.context.collection.objects.link(ob)
        tint(ob, mat)
        ob.modifiers.new("Binding", "SOLIDIFY").thickness = .002

# Soft barrel with rounded end pockets and a reinforced flat bottom.
bpy.ops.mesh.primitive_cylinder_add(vertices=40, radius=.134, depth=.58,
    location=(0, 0, -.318), rotation=(0, pi/2, 0))
body = tint(bpy.context.object, teal)
for face in body.data.polygons:
    face.use_smooth = len(face.vertices)==4
mod = body.modifiers.new("Panels", 'BEVEL')
mod.width, mod.segments = .026, 4
box((0, 0, -.434), (.531, .18, .052), edge, .022, 3)
box((0, 0, -.013), (.144, .042, .039), edge, .017, 4)
for sign in (-1, 1):
    ring(sign*.249, .006, cream)
    ring(sign*.238, .004, navy)
    box((sign*.288, 0, -.333), (.062, .223, .178), navy, .030, 5)
    box((sign*.320, 0, -.291), (.004, .18, .01), edge)
    box((sign*.323, .065, -.304), (.006, .012, .031), brass, .002)
    box((sign*.055, 0, -.013), (.01, .045, .041), brass, .004)
    for side in (-1, 1):
        webbing([(sign*x, side*y, z) for x,y,z in [
            (.171,.076,-.437),(.171,.116,-.394),(.171,.133,-.35),(.171,.135,-.32),
            (.171,.131,-.28),(.171,.117,-.24),(.165,.098,-.204),(.146,.064,-.146),
            (.114,.039,-.082),(.086,.024,-.038),(.055,.01,-.013)]])
    box((0, sign*.13, -.323), (.234, .032, .157), navy, .015, 4)
    box((0, sign*.147, -.271), (.209, .005, .007), ochre)
    box((sign*.084, sign*.152, -.281), (.011, .005, .025), brass, .002)
    # Double border, a stitched football mark and independent FC lettering.
    def patch(x, z, wide, high, mat=cream):
        box((x*sign, sign*.149, z), (wide, .004, high), mat)
    for x in [-.107,.107]:
        patch(x, -.335, .003, .102, teal)
    patch(0, -.386, .216, .003, teal)
    for x in [.021,-.039]:
        patch(x, -.333, .011, .066)
        patch(x-.019, -.305, .046, .011)
    patch(.006, -.331, .036, .009)
    patch(-.058, -.361, .046, .011)
    for n,r in [(20,.022),(5,.010)]:
        seam([(sign*(.064+r*cos(2*pi*i/n)), sign*.152, -.333+r*sin(2*pi*i/n)) for i in range(n)],.0028,ochre,True)
box((0, 0, -.184), (.52, .024, .009), edge)
for i in range(-17,18):
    box((i*.014, 0, -.178), (.007,.009,.004), brass)
box((-.184, 0, -.174), (.043,.016,.009), brass, .004)

# Closed work glove on the two temporary night actors only. The cuff
# overlaps the sleeve. The four distinct pads fold around the handle.
pad = box((0, .016, .046), (.104, .082, .085), navy, .029, 4)
pad.rotation_euler.x = -.50
for offset, length in enumerate([.048, .056, .054, .045]):
    x = -.0375+.025*offset
    box((x, -.026, .008), (.024, .035, length), navy, .011, 4)
    finger = box((x, -.019, -.027), (.023, .045, .033), edge, .011, 4)
    finger.rotation_euler.x = -.5
    box((x, -.043, .012), (.019, .005, .014), teal, .002)
    box((x, .001, -.039), (.022, .028, .020), navy, .009, 3)
thumb = box((.037, .027, .002), (.042, .037, .075), navy, .016, 4)
thumb.rotation_euler.y = .68
for y, z, r, mat in [(.049, .077, .130, edge), (.041, .064, .132, ochre)]:
    cuff = box((0, y, z), (r, .123, .022 if mat==edge else .008), mat, .004)
    cuff.rotation_euler.x = -.54

# Bake curves and group meshes by material for six draw surfaces in Godot.
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active = body
bpy.ops.object.convert(target='MESH')
bpy.ops.object.select_all(action='SELECT')
bpy.context.view_layer.objects.active = body
bpy.ops.object.join()
bag = bpy.context.object
bag.name = bag.data.name = "ClubBag"
bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
bpy.ops.export_scene.gltf(filepath=str(dest), export_format="GLB", export_yup=True,
                          export_animations=False, export_texcoords=False)
print("FC BAG", len(bag.data.vertices), len(bag.data.polygons), dest.stat().st_size)
