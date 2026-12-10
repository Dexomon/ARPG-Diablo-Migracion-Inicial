function oracle(source) {
 const data=JSON.parse(source);let checks=0;const check=(x,m)=>{checks++;if(!x)throw Error(m)};
 const modelKeys=Object.keys(data.models).filter(k=>data.models[k].source==="original_021d").sort();
 const ids=modelKeys.map(k=>Object.keys(data.entries).sort().find(id=>data.entries[id].modelKey===k&&!data.entries[id].boss));
 check(modelKeys.length===18,"18 original model keys");check(ids.every(Boolean),"canonical ids");
 const valid=s=>["remaining","pending","active","dormant","liveNodes","peakLiveNodes","lastBatch","lastTickUsec"].every(k=>Number.isSafeInteger(s[k])&&s[k]>=0)&&typeof s.zoneId==="string"&&s.zoneId.length>0&&typeof s.balanced==="boolean"&&s.balanced===true&&s.active+s.dormant===s.liveNodes&&s.remaining===s.liveNodes+s.pending&&s.peakLiveNodes>=s.liveNodes;
 const cases=[];
 for(const count of [32,64,128,256]){
  const rows=ids.map(id=>data.models[data.entries[id].modelKey]);
  const result=[0,1].map(lod=>{
   const sums={triangles:0,primitives:0,sourceNodes:0};
   for(let i=0;i<count;i++){const m=rows[i%rows.length];const r=m.lods[lod];check(r.triangles>0&&r.primitives>0&&r.nodes>0,"positive geometry");check(r.lod===lod,"lod");check(r.clips.includes("idle"),"idle");check(r.blobSha.length===40,"sha");sums.triangles+=r.triangles;sums.primitives+=r.primitives;sums.sourceNodes+=r.nodes;}
   return sums;
  });
  check(result[1].triangles<result[0].triangles,"lod reduction");
  for(const logical of [640,832]){
   for(const dormant of [0,Math.min(64,logical-count),logical-count]){
    const snapshot={zoneId:"f0",remaining:logical,pending:logical-count-dormant,active:count,dormant,liveNodes:count+dormant,peakLiveNodes:count+dormant,lastBatch:0,lastTickUsec:0,balanced:true};
    check(valid(snapshot),"valid fixture");
    for(const key of ["remaining","pending","active","dormant","liveNodes","peakLiveNodes","lastBatch","lastTickUsec"]){const bad={...snapshot,[key]:-1};check(!valid(bad),"negative");check(!valid({...snapshot,[key]:1.5}),"fraction");}
    check(!valid({...snapshot,remaining:logical+1}),"conservation");check(!valid({...snapshot,balanced:false}),"flag");check(!valid({...snapshot,liveNodes:snapshot.liveNodes+1}),"node count");
   }
  }
  cases.push({count,lod0:result[0],lod1:result[1]});
 }
 const fixture={schema:"edran-horde-qa-1",ids,cases,logicalCounts:[640,832],warmup:30,samples:120,measurement:"structural estimates only, no engine/renderer"};
 return {fixture,checks};
}
import fs from 'node:fs';
import path from 'node:path';
import {fileURLToPath} from 'node:url';
const root=path.resolve(path.dirname(fileURLToPath(import.meta.url)),'../../..');
const r=oracle(fs.readFileSync(path.join(root,'assets/edran_creatures_v2/registry.json'),'utf8'));
const fixture=path.join(root,'tests/presentation_v2/services/horde_fixture.json');
if(JSON.stringify(r.fixture)!==JSON.stringify(JSON.parse(fs.readFileSync(fixture,'utf8'))))throw Error('fixture mismatch');
console.log('HORDE_ORACLE',r.checks,'checks',r.fixture.cases);
