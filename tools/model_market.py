"""Blender 4.3.2, metre units. Local front is -Y (+Z after glTF conversion)."""
from math import sin, cos, pi, tau
from pathlib import Path
from random import Random

import bpy
from mathutils import Vector as V

bpy.ops.wm.read_factory_settings(use_empty=True)
out = Path(__file__).resolve().parents[1] / 'game/world/market'
rng = Random(1051)
up = V((0,0,1))


def radial(a):
    return V((cos(a),sin(a),0))


def part(name, bevel=0, smooth=True):
    mesh = bpy.data.meshes.new(name)
    mesh.from_pydata(verts, [], faces)
    mesh.update()
    uv = mesh.uv_layers.new()
    for f in mesh.polygons:
        f.use_smooth = smooth
        for i in f.loop_indices:
            j = mesh.loops[i].vertex_index
            x,y,z = verts[j]
            uv.data[i].uv = coords[j] or ((y if abs(f.normal.x)>.5 else x),z if abs(f.normal.z)<.6 else y)
    obj = bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    if bevel:
        edge = obj.modifiers.new('Soft cut','BEVEL')
        edge.width = bevel
        edge.segments = 2
        edge.harden_normals = True
        obj.modifiers.new('Face normals','WEIGHTED_NORMAL')
    verts.clear()
    faces.clear()
    coords.clear()


verts, faces, coords = [], [], []


def quad(points, mapped=False):
    n = len(verts)
    verts.extend(points)
    faces.append((n,n+1,n+2,n+3))
    coords.extend([(0,0),(1,0),(1,1),(0,1)] if mapped else [None]*4)


def board(x,y,z,w,d,h):
    n = len(verts)
    for c in (-1,1):
        for a,b in [(-1,-1),(1,-1),(1,1),(-1,1)]:
            verts.append((x+a*w/2,y+b*d/2,z+c*h/2))
            coords.append(None)
    faces.extend([(n+3,n+2,n+1,n),tuple(range(n+4,n+8))])
    for i in range(4):
        j = (i+1)%4
        faces.append((n+i,n+j,n+4+j,n+4+i))


def tube(points,r,steps=7):
    path = list(map(V,points))
    v = up
    length = 0
    for j,p in enumerate(path):
        t = (path[min(j+1,len(path)-1)]-path[max(j-1,0)]).normalized()
        if abs(t.dot(v))>.995:
            v = t.orthogonal()
        u = v.cross(t).normalized()
        v = t.cross(u)
        if j:
            length += (p-path[j-1]).length
        radius = r[j] if isinstance(r,list) else r
        for i in range(steps+1):
            a = tau*i/steps
            verts.append(p+radius*(cos(a)*u+sin(a)*v))
            coords.append((i/steps,length*.8))
            if i and j:
                k = len(verts)-1
                faces.append((k-steps-2,k-steps-1,k,k-1))


def tree(index):
    root = V((.07,0,1.02))
    tube([(0,0,-.28),(.02,.035,.15),(-.045,0,.61),root,(0,.09,1.6),(.17,.12,2.4),(.03,.1,3.38)],
         [.27,.18,.139,.126,.104,.07,.012],14)
    sprays = []
    for i in range(14):
        a = i*2.4 + rng.uniform(-.22,.22)
        direction = radial(a)
        base = root + up*(.106*i)
        elbow = base+direction*rng.uniform(.4,.74)+up*.47
        tip = elbow+direction*rng.uniform(.45,.94)+up*rng.uniform(.2,.84)
        tube([base,elbow,tip], [.077,.049,.014],8)
        for j in range(5):
            joint = elbow.lerp(tip,j/5)
            end = joint+radial(a+(-1)**j*.86)*rng.uniform(.32,.76)+up*rng.uniform(.13,.66)
            tube([joint,end], [.024,.007],5)
            sprays.append(end)
    for i in range(6):
        a = pi/2+(i-2.5)*.32
        # Each spur terminates at an exported grip marker. The Godot
        # adapter subtracts only the stalk length after tree scaling.
        tip = radial(a)*rng.uniform(1.31,1.53)+up*rng.uniform(1.23,1.54)
        fork = radial(a)*.93+up*1.81
        tube([root+up*.52,fork,tip],[.035,.016,.004],6)
        for tier in range(3):
            end = tip.copy()
            if tier:
                end += radial(a+pi/2)*(1 if tier==1 else -1)*rng.uniform(.085,.136)
                end += up*rng.uniform(.07,.186)-radial(a)*rng.uniform(.04,.14)
                tube([fork.lerp(tip,.45),end+up*.055,end],[.009,.005,.003],5)
            marker = bpy.data.objects.new(f'Spur{index}_{i+6*tier}',None)
            marker.location = end
            bpy.context.collection.objects.link(marker)
        sprays.append(tip+up*.39)
        tube([(.01,0,.23),radial(i)*.48-up*.09],[.105,.039],7)
    part('Trunk'+str(index))
    for end in sprays:
        for j in range(10):
            a = rng.random()*tau
            p = end+radial(a)*rng.random()*.38+up*rng.uniform(-.19,.18)
            u = radial(a+pi/2)*rng.uniform(.23,.41)
            v = up*rng.uniform(.12,.39)+radial(a)*rng.uniform(-.26,.27)
            quad([p-u-v,p+u-v,p+u+v,p-u+v], True)
    part('Sprays'+str(index))


for variant in range(2):
    tree(variant)

# Five slightly lobed ribs, narrower foot and a dimple at the stalk.
for j,(r,h) in enumerate([(0,-.038),(.023,-.043),(.037,-.028),(.047,.003),(.048,.022),(.039,.039),(.021,.046),(.008,.038),(0,.033)]):
    for i in range(21):
        a = tau*i/20
        verts.append(radial(a)*r*(1+.037*cos(5*a))+up*(h+.002*sin(5*a)*r/.045))
        coords.append((i/20,j/8))
        k = len(verts)-1
        if i and j:
            faces.append((k-22,k-21,k,k-1))
part('Apple')
tube([(0,0,.032),(.003,0,.055),(.009,0,.072)],.0026,5)
part('Stem')
quad([(.004,0,.058),(.032,-.014,.064),(.069,0,.055),(.033,.014,.067)])
part('Leaf')

# Willow picking basket with two rigid wrapped grips.
def rim(a,t,offset=0):
    return V(((.204+.044*t+offset)*cos(a),(.142+.039*t+offset)*sin(a),.012+.21*t))


for j in range(12):
    tube([rim(i*tau/64,j/11,.009*cos(i*pi/2+j*pi)) for i in range(65)],.0098,5)
for j in range(32):
    tube([rim(j*tau/32,t) for t in (0,.5,1)],.007,5)
for t in (0,1):
    tube([rim(i*tau/48,t) for i in range(49)],.012,7)
for side in (-1,1):
    tube([(side*.225,.077*cos(i*pi/16),.218+.072*sin(i*pi/16)) for i in range(17)],.014,8)
for i in range(-7,8):
    tube([(i*.026,s*.14*(1-(i/8)**2)**.5,.012) for s in [-1,1]],.014,5)
part('Willow')

# Slatted shipping boxes and a deep timber counter with removable trays.
for s in (-1,1):
    for t in (-1,1):
        board(s*.28,t*.187,.115,.035,.034,.23)
    for i in range(3):
        board(0,s*.21,.044+i*.076,.62,.018,.063)
        if i==2:
            for t in (-1,1):
                board(s*.304,t*.143,.196,.018,.125,.06)
        else:
            board(s*.304,0,.044+i*.076,.018,.4,.063)
for j in range(5):
    board(0,(j-2)*.078,.012,.57,.073,.021)
part('Crate',.003,False)
for s in (-1,1):
    for t in (-1,1):
        board(1.24*s,.46*t,1.05,.094,.094,2.38)
    board(0,s*.46,2.19,2.69,.089,.145)
    board(0,s*.46,.21,2.63,.092,.1)
    board(s*1.24,0,2.22,.084,1.53,.09)
    tube([(s*.78,-.47,2.18),(s*1.24,-.47,1.73)],.05,6)
for j in range(6):
    board(0,(j-2.5)*.19,.87,2.79,.185,.061)
for j in range(17):
    board((j-8)*.139,-.45,.48,.132,.048,.71)
board(0,-.54,1.95,1.85,.055,.32)
part('Joinery',.006,False)
for parity in (0,1):
    for j in range(parity,15,2):
        x = (j-7)*.2
        for i in range(6):
            a,b = x-.1+i/30,x-.1+(i+1)/30
            def edge(p):
                return 2.24+.014*cos((p-x)*10*pi)
            quad([(a,-.84,edge(a)),(b,-.84,edge(b)),(b,.78,edge(b)+.32),(a,.78,edge(a)+.32)])
            quad([(a,-.84,edge(a)),(b,-.84,edge(b)),(b,-.84,2.134-.072*sin((i+1)*pi/6)),(a,-.84,2.134-.072*sin(i*pi/6))])
    part(['Canvas','Stripe'][parity])
# Free-standing hose reel with crank, spray wand, brass couplings and bucket.
for s in (-1,1):
    tube([(.24*s,-.32,.023),(.24*s,.12,.023),(.24*s,.025,.68),(.24*s,-.32,.023)],.022)
    tube([(.21*s,.21*cos(i*tau/30),.5+.21*sin(i*tau/30)) for i in range(31)],.015)
    for i in range(6):
        tube([(.21*s,0,.5),(.21*s,.21*cos(i*tau/6),.5+.21*sin(i*tau/6))],.012)
tube([(-.28,0,.5),(.29,0,.5),(.29,0,.66),(.39,0,.66)],.018)
tube([(-.23,.05,.52),(-.23,.14,1.04),(.23,.14,1.04),(.23,.05,.52)],.022)
tube([(.38,-.2,.15),(.48,-.22,.94)],.021)
part('Alloy')
for j in range(2):
    tube([(-.18+.36*i/192,(.14+j*.035)*cos(i*pi/8),.5+(.14+j*.035)*sin(i*pi/8)) for i in range(193)],.017,6)
tube([(.18,0,.36),(.18,-.26,.12),(.31,-.48,.047),(.49,-.54,.034),(.59,-.23,.035),(.38,-.2,.15)],.016)
tube([(.45,-.22,.72),(.48,-.22,.92)],.036)
part('Hose')
tube([(-.54,-.17,.01),(-.54,-.17,.31)],[.13,.173],24)
tube([(.48,-.22,.92),(.49,-.22,1.02)],[.03,.056],12)
part('Pail')
bpy.ops.export_scene.gltf(filepath=str(out/'Harvest.glb'),export_format='GLB',export_apply=True,export_materials='NONE')
