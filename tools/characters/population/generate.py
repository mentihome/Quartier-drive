"""Build one fictional actor in Blender 4.3 from the public Test A base."""
from pathlib import Path
import sys
import json
import bpy
import bmesh

here = Path(__file__).resolve().parent
sys.path[:0] = [str(here), str(here.parent/'pilot')]
from shared import map_skin, weights
from accessories import outfit
from eye_controls import active, corneas, add_controls, tracks


def surface(folder, part, size):
    mat = bpy.data.materials.new("Rocketbox_"+part)
    mat.use_nodes = True
    mat.use_backface_culling = part != "opacity"
    tree = mat.node_tree
    shader = tree.nodes["Principled BSDF"]
    for i, (channel, socket) in enumerate([("color","Base Color"), ("normal","Normal"), ("rough","Roughness")]):
        tex = tree.nodes.new("ShaderNodeTexImage")
        tex.location = (-720, 440-345*i)
        ext = "png" if part == "opacity" else "jpg"
        tex.image = bpy.data.images.load(str(folder/f"{size}_{part}_{channel}.{ext}"))
        if channel != 'color':
            tex.image.colorspace_settings.name = "Non-Color"
        tex.image.pack()
        node = tex
        if channel == 'normal':
            node = tree.nodes.new("ShaderNodeNormalMap")
            node.location = (-370, 100)
            node.inputs['Strength'].default_value = .53
            tree.links.new(tex.outputs[0], node.inputs['Color'])
        tree.links.new(node.outputs[0], shader.inputs[socket])
        if part == "opacity":
            tree.links.new(tex.outputs['Alpha'], shader.inputs["Alpha"])
            break
    return mat


def pose(rig, person):
    gain = {"brisk":1.10, "grounded":.92, "measured":.8}[person['gait']]
    for action in bpy.data.actions:
        for curve in action.fcurves:
            if not curve.data_path.endswith('rotation_quaternion') or curve.array_index == 0:
                continue
            if action.name in ("Walk","Run") and "upperarm01" in curve.data_path:
                for k in curve.keyframe_points:
                    k.co.y *= gain
                curve.update()
            if action.name in ("Walk","Run","Idle","Talk") and '"spine03"' in curve.data_path and curve.array_index==1:
                for k in curve.keyframe_points:
                    k.co.y += .021 if person['years'] >= 60 else (gain-1)*.04
                curve.update()


def fit(source, person):
    rig = bpy.data.objects["Biped"]
    kitchen = bpy.data.objects["Kitchen"]
    assert "Tongs" in rig.data.bones and "Gaze.L" not in rig.data.bones
    for obj in list(bpy.context.scene.objects):
        if obj not in (rig, kitchen):
            bpy.data.objects.remove(obj, do_unlink=True)
    render = bpy.context.scene.render
    clock = render.fps, render.fps_base
    images = set(bpy.data.images)
    fbx, = (source/person['asset']).glob("*.fbx")
    bpy.ops.import_scene.fbx(filepath=str(fbx), use_anim=False, use_image_search=False)
    render.fps, render.fps_base = clock
    for img in set(bpy.data.images)-images:
        bpy.data.images.remove(img, do_unlink=True)
    body, = [o for o in bpy.context.scene.objects if o.type == "MESH" and o != kitchen]
    parts = [m.name.split('_')[1] for m in body.data.materials]
    eyes = corneas(body.data)
    rows = map_skin(body,rig,body.find_armature(),person,eyes)
    for obj in list(bpy.context.scene.objects):
        if obj not in (rig,kitchen,body):
            bpy.data.objects.remove(obj, do_unlink=True)
    active(body)
    if body.data.has_custom_normals:
        bpy.ops.mesh.customdata_custom_splitnormals_clear()
    add_controls(rig,body.data,eyes)
    weights(body,rig,rows)
    tracks(rig)
    outfit(body, rig, person["gear"])
    pose(rig,person)
    z = [v.co.z for v in body.data.vertices]
    print('FIT',person['id'],min(z),max(z),rig.scale[:],rig.location[:],rig.data.bones["Gaze.L"].head_local[:])
    # Keep the shared rest pose. Stride lengths scale with the actor.
    ratio = person['height']/((max(z)-min(z))*rig.scale.x)
    rig.scale *= ratio
    rig.location.z = -min(z)*rig.scale.z
    bm = bmesh.new()
    bm.from_mesh(kitchen.data)
    bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts)>4])
    bm.to_mesh(kitchen.data)
    bm.free()
    return body, parts, ratio


def generate():
    donors, materials, output, roster = map(Path, sys.argv[-5:-1])
    key = sys.argv[-1]
    person, = [x for x in json.loads(roster.read_text()) if x['id']==key]
    assert key.isidentifier() and key.isascii()
    output.mkdir(exist_ok=True, parents=True)
    body, parts, ratio = fit(donors,person)
    notice = bpy.data.texts.new("Rocketbox MIT License")
    notice.write((here.parent/"pilot/LICENSE-Rocketbox.md").read_text())
    bpy.context.preferences.filepaths.save_version = 0
    active(body)
    original = body.data
    for suffix, size in [("",1024),("_mid",512),("_lod",256)]:
        body.data = original.copy()
        for i, part in enumerate(parts):
            body.data.materials[i] = surface(materials/key,part,size)
        if not suffix:
            mod = body.modifiers.new('Surface','SUBSURF')
            mod.levels = mod.render_levels = 1
            mod.uv_smooth = 'PRESERVE_BOUNDARIES'
        elif suffix == "_lod":
            mod = body.modifiers.new('Distance','DECIMATE')
            mod.ratio = .46
            mod.vertex_group = "head"
            mod.invert_vertex_group = True
            mod.vertex_group_factor = 10
        else:
            mod = None
        if mod:
            bpy.ops.object.modifier_move_to_index(modifier=mod.name,index=0)
            if not suffix:
                bpy.ops.wm.save_as_mainfile(filepath=str(output/(key+'.blend')),compress=True)
            bpy.ops.object.modifier_apply(modifier=mod.name)
        print("EXPORT",key,suffix,len(body.data.vertices))
        bpy.ops.export_scene.gltf(filepath=str(output/(key+suffix+".glb")),
            export_format="GLB",export_copyright=notice.as_string(), export_tangents=True,
            export_animation_mode="ACTIONS",export_frame_range=False,
            export_force_sampling=True,export_frame_step=1)
    (output/(key+".json")).write_text(json.dumps(dict(scale=ratio)))


if __name__ == "__main__":
    generate()
