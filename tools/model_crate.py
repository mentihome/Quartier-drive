"""Reusable fruit juice crate. Blender 4.3+, metres, one opaque draw.

blender -b --factory-startup -P tools/model_crate.py
The four handle rails are centred at +0.1833 m. The nearer half of each
opening fits the existing +55 mm hand offset even after a quarter turn.
"""
import math
import sys
from pathlib import Path

import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
vertices, faces, colours = [], [], []
teal, deep, light = '268d80', '155967', '3ab49e'
cream, honey, orange = 'fff1c9', 'ffc860', 'ed762c'


def face(indices, colour):
    faces.append(indices)
    colours.append(bytes.fromhex(colour))


def loft(rings, palette, top, bottom):
    n = len(rings[0])
    a = len(vertices)
    for ring in rings:
        vertices.extend(ring)
    face(list(range(a + n - 1, a - 1, -1)), bottom)
    for c in palette:
        for i in range(n):
            j = (i + 1) % n
            face((a+i, a+j, a+j+n, a+i+n), c)
        a += n
    face(list(range(a, a + n)), top)


def block(x, y, z, width, depth, height, col, trim=None, edge=.003):
    def ring(inset, rise):
        u, v = width/2 - inset, depth/2 - inset
        e = min(u*.4, v*.4, .006) - inset*.3
        return [(x+i, y+j, z+rise) for i, j in [
            (-u+e, -v), (u-e, -v), (u, -v+e), (u, v-e),
            (u-e, v), (-u+e, v), (-u, v-e), (-u, -v+e)]]
    h = height/2
    loft([ring(edge, -h), ring(0, -h+edge), ring(0, h-edge), ring(edge, h)],
         [col, col, trim or col], trim or col, col)


def bottle(x, y, glass, cap):
    # Axial section from the foot, printed collar and shoulder to the crown.
    rows = [(.049,-.203), (.055,-.164), (.055,-.121), (.055,.056),
            (.055,.105), (.049,.132), (.027,.159), (.024,.195),
            (.029,.199), (.029,.211), (.025,.215)]
    rings = [[(x+r*math.cos(i*math.tau/12),y+r*math.sin(i*math.tau/12),z)
              for i in range(12)] for r,z in rows]
    loft(rings, [deep,glass,cream,glass,glass,glass,glass,honey,cap,cream], cap, deep)


# Reinforced returnable case with drainage slots, moulded corner ribs and
# a cut-out on all four sides. Do not mirror the winding on opposite walls.
block(0,0,-.216,.598,.408,.038,deep)
block(0,0,-.192,.62,.43,.029,teal,light)
for sx in (-1, 1):
    for sy in (-1, 1):
        block(sx*.29,sy*.195,.002,.039,.039,.392,teal,light,.005)
        block(sx*.29,sy*.195,.216,.04,.04,.038,honey,cream)
for swapped in (False, True):
    half, plane = (.215,.297) if swapped else (.31,.202)
    for sign in (-1, 1):
        def rail(u, z, span, height, col, trim=None, depth=.022):
            x, y = u, plane*sign
            args = (y, x, z, depth, span) if swapped else (x, y, z, span, depth)
            block(*args, height, col, trim)

        width = (half-.13)/2
        for end in (-1, 1):
            rail(end*(half-width), .121, 2*width, .087, teal)
            rail(end*(half-.058), -.047, .024, .274, light, depth=.026)
            rail(end*(half-.105), -.047, .014, .265, teal, depth=.026)
        rail(0,-.148,half*2-.03,.057,teal,light)
        rail(0,-.017,half*2-.036,.155,teal)
        rail(0,.071,half*2,.029,light)
        rail(0,.1833,half*2,.047,teal,light)
        rail(0,.1833,.26,.049,honey,cream,.026)
        if not swapped:
            # Small original sun and alpine silhouette, printed on both long sides.
            def print_mark(points, ink, layer):
                start = len(vertices)
                vertices.extend([(-sign*x, sign*(.213+.0004*layer),z-.017) for x,z in points])
                face(list(range(start,len(vertices))), ink)

            print_mark([(.064*math.cos(i*math.pi/12),.064*math.sin(i*math.pi/12))
                        for i in range(24)], cream, 1)
            print_mark([(.047*math.cos(i*math.pi/12),.047*math.sin(i*math.pi/12))
                        for i in range(24)], orange, 2)
            print_mark([(-.068,-.026),(.013,-.026),(-.028,.022)], deep, 3)
            print_mark([(-.028,-.027),(.066,-.027),(.017,.036)], light, 4)
            print_mark([(-.001,.011),(.035,.011),(.017,.036)], cream, 5)
            for end in (-1,1):
                for z, w in [(-.012,.048),(.009,.075)]:
                    print_mark([(end*.132+x,z+y) for x,y in
                                [(-w/2,-.004),(w/2,-.004),(w/2,.004),(-w/2,.004)]],honey,2)

for i in range(4):
    for j in range(3):
        green = (i+j)%3 != 1
        bottle((i-1.5)*.136,(j-1)*.12,'368957' if green else 'b66527',
               'e14b30' if green else honey)

mesh = bpy.data.meshes.new('Orchard')
mesh.from_pydata(vertices, [], faces)
assert not mesh.validate()
mesh.update()
tints = mesh.color_attributes.new(name='Paint', type='BYTE_COLOR', domain='CORNER')
for polygon, rgb in zip(mesh.polygons, colours):
    for index in polygon.loop_indices:
        tints.data[index].color_srgb = (*(v/255 for v in rgb), 1)
obj = bpy.data.objects.new('Orchard', mesh)
bpy.context.collection.objects.link(obj)
target = Path(__file__).resolve().parents[1]/'game/world/summer/orchard.glb'
if '--' in sys.argv:
    target = Path(sys.argv[sys.argv.index('--')+1])
bpy.ops.export_scene.gltf(filepath=str(target), export_materials='NONE',
                          export_vertex_color='ACTIVE', export_animations=False)
