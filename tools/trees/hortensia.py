"""Original mophead hydrangea spray. One mesh, UV bands for leaf, petal and bud."""
import math
from pathlib import Path
from random import Random

import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
rng = Random(711)
up = Vector((0, 0, 1))
points, faces, coords = [], [], []


def radial(angle):
    return Vector((math.cos(angle), math.sin(angle), 0))


def surface(rows, band):
    width = len(rows[0])
    for j, row in enumerate(rows):
        for i, p in enumerate(row):
            k = len(points)
            points.append(p)
            coords.append((band + i / (width-1), j / (len(rows)-1)))
            if i and j:
                faces.append((k-width-1, k-width, k, k-1))


def stem(a, b, radius):
    normal = (b-a).normalized()
    u = normal.orthogonal().normalized()
    v = normal.cross(u)
    surface([[p + radius*(u*math.cos(t*math.pi/2)+v*math.sin(t*math.pi/2))
              for t in range(5)] for p in [a,b]], 0)


root = -up*.21
stem(root, up*.041, .004)
# Opposite leaves, serrated margins, midrib and cupped lamina.
for i in range(6):
    direction = radial(i*math.pi+(i//2)*1.41)
    across = direction.cross(up)
    base = root+up*(.033+.043*(i//2))
    length = rng.uniform(.122,.176)
    rows = []
    for j in range(13):
        t = j/12
        c = base + direction*length*t + up*(.059*math.sin(t*2.64)+.014*t)
        w = .001+.052*(math.sin(t*math.pi)**.8)*(1 if j%2 else .83)
        rows.append([c+w*(across*s+up*.23*abs(s)) for s in [-1,0,1]])
    surface(rows,0)

# Uneven dome of fertile centres and four overlapping, curled sepals each.
for i in range(46):
    a = 2.39996*i
    z = (i+.5)/46*1.15-.15
    n = radial(a)*math.sqrt(1-z*z)+up*z
    p = n*rng.uniform(.081,.099)
    u = n.cross(up).normalized()
    v = n.cross(u)
    stem(up*.016,p,.0016)
    size = rng.uniform(.019,.033)
    for k in range(4):
        theta = a+k*math.pi/2+rng.uniform(-.16,.16)
        d = u*math.cos(theta)+v*math.sin(theta)
        side = n.cross(d)
        rows = []
        for t,w in [(0,.05),(.48,.5),(.84,.45),(1,.095)]:
            centre = p+size*(d*t+n*(.39*t+.12*t*t))
            rows.append([centre+size*w*(side*s+n*(.25*abs(s)+.12*s)) for s in [-1,0,1]])
        surface(rows,2)
    surface([[p+n*h+(u*math.cos(j*math.pi/2)+v*math.sin(j*math.pi/2))*w
              for j in range(5)] for h,w in [(0,.003),(.005,.001)]],4)

mesh = bpy.data.meshes.new("Mophead")
mesh.from_pydata(points,[],faces)
mesh.update()
assert not mesh.validate()
uv = mesh.uv_layers.new()
for loop in mesh.loops:
    uv.data[loop.index].uv = coords[loop.vertex_index]
for face in mesh.polygons:
    face.use_smooth = True
bpy.context.collection.objects.link(bpy.data.objects.new(mesh.name,mesh))
dest = Path(__file__).resolve().parents[2]/'game/world/oak/Mophead.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_materials='NONE',export_animations=False)
