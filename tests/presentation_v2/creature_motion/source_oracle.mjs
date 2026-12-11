import fs from 'node:fs';
import path from 'node:path';
import crypto from 'node:crypto';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');
const m=JSON.parse(fs.readFileSync(path.join(root,'assets/edran_creature_motion_v2/manifest.json'),'utf8'));
let checks=0;const check=(b,msg)=>{checks++;if(!b)throw Error(msg)};
for(const [key,p] of Object.entries(m.profiles))for(const l of p.lods){
 const bytes=fs.readFileSync(path.join(root,l.resourcePath.replace('res://','')));
 const sha=crypto.createHash('sha1').update('blob '+bytes.length+'\0').update(bytes).digest('hex');
 check(sha===l.blobSha,'hash '+key);
 const j=JSON.parse(bytes.toString('utf8'));
 for(const n of p.requiredNodes)check(j.nodes.filter(x=>x.name===n).length===1,key+' '+n);
 let tris=0;for(const node of j.nodes)if(node.mesh!==undefined)for(const q of j.meshes[node.mesh].primitives)tris+=j.accessors[q.indices??q.attributes.POSITION].count/3;
 check(tris===l.triangles,'triangles '+key);
}
console.log('MOTION_SOURCE',checks);
