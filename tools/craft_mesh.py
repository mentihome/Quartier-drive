"""Shared Blender mesh helpers. Metres, Y up in Godot."""
import bpy
from math import sin, cos, pi, tau, exp, copysign
from mathutils import Vector as V
from random import Random
from pathlib import Path

bpy.ops.wm.read_factory_settings(use_empty=True)
X,Y,Z = (V(a) for a in [(1,0,0),(0,1,0),(0,0,1)])
rng = Random(4173)
verts, faces, dyes, coords = [], [], [], []


def grid(rows, rgb, band=0):
    width=len(rows[0])
    for j,row in enumerate(rows):
        for i,p in enumerate(row):
            k=len(verts)
            verts.append((p.x,-p.z,p.y))
            coords.append((band*2+i/(width-1),j/(len(rows)-1)))
            dyes.append(tuple((int(rgb[t:t+2],16)/255)**2.2 for t in (0,2,4))+(1.,))
            if i and j:
                faces.append((k-width-1,k-width,k,k-1))


def tube(path,r,tone,band=1,sides=7):
    u=(path[1]-path[0]).orthogonal().normalized()
    rings=[]
    for i,p in enumerate(path):
        d=(path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        v=d.cross(u).normalized()
        u=v.cross(d)
        rings.append([p+r*(u*cos(t*tau/sides)+v*sin(t*tau/sides)) for t in range(sides+1)])
    grid(rings,tone,band)


def plank(c,a,b,d,rgb,band=0):
    for u,v,w in [(a,b,d),(b,d,a),(d,a,b)]:
        for s in [-1,1]:
            grid([[c+(u*i*s+v*j+w*s)*.5 for i in (-1,1)] for j in (-1,1)],rgb,band)


def save(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    assert not mesh.validate()
    uv=mesh.uv_layers.new()
    colors=mesh.color_attributes.new(name="COLOR_0",type='FLOAT_COLOR',domain='POINT')
    for l in mesh.loops:
        uv.data[l.index].uv=coords[l.vertex_index]
    for i,dye in enumerate(dyes):
        colors.data[i].color=dye
    for f in mesh.polygons:
        f.use_smooth=True
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.select_set(True)
    dest=Path(__file__).resolve().parents[1]/'game/world/craft'/(name+'.glb')
    bpy.ops.export_scene.gltf(filepath=str(dest),use_selection=True,export_materials='NONE',export_animations=False)
    obj.select_set(False)
    for a in (verts,faces,dyes,coords): a.clear()
