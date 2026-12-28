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

# Hammered fire bowl, tripod, split logs. Charcoal is shaded in the game.
turn('FireIron',[(.004,.21),(.22,.23),(.38,.30),(.48,.41),(.51,.49),(.49,.49),(.46,.41),(.36,.33),(.2,.26),(.004,.25)])
ring('FireRim',Y*.49,X*.505,Z*.505,.021)
for i in range(3):
    d=X*cos(i*tau/3)+Z*sin(i*tau/3)
    rod('FireIron',[d*.36,d*.22+Y*.24],.035)
for j in range(5):
    a=j*2.4
    d=X*cos(a)+Z*sin(a)
    rod('FireLog',[d*.36+Y*.445,d*.08+Y*(.61+.035*j)],.067,9)
turn('FireCoal',[(.004,.44),(.46,.435)])

# Cart wheels with separate tyres, rims, spokes and hubs.
for x in (-.63,.63):
    for side in (-1,1):
        p=V((x,.316,side*.51))
        ring('CartTyre',p,X*.277,Y*.277,.038)
        ring('CartSteel',p,X*.242,Y*.242,.018)
        oval('CartSteel',p,X*.057,Y*.057,Z*.085,12)
        for i in range(14):
            a=tau*i/14
            rod('CartSteel',[p+Z*.033,p+.245*(X*cos(a)+Y*sin(a))],.007,5)
    rod('CartSteel',[V((x,.316,-.51)),V((x,.316,.51))],.034)

# The striped fabric follows a curved profile, scalloped at both edges.
for j in range(11):
    x=(j-5)*.2
    key='CartCoral' if j%2==0 else 'CartCream'
    strip(key,[[V((x+dx,2.51-.22*(z/.79)**2,z)) for dx in (-.1,.1)]
               for z in (i*.079 for i in range(-10,11))],False)
    for side in (-1,1):
        strip(key,[[V((x+.1*cos(t),h,.79*side)) for h in (2.29,2.18-.1*sin(t))]
                   for t in [pi*i/10 for i in range(11)]],False)
# Curved display case with brass end rails and transparent front.
def profile(x):
    return [V((x,1.29+.43*sin(i*pi/24),.385*cos(i*pi/24))) for i in range(13)]+[V((x,1.72,-.28))]
strip('CartGlass',[profile(-.81),profile(.81)],False)
for x in (-.82,.82):
    rod('CartBrass',profile(x),.021)
for z in (.39,-.28):
    rod('CartBrass',[V((-.82,1.29,z)),V((.82,1.29,z))],.018)
rod('CartBrass',[V((-.82,1.72,0)),V((.82,1.72,0))],.019)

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
    for f in mesh.polygons:
        f.use_smooth=True
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
dest=Path(__file__).resolve().parents[1]/'game/world/summer/Fete.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_materials='NONE',export_animations=False)
