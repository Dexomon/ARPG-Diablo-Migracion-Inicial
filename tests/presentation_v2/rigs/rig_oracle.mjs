import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');
const manifest=JSON.parse(fs.readFileSync(path.join(root,'assets/edran_rig_v2/manifest.json'),'utf8'));
let checks=0;const check=(ok,msg)=>{checks++;if(!ok)throw Error(msg)};
for(const row of Object.values(manifest.classes))for(const r of row.lods){
 const j=JSON.parse(fs.readFileSync(path.join(root,'assets/edran_rig_v2',r.file),'utf8'));
 const data=Buffer.from(j.buffers[0].uri.split(',')[1],'base64');
 check(data.length===j.buffers[0].byteLength,'buffer');
 const dim={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16},sz={5121:1,5123:2,5125:4,5126:4};
 const read=i=>{const a=j.accessors[i],b=j.bufferViews[a.bufferView],n=dim[a.type],s=sz[a.componentType],o=(a.byteOffset??0)+(b.byteOffset??0),stride=b.byteStride??n*s;check(o>=0&&o+(a.count-1)*stride+s*n<=data.length,'accessor');return Array.from({length:a.count*n},(_,k)=>{const p=o+Math.floor(k/n)*stride+k%n*s;return a.componentType===5126?data.readFloatLE(p):s===2?data.readUInt16LE(p):s===1?data.readUInt8(p):data.readUInt32LE(p)})};
 check(j.skins.length===1&&j.skins[0].joints.length===r.jointCount,'skin');const skin=j.skins[0],ib=read(skin.inverseBindMatrices);
 check(ib.length===16*r.jointCount&&ib.every(Number.isFinite),'bind');
 let triangles=0,vertices=0,blended=0;const slots={};
 for(const n of j.nodes.filter(n=>n.mesh!==undefined)){
 check(n.skin===0,'node skin');const name=n.name.replace('RigMesh_','');check(!slots[name],'unique slot');slots[name]=true;
 for(const p of j.meshes[n.mesh].primitives){const a=p.attributes,ps=read(a.POSITION),ns=read(a.NORMAL),js=read(a.JOINTS_0),ws=read(a.WEIGHTS_0),ix=read(p.indices);check(j.accessors[a.WEIGHTS_0].normalized===true,'norm weights');check(ps.length===ns.length&&js.length===ws.length&&js.length/4===ps.length/3,'counts');
 for(let i=0;i<ps.length/3;i++){const w=ws.slice(i*4,i*4+4),joints=js.slice(i*4,i*4+4);check(w.reduce((s,x)=>s+x,0)===255,'sum');check(joints.every(x=>x>=0&&x<r.jointCount),'joint');check(Math.abs(Math.hypot(...ns.slice(i*3,i*3+3))-1)<1e-5,'normal');check(ps.slice(i*3,i*3+3).every(Number.isFinite),'finite');if(w[1])blended++;}
 check(ix.length%3===0&&ix.every(i=>i>=0&&i<ps.length/3),'indices');triangles+=ix.length/3;vertices+=ps.length/3;}}
 check(triangles===r.triangles&&vertices===r.vertices&&blended===r.blended,'manifest');check(Object.keys(slots).length===5,'slots');
 for(const a of j.animations){check(r.clips.includes(a.name),'clip');for(const c of a.channels)check(skin.joints.includes(c.target.node),'target');for(const sm of a.samplers){const times=read(sm.input);check(times.every((t,i)=>i===0||t>times[i-1]),'monotonic time');}}
}
console.log('RIG_ORACLE',checks);
