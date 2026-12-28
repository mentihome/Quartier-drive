"""Festival furniture. Blender 4.3, metre coordinates in Godot's X/Y/Z order."""
from collections import defaultdict
from math import sin, cos, pi, tau
from pathlib import Path
import bpy
from mathutils import Vector as V

bpy.ops.wm.read_factory_settings(use_empty=True)
parts = defaultdict(lambda: ([], []))
X,Y,Z = V((1,0,0)), V((0,1,0)), V((0,0,1))


def strip(name, rows, wrap=True):
    vertices, faces = parts[name]
    start = len(vertices)
    n = len(rows[0])
    for row in rows:
        vertices.extend(row)
    for j in range(len(rows)-1):
        for i in range(n if wrap else n-1):
            a, b = start+j*n+i, start+j*n+(i+1)%n
            faces.append((a,b,b+n,a+n))


def rod(name, path, radius, sides=7):
    rows = []
    u = (path[1]-path[0]).orthogonal().normalized()
    for i,p in enumerate(path):
        axis = (path[min(i+1,len(path)-1)]-path[max(0,i-1)]).normalized()
        v = axis.cross(u).normalized()
        u = v.cross(axis)
        rows.append([p+radius*(u*cos(tau*j/sides)+v*sin(tau*j/sides)) for j in range(sides)])
    strip(name, rows)


def ring(name, p, a, b, radius, n=36):
    rod(name,[p+a*cos(tau*j/n)+b*sin(tau*j/n) for j in range(n+1)],radius)


def oval(name, p, a, b, c, n=20):
    rows=[]
    for j in range(11):
        t=pi*(j/10-.5)*.995
        rows.append([p+c*sin(t)+cos(t)*(a*cos(tau*i/n)+b*sin(tau*i/n)) for i in range(n)])
    strip(name, rows)


def turn(name, profile, n=48):
    strip(name, [[r*(X*cos(i*tau/n)-Z*sin(i*tau/n))+Y*h for i in range(n)] for r,h in profile])


# Freestanding cane egg. The ribs sweep around an open front.
ring('SeatIron',Y*.04,X*.66,Z*.63,.04)
rod('SeatIron',[V((0,h,z)) for h,z in [(0,-.62),(.8,-.82),(1.45,-.77),(1.95,-.58),(2.24,-.26),(2.3,.03)]],.049,12)
for i in range(5):
    ring('SeatIron',Y*(2.25-i*.052),(.025*X if i%2 else .025*Z),Y*.043,.007,12)


def shell(t,a):
    return V((.65*sin(t)*cos(a),1.14+.91*cos(t),.55*sin(t)*sin(a)+.09*cos(t)))


for i in range(25):
    a=.41-(pi+.82)*i/24
    rod('SeatCane',[shell(j*pi/24,a) for j in range(25)],.026 if i in (0,24) else .011)
for j in range(1,23):
    t=j*pi/23
    rod('SeatWeave',[shell(t,.41-(pi+.82)*i/48)+Y*(.009*cos(i*pi*.5+j*pi)) for i in range(49)],.009,5)
oval('SeatLinen',V((0,.54,-.01)),X*.52,Y*.16,Z*.45)
oval('SeatLinen',V((0,1,-.25)),X*.47,Y*.49-Z*.14,Z*.17)
oval('SeatOchre',V((.16,.86,.04)),X*.31+Y*.08,Y*.25-Z*.09,Z*.115)
ring('SeatWeave',V((0,.55,0)),X*.52,Z*.45,.012)

# Rolled black steel cooking plate and tapered ventilated pedestal.
turn('FireIron',[(.004,.02),(.33,.02),(.33,.043),(.225,.061),(.23,.225),(.375,.274),(.53,.432),(.546,.477),(.52,.488),(.355,.327),(.004,.25)],64)
turn('FireRim',[(.295,.483),(.571,.483),(.58,.495),(.57,.517),(.305,.517),(.295,.503),(.295,.483)],80)
for r in (.31,.561):
    ring('FireIron',Y*.518,X*r,Z*r,.004,64)
for i in range(24):
    d=X*cos(i*tau/24)+Z*sin(i*tau/24)
    rod('FireRim',[d*.227+Y*.095,d*.229+Y*.177],.012)
for j in range(5):
    d=X*cos(j*2.4)+Z*sin(j*2.4)
    rod('FireLog',[d*.242+Y*.422,d*.055+Y*(.51+.022*j)],.048,9)
turn('FireCoal',[(.004,.406),(.338,.408)])

# Chamfered rectangular sections. Sweep along the cabinet width.
def moulding(name,p,w,h,depth,r=.008):
    contour=[]
    for j in range(4):
        for i in range(4):
            a=(j+i/3)*pi/2
            contour.append(Y*((h/2-r)*(1 if j in (0,3) else -1)+r*cos(a))+
                           Z*((depth/2-r)*(1 if j<2 else -1)+r*sin(a)))
    strip(name,[[p+X*x+d*scale for d in contour] for x,scale in
                [(-w/2,.0001),(-w/2,.98),(-w/2+.003,1),(w/2-.003,1),(w/2,.98),(w/2,.0001)]])

moulding('CartEnamel',Y*.788,1.796,.76,.816,.051)
moulding('CartEnamel',Y*1.185,1.875,.124,.889,.037)
for y in (.443,1.136,1.243):
    moulding('CartBrass',Y*y,1.855,.017,.88)
for side in (-1,1):
    for i in range(35):
        x=(i-17)*.049
        if abs(x)<.47 and side>0: continue
        rod('CartFlute',[V((x,.504,side*.407)),V((x,1.078,side*.407))],.009)
    for i in range(10):
        y=.705+.031*i
        rod('CartFlute',[V((side*.9,y,-.22)),V((side*.9,y,.22))],.009)
    rod('CartBrass',[V((.86,1.1,side*.31)),V((1.046,1.187,side*.31)),V((1.12,1.19,side*.31))],.017)
rod('CartEnamel',[V((1.12,1.19,-.33)),V((1.12,1.19,.33))],.031)
for y in (.647,.935):
    rod('CartBrass',[V((-.41,y,.417)),V((.41,y,.417))],.006)
# Rimmed pans and ridges of gelato under the display.
for j in range(5):
    p=V(((j-2)*.317,1.263,0))
    moulding('CartSteel',p,.308,.055,.562,.022)
    for k in range(5):
        h=.056+.035*(.5+.5*cos(k*3+j))
        oval('CartFlavour'+str(j),p+Z*(k-2)*.096+Y*.027,X*.129,Y*h,Z*.08,8)
# Cart wheels with separate tyres, rims, spokes and hubs.
# A tall spoked pair under the display and two swivelling castors.
for side in (-1,1):
    p=V((.52,.414,side*.51))
    ring('CartTyre',p,X*.371,Y*.371,.043,56)
    ring('CartBrass',p,X*.338,Y*.338,.012,52)
    ring('CartSteel',p,X*.326,Y*.326,.014,52)
    oval('CartSteel',p,X*.062,Y*.062,Z*.085,14)
    for i in range(24):
        a=tau*i/24
        u=a+.29*(-1 if i%2 else 1)
        rod('CartSteel',[p+Z*.034*side+X*.041*cos(u)+Y*.041*sin(u),
                         p+.328*(X*cos(a)+Y*sin(a))],.005,5)
    q=V((-.72,.114,.326*side))
    ring('CartTyre',q,X*.086,Y*.086,.028,24)
    oval('CartSteel',q,X*.074,Y*.074,Z*.034,12)
    for k in (-1,1):
        rod('CartSteel',[q+Z*.037*k,q+Z*.037*k+Y*.13+X*.043],.016)
    rod('CartFlute',[q+Y*.13+X*.043,q+Y*.326+X*.043],.043,10)
rod('CartSteel',[V((.52,.414,-.51)),V((.52,.414,.51))],.041)

# Curved display case with brass end rails and transparent front.
def profile(x):
    return [V((x,1.29+.43*sin(i*pi/24),.385*cos(i*pi/24))) for i in range(13)]+[V((x,1.72,-.28))]
strip('CartGlass',[profile(-.81),profile(.81)],False)
for x in (-.82,.82):
    rod('CartEnamel',profile(x),.025)
    strip('CartGlass',[[V((x,1.29,q.z)) for q in profile(x)],profile(x)],False)
    rod('CartEnamel',[V((x,1.29,-.28)),V((x,1.72,-.28))],.023)
moulding('CartEnamel',V((0,1.717,-.154)),1.72,.047,.328,.019)
moulding('CartLight',V((0,1.682,-.018)),1.57,.019,.026)
for z in (.39,-.28):
    rod('CartBrass',[V((-.82,1.29,z)),V((.82,1.29,z))],.018)
rod('CartBrass',[V((-.82,1.72,0)),V((.82,1.72,0))],.019)

# Wicker shades. Origin on hanging loop.
rod('PendantCane',[Y*.035,-Y*.34],.009)
for j in range(12):
    y=.135+j*.026
    r=.087+.052*sin(pi*j/11)
    ring('PendantCane',-Y*y,X*r,Z*r,.005,18)
for j in range(8):
    d=X*cos(j*pi/4)+Z*sin(j*pi/4)
    rod('PendantCane',[-Y*(.135+i*.026)+d*(.087+.052*sin(i*pi/11)) for i in range(12)],.005,4)
oval('PendantSilk',-Y*.278,X*.118,Z*.118,Y*.167,12)

# Wrought iron trellis, with an open middle for the display.
for z in (-.46,.46):
    arch=[V((-1.16,0,z))]+[V((-1.16*cos(t),1.79+.73*sin(t),z)) for t in (pi*i/24 for i in range(25))]+[V((1.16,0,z))]
    rod('CartArch',arch,.021)
for i in range(13):
    t=i*pi/12
    p=V((-1.16*cos(t),1.79+.73*sin(t),0))
    rod('CartArch',[p-Z*.46,p+Z*.46],.011)
    if i%2:
        rod('CartArch',[p,p-Y*.107],.01)
        oval('CartLight',p-Y*.143,X*.045,Z*.045,Y*.058,8)
for side in (-1,1):
    for j in range(5):
        p=V((side*1.16,.2+j*.32,0))
        rod('CartArch',[p-Z*.46,p+Z*.46],.012)
        for sign in (-1,1):
            rod('CartArch',[p-Z*(.46*sign),p+Y*.32+Z*(.46*sign)],.006)

# Stage truss. Housed rafters with rolled steel shoes and exposed pegs.
for z in (-1.6,1.6):
    moulding('StageOak',V((0,2.99,z)),5.44,.203,.204,.015)
    for side in (-1,1):
        x=side*2.35
        moulding('StageOak',V((x,1.78,z)),.174,2.534,.173,.014)
        moulding('StageIron',V((x,.698,z)),.194,.158,.193,.009)
        for y in (.717,2.349,2.89):
            oval('StageIron',V((x,y,z-.096)),X*.021,Y*.021,Z*.016,8)
        rod('StageOak',[V((x,2.22,z)),V((side*1.61,3,z))],.094,8)
for j in range(13):
    x=(j-6)*.434
    moulding('StageOak',V((x,3.158,0)),.099,.146,4.32,.014)
    moulding('StageIron',V((x,3.16,-2.156)),.107,.151,.044)
for j in range(20):
    moulding('StageOak',V((0,3.255,(j-9.5)*.205)),5.62,.054,.201,.008)
for z in (-2.052,2.052):
    moulding('StageIron',V((0,3.256,z)),5.65,.083,.039)

# Padded trampoline ring, bowed uprights and a closeable entrance.
turn('JumpPad',[(1.31,.78),(1.32,.87),(1.39,.907),(1.54,.91),(1.62,.865),(1.62,.75),(1.49,.74),(1.31,.78)],64)
turn('JumpMat',[(.002,.807),(1.33,.81)],64)
ring('JumpMark',Y*.812,X*.97,Z*.97,.009,64)
for i in range(8):
    a=i*tau/8
    d=X*cos(a)+Z*sin(a)
    rod('JumpPole',[d*1.56+Y*.75,d*1.59+Y*1.76,d*1.51+Y*2.6],.034)
    oval('JumpPad',d*1.51+Y*2.62,X*.057,Y*.068,Z*.057,10)
ring('JumpPole',Y*2.6,X*1.51,Z*1.51,.017,64)
for name,(verts,faces) in parts.items():
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata([(x,-z,y) for x,y,z in verts],[],faces)
    mesh.update()
    # Only the metals using baked roughness need a UV stream. Other
    # surfaces sample world coordinates or use a constant finish.
    uv=mesh.uv_layers.new() if name in ('FireRim','FireIron','CartEnamel','CartFlute','StageIron') else None
    for f in mesh.polygons:
        f.use_smooth=True
        if uv is None: continue
        axes=sorted(range(3),key=lambda k:abs(f.normal[k]))[:2]
        for idx in f.loop_indices:
            pt=mesh.vertices[mesh.loops[idx].vertex_index].co
            uv.data[idx].uv=(pt[axes[0]],pt[axes[1]])
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
dest=Path(__file__).resolve().parents[1]/'game/world/summer/Fete.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_materials='NONE',export_animations=False)
