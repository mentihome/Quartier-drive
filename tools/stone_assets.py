"""Import the pinned Terrain3D garden rocks, in metres, without demo materials."""
import bpy
import hashlib
import json
from pathlib import Path
import sys

root = Path(__file__).resolve().parents[1]
src = Path(sys.argv[sys.argv.index('--')+1])/'project/demo/assets'
out = root/'game/world/stone'
bpy.ops.wm.read_factory_settings(use_empty=True)
for entry in json.loads((root/'ASSET_REGISTRY.json').read_text())['assets']:
    if entry.get('id') != 'lane_stone':
        continue
    for path, digest in entry['inputs_sha256'].items():
        source = src/path
        if hashlib.sha256(source.read_bytes()).hexdigest() != digest:
            raise ValueError(path)
        if path.endswith('.png'):
            image = bpy.data.images.load(str(source))
            assert tuple(image.size) == (1024, 1024)
            (out/source.name).write_bytes(source.read_bytes())
            continue
        bpy.ops.import_scene.gltf(filepath=str(source))
        obj = bpy.context.object
        obj.name = source.stem
        obj.data.materials.clear()
        bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
        assert obj.data.uv_layers.active
        verts = obj.data.vertices
        width = max(obj.dimensions.x, obj.dimensions.y)
        low = min(v.co.z for v in verts)
        center = sum((v.co for v in verts), verts[0].co*0)/len(verts)
        center.z = low + .28*obj.dimensions.z
        for v in verts:
            v.co = (v.co-center)/width
        print(obj.name, len(obj.data.polygons), 'faces')
assert len(bpy.context.scene.objects)==3
bpy.ops.export_scene.gltf(filepath=str(out/'Fieldstones.glb'),export_materials='NONE',export_animations=False)
