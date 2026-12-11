import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');
const read=p=>JSON.parse(fs.readFileSync(path.join(root,p),'utf8'));
const m=read('assets/edran_equipment_v2/manifest.json');
const w=read('assets/edran_equipment_3d/weapons/manifest.json').models;
const a=read('assets/edran_equipment_3d/armor/manifest.json').models;
let checks=0;const check=(b,msg)=>{checks++;if(!b)throw Error(msg)};
for(const [id,c] of Object.entries(m.classes)){
 const g=read(c.modelPath.replace('res://',''));
 check(!g.skins?.length,'rigid');
 for(const [anchor,children] of Object.entries(c.anchors)){
  const found=g.nodes.filter(n=>n.name===anchor);
  check(found.length===1,anchor);
  check(JSON.stringify(found[0].children.map(i=>g.nodes[i].name))===JSON.stringify(children),'children');
 }
 for(const [hand,name] of c.weaponAnchors)check(c.anchors[hand].includes(name),'weapon');
 for(const base of c.weaponCandidates)check(w[base].classes.includes(id),'class');
 for(const clip of c.clips)check(g.animations.some(x=>x.name===clip),'clip');
}
for(const [id,x] of Object.entries(m.models)){const y=w[id]??a[id];check(x.sha256===y.sha256,'hash');check(x.triangles===y.triangles,'triangles');}
check(m.profiles.length===12,'profiles');
for(const p of m.profiles){check(Object.keys(p.equipment).length===7,'slots');for(const [slot,x] of Object.entries(p.equipment)){check(m.rarities.includes(x.rarity),'rarity');check(slot==='arma'?w[x.baseId].classes.includes(p.classId):slot===x.baseId,'slot');}}
console.log('EQUIPMENT_ORACLE',checks);
