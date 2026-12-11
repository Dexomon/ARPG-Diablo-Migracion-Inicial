import {readFileSync} from 'node:fs';
const x=JSON.parse(readFileSync(new URL('../../../../scripts/encounter_ecology_v2/ecology_data.gd',import.meta.url),'utf8').split('const DATA := ')[1]);
let checks=0;const metrics={};
for(const id of ['f1','c1','m1','h1','s1','r1','l1']){
 const pool=Object.values(x.variants).filter(v=>v.biome==='ash'&&(id==='f1'||(['c1','m1'].includes(id)?x.cave:['h1','s1'].includes(id)?x.house:x.field[1]).includes(v.familyKey)));
 const seen=new Set();
 for(let seed=0;seed<100;seed++)for(let pack=0;pack<60;pack++){
  const local=new Set();
  for(let i=0;i<10;i++){
   const pr=i===0&&pack%7===6?'élite':['normal','frágil'][(i+pack)%2];
   const eligible=pool.filter(v=>v.archetypes.includes(pr)).sort((a,b)=>a.creatureId<b.creatureId?-1:1);
   if(!eligible.length)throw Error(id);
   const off=(seed+pack*3+i)%eligible.length;let v=eligible[off];
   for(let j=0;j<eligible.length;j++){const q=eligible[(off+j)%eligible.length];if(!local.has(q.familyKey)){v=q;break}}
   local.add(v.familyKey);seen.add(v.familyKey);
   if(!x.actProfiles[1].includes(pr)||!v.archetypes.includes(pr))throw Error('profile');
   checks++;
  }
 }
 metrics[id]={covered:seen.size,expected:pool.length};
 if(seen.size!==pool.length)throw Error('coverage '+id);
}
console.log(JSON.stringify({checks,metrics}));
