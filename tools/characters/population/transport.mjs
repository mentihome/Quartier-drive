// Optional interchange probe. The shipping pack uses Godot-native scenes.
import { NodeIO } from '@gltf-transform/core';
import { ALL_EXTENSIONS, EXTMeshoptCompression, KHRTextureBasisu } from '@gltf-transform/extensions';
import { dedup, resample } from '@gltf-transform/functions';
import { MeshoptEncoder, MeshoptDecoder } from 'meshoptimizer';
import { execFileSync } from 'node:child_process';
import { readFileSync, writeFileSync, statSync, mkdtempSync, rmSync } from 'node:fs';
import { join } from 'node:path';
import { tmpdir } from 'node:os';
import { strict as assert } from 'node:assert';
const [, , input, stem, basis] = process.argv;
await Promise.all([MeshoptEncoder.ready,MeshoptDecoder.ready]);
const io=new NodeIO().registerExtensions(ALL_EXTENSIONS).registerDependencies({
    'meshopt.encoder':MeshoptEncoder, 'meshopt.decoder':MeshoptDecoder
});
const doc=await io.read(input);
function signature(d) {
    const root=d.getRoot();
    return [root.listSkins().map(s=>s.listJoints().length),
            root.listAnimations().map(a=>[a.getName(),a.listChannels().length]),
            root.listMeshes().map(m=>m.listPrimitives().map(p=>p.getIndices().getCount()))];
}
const check=signature(doc);
console.log('source',statSync(input).size,check[0],check[1].length);
await doc.transform(dedup(),resample({tolerance:1e-5}));
async function testWrite(kind) {
    const f=stem+'-'+kind+'.glb';
    await io.write(f,doc);
    const restored=await io.read(f);
    assert.deepEqual(signature(restored),check);
    console.log(kind,statSync(f).size);
}
await testWrite('plain');
const codec=doc.createExtension(EXTMeshoptCompression).setRequired(true)
   .setEncoderOptions({method: EXTMeshoptCompression.EncoderMethod.FILTER});
await testWrite('meshopt');
if (basis) {
    const dir=mkdtempSync(join(tmpdir(),'resident-'));
    try {
        for (const [i,t] of doc.getRoot().listTextures().entries()) {
            const path=join(dir,i+(t.getMimeType()==='image/png'?'.png':'.jpg'));
            writeFileSync(path,t.getImage());
            const opts=t.listParents().some(m=>m.getNormalTexture?.()===t||m.getMetallicRoughnessTexture?.()===t)
                ? ['-uastc','-uastc_level','1','-linear'] : ['-q','196'];
            execFileSync(basis,['-ktx2','-no_multithreading','-mipmap',...opts,'-file',path,'-output_file',path+'.ktx2']);
            t.setImage(readFileSync(path+'.ktx2')).setMimeType('image/ktx2');
        }
        doc.createExtension(KHRTextureBasisu).setRequired(true);
        await testWrite('ktx2');
        codec.dispose();
        await testWrite('basis-only');
    } finally { rmSync(dir,{recursive:true,force:true}); }
}
