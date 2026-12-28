"""Blender 4.3.2. Fit the licensed fictional head to the public slot 41 rig."""
import math
import sys
from pathlib import Path

import bmesh
import bpy
from mathutils import Matrix, Quaternion, Vector

sys.path.insert(0, str(Path(__file__).resolve().parent))
from surfaces import material

source, output = map(Path, sys.argv[sys.argv.index("--") + 1:][:2])
scene = bpy.context.scene
rig = bpy.data.objects["Biped"]


def active(obj):
    bpy.ops.object.select_all(action="DESELECT")
    obj.select_set(True)
    bpy.context.view_layer.objects.active = obj


def smooth(t):
    t = max(0., min(1., t))
    return t*t*(3.-2.*t)


def wave(x, radius):
    return math.exp(-(x/radius)**2)


def import_head():
    before = set(scene.objects)
    images = set(bpy.data.images)
    clock = scene.render.fps, scene.render.fps_base
    bpy.ops.import_scene.fbx(filepath=str(source / "Male_Adult_20.fbx"),
                             use_image_search=False, use_anim=False)
    scene.render.fps, scene.render.fps_base = clock
    for image in set(bpy.data.images) - images:
        bpy.data.images.remove(image, do_unlink=True)
    imported = set(scene.objects) - before
    body, = [o for o in imported if o.type == "MESH"]
    material = next(i for i, m in enumerate(body.data.materials) if "_head" in m.name)
    bm = bmesh.new()
    bm.from_mesh(body.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if f.material_index != material], context="FACES")
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if not v.link_faces], context="VERTS")
    for f in bm.faces:
        f.material_index = 0
        f.smooth = True
    # Match the neckline without scaling the corneas relative to their lids.
    for v in bm.verts:
        x, y, z = body.matrix_world @ v.co
        neck = smooth((1.586-z)/.084)
        v.co = (x*(1.035-.32*neck), y-.035+neck*(.027-.23*y), z+.003)
    bm.to_mesh(body.data)
    bm.free()
    active(body)
    if body.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    body.name = "Face"
    body.data.materials.clear()
    body.modifiers.clear()
    body.parent = rig
    body.matrix_parent_inverse = Matrix.Identity(4)
    body.matrix_basis = Matrix.Identity(4)
    for obj in imported - {body}:
        bpy.data.objects.remove(obj, do_unlink=True)
    return body


def corneas(mesh):
    # Use connected components, not the FBX eye weights. Those also touch the lids.
    bm = bmesh.new()
    bm.from_mesh(mesh)
    todo = set(bm.verts)
    eyes = {}
    while todo:
        queue = [todo.pop()]
        region = []
        while queue:
            v = queue.pop()
            region.append(v)
            for edge in v.link_edges:
                other = edge.other_vert(v)
                if other in todo:
                    queue.append(other)
                    todo.remove(other)
        if len(region) == 73:
            name = "Gaze.L" if region[0].co.x > 0 else "Gaze.R"
            eyes[name] = [v.index for v in region]
    bm.free()
    assert set(eyes) == {"Gaze.L", "Gaze.R"}
    return eyes


def add_controls(mesh, eyes):
    active(rig)
    bpy.ops.object.mode_set(mode="EDIT")
    bones = rig.data.edit_bones
    for name in ("Gaze.L", "Gaze.R", "LidRaise"):
        position = Vector((0., -.08, 1.63))
        if name in eyes:
            # Fit the centre of curvature, not the centre of the visible hemisphere.
            import numpy as np
            points = np.array([mesh.vertices[i].co[:] for i in eyes[name]])
            coefficients = np.c_[2*points, np.ones(len(points))]
            position = Vector(np.linalg.lstsq(coefficients, (points**2).sum(axis=1), rcond=None)[0][:3])
        bone = bones.new(name)
        bone.head = position
        bone.tail = position + Vector((0., 0., .02))
        bone.parent = bones["head"]
    bpy.ops.object.mode_set(mode="OBJECT")


def bind(body, eyes):
    names = {i: name for name, indices in eyes.items() for i in indices}
    mapped = []
    for v in body.data.vertices:
        if v.index in names:
            mapped.append({names[v.index]: 1.})
            continue
        weights = {}
        for g in v.groups:
            key = body.vertex_groups[g.group].name
            target = "head"
            if key.endswith(("Jaw", "BottomLip", "MouthBottom", "Tongue", "Masseter")):
                target = "Jaw"
            elif key.endswith(("MouthCorner", "Cheek", "Caninus")):
                target = "Cheeks"
            elif key.endswith("Eyebrow"):
                target = "Brow"
            elif key.endswith("EyeBlinkTop"):
                target = "Blink"
            elif key.endswith("EyeBlinkBottom"):
                target = "LidRaise"
            weights[target] = weights.get(target, 0.) + g.weight
        x, y, z = v.co
        t = smooth((1.601-z)/.092)*smooth((y+.135)/.067)
        weights = {k:w*(1.-t) for k,w in weights.items()}
        weights["spine01"] = t
        top = sorted(weights.items(), key=lambda x:-x[1])[:4]
        total = sum(w for _,w in top)
        mapped.append({k:w/total for k,w in top if w>0.})
    body.vertex_groups.clear()
    for name in sorted(set().union(*mapped)):
        body.vertex_groups.new(name=name)
    for i, weights in enumerate(mapped):
        for name, value in weights.items():
            body.vertex_groups[name].add([i], value, "REPLACE")
    body.modifiers.new("Biped", "ARMATURE").object = rig
    active(body)
    sub = body.modifiers.new("Portrait", "SUBSURF")
    sub.levels = 1
    sub.uv_smooth = "PRESERVE_BOUNDARIES"
    bpy.ops.object.modifier_move_to_index(modifier=sub.name, index=0)
    bpy.ops.object.modifier_apply(modifier=sub.name)


def tracks():
    for action in bpy.data.actions:
        lo, hi = action.frame_range
        # Existing dialogue and movement clocks are authoritative.
        for name in ("Gaze.L", "Gaze.R"):
            basis = rig.data.bones[name].matrix_local.to_quaternion()
            keys = [(0, 0, 0), (.24, 1, .3), (.55, 1, .3), (.64, -.6, .2), (1, 0, 0)]
            if action.name == "Talk":
                keys = [(0,0,0), (.12,0,0), (.16,-4,1), (.29,-4,1),
                        (.33,.4,0), (.63,0,0), (.68,3.2,.5), (.75,3,.5), (.8,0,0), (1,0,0)]
            elif action.name == "Idle":
                keys = [(0,0,0), (.18,0,0), (.21,4,1), (.36,4,.8), (.39,0,0),
                        (.61,0,0), (.66,-3,.5), (.78,-3,.5), (.81,0,0), (1,0,0)]
            elif action.name in ("Pickup","PutDown","Grill","Carry"):
                keys = [(0,0,0), (.14,-1,4), (.49,-1,5), (.54,2,5), (.85,1,4), (1,0,0)]
            for axis in range(4):
                curve = action.fcurves.new(f'pose.bones["{name}"].rotation_quaternion',
                                            index=axis, action_group=name)
                for t, yaw, pitch in keys:
                    q = Quaternion((0,0,1), math.radians(yaw)) @ Quaternion((1,0,0), math.radians(pitch))
                    q = basis.inverted() @ q @ basis
                    curve.keyframe_points.insert(round(lo+t*(hi-lo)), q[axis]).interpolation = "LINEAR"
        for axis in range(3):
            path = 'pose.bones["Blink"].location'
            blink = action.fcurves.find(path, index=axis)
            lower = action.fcurves.new('pose.bones["LidRaise"].location',index=axis,action_group="LidRaise")
            for k in blink.keyframe_points:
                lower.keyframe_points.insert(k.co.x, k.co.y*(-1.19 if axis==1 else 2.))
                k.co.y *= 1.90 if axis == 1 else 3.25
            blink.update()


def reduce_mesh(obj, ratio):
    active(obj)
    md = obj.modifiers.new("Mid", "DECIMATE")
    md.ratio = ratio
    bpy.ops.object.modifier_move_to_index(modifier=md.name,index=0)
    bpy.ops.object.modifier_apply(modifier=md.name)


def trim(obj, height):
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.delete(bm, geom=[v for v in bm.verts if v.co.z > height], context="VERTS")
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def groom(obj, head):
    # A short swept crop rooted on the scalp. Use opaque curved strips sharing
    # the existing hair island so the mobile pass needs no alpha sorting.
    import random
    from mathutils.bvhtree import BVHTree
    rng = random.Random(41)
    skull = BVHTree.FromPolygons([v.co for v in head.vertices], [p.vertices[:] for p in head.polygons])
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    uv = bm.loops.layers.uv.active
    tint = bm.verts.layers.color.get("Tint") or bm.verts.layers.float_color["Tint"]
    skin = bm.verts.layers.deform.active
    group = obj.vertex_groups["head"].index
    for i in range(1550):
        x,y = rng.uniform(-.075,.075), rng.uniform(-.113,.060)
        if i < 715:
            z = rng.uniform(1.766-.019*(x/.075)**2+rng.uniform(-.004,.004),1.794)
            p,n,_,_ = skull.ray_cast((x,-.2,z),(0,1,0))
            if p is None or n.y > -.29:
                continue
        else:
            p,n,_,_ = skull.ray_cast((x,y,1.9),(0,0,-1))
            if p is None or n.z < .41:
                continue
        front = smooth((-p.y-.017)/.10)
        axis = Vector((.76*front-5.6*x+rng.uniform(-.5,.46),.84,.93*front))
        across = axis.cross(n).normalized()
        along = n.cross(across)
        length = rng.uniform(.011,.019)+front*.006
        loft = rng.uniform(.002,.0045)+front*.002
        width = rng.uniform(.00058,.00186)
        tone = rng.uniform(.71,1.16)
        previous = []
        for t, lift, taper, brightness in [(.0,-.51,.17,.68),(.29,.69,1.,.8),(.68,1.,.63,1.),(1.,.28,.016,.74)]:
            row = []
            for sign in [-1,1]:
                vertex = bm.verts.new(p + along*(length*t) + n*(loft*lift)
                                      + across*(width*(taper*sign+.66*math.sin(t*math.pi))))
                vertex[skin][group] = 1.
                value = tone*brightness*(1.+.13*sign)
                vertex[tint] = (.169*value,.121*value,.108*value,1.)
                row.append(vertex)
            if previous:
                f = bm.faces.new((*previous,row[1],row[0]))
                f.smooth = True
                for loop in f.loops:
                    loop[uv].uv = (-8.,0.)
            previous = row
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


def neckline(shirt):
    # Stand collar with a folded edge and two narrow rows of topstitching.
    bm = bmesh.new()
    bm.from_mesh(shirt.data)
    uv = bm.loops.layers.uv.active
    tint = bm.verts.layers.color.get("Tint") or bm.verts.layers.float_color["Tint"]
    skin = bm.verts.layers.deform.active
    section = [(-.038,-.009,.60),(-.024,-.002,.68),(-.020,.003,.85),(-.017,.004,1.03),
               (-.015,.004,.86),(-.013,.004,.95),(.000,.003,.94),
               (.002,.003,.66),(.003,.004,1.05),(.005,.002,.86),
               (.006,.000,.77),(.005,-.006,.43),(-.001,-.022,.28),(-.016,-.030,.28)]
    previous = []
    for rise, flare, light in section:
        row = []
        for j in range(72):
            angle = math.tau*j/72
            u, v = math.sin(angle), math.cos(angle)
            height = 1.55-.008*v+.001*math.sin(3*angle)
            # Widen towards the trapezius but follow the base of the throat at front.
            x = (.073 + flare + .019*smooth(-rise/.026)*u*u)*u
            y = -.025-(.064 + flare + .001*v*smooth(-rise/.021))*v
            vertex = bm.verts.new((x,y,height+rise*.66))
            vertex[skin][shirt.vertex_groups["spine01"].index] = 1.
            vertex[tint] = (.63*light,.309*light,.145*light,1.)
            row.append(vertex)
        if previous:
            for j in range(len(row)):
                f = bm.faces.new((previous[j-1],previous[j],row[j],row[j-1]))
                f.smooth = True
                for loop in f.loops:
                    x,y,z = loop.vert.co
                    loop[uv].uv = (5+x*7+y*6,z*9)
        previous = row
    bm.to_mesh(shirt.data)
    bm.free()
    shirt.data.update()


def tailor(shirt):
    mesh = shirt.data
    cloth = {loop.vertex_index for loop,uv in zip(mesh.loops,mesh.uv_layers.active.data) if uv.uv.x > -3}
    for v in mesh.vertices:
        x,y,z = v.co
        d = abs(x)
        if z<.925 or d>.37:
            continue
        if z>1.536 and d<.105:
            t = smooth((z-1.536)/.021)
            v.co.x *= 1-.31*t
            v.co.y = (y+.025)*(1-.38*t)-.025
        if v.index not in cloth and not (d<.209 and z<1.15):
            continue
        # Soft gathering above the waistband and tension below the sleeves.
        hem = smooth((1.157-z)/.093)
        v.co.x *= 1+.175*hem
        v.co.y *= 1+.153*hem
        v.co.z += .013*hem + (1.006-z)*.84*smooth((1.042-z)/.03) + .004*wave(z-1.105,.055)*math.sin(x*39+y*14)
        if z>1.535:
            v.co.z -= .003*smooth((z-1.535)/.008)
        axilla = (.24+.65*smooth((d-.035)/.092))*smooth((.237-d)/.089)*smooth((-y-.04)/.077)
        folds = 0.
        for height, slope, width, depth in [(1.082,.14,.013,.006), (1.265,.68,.012,.004),
                                            (1.223,.57,.015,.005), (1.128,-.18,.012,.005)]:
            t = z-height-slope*d-.11*x+(.013*math.sin(15*x))
            folds += depth*(wave(t,width)-.72*wave(t-width*1.65,width*.72))
        v.co.y -= folds*axilla
        c = mesh.color_attributes["Tint"].data[v.index]
        red,green,blue,alpha = c.color_srgb
        shade = 1.+axilla*folds*11
        c.color_srgb = (red*.88*shade,green*.78*shade,blue*.81*shade,alpha)
    mesh.update()


def complexion(mat):
    # Work in linear colour. Keep the eye and mouth charts distinct.
    import numpy as np
    for node in mat.node_tree.nodes:
        if node.type != "TEX_IMAGE":
            continue
        image = node.image
        if "color" not in image.name:
            image.scale(512,512)
            image.pack()
            continue
        w,h = image.size[:]
        data = np.empty((h,w,4),dtype=np.float32)
        image.pixels.foreach_get(data.ravel())
        y,x = np.mgrid[:h,:w]
        x,y = x/w,1-y/h
        d = np.abs(x-.5)
        fore = y<.75
        c = data[:,:,:3]
        c[fore] *= [.53,.342,.246]
        c[~fore] *= .57
        pupil = np.hypot(x-.264,y-.936)
        c *= 1.-.22*np.clip((.041-pupil)/.025,0,1)[:,:,None]
        # Darken the roots at the hairline and the stubble on the cheeks.
        chin = np.clip((y-.376-.06*d)/.054,0,1)*np.clip((.565-y)/.053,0,1)
        chin *= np.clip((.196-d)/.074,0,1)
        chin *= 1-np.exp(-((y-.402)/.023)**2-(d/.057)**2)
        rng = np.random.default_rng(41)
        grain = rng.normal(size=d.shape)
        strands = np.sin(1680*d+325*y+1.5*np.cos(124*x+191*y)+.83*grain)
        jaw = np.clip((y-.38+.31*d+.005*grain)/.047,0,1)*np.clip((.56-y)/.064,0,1)
        jaw *= np.clip((.203-d)/.071,0,1)*np.clip((d-.04)/.039,0,1)
        stubble = np.maximum(chin,jaw)
        c *= 1.-(.4*stubble*(1.+.15*grain+.21*strands))[:,:,None]
        c *= 1.-(.21*np.exp(-((y-.38)/.015)**2-(d/.053)**2))[:,:,None]
        image.pixels.foreach_set(data.ravel())
        image.update()
        image.pack()


def triangulate_caps(obj):
    bm=bmesh.new()
    bm.from_mesh(obj.data)
    bmesh.ops.triangulate(bm,faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(obj.data)
    bm.free()
    obj.data.update()


bpy.data.objects.remove(scene.objects["EyeDetail"], do_unlink=True)
shirt = scene.objects["Henley"]
shoes = scene.objects["Groom and trainers"]
for obj, ratio in [(shirt,.44), (shoes,.25), (scene.objects["Denim"],.25)]:
    reduce_mesh(obj, ratio)
for v in scene.objects["Denim"].data.vertices:
    v.co.xy *= 1.-.157*smooth((v.co.z-.943)/.097)
trim(shirt, 1.55)
tailor(shirt)
neckline(shirt)
trim(shoes, 1.36)
for prop in (shoes,scene.objects["Kitchen"],shirt,scene.objects["Denim"]):
    triangulate_caps(prop)
face = import_head()
eyes = corneas(face.data)
add_controls(face.data, eyes)
bind(face, eyes)
groom(shoes, face.data)
face.data.materials.append(material(output, "head", 1024))
complexion(face.data.materials[0])
tracks()
scene.frame_set(1)
notice = bpy.data.texts.new("Rocketbox MIT License")
notice.write(Path(__file__).with_name("LICENSE-Rocketbox.md").read_text())
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=str(output/"41.blend"),compress=True)
bpy.ops.export_scene.gltf(filepath=str(output/"41_mid.glb"),export_vertex_color="ACTIVE",
    export_copyright=notice.as_string(), export_tangents=True, export_animation_mode="ACTIONS", export_frame_range=False,
    export_frame_step=1, export_force_sampling=True, export_optimize_animation_size=True)
