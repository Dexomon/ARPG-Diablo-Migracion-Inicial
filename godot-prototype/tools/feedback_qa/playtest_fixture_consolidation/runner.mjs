import {readFileSync} from 'node:fs';
import {createHash} from 'node:crypto';
import {spawnSync} from 'node:child_process';
import {fileURLToPath} from 'node:url';
import {resolve,relative,isAbsolute} from 'node:path';
const root=fileURLToPath(new URL('../../../',import.meta.url));
const manifest=JSON.parse(readFileSync(resolve(root,'assets/edran_playtest_fixture_consolidation_v2/manifest.json'),'utf8'));
const safe=p=>{const f=resolve(root,p),r=relative(root,f);if(r.startsWith('..')||isAbsolute(r))throw Error('path outside checkout');return f;};
let count=0;
for(const b of manifest.blocks)for(const f of b.files){const data=readFileSync(safe(f.path));const sha=createHash('sha1').update('blob '+data.length).update(Buffer.from([0])).update(data).digest('hex');if(data.length!==f.bytes||sha!==f.sha)throw Error('blob mismatch: '+f.path);count++;}
console.log('verified '+count+' candidate blobs');
if(process.argv.includes('--reference'))for(const b of manifest.blocks){const r=spawnSync(process.execPath,[safe(b.oracle)],{cwd:root,stdio:'inherit',timeout:30000});if(r.status!==0)throw Error(b.id+' oracle failed: '+r.status);}
console.log('Engine smokes intentionally excluded. Run individually in disposable Godot checkout.');
