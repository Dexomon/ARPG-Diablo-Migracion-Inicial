import vm from 'node:vm';
import fs from 'node:fs';
import assert from 'node:assert/strict';
const lines=fs.readFileSync(new URL('../../../js/main.js',import.meta.url),'utf8').split('\n');
const ctx=vm.createContext({TM:[],C:{hp:0,max:100},e:{sp:10}});
vm.runInContext(lines[914],ctx);
const rules={};
for(const kind of ['fire','poison','ice','shock','void','blood']){
  vm.runInContext('aplEl(e,'+JSON.stringify(kind)+')',ctx);
  rules[kind]=kind==='blood'?0:1000*(kind==='ice'?ctx.e.slow:kind==='shock'?ctx.TM[0].t:kind==='void'?ctx.e.mk:ctx.e.poi.t);
}
const data=JSON.stringify(rules)+'\n';
const path=new URL('./oracle.json',import.meta.url);
if(process.argv.includes('--write')) fs.writeFileSync(path,data); else assert.equal(fs.readFileSync(path,'utf8'),data);
console.log('6 elementos contrastados con aplEl');
