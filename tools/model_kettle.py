"""Kettle grill in metres. Grate and skewer placement belong to M11.
Run with blender -b --factory-startup -P tools/model_kettle.py
"""
from collections import defaultdict
from math import pi, sin, cos, tau
from pathlib import Path

import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = defaultdict(lambda: ([], []))
X,Y,Z = Vector((1,0,0)),Vector((0,1,0)),Vector((0,0,1))


def turn(material, center, axis, profile, steps=48, closed=True):
    """Turn radius/height pairs around a local axle."""
    verts, faces = parts[material]
    offset = len(verts)
    n = len(profile)
    u = axis.orthogonal().normalized()
    v = axis.cross(u)
    for i in range(steps):
        angle = tau*i/steps
        radial = u*cos(angle)+v*sin(angle)
        for radius, h in profile:
            verts.append(center+radial*radius+axis*h)
        a, b = offset+n*i,offset+n*((i+1)%steps)
        for k in range(n if closed else n-1):
            j=(k+1)%n
            faces.append((a+k,b+k,b+j,a+j))


def rolled(material, radius, height, width):
    profile=[(radius+width*cos(tau*i/8),height+width*sin(tau*i/8)) for i in range(8)]
    turn(material,Vector(),Z,profile)


def rod(material, start, end, radius):
    axis=(end-start).normalized()
    length=(end-start).length
    turn(material,start,axis,[(.001,0),(radius,0),(radius,length),(.001,length)],12)


# The turned enamel shell stays under the existing coals and 0.91 m grate.
outer=[(.527*sin(a),.866-.435*cos(a)) for a in (i*pi/32 for i in range(5,17))]
inner=[(r-.012,h+.007) for r,h in outer]
turn('Enamel',Vector(),Z,outer+inner[::-1])
rolled('Steel',.525,.861,.014)
rolled('Steel',.497,.723,.007)
turn('Steel',Vector(),Z,[(.24,.465),(.262,.474),(.269,.497),(.24,.511)])
turn('Enamel',Vector(),Z,[(.126,.36),(.168,.39),(.206,.465),(.205,.488),(.125,.488)])
rolled('Steel',.131,.36,.01)
turn('Steel',Vector(),Z,[(.001,.347),(.134,.347),(.135,.354),(.001,.354)])
for i in range(18):
    t=tau*i/18
    n=Vector((cos(t),sin(t),0))
    rod('Vent',n*.176+Z*.411,n*.194+Z*.411,.018)
for side in (-1,1):
    for end in (-1,1):
        socket=X*side*.472+Y*end*.158+Z*.754
        grip=X*side*.639+Y*end*.158+Z*.775
        rod('Steel',socket,grip,.017)
        rod('Steel',grip,grip+Y*(-end*.048),.028)
    center=X*side*.639+Z*.775
    turn('Grip',center,Y,[(.012,-.132),(.029,-.13),(.035,-.096),
                         (.032,0),(.035,.096),(.029,.13),(.012,.132)],20)
for i in range(3):
    # Godot rotates its +X foot towards -Z.
    n=X*cos(i*tau/3)+Y*sin(i*tau/3)
    rod('Steel',n*.24+Z*.431,n*.205+Z*.526,.045)
    rod('Steel',n*.24+Z*.455,n*.244+Z*.465,.049)
for material,(verts,faces) in parts.items():
    mesh=bpy.data.meshes.new(material)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    for polygon in mesh.polygons:
        polygon.use_smooth=True
    obj=bpy.data.objects.new(material,mesh)
    bpy.context.collection.objects.link(obj)
target=Path(__file__).resolve().parents[1]/'game/world/summer/kettle.glb'
bpy.ops.export_scene.gltf(filepath=str(target),export_materials='NONE',export_animations=False)
