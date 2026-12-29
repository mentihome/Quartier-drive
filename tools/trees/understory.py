"""Lower scaffold branches of the M01 oak. Metres in Blender Z-up space."""
import math
import random
from pathlib import Path
import bpy
from mathutils import Vector, Quaternion

bpy.ops.wm.read_factory_settings(use_empty=True)
rng = random.Random(146)
up = Vector((0,0,1))
bark, leaves = ([],[],[]), ([],[],[])


def ribbon(mesh, rows, closed):
    points, faces, uv = mesh
    width = len(rows[0])
    length = 0
    for j, ring in enumerate(rows):
        if j:
            length += (ring[0]-rows[j-1][0]).length
        for i, p in enumerate(ring):
            points.append(p)
            uv.append((i/(width-1),length if closed else j/(len(rows)-1)))
            k = len(points)-1
            if j and i:
                faces.append((k-width-1,k-width,k,k-1))


def branch(path, radius, count):
    rows=[]
    for j,p in enumerate(path):
        axis=(path[min(j+1,len(path)-1)]-path[max(0,j-1)]).normalized()
        tangent=axis.cross(up).normalized()
        normal=axis.cross(tangent)
        r=radius*(1-.93*j/(len(path)-1))
        rows.append([p+r*(tangent*math.cos(i*math.tau/count)+normal*math.sin(i*math.tau/count))
                     for i in range(count+1)])
    ribbon(bark,rows,True)


def leaf(p,angle,length):
    blade=Vector((math.cos(angle),math.sin(angle),rng.uniform(-.69,.48))).normalized()
    side=blade.cross(up).normalized()
    side.rotate(Quaternion(blade,rng.uniform(-1.2,1.2)))
    rows=[]
    widths=[.01,.15,.11,.24,.16,.28,.2,.23,.015]
    for j,width in enumerate(widths):
        t=j/(len(widths)-1)
        centre=p+length*(blade*t+up*(.23*t-.34*t*t))
        rows.append([centre+length*width*(side*i-up*abs(i)*.22) for i in [-1,0,1]])
    ribbon(leaves,rows,False)


# Long spreading lower limbs and upright leaders grow into different gaps.
# Keep the whole near-field layer in two batches, including the fine shoots.
scaffold = [
    # azimuth, insertion, reach, lift, sweep
    (.46,2.43,3.88,1.35,.55), (2.36,2.58,4.22,1.12,-.63),
    (3.97,2.78,3.74,1.53,.38), (5.61,2.36,3.57,1.35,-.74),
    (1.52,2.95,3.37,3.18,-.56), (3.07,3.15,3.75,2.81,.85),
    (4.81,3.36,3.19,3.94,-.48), (6.1,3.02,2.86,4.46,.61)
]
for angle,height,span,lift,sweep in scaffold:
    d=Vector((math.cos(angle),math.sin(angle),0))
    lateral=d.cross(up)
    path=[up*height]
    for t in [.13,.31,.49,.72,.86,1.]:
        rise=lift*(1-(1-t)**1.7)+rng.uniform(-.11,.11)
        path.append(d*span*t+lateral*(sweep*t*t+rng.uniform(-.16,.16))+up*(height+rise))
    branch(path,.145 if lift<2 else .112,9)
    for j in range(2,7):
        start=path[j]
        direction=(d*rng.uniform(.36,.93)+lateral*(-1)**j*rng.uniform(.48,1.)).normalized()
        reach=rng.uniform(.72,1.43)
        rise=rng.uniform(.03,.78)
        fork=[start]+[start+direction*reach*t+up*(rise*t+.21*math.sin(t*math.pi))
                      +lateral*rng.uniform(-.12,.12) for t in [.38,.69,1.]]
        branch(fork,.038,6)
        for index in range(1,4):
            tip=fork[index]
            for side in ([-1,1] if index!=1 else [1]):
                end=tip+d*rng.uniform(.19,.54)*side+up*rng.uniform(-.36,.43)+direction*.23
                end.z=max(3.05,end.z)
                shoot=[tip,tip.lerp(end,.55)+up*.09,end]
                branch(shoot,.009,4)
                count=rng.randint(5,8)
                for k in range(count):
                    t=.19+.81*k/(count-1)
                    p=shoot[0].lerp(shoot[1],t*2) if t<.5 else shoot[1].lerp(end,t*2-1)
                    leaf(p,angle+2.4*k+rng.uniform(-.55,.55),rng.uniform(.112,.217))

for name,(points,faces,coords) in [('Limbs',bark),('Flush',leaves)]:
    data=bpy.data.meshes.new(name)
    data.from_pydata(points,[],faces)
    data.update()
    uv=data.uv_layers.new()
    for loop in data.loops:
        uv.data[loop.index].uv=coords[loop.vertex_index]
    for f in data.polygons:
        f.use_smooth=True
    obj=bpy.data.objects.new(name,data)
    bpy.context.collection.objects.link(obj)
    print(name,len(faces)*2)
path=Path(__file__).resolve().parents[2]/'game/world/oak/Lower.glb'
bpy.ops.export_scene.gltf(filepath=str(path),export_materials='NONE')
