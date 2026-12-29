import bpy,json,math,sys
from pathlib import Path
dest=Path(__file__).resolve().parents[2]/'game/world/oak'
hero='--hero' in sys.argv
pine='--pines' in sys.argv
source=Path('node_modules/@dgreenheck/ez-tree/src/lib/assets').resolve()
for stem in (['pine','spire'] if pine else ['oak','grove']):
 if hero and stem!='oak': break
 bpy.ops.wm.read_factory_settings(use_empty=True)
 for name,(xyz,uv,norm,idx) in json.load(open(stem+'.json')).items():
    coords=[]
    for x,y,z in zip(*[iter(xyz)]*3):
        if pine:
            coords.append((x*.15,-z*.15,y*.165))
            continue
        # Broader crown, keep low branches above the access path
        r=math.hypot(x,z)
        foot=max(0,1-y/5)
        s=.114*(1+.75*foot)
        if hero:
            # Root flare and asymmetric buttresses. Keep clear of the path.
            a=math.atan2(z,x)
            s*=1+.32*foot**2*(.5+.5*math.sin(7*a+.4*math.sin(a*3)))
            s*=1+.09*math.sin(2*a+.2)*min(1,r/19)
            if y<.1: y-=1.1
        coords.append((x*s,-z*s,.089*y+1.9*min(1,r/19)*max(0,1-y/90)+min(y/15,1)*.92))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(coords,[],list(zip(*[iter(idx)]*3)))
    mesh.update()
    if hero: mesh.validate(clean_customdata=False)
    layer=mesh.uv_layers.new()
    for loop in mesh.loops:
        i=loop.vertex_index*2
        layer.data[loop.index].uv=(uv[i],uv[i+1])
    for f in mesh.polygons: f.use_smooth=True
    if not hero or name!="Bark": mesh.normals_split_custom_set_from_vertices([(x,-z,y) for x,y,z in zip(*[iter(norm)]*3)])
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    mat=bpy.data.materials.new(name)
    mat.use_nodes=True
    tree=mat.node_tree
    tex=tree.nodes.new('ShaderNodeTexImage')
    path=dest/('leaves.png' if name=='Oak' else 'oak_color_1k.jpg')
    if pine: path=source/('leaves/pine_color.png' if name=='Oak' else 'bark/pine_color_1k.jpg')
    tex.image=bpy.data.images.load(str(path))
    bs=tree.nodes.get('Principled BSDF')
    tree.links.new(tex.outputs['Color'],bs.inputs['Base Color'])
    if name=='Oak': tree.links.new(tex.outputs['Alpha'],bs.inputs['Alpha'])
    mesh.materials.append(mat)
    print(stem,name,len(mesh.polygons),list(obj.dimensions))
 if not pine: bpy.ops.export_scene.gltf(filepath=str(dest/(stem+'.glb')),export_materials='NONE',export_animations=False,export_cameras=False,export_lights=False)
 if hero: break
 scene=bpy.context.scene
 scene.render.engine='CYCLES'
 scene.cycles.samples=5
 scene.cycles.use_denoising=False
 scene.cycles.transparent_max_bounces=24
 scene.render.film_transparent=True
 scene.render.resolution_x=512
 scene.render.resolution_y=512
 scene.render.resolution_percentage=100
 sky=bpy.data.worlds.new("Sky")
 scene.world=sky
 sky.color=(.92,.94,1)
 bpy.ops.object.light_add(type='SUN',rotation=(.63,-.64,-.4))
 bpy.context.object.data.energy=3
 bpy.ops.object.camera_add(location=(0,-26,5),rotation=(math.pi/2,0,0))
 cam=bpy.context.object
 cam.data.type='ORTHO'
 cam.data.ortho_scale=14
 scene.camera=cam
 scene.render.filepath=str(dest/(stem+'_view.png'))
 bpy.ops.render.render(write_still=True)
