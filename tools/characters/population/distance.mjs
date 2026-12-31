// Reduce indexed skinned meshes offline. Keep hands for close tool contact,
// feet for planted poses and eyes for the conversation skeleton.
import {NodeIO} from '@gltf-transform/core';
import {ALL_EXTENSIONS} from '@gltf-transform/extensions';
import {compactPrimitive,dedup,prune} from '@gltf-transform/functions';
import {MeshoptSimplifier} from 'meshoptimizer';
import {strict as assert} from 'node:assert';
import {join} from 'node:path';

const io=new NodeIO().registerExtensions(ALL_EXTENSIONS);
await MeshoptSimplifier.ready;
const [folder,dest]=process.argv.slice(2);
for(let i=0;i<6;i++){
    const key='adult'+i;
    const mid=await io.read(join(folder,key+'_mid.glb'));
    const low=await io.read(join(folder,key+'_lod.glb'));
    const textures=low.getRoot().listTextures();
    for (const tex of mid.getRoot().listTextures()){
        const name=tex.getName().replace(/^512_/,'256_');
        const source=textures.find(t=>t.getName()===name);
        assert(source&&source.getMimeType()===tex.getMimeType(),name);
        tex.setName(name).setImage(source.getImage());
    }
    const actor=mid.getRoot().listNodes().find(n=>n.getName()==='Resident');
    const bones=actor.getSkin().listJoints().map(n=>n.getName());
    let before=0,after=0;
    for(const p of actor.getMesh().listPrimitives()){
        const positions=p.getAttribute('POSITION').getArray();
        const indices=Uint32Array.from(p.getIndices().getArray());
        const joints=p.getAttribute('JOINTS_0'), weights=p.getAttribute('WEIGHTS_0');
        const locks=new Uint8Array(positions.length/3);
        const js=[],ws=[];
        for(let v=0;v<locks.length;v++){
            joints.getElement(v,js);
            weights.getElement(v,ws);
            if(js.some((j,k)=>ws[k]>0 && /^(finger|wrist|foot|Gaze|Blink|LidRaise)/.test(bones[j])))locks[v]=1;
        }
        const ratio=p.getMaterial().getName().includes('_head')?.68:.38;
        const [reduced]=MeshoptSimplifier.simplifyWithAttributes(indices,positions,3,
            p.getAttribute('TEXCOORD_0').getArray(),2,[.045,.045],locks,
            Math.floor(indices.length*ratio/3)*3,.018,['RegularizeLight']);
        const present=new Set(reduced);
        for (let v=0;v<locks.length;v++) if(locks[v])assert(present.has(v),'lost joint vertex');
        p.getIndices().setArray(new Uint16Array(reduced));
        compactPrimitive(p);
        before+=indices.length;
        after+=reduced.length;
    }
    assert(after<before);
    await mid.transform(dedup(),prune({keepAttributes:true,keepLeaves:true,keepSolidTextures:true}));
    const path=join(dest,key+'_lod.glb');
    await io.write(path,mid);
    const check=(await io.read(path)).getRoot();
    assert.equal(check.listAnimations().length,21);
    assert.equal(check.listSkins()[0].listJoints().length,60);
    console.log(key,before/3,'->',after/3);
}
