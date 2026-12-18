import fs from 'node:fs';
import assert from 'node:assert/strict';
const source = fs.readFileSync(new URL('../../../../js/main.js',import.meta.url),'utf8');
const ids = [];
for(const [,group] of source.matchAll(/(?:const ACH=\[|^ACH\.push\()([\s\S]*?)(?:\];|\);)\s*$/gm)){
  for(const [,id] of group.matchAll(/\['([a-z0-9]+)','[^']*',\(\)=>/g)) ids.push(id);
}
assert.equal(new Set(ids).size,ids.length);
assert.ok(ids.includes("camp3") && ids.includes("gr5") && ids.includes("rb20") && ids.includes("gr20"));
const spt = JSON.parse(source.match(/\bSPT=(\[[\d,]+\])/)[1]);
const path = new URL('../../../scripts/world_v2/season_objective_compatibility/browser.json',import.meta.url);
const data = JSON.stringify({ids:ids.sort(),spt},null,2)+'\n';
if(process.argv.includes('--write')) fs.writeFileSync(path,data);
else assert.equal(fs.readFileSync(path,'utf8'),data);
console.log(ids.length,'ACH',spt.length,'SPT');
