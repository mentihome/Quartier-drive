// Geometry only. Blender loads the maps from disk. Run in a disposable npm folder.
import * as T from 'three';
import fs from 'node:fs';
T.TextureLoader.prototype.load = ()=>new T.Texture();
const {Tree}=await import('@dgreenheck/ez-tree');
let a=new Tree();
let options=JSON.parse(fs.readFileSync('node_modules/@dgreenheck/ez-tree/src/lib/presets/oak_large.json'));
options.branch.children={0:13,1:7,2:4};
options.branch.segments={0:20,1:7,2:4,3:3};
options.branch.start[1]=.31;
options.leaves.count=13;
options.leaves.size=5.1;
function exportMeshes(stem) {
  a.loadFromJson(options);
  const out={};
  for(const [name,m] of Object.entries({Bark:a.branchesMesh,Oak:a.leavesMesh})){
    const g=m.geometry;
    if (g.attributes.position.count>65535) throw new Error("EZ Tree index overflow");
    out[name]=[...['position','uv','normal'].map(k=>Array.from(g.attributes[k].array)),Array.from(g.index.array)];
  }
  fs.writeFileSync(stem+'.json',JSON.stringify(out));
}
if (process.argv.includes('--hero')) {
  // Wider axes, more short laterals and smaller terminal sprays.
  options.branch.children={0:15,1:8,2:4};
  options.branch.sections={0:24,1:9,2:6,3:3};
  options.branch.segments={0:24,1:9,2:5,3:3};
  options.branch.start[1]=.255;
  options.branch.angle[1]=62;
  options.branch.gnarliness[1]=.225;
  options.leaves.count=10;
  options.leaves.size=5.4;
  exportMeshes('oak');
  process.exit(0);
}
exportMeshes('oak');
options.branch.children={0:10,1:5,2:2};
options.branch.sections={0:12,1:6,2:4,3:2};
options.branch.segments={0:9,1:4,2:3,3:3};
options.leaves.count=6;
options.leaves.size=8.5;
options.seed=314;
exportMeshes('grove');

options=JSON.parse(fs.readFileSync('node_modules/@dgreenheck/ez-tree/src/lib/presets/pine_large.json'));
options.leaves.size=3.85;
options.branch.start[1]=.21;
exportMeshes('pine');
options.seed=1175;
options.branch.length[1]=26;
options.branch.start[1]=.12;
options.leaves.size=3.42;
exportMeshes('spire');
