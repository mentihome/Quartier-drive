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


for angle,height,span in [(.47,2.43,3.56),(2.45,2.58,3.95),(3.8,2.78,4.18),(5.57,2.36,3.72)]:
    d=Vector((math.cos(angle),math.sin(angle),0))
    lateral=d.cross(up)
    path=[d*span*t+lateral*w+up*(height+h) for t,w,h in [
        (0,0,0),(.13,.05,.48),(.32,-.05,.84),(.54,.16,1.01),
        (.7,.14,1.27),(.89,.31,1.18),(1,.45,1.32)]]
    branch(path,.137,10)
    for j in range(2,6):
        for sign in [-1,1]:
            direction=d*.57+lateral*sign*.87
            start=path[j]
            fork=[start,start+direction*.44+up*.22,start+direction*.78+up*.27,
                  start+direction*1.16+up*.12+d*.19]
            branch(fork,.039,7)
            for index in range(1,4):
                tip=fork[index]
                for side in [-1,1]:
                    end=tip+d*.37*side+up*rng.uniform(-.46,.36)+direction*.19
                    shoot=[tip,tip.lerp(end,.55)+up*.09,end]
                    branch(shoot,.009,4)
                    for k in range(7):
                        t=.24+k*.125
                        p=shoot[0].lerp(shoot[1],t*2) if t<.5 else shoot[1].lerp(end,t*2-1)
                        leaf(p,angle+2.4*k+rng.uniform(-.32,.32),rng.uniform(.124,.202))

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
