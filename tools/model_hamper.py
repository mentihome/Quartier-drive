"""Single-surface plaited willow basket. Blender 4.3, Z up."""
from math import cos, sin, tau, pi
from pathlib import Path
import bpy
from mathutils import Vector as V

bpy.ops.wm.read_factory_settings(use_empty=True)
verts,faces,colours=[],[],[]


def band(path, width, tone, sides=5):
    start=len(verts)
    v=V((0,0,1))
    for j,p in enumerate(path):
        axis=(path[min(j+1,len(path)-1)]-path[max(j-1,0)]).normalized()
        if abs(axis.dot(v))>.99:
            v=axis.orthogonal()
        u=v.cross(axis).normalized()
        v=axis.cross(u)
        for i in range(sides):
            a=i*tau/sides
            verts.append(p+width*(u*cos(a)+v*sin(a)))
            colours.append((*tone,1.))
            if j:
                k=start+(j-1)*sides
                b,c=k+i,k+(i+1)%sides
                faces.append((b,c,c+sides,b+sides))


def rim(a,t,r=0):
    return V(((.191+.039*t+r)*cos(a),(.136+.04*t+r)*sin(a),-.23+.216*t))


for i in range(32):
    band([rim(i*tau/32,j/12) for j in range(13)],.007,(.29,.115,.035))
for j in range(13):
    # Alternate the inside and outside strands at every upright.
    f=.77+.22*sin(j*1.7)
    band([rim(i*tau/64,j/12,.008*cos(i*pi/2+j*pi)) for i in range(65)],
         .0095,(.56*f,.265*f,.08*f))
for h in (0,1):
    band([rim(i*tau/48,h) for i in range(49)],.011,(.22,.074,.022),8)
for s in (-1,0,1):
    band([V((.213*cos(i*pi/28),s*.012,.178*sin(i*pi/28)-.032)) for i in range(29)],
         .009,(.36,.146,.04),8)
# Woven bottom, wound outwards for the carried view.
start=len(verts)
for i in range(48):
    verts.append(rim(i*tau/48,0))
    colours.append((.23,.092,.03,1.))
faces.append(tuple(reversed(range(start,start+48))))

# Map a square gingham grid to the ellipse. The warp stays parallel at centre.
start=len(verts)
for j in range(21):
    for i in range(25):
        a,b=(i-12)/12,(j-10)/10
        x,y=a*(1-b*b*.5)**.5,b*(1-a*a*.5)**.5
        h=.018-.036*(x*x+y*y)+.005*sin(17*x+4*y)
        verts.append((x*.23,y*.176,h))
        colours.append((.54,.032,.014,1.) if i%4<2 and j%4<2 else
                       ((.94,.76,.5,1.) if i%4>=2 and j%4>=2 else (.84,.25,.16,1.)))
        if i and j:
            k=start+j*25+i
            faces.append((k-26,k-25,k,k-1))
mesh=bpy.data.meshes.new('Hamper')
mesh.from_pydata(verts,[],faces)
mesh.update()
colour=mesh.color_attributes.new(name='Wicker',type='FLOAT_COLOR',domain='POINT')
for point,value in zip(colour.data,colours):
    point.color=value
for poly in mesh.polygons:
    poly.use_smooth=True
obj=bpy.data.objects.new('Hamper',mesh)
bpy.context.collection.objects.link(obj)
dest=Path(__file__).resolve().parents[1]/'game/world/summer/Hamper.glb'
bpy.ops.export_scene.gltf(filepath=str(dest),export_materials='NONE',export_vertex_color='ACTIVE',export_animations=False)
