"""Original compact estate. Blender 4.3, metres, X towards the bonnet."""
from math import sin, cos, pi, tau, sqrt
from pathlib import Path
import bpy
from mathutils import Vector

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = {}


def surface(name, points, polygons):
    vertices, faces = parts.setdefault(name, ([], []))
    n = len(vertices)
    vertices.extend((x, -z, y) for x, y, z in points)
    faces.extend(tuple(n + i for i in face) for face in polygons)


def rings(name, rows, cap=True):
    size = len(rows[0])
    faces = []
    for i in range(len(rows)-1):
        for j in range(size):
            u, v = i*size+j, i*size+(j+1)%size
            faces.append((u, v, v+size, u+size))
    if cap:
        faces.extend([tuple(reversed(range(size))), tuple(range((len(rows)-1)*size, len(rows)*size))])
    surface(name, [p for row in rows for p in row], faces)


def box(name, p, dims, slope=0):
    x,y,z = p
    a,b,c = (d/2 for d in dims)
    rings(name,[[(x+i,y+j+i*slope,z+k) for j,k in [(-b,-c),(b,-c),(b,c),(-b,c)]] for i in [-a,a]])


def rod(name, points, radius, count=7):
    path = list(map(Vector,points))
    v = Vector((0,1,0))
    rows = []
    for i,p in enumerate(path):
        t = (path[min(i+1,len(path)-1)]-path[max(i-1,0)]).normalized()
        if abs(v.dot(t))>.99:
            v = t.orthogonal()
        u = v.cross(t).normalized()
        v = t.cross(u)
        rows.append([p+radius*(u*cos(tau*j/count)+v*sin(tau*j/count)) for j in range(count)])
    rings(name, rows)


def loft(name, data):
    # Rounded rectangular roof and glass sections with a distinct shoulder.
    rows = []
    for x,b,t,w,r in data:
        side = [(b,w*.98),(b+.018,w),(t-.04,r+.035),(t-.008,r),(t,r*.78)]
        rows.append([(x,y,z) for y,z in reversed(side)]+[(x,y,-z) for y,z in side])
    rings(name,rows)


def width(x):
    return .908-(.167 if x>0 else .083)*max(0,(abs(x)-1.74)/.38)**2


def shoulder(x):
    return .995-.048*x-.075*max(0,abs(x)-1.45)**2-.1*max(0,(x-1.62)/.5)**2


# Cut out the arches in the body itself so the coated panel is also the jet target.
xs = [-2.12,-2.08,-2,-1.87,-.82,-.42,0,.62,.8,1.85,1.925,2,2.055,2.085,2.12]
for axle in [-1.34,1.33]:
    xs += [axle+.405*cos(i*pi/14) for i in range(15)]
    xs += [axle-.425, axle+.425]
rows = []
for x in sorted(xs):
    w = width(x)
    d = min(abs(x+1.34),abs(x-1.33))
    low = .34+sqrt(max(0,.405**2-d*d)) if d<=.406 else .251
    top = shoulder(x)
    if x>1.76:
        low+=.138*((x-1.76)/.36)**2
    side = [(low,.655),(low,w-.035),(low+.036,w-.008),
            (low+(top-low)*.58,w),(top-.062,w-.012),(top-.026,w-.033),
            (top,w-.09),(top+.017,.608),(top+.029,.483)]
    rows.append([(x,y,z) for y,z in reversed(side)]+[(x,y,-z) for y,z in side])
rings('Body',rows)
loft('Glazing',[(-1.98,1.,1.109,.806,.722),(-1.68,1.02,1.48,.83,.672),
                (-1.53,1.,1.524,.833,.67),(-1.25,.992,1.541,.841,.68),(-1.05,.985,1.548,.846,.686),
                (-.46,.98,1.553,.847,.683),(.19,.947,1.517,.844,.671),
                (.32,.939,1.477,.841,.668),(1.052,.91,.983,.808,.713)])
loft('Roof',[(-1.842,1.47,1.526,.674,.621),(-1.49,1.48,1.571,.719,.644),
             (-.5,1.512,1.592,.724,.645),(.21,1.475,1.552,.701,.625),
             (.36,1.432,1.485,.68,.61)])
box('Dark',(0,.312,0),(3.72,.155,1.38))
for s in (-1,1):
    # Window reveals, belt, pillar caps, door seals, sill and roof rails.
    rod('Bright',[(-1.94,1.066,s*.811),(-1.64,1.466,s*.727),(-1.43,1.513,s*.716),
                  (-.46,1.528,s*.712),(.21,1.485,s*.705),(.95,.961,s*.819)],.019)
    rod('Bright',[(x,shoulder(x)-.005,s*.848) for x in (-1.91,-1.55,-.51,.74,1.02)],.014)
    for a,b,r,mat in [(-1.856,-1.57,.077,'Roof'),(-1.27,-1.17,.025,'Dark'),(-.46,-.48,.057,'Dark'),(.937,.245,.049,'Roof')]:
        rod(mat,[(a,shoulder(a),s*.835),(b,1.49,s*.694)],r,10)
    for x in (-.42,.8):
        rod('Seal',[(x+.024,.31,s*.899),(x,.56,s*.91),(x,.875,s*.905),(x,shoulder(x),s*.837)],.005)
    rod('Seal',[(-.905,.305,.89*s),(-.9,.74,.91*s),(-1.16,.932,.895*s),(-1.25,1.046,.845*s)],.005)
    box('Dark',(-.01,.28,.883*s),(1.86,.075,.066))
    box('Bright',(-.01,.302,.919*s),(1.81,.014,.008))
    for x in (-.936,-.244):
        box('Dark',(x,.841-.043*x,.904*s),(.176,.046,.021))
        box('Bright',(x,.853-.043*x,.921*s),(.158,.027,.021))
    rod('Dark',[(.676,1.002,.8*s),(.62,1.049,.952*s)],.033)
    box('Roof',(.62,1.075,.994*s),(.162,.095,.196))
    box('Bright',(.535,1.075,.997*s),(.009,.064,.151))
    rod('Dark',[(-1.54,1.527,.561*s),(-1.426,1.604,.561*s),(-.6,1.63,.561*s),(.02,1.602,.561*s),(.143,1.516,.561*s)],.028)
    for axle in (-1.34,1.33):
        arc = [(axle+.406*cos(i*pi/20),.34+.406*sin(i*pi/20),s*.901) for i in range(21)]
        rod('Dark',arc,.021)
        rod('Seal',[(x,y,.838*s) for x,y,z in arc],.061)
    # Rear light cluster wraps onto the quarter. Twin internal light guides.
    box('Dark',(-2.077,.848,.619*s),(.132,.165,.448))
    box('Lens',(-2.103,.855,.622*s),(.104,.14,.424))
    for y in (.82,.894):
        rod('Red',[(-2.159,y,.443*s),(-2.159,y,.756*s),(-2.137,y,.815*s),(-2.,y,.853*s),(-1.836,y,.881*s)],.013)
    box('Pearl',(-2.162,.852,.536*s),(.009,.027,.145))
    box('Red',(-2.132,.434,.724*s),(.027,.034,.162))
    # Swept housings and two narrow light pipes follow the curved wing.
    surround = [(1.756,.815,.887*s),(1.884,.763,.873*s),(2.,.716,.825*s),
                (2.075,.692,.761*s),(2.105,.677,.657*s),(2.11,.678,.425*s)]
    rod('Dark',surround,.061,10)
    for dy in (-.024,.021):
        rod('Pearl',[(x+.042*max(0,min(1,(x-1.96)/.13)),y+dy,z+s*.052*max(0,min(1,(abs(z)-.65)/.1))) for x,y,z in surround],.014)
    rod('Seal',[(x,shoulder(x)+.016,s*(width(x)-.148)) for x in [1.04,1.45,1.74,1.85,1.925,2.]],.004)
    box('Bright',(2.116,.455,.665*s),(.039,.026,.211))
    rod('Dark',[(-2.129,.37,s*.748),(-2.129,.654,s*.751),(-2.124,.719,s*.761)],.007)
    box('Bright',(-2.168,.325,s*.599),(.08,.072,.154))
    box('Dark',(-2.211,.325,s*.599),(.012,.051,.12))
for x in (-2.128,2.126):
    box("Dark",(x,.341,0),(.055,.116,1.57))
box('Dark',(-2.127,.571,0),(.036,.196,.688))
box('Pearl',(-2.153,.569,0),(.024,.116,.477))
box('Bright',(-2.147,.778,0),(.046,.026,.807))
box('Red',(-1.85,1.489,0),(.03,.023,.443))
rod('Dark',[(-2.,1.107,0),(-1.936,1.208,.184),(-1.956,1.179,.485)],.014)
for j in range(4):
    box('Dark',(2.125,.49+j*.052,0),(.039,.037,1.03))
box('Pearl',(2.153,.567,0),(.015,.104,.364))
# Hatch seal, tailgate release, a fictional mountain mark and plate fasteners.
for side in (-1,1):
    rod('Seal',[(-2.123,.44,.548*side),(-2.123,.46,.581*side),(-2.123,.745,.581*side)],.006)
    rod('Dark',[(-2.167,.568,.2*side),(-2.171,.568,.2*side)],.009)
    box('Red',(-2.168,.568,.153*side),(.004,.065,.043))
    box('Bright',(-2.172,.568,.153*side),(.004,.01,.03))
    box('Bright',(-2.172,.568,.153*side),(.004,.034,.009))
rod('Seal',[(-2.123,.44,-.548),(-2.123,.44,.548)],.006)
rod('Bright',[(-2.131,.849,-.094),(-2.131,.916,-.036),(-2.131,.871,.005),(-2.131,.95,.045),(-2.131,.849,.098)],.011)
box('Dark',(-2.134,.715,0),(.04,.048,.24))
box('Bright',(-2.154,.731,0),(.022,.016,.243))
for i in range(7):
    y=1.151+.044*i
    x=-1.988+.81*(y-1.109)
    rod('Seal',[(x,y,-.63),(x,y,.63)],.0026,4)
# Fixtures in local reel coordinates, independent of the removable spray lance.
def loop(name, radius, h, gauge):
    rod(name,[(-.54+radius*cos(i*tau/36),h,.17+radius*sin(i*tau/36)) for i in range(37)],gauge)
loop('BucketBand',.172,.307,.009)
loop('BucketBand',.161,.226,.004)
loop('BucketBand',.134,.032,.009)
rod('BucketBand',[(-.54+.177*cos(i*pi/24),.256+.154*sin(i*pi/24),.17+.08*sin(i*pi/24)) for i in range(25)],.005)
rod('BucketFeet',[(-.598,.406,.25),(-.482,.406,.25)],.013)
rings('Rinse',[[(-.54+.157*cos(i*tau/36),y,.17+.157*sin(i*tau/36)) for i in range(36)] for y in [.218,.221]])
for side in [-1,1]:
    for z in [-.083,.29]:
        box('BucketFeet',(.24*side,.022,z),(.098,.047,.092))
    rod('BucketBand',[(side*.236,0.5,0),(side*.267,.5,0)],.044,16)
rod('BucketFeet',[(-.167,1.04,-.14),(.167,1.04,-.14)],.031)
# Each wheel is drawn once per hub. Local +Z is outboard.
def revolve(key,profile):
    rings(key,[[(r*cos(i*tau/40),r*sin(i*tau/40),z) for i in range(40)] for r,z in profile],False)


revolve('Tyre',[(.21,.096),(.247,.11),(.294,.107),(.327,.09),(.34,.068),(.34,.04),(.334,.035),(.34,.03),(.34,-.03),(.334,-.035),(.34,-.04),(.34,-.073),(.316,-.101),(.216,-.105),(.21,.096)])
revolve('Rim',[(.209,.071),(.213,.108),(.229,.108),(.234,.089),(.234,-.075)])
revolve('Rotor',[(.001,.047),(.202,.047),(.202,-.04),(.001,-.04)])
revolve('Rim',[(.001,.121),(.051,.121),(.062,.108),(.057,.079)])
for i in range(5):
    a = i*tau/5
    for side in [-1,1]:
        b = a+side*.17
        rod('Rim',[(.048*cos(a),.048*sin(a),.094),(.116*cos(a),.116*sin(a),.082),(.218*cos(b),.218*sin(b),.105)],.014,6)
    rod('Rotor',[(.041*cos(a),.041*sin(a),z) for z in [.119,.127]],.008,6)

for name,(verts,faces) in parts.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    uv=mesh.uv_layers.new()
    for face in mesh.polygons:
        face.use_smooth=True
        for loop in face.loop_indices:
            x,y,z=verts[mesh.loops[loop].vertex_index]
            uv.data[loop].uv=(x if abs(face.normal.x)<.65 else y,z if abs(face.normal.z)<.7 else y)
    if name not in ('Rim','Tyre','Rotor'):
        edge=obj.modifiers.new('Rolled edge','BEVEL')
        edge.width=.014 if name in ('Body','Roof','Glazing') else .005
        edge.segments=2
        edge.angle_limit=1.16 if name not in ("Body","Glazing") else .94
        edge.harden_normals=True
        obj.modifiers.new('Weighted normals','WEIGHTED_NORMAL')
# Partition the bevelled skin while preserving its corner normals and UVs.
# Each opening leaf has its own painted outer panel, window and pull.
# The four hinge markers use the same origin as the body and wash mask.
for side, label in [(-1,"L"),(1,"R")]:
    for end, x in [("Front",.8),("Rear",-.42)]:
        pivot=bpy.data.objects.new("Hinge"+end+label,None)
        pivot.location=(x,-.895*side,.72)
        bpy.context.collection.objects.link(pivot)

def leaf(key, centre):
    x,z,y=centre.x,-centre.y,centre.z
    if key=="Body" and .285<y<1.07 and abs(z)>.859 and -1.25<x<.8:
        return "Rear" if x<-.42 else "Front"
    if key=="Glazing" and abs(z)>.68 and -1.25<x<.22:
        return "Rear" if x<-.46 else "Front"
    if key in ("Dark","Bright") and abs(z)>.898 and -.1<y+.043*x-.84<.04 and -1.04<x<-.14:
        return "Rear" if x<-.42 else "Front"
    return ""

deps=bpy.context.evaluated_depsgraph_get()
for key in ("Body","Glazing","Dark","Bright"):
    src=bpy.data.objects[key]
    evaluated=src.evaluated_get(deps)
    data=evaluated.to_mesh()
    pieces={}
    for face in data.polygons:
        end=leaf(key,face.center)
        group=key+end+("R" if face.center.y<0 else "L") if end else key
        pieces.setdefault(group,[]).append(face)
    for group, polygons in pieces.items():
        ids={}
        faces=[]
        normals=[]
        uv=[]
        for f in polygons:
            faces.append([ids.setdefault(i,len(ids)) for i in f.vertices])
            for i in f.loop_indices:
                normals.append(tuple(data.corner_normals[i].vector))
                uv.append(tuple(data.uv_layers.active.data[i].uv))
        new=bpy.data.meshes.new(group)
        new.from_pydata([data.vertices[i].co[:] for i in ids],[],faces)
        new.update()
        layer=new.uv_layers.new()
        for i,p in enumerate(uv):
            layer.data[i].uv=p
        for f in new.polygons:
            f.use_smooth=True
        new.normals_split_custom_set(normals)
        obj=bpy.data.objects.new("Split"+group,new)
        bpy.context.collection.objects.link(obj)
    evaluated.to_mesh_clear()
    bpy.data.objects.remove(src,do_unlink=True)
    for group in pieces:
        bpy.data.objects["Split"+group].name=group
out=Path(__file__).resolve().parents[1]/'game/world/market/Valley.glb'
bpy.ops.export_scene.gltf(filepath=str(out),export_format='GLB',export_apply=True,export_materials='NONE')
