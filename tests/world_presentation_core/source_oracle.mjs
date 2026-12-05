import { readFileSync } from 'node:fs';
import assert from 'node:assert/strict';
const read = path => readFileSync(new URL(path, import.meta.url), 'utf8');
const js = read('../../../js/main.js');
const data = js.match(/const BIO=\[([\s\S]*?)\];/)[1];
const gd = read('../../scripts/world_presentation_core/biome_style.gd');
const original = [...data.matchAll(/bg:'(#[\da-f]{6})',gr:'(#[\da-f]{6})',ob:\['(#[\da-f]{6})','#[\da-f]{6}'\],tint:'(#[\da-f]{6})'/g)];
assert.equal(original.length,5);
for(const [i,biome] of ['forest','ash','frost','citadel','abyss'].entries()){
 const [_,bg,ground,wall,tint]=original[i];
 assert.ok(gd.includes('"' + biome + '": ["' + [ground,wall,tint,bg].map(s=>s.toUpperCase()).join('", "')+'"'));
}
console.log('WORLD_PRESENTATION_ORACLE: 5 BIO palettes, 20 colors verified');
