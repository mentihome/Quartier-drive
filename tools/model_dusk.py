"""Festival planting and lanterns, original Blender geometry in metres, Z up."""
from collections import defaultdict
from math import sin, cos, tau, pi, sqrt
from pathlib import Path
from random import Random
import bpy
from mathutils import Vector as V

bpy.ops.wm.read_factory_settings(use_empty=True)
root = Path(__file__).resolve().parents[1]/'game/world/summer'
rng = Random(1007)
parts = defaultdict(lambda: ([], [], [], []))
up = V((0,0,1))


def polar(a):
    return V((cos(a), sin(a), 0))


def tint(hexcode, k=1):
    return tuple(min(1, k*(int(hexcode[i:i+2],16)/255)**2.2) for i in (0,2,4))+(1.,)


def grid(key, rows, colour, shade=lambda u,v:1.):
    points, faces, colors, uv = parts[key]
    n = len(rows[0])
    for j,row in enumerate(rows):
        for i,p in enumerate(row):
            u,v = i/(n-1),j/(len(rows)-1)
            uv.append((u,v))
            colors.append(tint(colour, shade(u,v)))
            points.append(p)
            k = len(points)-1
            if i and j:
                faces.append((k-n-1,k-n,k,k-1))


def turned(key, p, profile, colour, n=12):
    grid(key,[[p+up*z+polar(i*tau/n)*r for i in range(n+1)] for z,r in profile],colour)


def rod(key,p,q,r,colour,n=6):
    axis=(q-p).normalized()
    x=axis.orthogonal().normalized()
    y=axis.cross(x)
    grid(key,[[centre+r*(x*cos(tau*i/n)+y*sin(tau*i/n)) for i in range(n+1)]
              for centre in [p,q]],colour)


def board(p,length,width,height,across=False,colour='aa7951'):
    x,y = length/2,width/2
    b=.004
    corners = [(x-b,y),(-x+b,y),(-x,y-b),(-x,-y+b),(-x+b,-y),(x-b,-y),(x,-y+b),(x,y-b),(x-b,y)]
    grid('Cedar',[[p+V((-j,i,z) if across else (i,j,z)) for i,j in corners]
                  for z in [-height/2,height/2]],colour,lambda u,v:.69+.31*v)
    for sign in [-1,1]:
        grid('Cedar',[[p+V((-j,i,height*sign/2) if across else (i,j,height*sign/2))
                      for i in [-x+b,x-b]] for j in [-y+b,y-b]],colour)


def leaf(p,a,length,width,rise,colour):
    d,side=polar(a),polar(a+pi/2)
    rows=[]
    for t in [0,.32,.66,.94,1]:
        centre=p+d*length*t+up*(rise*t+.034*sin(t*pi))
        rows.append([centre+(side*k-up*abs(k)*.28)*width*(.04+sin(t*pi)) for k in [-1,0,1]])
    grid('Geranium',rows,colour,lambda u,v:.43+.49*v+.14*abs(2*u-1))


def flower(key,p,axis,r,colour,count):
    x=axis.orthogonal().normalized()
    y=axis.cross(x)
    for i in range(count):
        a=tau*i/count
        mid=x*cos(a)+y*sin(a)
        side=axis.cross(mid)
        size=r*rng.uniform(.86,1.09)
        grid(key,[[p+size*(mid*t+side*k*w+axis*h) for k in (-1,1)]
                  for t,w,h in [(.11,.05,0),(.74,1.98/count,.13),(1.,1.24/count,.29)]],
             colour,lambda u,v:.48+.56*v)


def export(stem):
    for name,(verts,faces,colors,uv) in parts.items():
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(verts,[],faces)
        mesh.update()
        layer=mesh.uv_layers.new()
        for loop in mesh.loops:
            layer.data[loop.index].uv=uv[loop.vertex_index]
        paint=mesh.color_attributes.new(name='Color',type='BYTE_COLOR',domain='POINT')
        for i,col in enumerate(colors):
            paint.data[i].color=col
        for poly in mesh.polygons:
            poly.use_smooth=name not in ['Cedar','Brass','Pane']
        obj=bpy.data.objects.new(name,mesh)
        bpy.context.collection.objects.link(obj)
        print(stem,name,2*len(faces))
    bpy.ops.export_scene.gltf(filepath=str(root/(stem+'.glb')),export_materials='NONE',
        export_vertex_color='ACTIVE',export_all_vertex_colors=True,export_animations=False)
    bpy.ops.wm.read_factory_settings(use_empty=True)
    parts.clear()


for side in [-1,1]:
    for row in range(3):
        z=.064+row*.091
        board(V((0,side*.164,z)),.9,.025,.086,colour=['825439','a86e48','b58455'][row])
        board(V((side*.437,0,z)),.31,.024,.086,True)
    board(V((0,side*.167,.305)),.924,.05,.027)
    board(V((side*.437,0,.305)),.29,.05,.027,True)
    for x in [-.36,.36]:
        board(V((x,side*.181,.15)),.045,.017,.297,colour='775139')
        for z in [.061,.245]:
            p=V((x,side*.19,z))
            rod('Geranium',p,p+V((0,.004*side,0)),.007,'594734')
board(V((0,0,.266)),.86,.31,.026,colour='362919')
for j in range(9):
    base=V((-.374+.094*j,rng.uniform(-.09,.09),.268))
    for i in range(12):
        leaf(base+up*rng.uniform(0,.055),i*2.4+j,rng.uniform(.09,.194),
             rng.uniform(.034,.063),rng.uniform(-.038,.17),rng.choice(['557337','6f8c42','375a31']))
    centre=base+up*rng.uniform(.16,.315)
    rod('Geranium',base,centre,.004,'50762c',5)
    for i in range(13):
        z=1.-i/9.
        axis=polar(i*2.4)*sqrt(1-z*z)+up*z
        flower('Geranium',centre+axis*.054,axis,.036,
               rng.choice(['ff8293','ff6775','d84170','f3a4b3'] if j%3 else ['ffe0dd','fff2e1']),5)
export('Windowbox')

p=V((0,0,0))
turned('Brass',p,[(0,0),(.002,.126),(.014,.132),(.024,.127),(.034,.11),(.035,0)],'584339',8)
turned('Brass',p,[(.035,.11),(.049,.111),(.051,.106)],'d5a162',8)
turned('Pane',p,[(.045,.105),(.289,.105)],'ffcb75',8)
for i in range(8):
    q=polar(i*tau/8)*.11
    rod('Brass',q+up*.032,q+up*.284,.006,'83502b')
turned('Brass',p,[(.275,.114),(.28,.128),(.29,.128),(.294,.11),(.347,.054),(.358,.054),(.376,.049),(.378,0)],'74452e',8)
turned('Brass',p,[(.286,.129),(.292,.129)],'e5be79',8)
turned('Wax',p,[(.037,.055),(.212,.055),(.216,.05),(.207,0)],'ffcf75',20)
turned('Flame',p,[(.209,.001),(.234,.014),(.241,.011),(.272,.001)],'ffdf98')
for i in range(16):
    def handle(k):
        return polar(.46)*cos(k*pi/16)*.062+up*(.357+.102*sin(k*pi/16))
    rod('Brass',handle(i),handle(i+1),.004,'c99054')
export('Hurricane')

for i in range(44):
    angle=i*2.4
    d=polar(angle)
    q=polar(i*5.1)*rng.uniform(.006,.119)
    h=rng.uniform(.04,.16)
    tilt=d*rng.uniform(.018,.094)
    side=polar(angle+pi/2)*rng.uniform(.002,.006)
    grid('Verge',[[q+up*h*(t-.15*t*t)+tilt*t*t+side*k*(1.-t*.96) for k in [-1,1]]
                 for t in [0,.52,1]],rng.choice(['929845','b6b05e','617332','748e3c']),lambda u,v:.28+.9*v)
for i in range(4):
    q=polar(2.4*i)*.08
    top=q+up*rng.uniform(.15,.25)+polar(i)*.039
    rod('Oxeye',q,top,.002,'7b8136',4)
    flower('Oxeye',top,(up+polar(i)*.86).normalized(),.032,'fff4cc',11)
    turned('Oxeye',top,[(-.003,.009),(.005,.01),(.01,.002)],'f8b333',7)
export('Wayside')

# Refit the existing pitch floodlights. Local +Z becomes the optical axis.
def rim(w,h,bevel):
    x,y=w/2,h/2
    b=bevel
    return [(x-b,y),(-x+b,y),(-x,y-b),(-x,-y+b),(-x+b,-y),(x-b,-y),(x,-y+b),(x,y-b),(x-b,y)]


grid('Housing',[[V((i,j,z)) for i,j in rim(w,h,.032)] for w,h,z in [
    (.95,.36,-.104),(1.137,.483,-.043),(1.14,.486,.038),
    (1.12,.462,.059),(1.055,.397,.059),(1.055,.397,.015)]],'414449')
for z in [-.103,.012]:
    grid('Housing',[[V((i,j,z)) for i in [-.52,.52]] for j in [-.199,.199]],'292b2b')
for i in range(19):
    x=(i-9)*.048
    grid('Housing',[[V((x+a,b,z)) for b in [-.154,.154]]
                    for a,z in [(-.008,-.101),(-.006,-.145),(.006,-.145),(.008,-.101)]],'606569')
for i in range(10):
    for j in range(4):
        q=V(((i-4.5)*.104,(j-1.5)*.097,0))
        turned('Lens',q,[(.014,.046),(.031,.044),(.038,.034),(.045,0)],'d1ddea',8)
for sign in [-1,1]:
    q=V((sign*.48,0,-.124))
    rod('Housing',q,V((0,-.28,-.14)),.026,'44484b',8)
export('Flood')
