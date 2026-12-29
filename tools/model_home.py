"""Build the four stepped duplex sections on the festival lane with Blender 4.3.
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
W, D = 12.46, 10.22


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


def wall(start, end, windows, door=False, raised=False):
    a, b = Vector((*start, 0)), Vector((*end, 0))
    width = (b-a).length
    u = (b-a).normalized()
    out = u.cross(Z)

    def panel(material, x, z, w, h, depth, stand=0):
        board(material, a+u*x+Z*z+out*stand, u*w, -out*depth, Z*h)

    panel('Stone', width/2, -.56, width, 1.12, .27, -.124)
    for level in range(2 if raised else 1):
        low, high = (0, 3.18 if raised else 3.65) if not level else (3.18, 6.03)
        skin = 'Cedar' if level else ('Masonry' if raised else 'Render')
        cursor = 0
        uphill = start == (10.76,1.66)
        openings = windows
        if uphill:
            openings = [(3.28,1.72)] if not raised or level else [(3.47,1.94)]
        for center, span in openings:
            entry = door and center == 2.1 and not level
            bottom = .04 if entry or (door and not level and center==8.2) else low+.88
            if not level and not entry and start in [(1.58,1.66),(10.76,12.06),(3.7,10.91)]:
                bottom = 1.33
            if uphill:
                bottom = low + (1.38 if level else 1.84)
            top = low+2.43
            if uphill and not level: top = 2.82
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
            if raised and (level or uphill):
                # Roller blinds sit inside the reveals, with alternating drops.
                drop = height*.94 if uphill or center<3 else height*.42
                for i in range(int(drop/.072)):
                    panel('Slats',center,top-.06-i*.072,span-.06,.061,.046,.026)
                for side in (-1,1):
                    panel('Zinc',center+side*(span/2-.02),mid,.041,height,.062,.026)
                panel('Zinc',center,top-.02,span,.085,.102,.039)
        panel(skin,(cursor+width)/2,(high+low)/2,width-cursor,high-low,.23,-.115)
    if raised: panel('Zinc',width/2,3.18,width+.04,.058,.21,.008)


def section(prefix, rear, raised):
    parts.clear()
    H = 6.03 if raised else 3.65
    if rear:
        wall((0,0),(1.58,0),[],raised=raised)
        wall((1.58,0),(1.58,1.66),[],raised=raised)
        wall((1.58,1.66),(10.76,1.66),[(2.1,1.29),(4.91,1.32),(7.34,1.66)],True,raised)
        wall((10.76,1.66),(10.76,12.06),[(2.2,1.35),(7.45,1.48)],raised=raised)
        wall((10.76,12.06),(3.7,12.06),[(1.65,1.32),(4.87,2.26)],raised=raised)
        wall((3.7,12.06),(3.7,10.91),[],raised=raised)
        wall((3.7,10.91),(0,10.91),[(1.75,1.45)],raised=raised)
        wall((0,10.91),(0,0),[],raised=raised)
        board('Zinc',Vector((.83,.86,H-.24)),X*1.94,Y*1.96,Z*.12)
    else:
        wall((0,0),(W,0),[(2.1,1.29),(5.15,1.66),(8.2,2.65),(10.99,1.34)],True,raised)
        wall((W,0),(W,D),[(2.5,1.54),(7,1.54)],raised=raised)
        wall((W,D),(1.12,D),[(2,1.4),(5.7,2.6),(9,1.4)],raised=raised)
        wall((1.12,D),(1.12,6.5),[(1.8,1.26)],raised=raised)
        wall((1.12,6.5),(0,6.5),[],raised=raised)
        wall((0,6.5),(0,0),[(1.76,1.47),(4.82,1.16)],raised=raised)

    # Narrow recessed studio opening under the ridge, on the outer end.
    ridge, slope = D/2, .59
    x = 10.76 if rear else 0
    y = 1.66 if rear else 0
    normal = 1 if rear else -1
    def end_point(t,h,offset=0):
        return Vector((x+normal*offset,y+ridge+t,H+h))
    skin='Cedar' if raised else 'Render'
    if raised:
        sweep(skin,[end_point(-ridge,0),end_point(ridge,0),end_point(0,ridge*slope)],-X*.13)
        for side in (-1,1):
            edge = Vector((10.57, y+ridge+side*(ridge+.813),H-.44))
            elbow = edge-Y*side*.68-Z*.39
            foot = Vector((elbow.x,elbow.y,.04))
            pipe(edge+Z*.35,edge,.064)
            pipe(edge,elbow,.064)
            pipe(elbow,foot,.064)
            for h in (1.78,3.09,4.83):
                pipe(foot+Z*h,foot+Z*(h+.055),.077)
    else:
        for side in (-1,1):
            outer=end_point(side*ridge,0)
            edge=end_point(side*.56,0)
            shoulder=end_point(side*.56,(ridge-.56)*slope)
            sweep(skin,[outer,edge,shoulder],X*(-normal*.13))
        sweep(skin,[end_point(-.56,1.88),end_point(.56,1.88),
                    end_point(.56,(ridge-.56)*slope),end_point(0,ridge*slope),
                    end_point(-.56,(ridge-.56)*slope)],X*(-normal*.13))
        board(skin,end_point(0,.23,-.065),X*.13,Y*1.12,Z*.46)
        board('Glass',end_point(0,1.17,-.09),X*.03,Y*1.12,Z*1.42)
        for i in (-1,0,1):
            board('Frame',end_point(i*.53,1.17,-.03),X*.15,Y*.071,Z*1.45)
        for h in (.46,1.88):
            board('Frame',end_point(0,h,-.03),X*.15,Y*1.19,Z*.085)
        board('Stone',end_point(0,.411,.03),X*.29,Y*1.29,Z*.061)
    # Close the party wall where the eaves step.
    party=0 if rear else W
    sweep(skin,[Vector((party,y,H)),Vector((party,y+D,H)),Vector((party,y+ridge,H+ridge*slope))],X*(normal*.12))
    # Close the underside where the wall steps back from the gable.
    if rear:
        board('Cedar',Vector((5.38,6.77,H-.06)),X*10.66,Y*10.12,Z*.12)
    else:
        board('Cedar',Vector((W/2,ridge,H-.06)),X*(W-.1),Y*(D-.1),Z*.12)
    # Only transform the roof vertices. Leave survey corners untouched.
    first={key:len(value[0]) for key,value in parts.items()}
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
        for a,b in [(drain,bend),(bend,elbow),(elbow,elbow-Z*(H-.92))]:
            pipe(a,b,.072)
    for i in range(35):
        start=peak+Z*.14+X*(i*.40-1.03)
        pipe(start,start+X*.394,.139,'Clay')
    board('Stone',Vector((3.25,6.2,H+2.65)),X*.65,Y*.58,Z*2.02)
    board('Zinc',Vector((3.25,6.2,H+3.69)),X*.79,Y*.74,Z*.105)

    if rear:
        for key,(points,_) in parts.items():
            for idx in range(first.get(key,0),len(points)):
                v=points[idx].copy()
                points[idx]=v
                v.x=.85*v.x+.79
                v.y+=1.66
    else:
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
        for x,w in [(5.15,1.66),(10.99,1.34)]:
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

        for key in ('Chimney','Cap'):
            if key=='Chimney':
                board(key,Vector((9.62,5.94,H+2.95)),X*.69,Y*.64,Z*1.75)
            else:
                board(key,Vector((9.62,5.94,H+3.85)),X*.85,Y*.8,Z*.095)
                for x in (9.46,9.78):
                    pipe(Vector((x,5.94,H+3.89)),Vector((x,5.94,H+4.25)),.128,key)
                    pipe(Vector((x,5.94,H+4.25)),Vector((x,5.94,H+4.29)),.163,key)

    # All sections share the same tiled roof. Godot offsets it at the eave.
    if prefix:
        for key in ('Clay','Tiles'):
            del parts[key]
    export_parts(prefix)


def extension():
    """Street half of the third duplex, local metres from the lane corner."""
    parts.clear()

    def facade(start, end, low, top, openings, upper=False):
        a,b = Vector((*start,0)),Vector((*end,0))
        u = (b-a).normalized()
        out = u.cross(Z)
        width = (b-a).length
        skin = 'Panel' if upper else 'Render'

        def slab(key,l,r,z,h,d,offset=0):
            if r-l < .001 or h < .001:
                return
            board(key,a+u*((l+r)*.5)+Z*(z+h*.5)+out*(offset-d*.5),u*(r-l),-out*d,Z*h)

        def fill(l,r,z,h):
            slab(skin,l,r,z,h,.285)

        if not upper:
            slab('Stone',0,width,-1.2,1.2,.31)
        cursor = 0
        for x,w,sill,head,kind in openings:
            l,r = x-w/2,x+w/2
            fill(cursor,l,low,top-low)
            fill(l,r,low,sill-low)
            fill(l,r,head,top-head)
            cursor = r
            depth = .206 if upper else .115
            height = head-sill
            slab('Recess',l,r,sill,height,.04,-.264)
            slab('Flash',l-.04,r+.04,sill-.04,.04,.34,.047)
            if kind=='entry':
                slab('Door',l,r,sill,height,.09,-depth)
                for j in range(14):
                    t=l+j*w/14
                    slab('Cedar',t,t+w/14-.007,sill,height,.02,-depth+.018)
                slab('Flash',l+.13,l+.159,.82,.7,.08,-.027)
                continue
            for edge in (l,r-.052):
                slab('Zinc',edge,edge+.052,sill,height,.08,-depth+.04)
            for edge in (sill,head-.052):
                slab('Zinc',l,r,edge,.052,.08,-depth+.04)
            slab('Glass',l+.048,r-.048,sill+.05,height-.1,.028,-depth)
            if kind=='pair':
                slab('Zinc',x+.06,x+.11,sill,height,.065,-depth+.03)
            if upper:
                slab('Trim',l,r,head-.045,.045,.24,.003)
        fill(cursor,width,low,top-low)
        if upper:
            slab('Trim',0,width,low-.075,.085,.21,.025)
            slab('Trim',0,width,top-.035,.091,.19,.032)
            slab('Zinc',-.025,width+.025,top+.055,.029,.245,.045)

    facade((0,0),(W,0),0,3.26,[(5.66,.56,1.49,2.32,''),(6.62,.58,1.49,2.32,''),(9.65,1.29,.04,2.44,'entry')])
    facade((W,0),(W,D),0,3.26,[])
    facade((W,D),(1.12,D),0,3.26,[(2.9,2.7,.09,2.49,'pair'),(7.6,2.8,.09,2.49,'pair')])
    facade((1.12,D),(1.12,6.5),0,3.26,[(1.73,1.25,.85,2.32,'')])
    facade((1.12,6.5),(0,6.5),0,3.26,[])
    facade((0,6.5),(0,0),0,3.26,[])
    # The cladding projects slightly over the light render and wraps the return.
    facade((-.09,-.09),(W,-.09),3.26,6.14,[(2.94,1.07,3.31,5.71,'pair'),(5.62,1.55,4.18,5.71,'pair'),(9.85,1.54,4.18,5.71,'pair')],True)
    facade((W,-.09),(W,D+.09),3.26,6.14,[],True)
    facade((W,D+.09),(-.09,D+.09),3.26,6.14,[(3,1.63,4.16,5.68,'pair'),(8.25,1.6,4.16,5.68,'pair')],True)
    facade((-.09,D+.09),(-.09,-.09),3.26,6.14,[(D-3.64,1.22,4.07,5.48,'')],True)
    # The two folded perimeter caps lap over the joint at the floor line.
    board('Belt',Vector(((W-.09)/2,D/2,3.02)),X*(W+.09),Y*(D+.18),Z*.36)
    board('Trim',Vector(((W-.09)/2,D/2,5.98)),X*(W+.088),Y*(D+.178),Z*.25)
    # Low standing seams and shallow falls behind the parapet.
    for i in range(20):
        board('Zinc',Vector((.3+.62*i,D/2,6.115)),X*.022,Y*(D-.22),Z*.04)
    for x in (.24,W-.23):
        pipe(Vector((x,D+.17,.1)),Vector((x,D+.17,6.09)),.05)
    board('Cedar',Vector((9.65,-.05,2.67)),X*3.57,Y*.11,Z*.37)
    board('Flash',Vector((10.71,-.1,1.22)),X*.46,Y*.18,Z*.3)
    board('Trim',Vector((10.71,-.198,1.28)),X*.39,Y*.02,Z*.041)
    # Balcony outside the full-height opening. Posts land on the planter.
    for x in (.31,4.76):
        foot=Vector((x,-1.08,.21))
        board('Steel',foot+Z*1.435,X*.086,Y*.086,Z*2.87)
        board('Steel',foot,X*.215,Y*.215,Z*.042)
        for dx in (-.078,.078):
            for dy in (-.078,.078):
                v=foot+X*dx+Y*dy
                pipe(v,v+Z*.044,.017,'Steel',6)
        for h in (3.04,3.19):
            board('Steel',Vector((x,-.768,h)),X*.124,Y*1.45,Z*.027)
        board('Steel',Vector((x,-.768,3.115)),X*.024,Y*1.45,Z*.14)
    for j in range(10):
        board('Floor',Vector((2.535,-.17-j*.142,3.25)),X*4.82,Y*.136,Z*.076)
    for x in (.16,4.91):
        for y in (-.14,-1.516):
            board('Steel',Vector((x,y,3.71)),X*.063,Y*.063,Z*1.15)
    for z in (3.19,3.38,4.26):
        board('Steel',Vector((2.535,-1.516,z)),X*4.86,Y*.07,Z*(.15 if z<3.2 else .047))
        for x in (.16,4.91):
            board('Steel',Vector((x,-.82,z)),X*.07,Y*1.44,Z*.05)
    for j in range(1,40):
        x=.16+j*4.75/40
        board('Bars',Vector((x,-1.516,3.82)),X*(.045 if j%10==0 else .019),Y*.025,Z*.88)
    for x in (.16,4.91):
        for j in range(1,12):
            board('Bars',Vector((x,-.14-j*.114,3.82)),X*.022,Y*.019,Z*.88)
    export_parts('Tall')


def export_parts(prefix):
    for key,(vertices,faces) in parts.items():
        mesh=bpy.data.meshes.new(prefix+key)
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
        obj=bpy.data.objects.new(prefix+key,mesh)
        bpy.context.collection.objects.link(obj)
        # Fine double bevels on each narrow muntin and gable batten cost
        # more than 30k triangles per building. Reserve them for the entrance.
        if key in ('Door','Deck'):
            bevel=obj.modifiers.new('Milled edge','BEVEL')
            bevel.width=.007
            bevel.segments=1

def cold_frame():
    """Twin-lid garden frame. Separate panes for the mobile glass pass."""
    parts.clear()
    for sign in (-1,1):
        for height in (.06,.64):
            board("Rail", Y*(sign*.61)+Z*height,X*2.12,Y*.044,Z*.044)
            board("Rail", X*(sign*1.04)+Z*height,X*.046,Y*1.22,Z*.044)
        for x in (-1.04,-.52,0,.52,1.04):
            point=X*x+Y*(sign*.61)
            board("Rail",point+Z*.32,X*.032,Y*.035,Z*.68)
            board("Rail",X*x+Y*(sign*.305)+Z*.806,X*.034,Y*.61-Z*(sign*.332),Z*.027)
        board("Pane",Y*(sign*.61)+Z*.35,X*2.07,Y*.009,Z*.56)
        board("Pane",Y*(sign*.305)+Z*.806,X*2.07,Y*.61-Z*(sign*.332),Z*.009)
        board("Pane",X*(sign*1.04)+Z*.35,X*.009,Y*1.21,Z*.56)
        edge=X*(sign*1.04)+Z*.64
        sweep("Pane",[edge-Y*.61,edge+Y*.61,edge+Z*.332],X*.009)
        for x in (-.52,.52):
            pipe(X*(x-.091)+Y*(sign*.568)+Z*.713,X*(x+.091)+Y*(sign*.568)+Z*.713,.014,"Rail")
    board("Rail",Z*.973,X*2.16,Y*.047,Z*.041)
    export_parts("Bed")


def lane_details():
    parts.clear()
    # Garden arch, open at both ends.
    for y in (-.25,.25):
        loop=[Vector((-.94,y,0))]
        loop += [Vector((-.94*cos(tau*i/48),y,1.77+.79*sin(tau*i/48))) for i in range(25)]
        loop.append(Vector((.94,y,0)))
        for a,b in zip(loop,loop[1:]):
            pipe(a,b,.018,'Arch',8)
        if y<0:
            for v in loop[1:-1:3]:
                pipe(v,v+Y*.5,.014,'Arch',8)
    for x in (-.94,.94):
        for i in range(6):
            a=Vector((x,-.25,.08+i*.282))
            pipe(a,a+Y*.5,.013,'Arch',8)
            pipe(a,a+Y*.5+Z*.282,.009,'Arch',6)
            pipe(a+Z*.282,a+Y*.5,.009,'Arch',6)
    # Round cast-iron grate with a recessed backing.
    pipe(-Z*.06,Z*.004,.318,'Grate',48)
    for i in range(40):
        a,b=[Vector((.29*cos(tau*j/40),.29*sin(tau*j/40),.008)) for j in (i,i+1)]
        pipe(a,b,.014,'Rim',6)
    for j in range(-7,8):
        span=2*(.269**2-(j*.037)**2)**.5
        board('Rim',Vector((j*.037,0,.009)),X*.016,Y*span,Z*.015)
    export_parts('Lane')


lane_details()
cold_frame()
section('',False,False)
extension()
section('Rear',True,False)
section('Upper',True,True)
target=Path(__file__).resolve().parents[1]/'game/world/homes/Emme.glb'
bpy.ops.export_scene.gltf(filepath=str(target),export_apply=True,export_materials='NONE',export_animations=False)
