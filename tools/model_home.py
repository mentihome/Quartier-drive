"""Build the stepped six-corner house on the festival lane with Blender 4.3.
Metres. X follows the front wall, Y points inside, Z is height above the door.
Rebuild with blender -b --factory-startup -P tools/model_home.py
"""
from collections import defaultdict
from math import cos, sin, tau
from pathlib import Path

import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = defaultdict(lambda: ([], []))
X, Y, Z = Vector((1, 0, 0)), Vector((0, 1, 0)), Vector((0, 0, 1))
W, D, H = 12.46, 10.22, 6.47


def face(key, *points):
    verts, faces = parts[key]
    faces.append(tuple(range(len(verts), len(verts) + len(points))))
    verts.extend(points)


def sweep(key, profile, shift):
    verts, faces = parts[key]
    n = len(profile)
    start = len(verts)
    verts.extend(profile)
    verts.extend(p + shift for p in profile)
    faces.append(tuple(reversed(range(start, start + n))))
    faces.append(tuple(range(start+n, start+2*n)))
    for i in range(n):
        a, b = start+i, start+(i+1) % n
        faces.append((a, b, b+n, a+n))


def board(key, p, x, y, z):
    base = p-(x+y+z)/2
    sweep(key, [base, base+x, base+x+y, base+y], z)


def pipe(a, b, radius, name='Zinc', n=12):
    axis = (b-a).normalized()
    u = axis.orthogonal().normalized()*radius
    v = axis.cross(u)
    sweep(name, [a+u*cos(tau*i/n)+v*sin(tau*i/n) for i in range(n)], b-a)


def wall(start, end, windows, door=False, clad=False):
    a, b = Vector((*start, 0)), Vector((*end, 0))
    width = (b-a).length
    u = (b-a).normalized()
    out = u.cross(Z)

    def panel(material, x, z, w, h, depth, stand=0):
        board(material, a+u*x+Z*z+out*stand, u*w, -out*depth, Z*h)

    panel('Stone', width/2, -.56, width, 1.12, .27, -.124)
    for level in range(2):
        low, high = (0, 3.18) if not level else (3.18, H)
        skin = 'Cedar' if clad and not level else 'Render'
        cursor = 0
        for center, span in windows:
            entry = door and center == 2.1 and not level
            bottom = .04 if entry else low+.88
            top = low+2.43
            left, right = center-span/2, center+span/2
            # Real openings. The solid returns and deep sills shadow the glazing.
            for l, r, lo, hi in [(cursor,left,low,high),(left,right,low,bottom),(left,right,top,high)]:
                panel(skin,(l+r)/2,(lo+hi)/2,r-l,hi-lo,.23,-.115)
            cursor = right
            height, mid = top-bottom, (bottom+top)/2
            panel('Recess',center,mid,span,height,.035,-.205)
            panel('Stone',center,bottom,span+.19,.105,.46,.004)
            panel('Zinc',center,top+.025,span+.20,.045,.31,.04)
            for side in (-1, 1):
                panel('Frame',center+side*(span/2-.048),mid,.096,height,.14,-.069)
                panel('Frame',center,mid+side*(height/2-.045),span,.09,.14,-.069)
            if entry:
                panel('Door',center,mid,span-.18,height-.16,.095,-.107)
                for x in range(9):
                    panel('Cedar',center-.48+x*.12,mid,.107,height-.2,.055,-.04)
                panel('Glass',center+.3,mid+.16,.28,1.45,.03,-.004)
                panel('Zinc',center-.39,1.11,.038,.68,.08,.034)
                continue
            panel('Glass',center,mid,span-.18,height-.18,.026,-.117)
            panel('Frame',center,mid,.065,height,.1,-.049)
            panel('Frame',center,top-.39,span,.055,.095,-.054)
            if span>1.8:
                for sign in (-1,1):
                    panel('Frame',center+sign*span*.25,mid,.055,height,.09,-.06)
            if level and span<1.8:
                for side in (-1,1):
                    sx = center+side*(span/2+.23)
                    panel('Door',sx,mid,.42,height+.055,.064,.067)
                    for i in range(16):
                        panel('Slats',sx,bottom+.13+i*.085,.337,.049,.039,.111)
                    for s in (-1,1):
                        panel('Zinc',sx,mid+s*.58,.37,.036,.05,.144)
        panel(skin,(cursor+width)/2,(high+low)/2,width-cursor,high-low,.23,-.115)
    panel('Zinc',width/2,3.18,width+.04,.058,.21,.008)


wall((0,0),(W,0),[(2.1,1.29),(5.15,1.66),(8.2,2.65),(10.99,1.34)],True,True)
wall((W,0),(W,D),[(2.5,1.54),(7,1.54)])
wall((W,D),(1.12,D),[(2,1.4),(5.7,2.6),(9,1.4)])
wall((1.12,D),(1.12,6.5),[(1.8,1.26)])
wall((1.12,6.5),(0,6.5),[])
wall((0,6.5),(0,0),[(1.76,1.47),(4.82,1.47)],clad=True)

# Gable on the street side. Vertical sawn boards with a cut-out loft window.
ridge, slope = D/2, .59
for i in range(73):
    y = (i+.5)*D/73
    top = H+min(y,D-y)*slope
    intervals = [(H,top)]
    if abs(y-ridge)<.84:
        intervals = [(H,6.89),(8.32,top)]
    for low, high in intervals:
        board('Cedar', Y*y+Z*((high+low)/2),X*.135,Y*.138,Z*(high-low))
board('Glass',Y*ridge+Z*7.6,X*.06,Y*1.76,Z*1.5)
for i in (-1,0,1):
    board('Frame',Y*(ridge+i*.82)+Z*7.6-X*.06,X*.142,Y*.078,Z*1.5)
for z in (6.89,8.32):
    board('Frame',Y*ridge+Z*z-X*.06,X*.14,Y*1.87,Z*.09)
face('Render', X*W+Z*H,X*W+Y*D+Z*H,X*W+Y*ridge+Z*(H+ridge*slope))
board('Cedar', X*(W/2)+Y*ridge+Z*(H-.12),X*W,Y*D,Z*.24)

# Eaves, scalloped courses, standing ridge caps, rafter tails and folded gutter.
peak = Y*ridge+Z*(H+ridge*slope)
for side in (-1,1):
    run = Y*side-Z*slope
    lip = peak+run*(ridge+.69)
    board('Clay', (peak+lip)/2+X*5.92, X*13.9, run*5.8, Z*.17)
    board('Cedar',lip+X*5.92-Z*.084,X*13.92,Y*.114,Z*.25)
    board('Cedar',(peak+lip)/2-X*1.03, X*.12,run*5.89,Z*.33)
    for j in range(17):
        board('Cedar',lip+X*(j*.82-.71)-run*.45-Z*.16,X*.115,run*.94,Z*.155)
    for row in range(18):
        for col in range(46):
            p = peak+run*(row*5.8/18)+X*(col*.302-1.02)+Z*.122
            profile = [p+X*x+Z*z for x,z in [(0,0),(.033,.034),(.073,.036),(.11,.009),(.3,.009),(.3,-.023),(0,-.023)]]
            # The solid roof below closes the underside. Draw only the exposed
            # rolled faces and front lip, sharing the silhouette with the low LOD.
            step=run*.326+Z*.019
            for a,b in zip(profile[:4],profile[1:5]):
                face('Tiles',a,b,b+step,a+step)
            face('Tiles',profile[0]+step,profile[4]+step,profile[5]+step,profile[6]+step)
    # Flush roof lights. The flashing laps over the rolled tile crests.
    down = run.normalized()
    normal = (Z + Y*(side*slope)).normalized()
    for x in (2.18, 10.68):
        centre = peak + run*2.68 + X*x + normal*.158
        board('Flash', centre, X*1.24, down*1.68, normal*.043)
        board('Recess', centre+normal*.039, X*1.10, down*1.52, normal*.056)
        board('Skylight', centre+normal*.071, X*.985, down*1.38, normal*.024)
        for edge in (-1,1):
            board('Flash', centre+X*(edge*.531)+normal*.089, X*.06, down*1.53, normal*.061)
            board('Flash', centre+down*(edge*.726)+normal*.089, X*1.05, down*.062, normal*.061)
        board('Zinc', centre+down*.823+normal*.04, X*1.25, down*.092, normal*.048)
    gutter = lip+Y*side*.125-Z*.035
    arc = [gutter+Y*(.106*cos(i*tau/20))-Z*(.106*sin(i*tau/20)) for i in range(11)]
    for a,b in zip(arc,arc[1:]):
        face('Zinc',a-X,b-X,b+X*12.9,a+X*12.9)
    for x in (-.88,12.84):
        for p in (arc[0],arc[-1]):
            pipe(p+X*x,p+X*(x+.15),.022)
    drain = gutter+X*.21
    bend = drain-Z*.25
    elbow = bend-Y*side*.68-Z*.39
    for a,b in [(drain,bend),(bend,elbow),(elbow,elbow-Z*5.75)]:
        pipe(a,b,.072)
for i in range(35):
    start=peak+Z*.14+X*(i*.40-1.03)
    pipe(start,start+X*.394,.139,'Clay')
board('Stone',Vector((3.25,6.2,9.12)),X*.65,Y*.58,Z*2.02)
board('Zinc',Vector((3.25,6.2,10.16)),X*.79,Y*.74,Z*.105)

# A covered timber terrace, set clear of the entry on the existing approach.
for x in (4.08,9.98):
    board('Cedar',Vector((x,-2.22,1.36)),X*.166,Y*.166,Z*2.72)
    board('Zinc',Vector((x,-2.22,.2)),X*.185,Y*.185,Z*.32)
    board('Cedar',Vector((x,-1.88,2.3)),X*.114,Y*.77+Z*.69,Z*.174)
board('Cedar',Vector((7.03,-2.22,2.65)),X*6.42,Y*.183,Z*.206)
for j in range(11):
    x=3.84+j*.638
    board('Frame',Vector((x,-1.2,2.895)),X*.082,Y*2.48+Z*.302,Z*.105)
    if j<10:
        board('Canopy',Vector((x+.319,-1.2,2.94)),X*.599,Y*2.45+Z*.30,Z*.044)
for j in range(17):
    board('Deck',Vector((7.03,-.077-j*.154,.081)),X*6.4,Y*.148,Z*.076)
board('Stone',Vector((7.03,-1.27,-.38)),X*6.31,Y*2.55,Z*.86)

# Deep glazing beads and drip edges for the existing terrace openings.
for x,w in [(5.15,1.66),(8.2,2.65),(10.99,1.34)]:
    for side in (-1,1):
        board('Reveal', Vector((x+side*(w/2+.044),-.036,1.655)),X*.076,Y*.135,Z*1.63)
    board('Reveal',Vector((x,-.055,2.49)),X*(w+.27),Y*.192,Z*.094)
    board('PorchMetal',Vector((x,-.195,.877)),X*(w+.23),Y*.143,Z*.044)
    for edge in (-1,1):
        board('PorchMetal',Vector((x+edge*w*.38,-.116,.771)),X*.05,Y*.185,Z*.16)
# Formed gutter and brackets along the existing glass eave.
for z,y,dy,dz in [(2.74,-2.475,.145,.027),(2.798,-2.54,.025,.138)]:
    board('PorchMetal',Vector((7.03,y,z)),X*6.58,Y*dy,Z*dz)
for i in range(11):
    board('PorchMetal',Vector((3.84+i*.638,-2.365,2.712)),X*.048,Y*.327,Z*.059)
for a,b in [(Vector((9.98,-2.493,2.73)),Vector((10.11,-2.22,2.53))),
            (Vector((10.11,-2.22,2.53)),Vector((10.11,-2.22,.13)))]:
    pipe(a,b,.042,'PorchMetal')

# A zinc-clad dormer for the entrance house only. The slope intersects
# the back of each cheek, leaving the tile courses intact below the front.
board('Dormer',Vector((6.72,3.53,8.56)),X*4.5,Y*2.86,Z*1.84)
board('Dormer',Vector((6.72,3.49,9.49)),X*4.81,Y*3.11,Z*.137)
for x in (5.69,7.75):
    board('DormerGlass',Vector((x,2.065,8.64)),X*1.76,Y*.06,Z*1.09)
    for offset in (-.88,0,.88):
        board('Dormer',Vector((x+offset,2.008,8.64)),X*.059,Y*.135,Z*1.18)
    board('Dormer',Vector((x,2.02,8.08)),X*1.92,Y*.29,Z*.068)

# Slatted gallery on the second house. The deck replaces the metal canopy.
board('Gallery',Vector((7.03,-1.24,3.124)),X*6.62,Y*2.55,Z*.148)
for i in range(7):
    x=3.82+i*1.07
    board('Gallery',Vector((x,-2.42,3.73)),X*.105,Y*.105,Z*1.1)
board('Gallery',Vector((7.03,-2.42,4.29)),X*6.61,Y*.168,Z*.081)
for j in range(47):
    board('Gallery',Vector((3.88+j*.137,-2.49,3.75)),X*.101,Y*.041,Z*.92)
for x in (3.82,10.24):
    board('Gallery',Vector((x,-1.2,4.29)),X*.168,Y*2.45,Z*.081)
    for j in range(17):
        board('Gallery',Vector((x,-.11-j*.137,3.75)),X*.044,Y*.1,Z*.92)

# Stitched canvas and a scalloped valance over the family terrace.
for j in range(22):
    x=3.84+(j+.5)*.29
    key='Awning' if j%2 else 'Stripe'
    board(key,Vector((x,-1.20,2.96)),X*.29,Y*2.45+Z*.3,Z*.034)
    edge=[Vector((x+.145*cos(tau*n/16),-2.417,2.70+.096*sin(tau*n/16))) for n in range(8,17)]
    sweep(key,edge+[Vector((x+.145,-2.417,2.82)),Vector((x-.145,-2.417,2.82))],-Y*.024)

for key in ('Chimney','Cap'):
    if key=='Chimney':
        board(key,Vector((9.62,5.94,9.42)),X*.69,Y*.64,Z*1.75)
    else:
        board(key,Vector((9.62,5.94,10.32)),X*.85,Y*.8,Z*.095)
        for x in (9.46,9.78):
            pipe(Vector((x,5.94,10.36)),Vector((x,5.94,10.72)),.128,key)
            pipe(Vector((x,5.94,10.72)),Vector((x,5.94,10.76)),.163,key)

for key,(vertices,faces) in parts.items():
    mesh=bpy.data.meshes.new(key)
    # glTF converts Blender +Y to Godot -Z. The survey depth runs along +Z.
    mesh.from_pydata([(x,-y,z) for x,y,z in vertices],[],[f[::-1] for f in faces])
    mesh.update()
    if key.endswith('Glass'):
        # One coordinate system per pane, independent of world rotation.
        uv=mesh.uv_layers.new()
        for k in range(0,len(vertices),8):
            group=vertices[k:k+8]
            axis=max((0,1),key=lambda i:max(v[i] for v in group)-min(v[i] for v in group))
            low=[min(v[i] for v in group) for i in (axis,2)]
            size=[max(v[i] for v in group)-m for i,m in zip((axis,2),low)]
            for poly in list(mesh.polygons)[k//8*6:k//8*6+6]:
                for j in poly.loop_indices:
                    v=vertices[mesh.loops[j].vertex_index]
                    uv.data[j].uv=((v[axis]-low[0])/size[0],(v.z-low[1])/size[1])
    obj=bpy.data.objects.new(key,mesh)
    bpy.context.collection.objects.link(obj)
    # Fine double bevels on each narrow muntin and gable batten cost
    # more than 30k triangles per building. Reserve them for the entrance.
    if key in ('Door','Deck'):
        bevel=obj.modifiers.new('Milled edge','BEVEL')
        bevel.width=.007
        bevel.segments=1
target=Path(__file__).resolve().parents[1]/'game/world/homes/Emme.glb'
bpy.ops.export_scene.gltf(filepath=str(target),export_apply=True,export_materials='NONE',export_animations=False)
