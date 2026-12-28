"""Blender 4.3: bind Rocketbox Male Adult 20 to the existing animated Biped."""
import sys
from pathlib import Path
import bpy
import bmesh
from mathutils import Matrix, Vector

source, output = map(Path, sys.argv[sys.argv.index("--") + 1:])
rig = bpy.data.objects["Biped"]
scale = rig.scale.x
assert .95 < scale < 1.1 and "Tongs" in rig.data.bones
for obj in list(bpy.context.scene.objects):
    if obj not in (rig, bpy.data.objects["Kitchen"]):
        bpy.data.objects.remove(obj, do_unlink=True)
existing_images = set(bpy.data.images)
# FBX imports can replace the animation clock even with use_anim disabled.
render = bpy.context.scene.render
clock = render.fps, render.fps_base
bpy.ops.import_scene.fbx(filepath=str(source / "Male_Adult_20.fbx"), use_anim=False,
                         use_image_search=False)
render.fps, render.fps_base = clock
# Only the separately verified maps are used. Do not retain obsolete TGA
# material references from the FBX in the packaged artist file.
for image in set(bpy.data.images) - existing_images:
    bpy.data.images.remove(image, do_unlink=True)
donor = bpy.data.objects["Bip01"]
body, = [o for o in bpy.context.scene.objects if o.type == "MESH" and o.name != "Kitchen"]
assert body.find_armature() == donor and len(body.data.materials) == 2
assert body.data.uv_layers.active and 1000 < len(body.data.vertices) < 40000
print("SOURCE", len(body.data.vertices), len(donor.data.bones), len(body.vertex_groups))

# Work in metres, not local FBX axes. Fit the source bind pose before
# transferring weights. Each limb segment uses its own length and direction.
src = {b.name.removeprefix("Bip01 "): donor.matrix_world @ b.head_local for b in donor.data.bones}
dst = {b.name: b.head_local.copy() for b in rig.data.bones}
links = {}


def segment(a, b, start, end):
    u, v = src[b] - src[a], dst[end] - dst[start]
    rot = u.rotation_difference(v).to_matrix()
    links[a] = (start, src[a], dst[start], rot * (v.length / u.length))


def fixed(name, target, delta, size=1.0):
    links[name] = (target, Vector(), Vector(delta), Matrix.Identity(3) * size)


for key, target in [("Pelvis", "root"), ("Spine", "spine05"), ("Spine1", "spine03"),
                    ("Spine2", "spine01"), ("Neck", "spine01")]:
    fixed(key, target, (0, -.024, .023))
for side in ("L", "R"):
    prefix = side + " "
    suffix = "." + side
    fixed(prefix+"Clavicle", "spine01", (0, -.042, .018))
    for a,b,start,end in [
        ("UpperArm","Forearm","upperarm01","lowerarm01"),
        ("Forearm","Hand","lowerarm01","wrist"),
        ("Hand","Finger2","wrist","finger3-1"),
        ("Thigh","Calf","upperleg01","lowerleg01"),
        ("Calf","Foot","lowerleg01","foot"),
    ]:
        segment(prefix+a, prefix+b, start+suffix, end+suffix)
    foot = dst["foot"+suffix] - src[prefix+"Foot"]
    for part in ["Foot","Toe0"]:
        fixed(prefix+part, "foot"+suffix, (foot.x, foot.y, -.002))
    for finger in range(5):
        for joint in range(3):
            key = prefix + "Finger" + str(finger) + (str(joint) if joint else "")
            name = f"finger{finger+1}-{joint+1}{suffix}"
            if joint < 2:
                segment(key, prefix+"Finger"+str(finger)+str(joint+1), name,
                        f"finger{finger+1}-{joint+2}{suffix}")
            else:
                links[key] = (name, src[key], dst[name], links[key[:-1]+"1"][3])

for key in src.keys() - links.keys():
    target = "head"
    if key.endswith(("Jaw","BottomLip","MouthBottom","Tongue","Masseter")):
        target = "Jaw"
    elif key.endswith(("MouthCorner","Cheek","Caninus")):
        target = "Cheeks"
    elif key.endswith("Eyebrow"):
        target = "Brow"
    elif key.endswith("EyeBlinkTop"):
        target = "Blink"
    fixed(key, target, (0, -.032, .008))

groups = {g.index: links[g.name.removeprefix("Bip01 ")] for g in body.vertex_groups}
weights = []
for vertex in body.data.vertices:
    point = body.matrix_world @ vertex.co
    fitted, total, row = Vector(), 0., {}
    for value in vertex.groups:
        bone, origin, anchor, basis = groups[value.group]
        fitted += (anchor + basis @ (point - origin)) * value.weight
        total += value.weight
        row[bone] = row.get(bone, 0.) + value.weight
    assert total > .95
    vertex.co = fitted / total
    weights.append(row)

body.vertex_groups.clear()
body.modifiers.clear()
body.parent = rig
body.matrix_parent_inverse = Matrix.Identity(4)
body.matrix_basis = Matrix.Identity(4)
body.name = "Pilot"
for bone in rig.data.bones:
    body.vertex_groups.new(name=bone.name)
for index, row in enumerate(weights):
    top = sorted(row.items(), key=lambda x: -x[1])[:4]
    for name, weight in top:
        body.vertex_groups[name].add([index], weight/sum(v for _,v in top), "REPLACE")
body.modifiers.new("Shared animations", "ARMATURE").object = rig
for obj in list(bpy.context.scene.objects):
    if obj not in (body, rig, bpy.data.objects["Kitchen"]):
        bpy.data.objects.remove(obj, do_unlink=True)
bpy.context.view_layer.objects.active = body
bpy.ops.object.select_all(action="DESELECT")
body.select_set(True)
if body.data.has_custom_normals:
    bpy.ops.mesh.customdata_custom_splitnormals_clear()
body.data.update()


def material(name, size):
    mat = bpy.data.materials.new("Rocketbox_" + name)
    mat.use_nodes = True
    tree = mat.node_tree
    shader = tree.nodes["Principled BSDF"]
    for channel, socket in [("color","Base Color"),("normal","Normal"),("rough","Roughness")]:
        tex = tree.nodes.new("ShaderNodeTexImage")
        ext = "jpg" if channel == "color" else "png"
        tex.location = (-820, {"color":450,"normal":100,"rough":-250}[channel])
        tex.image = bpy.data.images.load(str(output / f"{size}_{name}_{channel}.{ext}"))
        if channel != "color":
            tex.image.colorspace_settings.name = "Non-Color"
        tex.image.pack()
        node = tex
        if channel == "normal":
            node = tree.nodes.new("ShaderNodeNormalMap")
            node.location = (-480, 100)
            node.inputs["Strength"].default_value = .7
            tree.links.new(tex.outputs["Color"], node.inputs["Color"])
        tree.links.new(node.outputs[0], shader.inputs[socket])
    return mat


# Triangulate only prop n-gons before generating tangent space.
kitchen = bpy.data.objects["Kitchen"].data
bm = bmesh.new()
bm.from_mesh(kitchen)
bmesh.ops.triangulate(bm, faces=[f for f in bm.faces if len(f.verts) > 4])
bm.to_mesh(kitchen)
bm.free()
kitchen.update()
parts = [m.name.split("_")[1] for m in body.data.materials]
notice = bpy.data.texts.new("Rocketbox MIT License")
notice.write(Path(__file__).with_name("LICENSE-Rocketbox.md").read_text())
for suffix, size, budget in [("",2048,1.), ("_mid",1024,.75), ("_lod",512,.36)]:
    original = body.data
    body.data = original.copy()
    for i, part in enumerate(parts):
        body.data.materials[i] = material(part, size)
    if not suffix:
        bpy.ops.wm.save_as_mainfile(filepath=str(output/"41.blend"))
    else:
        dec = body.modifiers.new("Reduce","DECIMATE")
        dec.ratio = budget
        dec.vertex_group = "head"
        dec.invert_vertex_group = True
        dec.vertex_group_factor = 12
        bpy.ops.object.modifier_move_to_index(modifier=dec.name, index=0)
        bpy.ops.object.modifier_apply(modifier=dec.name)
    bpy.ops.export_scene.gltf(filepath=str(output / ("41"+suffix+".glb")),
        export_vertex_color="ACTIVE", export_tangents=True, export_animation_mode="ACTIONS",
        export_frame_range=False, export_force_sampling=True, export_frame_step=1)
    body.data = original
