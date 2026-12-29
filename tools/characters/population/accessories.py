"""Small fitted accessories attached to the shared rig, no extra bones."""
from math import sin, cos, tau
from mathutils import Vector
from mathutils.bvhtree import BVHTree
import bpy


def outfit(body, rig, kind):
    if kind in ('none','beard'):
        return
    skin = BVHTree.FromPolygons([v.co for v in body.data.vertices],
                              [p.vertices[:] for p in body.data.polygons])
    vertices, faces = [], []
    def wire(points, thickness, close=False, sides=7):
        pts = list(map(Vector,points))
        base = len(vertices)
        for i, pos in enumerate(pts):
            u = pts[(i+1)%len(pts)] if close or i<len(pts)-1 else pos
            v = pts[i-1] if i or close else pos
            axis=(u-v).normalized()
            side=axis.cross(Vector((0,1,0)))
            if side.length<.04:
                side=axis.cross(Vector((1,0,0)))
            side.normalize()
            up=axis.cross(side)
            for j in range(sides):
                a=j*tau/sides
                vertices.append(pos+thickness*(side*cos(a)+up*sin(a)))
                if i or close:
                    ix=base+sides*i
                    prev=base+sides*((i-1)%len(pts))
                    k=(j+1)%sides
                    faces.append((prev+j,prev+k,ix+k,ix+j))
        if not close:
            faces.append(tuple(reversed(range(base,base+sides))))
            faces.append(tuple(range(len(vertices)-sides,len(vertices))))
    def on_cloth(x,z):
        hit, *_=skin.ray_cast(Vector((x,-.6,z)),Vector((0,1,0)))
        assert hit is not None
        return hit.y-.003
    metal=(.74,.41,.13,1.)
    bone="head"
    if kind=="glasses":
        metal=(.084,.032,.026,1.)
        for sign in (-1,1):
            loops=[]
            for i in range(40):
                a=tau*i/40
                x=sign*(.032+.028*cos(a))
                loops.append((x,-.157+.009*cos(a),1.688+.019*sin(a)*(1+.13*cos(a))))
            wire(loops,.00175,True)
            wire([(sign*.060,-.148,1.691),(sign*.068,-.126,1.692),
                  (sign*.073,-.051,1.687),(sign*.075,-.022,1.674)],.00165)
        wire([(-.007,-.165,1.694),(0,-.168,1.696),(.007,-.165,1.694)],.00125)
    elif kind=="studs":
        for sign in (-1,1):
            wire([(sign*(.072+.003*cos(i*tau/16)),-.058,1.635+.006*sin(i*tau/16)) for i in range(16)],.0016,True)
    elif kind=="brooch":
        bone="spine01"
        for offset in [0.,.006]:
            wire([(.104+.013*cos(i*tau/30),on_cloth(.104,1.332)-offset*.24,
                   1.332+offset+.009*sin(i*tau/30)) for i in range(30)],.0022,True)
    elif kind=="pencil":
        bone="spine01"
        metal=(.81,.32,.036,1.)
        wire([(-.084,on_cloth(-.084,z),z) for z in [1.292,1.332,1.367]],.004,False,6)
        wire([(-.084,on_cloth(-.084,1.34)-.005,1.34),(-.084,on_cloth(-.084,1.365)-.005,1.365)],.0018)
    else:
        raise ValueError(kind)
    mesh=bpy.data.meshes.new(kind)
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    for poly in mesh.polygons:
        poly.use_smooth=len(poly.vertices)==4
    obj=bpy.data.objects.new(kind,mesh)
    bpy.context.collection.objects.link(obj)
    obj.parent=rig
    obj.vertex_groups.new(name=bone).add(list(range(len(vertices))),1.,'REPLACE')
    obj.modifiers.new("Biped",'ARMATURE').object=rig
    mat=bpy.data.materials.new("Enamel")
    mat.use_nodes=True
    bsdf=mat.node_tree.nodes.get("Principled BSDF")
    bsdf.inputs["Base Color"].default_value=metal
    bsdf.inputs["Metallic"].default_value=.45
    bsdf.inputs["Roughness"].default_value=.37
    mesh.materials.append(mat)
