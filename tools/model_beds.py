"""Original metre-scale understory. blender -b --factory-startup -P tools/model_beds.py"""
from math import sin,cos,tau
from random import Random
from pathlib import Path
from mathutils import Vector as V
import bpy

bpy.ops.wm.read_factory_settings(use_empty=True)
r=Random(241)
Z=V((0,0,1))
O=V((0,0,0))
verts,faces=[],[]

def radial(t):
    return V((cos(t),sin(t),0))

def leaf(p,d,w,fold):
    a=len(verts)
    mid=p+d*.48
    verts.extend([p,mid+w,mid+fold,mid-w,p+d])
    faces.extend((a+i,a+j,a+k) for i,j,k in [(0,1,2),(0,2,3),(2,1,4),(3,2,4)])

def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    mesh.validate()
    for f in mesh.polygons: f.use_smooth=True
    bpy.context.collection.objects.link(bpy.data.objects.new(name,mesh))
    verts.clear()
    faces.clear()

# Opposite leaf pairs with a curled centre vein.
for i in range(11):
    d=radial(i*2.4)
    t=d.cross(Z)
    axis=d*r.uniform(.19,.38)+Z*r.uniform(-.11,.35)
    for j in range(4):
        for sign in (-1,1):
            leaf(axis*(.37+.17*j),axis*.26+t*sign*.093+Z*r.uniform(-.05,.03),
                 (axis.normalized()-t*sign)*.025,Z*.016)
finish('Privet')
for name,n in [('Sedge',19),('Fescue',12)]:
    for i in range(n):
        d=radial(i*2.4)
        h=r.uniform(.115,.36) if n==19 else r.uniform(.047,.135)
        a=len(verts)
        for j in range(4):
            f=j/3
            p=d*(.04+f*f*h*.54)+Z*h*(f-.18*f**3)
            w=d.cross(Z)*(.008 if n==19 else .005)*(1-.92*f)
            verts.extend([p-w,p+w])
            if j: faces.append((a+2*j-2,a+2*j-1,a+2*j+1,a+2*j))
    finish(name)
# Mophead florets and tapering spikes.
for name,n in [('Hydrangea',29),('Salvia',19)]:
    for i in range(n):
        d=radial(i*2.4)
        up=(i+.5)/n
        axis=(d*(1-up**2)**.5+Z*up).normalized()
        p=axis*.091 if n==29 else Z*up*.204+d*(.025-.014*up)
        u=axis.cross(Z).normalized()
        v=u.cross(axis)
        length=.034 if n==29 else .022-.009*up
        for j in range(4):
            t=j*tau/4+i
            leaf(p,(u*cos(t)+v*sin(t)+axis*.4)*length,
                 (u*sin(t)-v*cos(t))*length*.53,-axis*.003)
    finish(name)
dest=Path(__file__).resolve().parents[1]/'game/world/oak/Borders.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_materials='NONE',export_animations=False)
