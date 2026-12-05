import fs from 'node:fs';
import vm from 'node:vm';
import assert from 'node:assert/strict';
const lines=fs.readFileSync(new URL('../../../js/main.js',import.meta.url),'utf8').split('\n');
const ctx=vm.createContext({S:{},ACT:{},C:{},menu(){},calc:()=>({hp:100}),msg(){},txt(){},render(){},lgGrant:n=>ctx.gem=n,seaAdd:n=>ctx.season=n});
vm.runInContext([lines[2036],lines[2039]].join('\n'),ctx);
const rows=[];
for(let rb=0;rb<=20;rb++) for(const level of [1,69,70]) for(const offset of [-1,0,1]) {
  const par=100+25*rb+offset;
  ctx.S={level,rb,par,bs:0,xp:43,pp:{dmg:2},inv:['keep']};
  ctx.gem=ctx.season=0;
  ctx.ACT.rbgo();
  const allowed=ctx.S.rb!==rb;
  if(allowed) {
    assert.equal(ctx.gem,2); assert.equal(ctx.season,100); assert.equal(ctx.S.bs,100);
    assert.equal(ctx.S.par,0); assert.equal(ctx.S.xp,0); assert.deepEqual(Object.keys(ctx.S.pp),[]);
    assert.deepEqual(ctx.S.inv,['keep']);
  }
  rows.push([rb,level,par,allowed]);
}
const path=new URL('./oracle.json',import.meta.url);
const data=JSON.stringify(rows)+'\n';
if(process.argv.includes('--write')) fs.writeFileSync(path,data); else assert.equal(fs.readFileSync(path,'utf8'),data);
console.log(rows.length,'fronteras de ACT.rbgo');
