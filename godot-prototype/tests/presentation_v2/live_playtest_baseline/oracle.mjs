import assert from 'node:assert/strict';
import {readFileSync} from 'node:fs';
const m=JSON.parse(readFileSync(new URL('../../../assets/edran_live_playtest_baseline_v2/manifest.json',import.meta.url)));
assert.equal(m.release,'d204a1d0848d52ea08b05a66562616bf5c7d29c7');
assert.equal(m.rows.length,12);
assert.equal(new Set(m.rows.map(r=>r.id)).size,m.rows.length);
for(const r of m.rows){assert.match(r.blob,/^[a-f0-9]{40}$/);assert.ok(r.evidence.length);for(const e of r.evidence)assert.ok(e.line>0);}
assert.equal(m.engineExecuted,false);
console.log('Manifest structural checks passed; does not execute Godot.');
