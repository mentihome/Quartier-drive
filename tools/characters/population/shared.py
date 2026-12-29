"""FBX skin binding for the existing MakeHuman Biped, in Blender metres."""
import bpy
from mathutils import Vector, Matrix


def map_skin(body, rig, donor, person, eyes):
    src = {b.name.removeprefix('Bip01 '): donor.matrix_world @ b.head_local for b in donor.data.bones}
    dst = {b.name: b.head_local.copy() for b in rig.data.bones}
    links = {}
    female = person['asset'].startswith('Female')
    def segment(a,b,start,end):
        u,v = src[b]-src[a],dst[end]-dst[start]
        links[a]=(start,src[a],dst[start],u.rotation_difference(v).to_matrix()*(v.length/u.length))
    scale = 1.055 if female else 1.
    shoulder = (src['L UpperArm']+src['R UpperArm'])/2.
    hip = src['Pelvis']
    middle = (dst['upperarm01.L']+dst['upperarm01.R'])/2.
    trunk = Matrix.Diagonal((person['build'],person['build'],(middle.z-dst['root'].z)/(shoulder.z-hip.z)))
    for name,bone in [('Pelvis','root'),('Spine','spine05'),('Spine1','spine03'),('Spine2','spine01'),('Neck','spine01')]:
        links[name]=(bone, shoulder, middle, trunk)
    for side in 'LR':
        p,s=side+' ','.'+side
        links[p+'Clavicle']=('spine01',shoulder,middle,trunk)
        for a,b,c,d in [('UpperArm','Forearm','upperarm01','lowerarm01'),
                        ('Forearm','Hand','lowerarm01','wrist'),('Hand','Finger2','wrist','finger3-1'),
                        ('Thigh','Calf','upperleg01','lowerleg01'),('Calf','Foot','lowerleg01','foot')]:
            segment(p+a,p+b,c+s,d+s)
        for part in ('Foot','Toe0'):
            links[p+part]=('foot'+s,src[p+'Foot'],dst['foot'+s],Matrix.Identity(3))
        for finger in range(5):
            for joint in range(3):
                key=p+'Finger'+str(finger)+(str(joint) if joint else '')
                name=f'finger{finger+1}-{joint+1}{s}'
                if joint<2:
                    segment(key,p+'Finger'+str(finger)+str(joint+1),name,f'finger{finger+1}-{joint+2}{s}')
                else:
                    links[key]=(name,src[key],dst[name],links[key[:-1]+'1'][3])
    eye=(src['LEye']+src['REye'])*.5
    for name in src.keys()-links.keys():
        target='head'
        for prefixes, replacement in [(('Jaw','BottomLip','MouthBottom','Tongue','Masseter'),'Jaw'),
                (('MouthCorner','Cheek','Caninus'),'Cheeks'),(('Eyebrow',),'Brow'),
                (('EyeBlinkTop',),'Blink'),(('EyeBlinkBottom',),'LidRaise')]:
            if name.endswith(prefixes):
                target=replacement
        links[name]=(target,eye,Vector((0,-.126,1.689)),Matrix.Identity(3)*scale)
    groups={g.index:links[g.name.removeprefix('Bip01 ')] for g in body.vertex_groups}
    pupils={i:k for k,items in eyes.items()for i in items}
    rows=[]
    for v in body.data.vertices:
        xyz=body.matrix_world @ v.co
        pos=Vector()
        row={}
        for group in v.groups:
            bone,origin,anchor,matrix=groups[group.group]
            pos+=(anchor+matrix@(xyz-origin))*group.weight
            row[bone]=row.get(bone,0.)+group.weight
        assert sum(row.values())>.94
        pos/=sum(row.values())
        if pos.z>1.53 and v.index not in pupils:
            pos.x*=1+(person['jaw']-1.)*max(0.,1-abs(pos.z-1.607)/.064)
        v.co=pos
        rows.append({pupils[v.index]:1.} if v.index in pupils else row)
    body.vertex_groups.clear()
    body.modifiers.clear()
    body.parent=rig
    body.matrix_parent_inverse=Matrix.Identity(4)
    body.matrix_basis=Matrix.Identity(4)
    body.name='Resident'
    return rows


def weights(body,rig,rows):
    for name in sorted(set().union(*rows)):
        assert name in rig.data.bones
        body.vertex_groups.new(name=name)
    for i,row in enumerate(rows):
        top=sorted(row.items(),key=lambda b:-b[1])[:4]
        for name,w in top:
            if w>0: body.vertex_groups[name].add([i],w/sum(t[1] for t in top),'REPLACE')
    body.modifiers.new('Biped','ARMATURE').object=rig
    body.data.update()
