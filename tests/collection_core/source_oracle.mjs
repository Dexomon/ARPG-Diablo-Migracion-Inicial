import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
const read = path => readFileSync(new URL(path,import.meta.url),'utf8');
const js = read('../../../js/main.js');
const gd = read('../../scripts/collection_core/catalog.gd');
const lore = js.match(/const LORE=\[([\s\S]*?)\];/)[1];
const pages = [...lore.matchAll(/\['([^']*)','[^']*'\]/g)].map(m=>m[1].replace(/\\u([a-f\d]{4})/gi,(_,n)=>String.fromCodePoint(parseInt(n,16))));
assert.equal(pages.length,15);
for(const name of pages) assert.ok(gd.includes(JSON.stringify(name)),name);
const tit = js.match(/const TIT=\[([\s\S]*?)\];/)[1];
for(const id of ['nov','elite','jefes','fis','lore','mat']){
 assert.ok(tit.includes("['"+id+"'"));
 assert.ok(gd.includes('"title/'+id+'"'));
}
console.log('COLLECTION_ORACLE: 15 page titles, 6 legacy title IDs verified');
