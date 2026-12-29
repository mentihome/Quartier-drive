"""Festival folding furniture and turned crockery, in metres. Blender 4.3."""
from collections import defaultdict
from math import cos, sin, tau
from pathlib import Path
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = defaultdict(lambda: ([], []))


def section(name, rings):
    verts, faces = parts[name]
    base = len(verts)
    count = len(rings[0])
    for row in rings:
        verts.extend(row)
    for j in range(len(rings)-1):
        for i in range(count):
            a = base+j*count+i
            b = base+j*count+(i+1)%count
            faces.append((a,b,b+count,a+count))
    faces.extend([tuple(reversed(range(base,base+count))),tuple(range(len(verts)-count,len(verts)))])


def rail(name, a, b, width, depth):
    axis = (Vector(b)-Vector(a)).normalized()
    right = Vector((1,0,0)) if abs(axis.x)<.9 else Vector((0,1,0))
    up = axis.cross(right)
    section(name, [[Vector(p)+right*(i*width/2)+up*(j*depth/2)
                    for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for p in (a,b)])


def lathe(name, x, y, profile, n=24):
    section(name, [[(x+r*cos(tau*i/n),y+r*sin(tau*i/n),h) for i in range(n)]
                   for h,r in profile])


for y,h,length in [(i*.168,.796,1.11) for i in range(-2,3)]+[
        (s*.82+i*.084,.461,1.07) for s in (-1,1) for i in (-1,1)]:
    rail('PicnicFir',(-length,y,h-.027),(length,y,h-.027),.162,.054)
    for x in (-.8,.8):
        lathe('Rivet',x,y,[(h,.009),(h+.002,.009),(h+.003,.006)],8)

for s in (-1,1):
    x = s*.8
    rail('Trestle',(x,-.39,.716),(x,.39,.716),.065,.052)
    rail('Trestle',(x,-.98,.38),(x,.98,.38),.065,.054)
    rail('Trestle',(x,0,.36),(.34*s,0,.715),.038,.037)
    for i in (-1,1):
        rail('Trestle',(x,.18*i,.716),(x,.39*i,.26),.054,.046)
        rail('Trestle',(x,.82*i,.38),(x,.82*i,.26),.054,.046)
        rail('Trestle',(x,.29*i,.245),(x,.65*i,.38),.032,.032)

for x,y in [(-.78,-.216),(-.28,.212),(.09,-.214),(.77,.21)]:
    lathe('Stoneware',x,y,[(.796,.074),(.8,.078),(.818,.132),(.823,.13),(.807,.078)])
    # Glazed handle and rolled rim.
    u,v=x+.164,y*.46
    lathe('Glaze',u,v,[(.796,.033),(.803,.041),(.902,.046),(.907,.044),(.905,.04),(.824,.036)],20)
    for i in range(10):
        def point(k):
            return (u,v+.041+.038*sin(k*tau/20),.856+.032*cos(k*tau/20))
        rail('Glaze',point(i),point(i+1),.011,.011)
    lathe('Glaze',u,v,[(.886,.038),(.888,.039)],16)

# Pierced cap, warm diffuser and bail. Lamp base sits on the table.
x,y=.49,-.09
lathe('Trestle',x,y,[(.796,.079),(.81,.081),(.818,.069),(.829,.066)])
lathe('LampWick',x,y,[(.825,.059),(.85,.069),(.964,.059),(.985,.052)])
lathe('Trestle',x,y,[(.976,.081),(.986,.081),(1.011,.047),(1.017,.041),(1.035,.041)])
for i in range(8):
    a=i*tau/8
    lathe('Trestle',x+.071*cos(a),y+.071*sin(a),[(.813,.003),(.984,.003)],6)
for i in range(12):
    def bail(k):
        return (x,y+.077*cos(k*tau/24),.98+.116*sin(k*tau/24))
    rail('Trestle',bail(i),bail(i+1),.006,.006)

for name,(verts,faces) in parts.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    if name in ('PicnicFir','Trestle'):
        bevel=obj.modifiers.new('Rolled edges','BEVEL')
        bevel.width=.006 if name=='PicnicFir' else .002
        bevel.segments=2 if name=='PicnicFir' else 1
        bevel.use_clamp_overlap=False
        obj.modifiers.new('Flat faces','WEIGHTED_NORMAL')
    else:
        for f in mesh.polygons:
            f.use_smooth=len(f.vertices)==4
dest=Path(__file__).resolve().parents[1]/'game/world/summer/Picnic.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_apply=True,export_materials='NONE',export_animations=False)
