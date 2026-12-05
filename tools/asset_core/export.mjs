// Reproduce only original model workshop visuals; no dependencies or downloads.
import { exportGltf } from '../../../tools/models-v2/export.mjs';
import { CREATURE_MODELS, creatureModel } from '../../../js/models-v2/creatures.mjs';
import { CLASS_MODELS, characterModel } from '../../../js/models-v2/catalog.mjs';
import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';
const out = fileURLToPath(new URL('../../assets/edran_creatures/', import.meta.url));
const check = process.argv.includes('--check');
const entries = [
  ...Object.keys(CREATURE_MODELS).map(id => [id, creatureModel(id)]),
  ...Object.keys(CLASS_MODELS).map(id => ['class-'+id, characterModel(id)])
];
if (entries.length !== 22) throw Error('Unexpected model catalog');
const manifest = {};
for (const [key, spec] of entries) {
  const doc = exportGltf([spec]);
  if (doc.scenes.length !== 1 || doc.scenes[0].nodes.length !== 1 ||
      doc.buffers.length !== 1 || !doc.buffers[0].uri.startsWith('data:application/octet-stream;base64,') ||
      doc.cameras || doc.images || doc.extensions || doc.nodes.some(n => n.camera !== undefined))
    throw Error('Unexpected external data: '+key);
  const data = JSON.stringify(doc)+'\n';
  const file = join(out,key+'.gltf');
  if (check) {
    if (readFileSync(file,'utf8') !== data) throw Error('Export differs: '+key);
  } else { mkdirSync(dirname(file),{recursive:true}); writeFileSync(file,data); }
  let triangles=0;
  for (const node of doc.nodes) if (node.mesh !== undefined)
    for (const primitive of doc.meshes[node.mesh].primitives)
      triangles += doc.accessors[primitive.attributes.POSITION].count / 3;
  manifest[key] = {bytes:Buffer.byteLength(data),triangles,clips:doc.animations.map(a=>a.name)};
}
const manifestFile=join(out,'manifest.json'), data=JSON.stringify(manifest,null,2)+'\n';
if(check) { if(readFileSync(manifestFile,'utf8')!==data) throw Error('Manifest differs'); }
else writeFileSync(manifestFile,data);
console.log((check?'Verified ':'Exported ')+entries.length+' standalone original glTF models');
