"""Metres, Godot axes. Original festival backline and neighbourhood goal."""
from collections import defaultdict
from math import cos, sin, tau
from pathlib import Path
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = defaultdict(lambda: ([], [], []))
up = Vector((0, 1, 0))
front = Vector((0, 0, -1))
silver, gold, black = "Chrome", "Brass", "Rubber"


def loft(name, rings):
    verts, faces, smooth = parts[name]
    start = len(verts)
    n = len(rings[0])
    for ring in rings:
        verts.extend((x, -z, y) for x, y, z in ring)
    for j in range(len(rings)-1):
        for i in range(n):
            a = start + j*n+i
            b = start + j*n+(i+1)%n
            faces.append((a, b, b+n, a+n))
            smooth.append(n != 8)
    faces.extend([tuple(reversed(range(start, start+n))), tuple(range(len(verts)-n, len(verts)))])
    smooth.extend([False, False])


def turn(name, p, axis, profile, n=16):
    axis = Vector(axis).normalized()
    x = axis.orthogonal().normalized()
    y = axis.cross(x)
    dirs = [x*cos(tau*i/n)+y*sin(tau*i/n) for i in range(n)]
    loft(name, [[Vector(p)+axis*h+d*r for d in dirs] for h, r in profile])


def rod(name, a, b, r, n=6):
    delta = Vector(b)-Vector(a)
    turn(name, a, delta, [(0,r), (delta.length,r)], n)


def enclosure(name, p, w, h, depth, bevel):
    a, b, v = w/2, h/2, bevel
    corners = [(a-v,b),(-a+v,b),(-a,b-v),(-a,-b+v),(-a+v,-b),(a-v,-b),(a,-b+v),(a,b-v)]
    loft(name, [[Vector(p)+Vector((x*s,y*s,z)) for x,y in corners]
                for z,s in [(-depth/2,.96),(-depth*.46,1),(depth*.46,1),(depth/2,.96)]])


def tripod(x,z,height):
    p = Vector((x,.63,z))
    turn(silver,p,up,[(0,.012),(.36,.012),(.37,.021),(.40,.021),(.41,.009),(height,.009)],10)
    for i in range(3):
        tip = p+Vector((.215*cos(i*tau/3),.009,.215*sin(i*tau/3)))
        rod(silver,p+up*.26,tip,.008)
        rod(black,tip,tip+up*.024,.015)
    return p+height*up


def drum(x,y,z,r,length,axis):
    p = Vector((x,y,z))
    turn("Lacquer",p,axis,[(-length,r),(0,r)],32)
    for end in [0,-length]:
        q = p+axis*end
        turn(silver,q,axis,[(-.018,r+.007),(.009,r+.009),(.012,r+.005)],32)
        turn("Vellum",q,axis,[(.0125,r-.009),(.014,r-.009)],32)
    for i in range(10):
        a = tau*i/10
        q = p+(r+.008)*Vector((cos(a),-axis.z*sin(a),axis.y*sin(a)))
        rod(silver,q,q-axis*length,.005)
        rod(silver,q-axis*length*.35,q-axis*length*.65,.011)


# Clear the duet marks, wheelchair turn and stair landing.
drum(0,.946,.66,.296,.43,front)
turn(black,(.124,.838,.645),front,[(0,.049),(.003,.049)],24)
for x,r in [(-.19,.152),(.18,.167)]:
    rod(silver,(0,1.22,.89),(x,1.37,.9),.017)
    drum(x,1.52,.9,r,.225,up)
for x,z,h,r in [(-.52,1.03,1.27,.195),(.49,1.12,1.26,.17)]:
    tripod(x,z,h-.84)
    drum(x,h,z,r,.19,up)
for x,z,h,r in [(-.73,.66,1.19,.235),(.73,.75,1.09,.25),(.86,1.26,.93,.159)]:
    p = tripod(x,z,h)
    axis = Vector((x*.17,1,-.14)).normalized()
    turn(gold,p,axis,[(-.01,r),(0,r),(.022,r*.64),(.033,.058),(.059,.039),(.064,.016)],36)
    rod(black,p+axis*.061,p+axis*.084,.016)
turn(black,(0,.63,1.42),up,[(0,.14),(.018,.14),(.026,.023),(.47,.023),(.48,.164),(.55,.164),(.56,.147)])
for x,z in [(-1.97,1.03),(1.97,-1.37)]:
    p = Vector((x,1.083,z))
    enclosure(black,p,.56,.91,.5,.046)
    for dy,r in [(-.133,.217),(.224,.103)]:
        q = p+Vector((0,dy,-.247))
        turn("Graphite",q,front,[(0,r),(.023,r),(.027,r*.93),(.012,r*.74),(.008,r*.51),(.025,r*.29),(.036,r*.22)],32)
        for i in range(8):
            a=i*tau/8
            tip=q+Vector((r*.96*cos(a),r*.96*sin(a),-.023))
            rod(silver,tip,tip+front*.002,.004)
    enclosure(gold,p+Vector((0,-.391,-.254)),.069,.027,.012,.004)
    for side in [-1,1]:
        enclosure("Graphite",p+Vector((side*.28,.06,0)),.012,.157,.175,.004)
for x in [-.87,.87]:
    p=Vector((x,.64,-.6))
    turn(black,p,up,[(-.011,.191),(.007,.2),(.024,.174),(.034,.043),(.102,.03),(.11,.016),(1.5,.016)])
    for h in [.75,1.46]:
        turn("Graphite",p,up,[(h,.022),(h+.05,.022)])
    q=p+up*1.5
    d=Vector((0,.06,.23)).normalized()
    rod(black,q-d*.08,q+d*.204,.022)
    turn(silver,q,d,[(.176,.024),(.183,.033),(.21,.039),(.24,.033),(.253,.017),(.255,.005)])
    for j in range(10):
        def lead(t):
            return q-d*.077+Vector((.058*sin(t*3.14),-1.47*t,-.139*sin(t*3.14)))
        rod(black,lead(j/10),lead((j+1)/10),.004,5)

# One 4.5 m goal, facing -Z. The net recedes from play and sags between ties.
for x in [-2.25,2.25]:
    turn("Enamel",(x,0,0),up,[(0,.058),(.13,.058),(.14,.05),(2.3,.05)])
    for a,b in [((x,2.3,0),(x,2.3,.64)),((x,2.3,.64),(x,.04,1.1)),((x,.04,1.1),(x,.04,0))]:
        rod("Enamel",a,b,.026,10)
    for h in [.16,2.17]:
        turn("Collar",(x,h,0),up,[(0,.052),(.037,.052)])
rod("Enamel",(-2.3,2.3,0),(2.3,2.3,0),.052,16)
rod("Enamel",(-2.25,.04,1.1),(2.25,.04,1.1),.024,10)


def net(u,v):
    x=4.5*u-2.25
    sag=sin(u*3.14159)
    if v<0:
        return Vector((x,2.3+.055*sin(v*3.14159)-.087*sag*(v+1),.64*(v+1)))
    return Vector((x,2.3-2.26*v-.087*sag*(1-v),.64+.46*v+.125*sin(v*3.14159)*sag))


def cord(points):
    for a,b in zip(points,points[1:]):
        rod("Net",a,b,.005,4)


for i in range(31):
    cord([net(i/30,v) for v in [-1,-.5,0,.25,.5,.75,1]])
for v in [-1,-.75,-.5,-.25]+[i/15 for i in range(16)]:
    cord([net(u/10,v) for u in range(11)])
for u in [0,1]:
    for i in range(16):
        q=net(u,i/15)
        cord([Vector((q.x,q.y,0)),q])
    for i in range(1,6):
        a,b=net(u,0),net(u,1)
        cord([Vector((a.x,a.y,a.z*i/6)),Vector((b.x,b.y,b.z*i/6))])

for name,(verts,faces,smooth) in parts.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    uv=mesh.uv_layers.new()
    for poly,soft in zip(mesh.polygons,smooth):
        poly.use_smooth=soft
        axes=[i for i in range(3) if i!=max(range(3),key=lambda j:abs(poly.normal[j]))]
        for idx in poly.loop_indices:
            co=mesh.vertices[mesh.loops[idx].vertex_index].co
            uv.data[idx].uv=tuple(co[a]*2 for a in axes)
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    obj.select_set(True)
path=Path(__file__).resolve().parents[1]/'game/world/summer/Show.glb'
bpy.ops.export_scene.gltf(filepath=str(path),export_format='GLB',export_materials='NONE')
