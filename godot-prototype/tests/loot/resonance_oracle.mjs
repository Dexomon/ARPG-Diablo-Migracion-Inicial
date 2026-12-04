import * as p from '../../../js/balance-v2/powers.mjs';
import * as s from '../../../js/balance-v2/sets.mjs';
import * as c from '../../../js/balance-v2/cube.mjs';
import {generateLoot} from '../../../js/balance-v2/loot.mjs';
import {unique,setPiece,ordinary,start,all,ctx,classes} from '../../../tools/balance-v2/cube-lab.mjs';
const methods={unique_for:p.uniqueFor,verify_unique:(o,m)=>verified(p.verifyUnique,o,m),resolve_powers:p.resolvePowers,
 set_for:s.setFor,verify_set:(o,m)=>verified(s.verifySet,o,m),resolve_gear_powers:s.resolveGearPowers,
 create_cube:c.createCube,verify_cube:c.verifyCube,cube_catalog:c.cubeCatalog,cube_quote:c.cubeQuote,cube_transact:c.cubeTransact,resolve_cube_powers:c.resolveCubePowers};
function verified(f,o,m){try{f(o,m);return true;}catch(e){if(!(e instanceof RangeError))throw e;return false;}}
function wire(k,v){return v?.rulesVersion==='2.0-007D.1'&&v.affixes?{...v,allocation:Object.fromEntries(v.affixes.map(a=>[a.stat,a.points]))}:v;}
function run(op,...args){
 let expected;
 try{expected=methods[op](...args);}catch(e){if(!(e instanceof RangeError))throw e;expected={};}
 console.log(JSON.stringify({op,args,expected},wire));
 return expected;
}
const char=(equipment=[],cls='guerrero',level=70)=>({equipment,cls,level});
const items={};
for(const u of p.uniques){
 const cls=u.cls??'guerrero', item=unique(cls,23,u.id,'🔥e\u0301/'+u.id);
 items[u.id]=item;
 const meta=run('unique_for',item.original);
 run('verify_unique',item.original,meta);
 run('verify_unique',item.original,{...meta,cost:0});
 run('resolve_powers',char([item],cls),{});
 run('resolve_powers',char([item],cls),all);
}
const full=Object.values(items).slice(0,7).reverse();
run('resolve_powers',char(full),{});
run('resolve_powers',char([items.muralla],'monje'),all);
run('resolve_powers',char([items.vigilia,items.vigilia]),{});
for(const cls of classes)for(let i=0;i<24;i++){
 const o=generateLoot(ctx(cls,i,'🎲'),i%2?0:0xffffffff,i);
 run('unique_for',o);run('set_for',o);
}
let chosen;
for(const def of s.sets){
 const cls=def.cls??'guerrero';
 const gear=s.setSlots.map(slot=>setPiece(cls,23,def.id,slot,'s/'+def.id+slot));
 for(const item of gear){
  const m=run('set_for',item.original);
  run('verify_set',item.original,m);
  run('verify_set',item.original,{...m,setId:'falso'});
  run('unique_for',item.original);
 }
 for(const n of [1,2,3,4,5,6])run('resolve_gear_powers',char(gear.slice(0,n),cls),{});
 run('resolve_gear_powers',char(gear,cls),all);
 if(def.id==='fragua'){chosen=gear;run('resolve_gear_powers',char(gear,'cazador'),all);}
}
const cw=run('create_cube');
run('cube_catalog',cw);
for(const u of p.uniques){
 const cls=u.cls??'guerrero',item=items[u.id],state=start(cls,23,[item]),family=c.cubeFamily(u.slot);
 const x={type:'extract',id:'extract/💎',itemId:item.original.id};
 run('cube_quote',state,x);
 const next={...state,...run('cube_transact',state,x)};
 run('verify_cube',next.cube,next.shop,next.economy);
 const cmd={type:'assign',id:'assign',powerId:u.id,family};
 const assigned={...next,...run('cube_transact',next,cmd)};
 for(const conditions of [{},all])run('resolve_cube_powers',char([],cls),assigned.cube,conditions);
 run('resolve_cube_powers',char([],cls,69),assigned.cube);
 run('cube_transact',assigned,{type:'clear',id:'clear',family});
 if(u.id==='juramento'){
  run('cube_transact',assigned,cmd);
  run('verify_cube',next.cube,state.shop,next.economy);
  run('verify_cube',next.cube,next.shop,state.economy);
  run('resolve_cube_powers',char([item]),assigned.cube);
  run('resolve_cube_powers',char([],'cazador'),assigned.cube);
  const copy=unique(cls,23,u.id,'duplicate');
  run('resolve_cube_powers',char([copy]),assigned.cube,{});
  run('resolve_cube_powers',char([...chosen,items.umbral]),assigned.cube,all);
  run('cube_transact',{...state,equipped:[item.original.id]},x);
  run('cube_transact',{...state,shop:{...state.shop,wallet:{gold:0}}},x);
  run('cube_transact',{...state,shop:{...state.shop,receipts:[x.id]}},x);
  run('resolve_cube_powers',char(),assigned.cube,{area:1});
  run('resolve_cube_powers',char(),assigned.cube,{extra:false});
 }
}
for(const [type,item] of [['transmute',chosen[0]],['ascend',ordinary('guerrero',23,'arma','epic','épico')]]){
 const state=start('guerrero',23,[item]),cmd={type,id:'cubo🌙',slot:'pecho',itemId:item.original.id,seed:0xffffffff};
 run('cube_transact',state,{...cmd,seed:.1});
 run('cube_transact',{...state,capacity:1},cmd);
}
run('cube_transact',start('guerrero',23),{type:'distill',id:'d'});
const rich=start('guerrero',23,[items.juramento,items.vigilia,items.eclipse]);
let working=rich;
for(const item of rich.shop.items){
 const u=p.uniqueFor(item.original);
 const extracted=run('cube_transact',working,{type:'extract',id:'take/'+u.id,itemId:item.original.id});
 working={...working,...extracted};
 working={...working,...run('cube_transact',working,{type:'assign',id:'assign/'+u.id,family:c.cubeFamily(u.slot),powerId:u.id})};
}
run('cube_catalog',working.cube);
run('resolve_cube_powers',char(),working.cube,all);
run('resolve_cube_powers',char(chosen),working.cube,all);
run('resolve_gear_powers',char([items.juramento,items.vigilia,items.eclipse,...chosen.slice(1,5)]),all);
run('verify_cube',{...working.cube,consumed:working.cube.consumed.concat(working.cube.consumed[0])});
run('verify_cube',{...working.cube,assigned:{...working.cube.assigned,armor:'juramento'}});
run('verify_unique',{...items.juramento.original,ilvl:1},null);
run('verify_set',{...chosen[0].original,quality:'fake'},null);
run('cube_quote',{...rich,shop:{...rich.shop,wallet:{gold:1}}},{type:'distill'});
run('cube_transact',{...rich,economy:{...rich.economy,stock:{...rich.economy.stock,shards:Number.MAX_SAFE_INTEGER}}},{type:'distill',id:'overflow'});
