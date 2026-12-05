import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';
const source = fs.readFileSync(new URL('../../../js/main.js', import.meta.url),'utf8').split('\n');
const ranges = [[195,198],[357,359],[624,624],[778,778],[902,913],[1043,1043],[1169,1170],[1172,1175],[1383,1383],[1385,1392],[1406,1412],[1657,1664],[1809,1810],[1909,1922]];
const code = ranges.map(([start,end])=>source.slice(start-1,end).join('\n')).join('\n');
const {POOL, RES, runeOf,rlv} = vm.runInNewContext('const POOL={};\n'+code+'\n;({POOL, RES, runeOf,rlv})');
const data = {};
for(const [cls,pool] of Object.entries(POOL)){
  assert.equal(pool.length,20);
  data[cls]={resource:{name:RES[cls][0],color:RES[cls][1]},skills:pool.map((k,i)=>{
    const id=cls+'/'+i;
    return {skill:{id,cls,name:k.n,type:k.t,unlockLevel:k.u,cost:k.c,cooldownSeconds:k.cd,coefficient:k.m??0,legacyParams:k,implementation:k.mx||k.fx||k.ch?'metadata_only':'data_ready'},
      runes:Array.from({length:5},(_,index)=>{
        const [name,modifiers,behavior,element,description]=runeOf(k,index);
        return {skillId:id,index,name,unlockLevel:rlv(k,index),modifiers,behavior:behavior||'',element:element||'',description};
      })};
  })};
}
const path=new URL('../../scripts/skill_core/catalog.json',import.meta.url);
const serialized=JSON.stringify(data,null,2)+'\n';
if(process.argv.includes('--write')) fs.writeFileSync(path,serialized);
else assert.equal(fs.readFileSync(path,'utf8'),serialized);
console.log('7 clases, 140 habilidades, 700 runas');
