"""Blender 4.3, metres in Godot space. Four local studies, no external assets."""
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


# Painted timber leaves with sloping louvres, strap hinges and hinge barrels.
for x,w in [(5.15,1.66),(10.99,1.34)]:
    for sign in (-1,1):
        c=V((x+sign*(w*.5+.322),1.655,-.094))
        for edge in (-1,1):
            plank(c+X*.184*edge,X*.048,Y*1.58,Z*.064,'425351')
            plank(c+Y*.752*edge,X*.34,Y*.075,Z*.058,'485e57')
            plank(c+Y*.58*edge-Z*.049,X*.351,Y*.033,Z*.017,'292c28',1)
            h=c-X*sign*.212+Y*.58*edge-Z*.032
            tube([h-Y*.064,h+Y*.064],.015,'433a2c')
        for j in range(18):
            plank(c+Y*(j-8.5)*.078,X*.324,Y*.073+Z*.032,Z*.018-Y*.008,'536b62')
for x in [4.08,9.98]:
    for j in range(3):
        plank(V((x,2.46+.066*j,-2.22)),X*(.22+.07*j),Y*.06,Z*(.22+.07*j),'8d5d3a')
    for s in [-1,1]:
        a=V((x,1.99,-2.22))
        tube([a,a+X*s*.52+Y*.59],.049,'885437',0,8)
        tube([a-Z*.08,a-Z*.11],.022,'bf975e')
save('Porch')

# The removable brass display and cone stacks follow the existing cart chassis.
gold='d7a359'
for s in [-1,1]:
    x=s*.478
    tube([V((x,.638,.425)),V((x,.95,.425))],.009,gold)
    tube([V((-x,.794+s*.151,.425)),V((x,.794+s*.151,.425))],.009,gold)
    for t in (-1,1):
        p=V((x,.794+t*.151,.427))
        tube([p,p+Z*.012],.018,'ffd995')
for i in range(3):
    c=V((-.65+i*.128,1.748,-.137))
    for j in range(5+i):
        p=c+Y*j*.026
        grid([[p+Y*h+(X*cos(a*tau/16)+Z*sin(a*tau/16))*r for a in range(17)]
              for h,r in [(0,.041),(.006,.045),(.017,.044),(.141,.002)]],'e2a455',4)
    tube([c-Y*.027,c+Y*.014],.053,gold,1,16)
for j in range(5):
    p=V(((j-2)*.323,1.318,.373))
    plank(p,X*.215,Y*.065-Z*.027,Z*.012,'fcdea1',1)
    for n in range(3):
        plank(p+X*(n-1)*.043+Z*.011,X*.026,Y*.029-Z*.012,Z*.006,
              ['e3b977','b14445','748644','673d28','da838a'][j],2)
save('CartTrim')

# Climbing roses on the two curved return rails. Stems follow the hoop.
for sign in [-1,1]:
    def vine(t):
        a=max(0.,t-1.79)/1.04
        return V((sign*(1.16*cos(a)+.032*sin(18*t)),min(1.79,t)+.73*sin(a),.46+.036*cos(18*t)))
    tube([vine(i*.055) for i in range(52)],.011,'53442c',2,5)
    for i in range(65):
        t=.17+i*.04
        p=vine(t)
        a=i*2.39996
        d=X*cos(a)+Z*sin(a)
        q=p+.12*d+Y*rng.uniform(-.07,.132)
        tube([p,q],.003,'48592b',2,4)
        for s in (-1,1):
            side=d.cross(Y)*s
            grid([[q+(d*.085+side*.085+Y*.062)*u-Y*.081*u*u+(d-side)*v*w+Y*.012*(1-abs(v))
                   for v in (-1,0,1)] for u,w in [(0,.001),(.35,.024),(.67,.021),(1,.001)]],
                 rng.choice(['658033','486529','839846','334824']),2)
        if i%6==2:
            for j in range(10):
                b=j*2.4
                v=X*cos(b)+Y*sin(b)
                u=v.cross(Z)
                length=.057-j*.004
                grid([[q+v*length*t+Z*(.025+.0035*j+.017*t*t)+u*length*h*s
                       for s in [-1,0,1]] for t,h in [(0,.02),(.62,.59),(1,.41)]],
                     'edac9f' if j<5 else 'c55265',2)
save('CartRose')

# Superelliptic linen cushions, compressed around stitched buttons.
def power(x,k):
    return copysign(abs(x)**k,x)


def pillow(c,a,b,d,rgb,seam):
    def point(t,h):
        u=power(cos(t)*cos(h),.63)
        v=power(sin(t)*cos(h),.63)
        depth=power(sin(h),.66)
        tuck=sum(exp(-((u-x)**2+(v-y)**2)*51) for x in [-.42,.42] for y in [-.45,.45])
        return c+a*u+b*v+d*depth*(1-.36*tuck+.025*sin(18*t)*cos(h))
    grid([[point(t*tau/40,pi*(j/20-.5)*.999) for t in range(41)] for j in range(21)],rgb,3)
    tube([point(t*tau/56,0) for t in range(57)],.006,seam,3,5)


pillow(V((0,.54,-.01)),X*.488,Z*.414,Y*.147,'d6bd95','79634f')
pillow(V((0,1,-.23)),X*.418,Y*.45-Z*.13,Z*.148,'ebd9b4','a88b60')
pillow(V((.133,.853,.04)),X*.26+Y*.065,Y*.23-Z*.068-X*.049,Z*.118,'b55838','f1b66b')
save('Linen')

# A compact Salvia clump with opposite leaves and whorls of small florets.
for i in range(7):
    a=i*2.4
    d=X*cos(a)+Z*sin(a)
    p=d*.047-Y*.16
    h=rng.uniform(.34,.55)
    axis=Y*h+d*.094
    tube([p,p+axis*.97],.0035,'60783d',2,4)
    for j in range(6):
        v=d.cross(Y)*(-1)**j
        q=p+axis*(.08*j+.08)
        grid([[q+(v*.125+d*.031)*t+Y*(.19*t-.15*t*t)+d*w*s
               for s in [-1,0,1]] for t,w in [(0,.001),(.39,.031),(.75,.017),(1,.001)]],'698347',2)
    for j in range(12):
        v=X*cos(j*2.4)+Z*sin(j*2.4)
        q=p+axis*(.56+.036*j)
        w=.022-.0009*j
        grid([[q+(Y*.028+v*w)*t+v.cross(Y)*s*width*w for s in [-1,0,1]]
              for t,width in [(0,.12),(.6,.46),(1,.28)]],rng.choice(['a18bd2','8861b8','774296','c89fce']),2)
save('Sage')
