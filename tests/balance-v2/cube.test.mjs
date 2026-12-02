import test from 'node:test';
import assert from 'node:assert/strict';
import { uniques, uniqueFor } from '../../js/balance-v2/powers.mjs';
import { setSlots, setFor, sets, evaluateSetCharacter } from '../../js/balance-v2/sets.mjs';
import { verifyLoot } from '../../js/balance-v2/loot.mjs';
import { workshop, socketedItem, gem } from '../../js/balance-v2/gems.mjs';
import { createEconomy, economyTransact } from '../../js/balance-v2/economy.mjs';
import { createCube, verifyCube, cubeCatalog, cubeFamilies, cubeFamily, cubeQuote, cubeTransact, resolveCubePowers, evaluateCubeCharacter } from '../../js/balance-v2/cube.mjs';
import { createLab, sampleUnique, sampleSet, useCube, quoteCube, stats, equip, unequip, configure, compare, trade, grantGem, craft, setConditions } from '../../loot-lab/model.mjs';
import { classes, ctx, unique, setPiece, ordinary, start, builds, summary, recipeReport, all } from '../../tools/balance-v2/cube-lab.mjs';
const apply=(s,c)=>({...s,...cubeTransact(s,c)});
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-9*Math.max(1,Math.abs(b)),a+' != '+b);
const u=(id,cls='guerrero',key=id)=>unique(cls,23,id,key);
const p=(id,slot,cls='guerrero')=>setPiece(cls,23,id,slot,id+'/'+slot);
const extract=(s,item,n=0)=>apply(s,{type:'extract',id:'extract/'+n,itemId:item.original.id});
const assign=(s,powerId,n=0)=>apply(s,{type:'assign',id:'assign/'+n,powerId,family:cubeFamily(uniques.find(u=>u.id===powerId).slot)});
const c=(equipment=[],cls='guerrero',level=70)=>({cls,level,equipment});

test('Cubo vacío y 21 poderes extraíbles canónicos: siete clases, tres familias, coste, 70% del máximo',()=>{
  assert.equal(cubeCatalog(createCube()).length,21);assert.equal(cubeCatalog(createCube()).filter(p=>p.unlocked).length,0);
  for(const power of uniques){
    const cls=power.cls??'guerrero',item=u(power.id,cls),s=start(cls,23,[item]),before=structuredClone(s);
    const q=cubeQuote(s,{type:'extract',itemId:item.original.id});assert.deepEqual(q.cost,{gold:6000,essence:5,shards:3});
    const next=extract(s,item);
    assert.deepEqual(s,before);assert.equal(next.shop.items.length,0);assert.deepEqual(next.cube.consumed,[item.original.id]);
    assert.equal(next.shop.wallet.gold,s.shop.wallet.gold-6000);assert.equal(next.economy.stock.shards,s.economy.stock.shards-3);
    assert.deepEqual(verifyCube(JSON.parse(JSON.stringify(next.cube)),next.shop,next.economy),next.cube);assert.ok(Object.isFrozen(next.cube.extracted[0].original));
    const unlock=cubeCatalog(next.cube).find(x=>x.id===power.id);assert.equal(unlock.unlocked,true);assert.equal(unlock.value,power.max*.7);
    assert.equal(unlock.family,cubeFamily(power.slot));assert.equal(unlock.cost,power.cost);
    const a=assign(next,power.id);assert.equal(a.cube.assigned[unlock.family],power.id);assert.equal(a.shop.wallet.gold,next.shop.wallet.gold);
    assert.equal(resolveCubePowers(c([],cls),a.cube,all).effects[0].status,'active');
  }
});
test('extracción atómica: equipada, engarzada, incompatible, nivel, coste, duplicados, historial y recibos',()=>{
  const item=u('juramento'),id=item.original.id,s=start('guerrero',23,[item]);
  const cmd={type:'extract',id:'extract/0',itemId:id},before=structuredClone(s);
  assert.throws(()=>cubeTransact({...s,equipped:[id]},cmd),RangeError);
  const withGem={...item,added:1,sockets:[gem({id:'ruby',kind:'ordinary',type:'rubi',rank:5}),...item.sockets]};
  assert.throws(()=>cubeTransact({...s,shop:workshop({...s.shop,items:[withGem]})},cmd),RangeError);
  assert.throws(()=>cubeTransact({...s,context:ctx('monje')},cmd),RangeError);
  assert.throws(()=>cubeTransact({...s,context:{...ctx('guerrero',3),playerLevel:69}},cmd),RangeError);
  assert.throws(()=>cubeTransact({...s,economy:createEconomy()},cmd),RangeError);
  const withHistory={...s,economy:{...s.economy,history:[{itemId:id,ops:[{type:'star'}]}]}};
  const next=extract(withHistory,item);assert.equal(next.economy.history.length,0);
  assert.throws(()=>cubeTransact(next,cmd),RangeError);
  const duplicate=u('juramento','guerrero','duplicate'),other={...next,shop:workshop({...next.shop,items:[duplicate]})};
  assert.throws(()=>extract(other,duplicate,1),RangeError);
  assert.throws(()=>verifyCube(next.cube,workshop({...next.shop,items:[item]}),next.economy),RangeError);
  assert.throws(()=>economyTransact(next,{type:'income',id:cmd.id,claimId:'x'}),RangeError);
  assert.deepEqual(s,before);
});
test('verificación rechaza metadatos falsificados, evidencia sin recibo, familia errónea e IDs repetidos',()=>{
  const item=u('juramento'),s=assign(extract(start('guerrero',23,[item]),item),'juramento');
  for(const bad of [
    {...s.cube,version:'bad'}, {...s.cube,consumed:[]}, {...s.cube,consumed:[...s.cube.consumed,...s.cube.consumed]},
    {...s.cube,extracted:[...s.cube.extracted,...s.cube.extracted]},
    {...s.cube,extracted:[{...s.cube.extracted[0],original:{...item.original,ilvl:2}}]},
    {...s.cube,extracted:[{...s.cube.extracted[0],receipt:'fake'}]},
    {...s.cube,assigned:{weapon:null,armor:'juramento',jewelry:null}},
    {...s.cube,assigned:{weapon:'umbral',armor:null,jewelry:null}},
    {...s.cube,extracted:[{...s.cube.extracted[0],value:99}]},
  ])assert.throws(()=>verifyCube(bad,s.shop,s.economy),RangeError);
  assert.throws(()=>cubeTransact(s,{type:'assign',id:'invalid',family:'armor',powerId:'juramento'}),RangeError);
  assert.throws(()=>cubeTransact(s,{type:'assign',id:'locked',family:'weapon',powerId:'umbral'}),RangeError);
  assert.throws(()=>cubeTransact(s,{type:'assign',id:'assign/0',family:'weapon',powerId:'juramento'}),RangeError);
  assert.throws(()=>evaluateCubeCharacter(c(),createEconomy(),s.cube),RangeError);
});
test('asignación, sustitución, retiro, clase/nivel y condición; los estados extranjeros no reservan',()=>{
  const a=u('juramento'),b=u('umbral'),s0=start('guerrero',23,[a,b]);
  let s=extract(extract(s0,a),b,1);s=assign(s,'juramento');
  const off=resolveCubePowers(c(),s.cube),on=resolveCubePowers(c(),s.cube,all);
  assert.equal(off.effects[0].status,'condition');assert.equal(off.spent,40);assert.equal(on.spent,40);assert.equal(on.modifiers[0].value,.1*.7);
  assert.equal(resolveCubePowers(c([],'monje'),s.cube,all).effects[0].status,'class');
  assert.equal(resolveCubePowers(c([],'guerrero',69),s.cube,all).spent,0);
  assert.throws(()=>assign({...s,context:ctx('monje')},'juramento',2),RangeError);
  s=assign(s,'umbral',1);assert.equal(s.cube.assigned.weapon,'umbral');assert.equal(resolveCubePowers(c([],'monje'),s.cube,all).spent,30);
  const low={...s,context:{...ctx('guerrero',0),playerLevel:1,encounterLevel:1}};
  const cleared=apply(low,{type:'clear',id:'clear',family:'weapon'});assert.equal(cleared.cube.assigned.weapon,null);assert.equal(cubeCatalog(cleared.cube).filter(x=>x.unlocked).length,2);
});
test('prioridad y presupuesto único + set + Cubo; duplicado no reserva aunque el poder equipado esté inactivo',()=>{
  const items=['juramento','vigilia','eclipse'].map(id=>u(id));let s=start('guerrero',23,items);items.forEach((i,n)=>{s=assign(extract(s,i,n),uniqueFor(i.original).id,n);});
  const full=setSlots.map(slot=>p('fragua',slot)),weapon=u('juramento','guerrero','worn');
  const noGear=resolveCubePowers(c(),s.cube,all);assert.equal(noGear.spent,100);assert.equal(noGear.effects.length,3);
  const complete=resolveCubePowers(c(full),s.cube,all);assert.equal(complete.spent,100);assert.deepEqual(complete.effects.map(x=>x.status),['active','budget','budget']);
  const mixed=resolveCubePowers(c([weapon,...full.slice(0,2)]),s.cube,all);
  assert.equal(mixed.spent,85);assert.deepEqual(mixed.effects.map(x=>x.status),['duplicate','active','budget']);assert.equal(mixed.gear.setSpent,15);
  assert.deepEqual(resolveCubePowers(c([weapon,...full.slice(0,2)].reverse()),s.cube,all),mixed);
  const cond=resolveCubePowers(c([weapon,...full.slice(0,2)]),s.cube);assert.equal(cond.spent,85);assert.equal(cond.effects[0].status,'duplicate');
  assert.throws(()=>resolveCubePowers(c([items[0]]),s.cube,all),RangeError);
  assert.throws(()=>resolveCubePowers(c(),s.cube,{guard:1}),RangeError);
});
test('composición con gema/estrella, control G2 sin Cubo y rechazo de modificadores falsos',()=>{
  const item=u('juramento'),s=assign(extract(start('guerrero',23,[item]),item),'juramento');
  const weapon=ordinary('guerrero',23,'arma','plain'),g=gem({id:'g',kind:'ordinary',type:'rubi',rank:10});
  const eq=[{...weapon,added:1,sockets:[g,...weapon.sockets]},...setSlots.map(slot=>p('fragua',slot))];
  const econ={...s.economy,history:[{itemId:weapon.original.id,ops:[{type:'star'}]}]},char=c(eq),base=evaluateSetCharacter(char,econ,all),on=evaluateCubeCharacter(char,econ,s.cube,all);
  assert.equal(on.gearBudget.spent,100);assert.equal(on.gearBudget.cubeSpent,40);close(on.stats.raw.skillDamage-base.stats.raw.skillDamage,.1*.7);
  for(const [category,n] of [['set',3],['cubo',1],['gema',1],['estrella',1]])assert.equal(on.stats.breakdown.filter(x=>x.category===category).length,n);
  assert.deepEqual(evaluateCubeCharacter(char,econ,createCube(),all).stats,base.stats);
  for(const field of ['modifiers','passives'])for(const [category,id] of [['cubo','fake'],['custom','cubo/forged'],['set','fake'],['poder','fake']])assert.throws(()=>evaluateCubeCharacter({...char,[field]:[{category,id,stat:'skillDamage',value:10,source:'fake'}]},econ,s.cube,all),RangeError);
});
test('ascensión, transmutación, destilación verificables, a capacidad llena, neto negativo y sin reusar insumos',()=>{
  const epic=ordinary('guerrero',23,'arma','epic','épico'),a={...start('guerrero',23,[epic]),capacity:1};
  const cmd={type:'ascend',id:'up',itemId:epic.original.id,seed:42};
  const up=cubeTransact(a,cmd);assert.deepEqual(up,cubeTransact(a,cmd));
  assert.equal(up.shop.items.length,1);assert.equal(up.output.slot,'arma');assert.ok(['legendario','mítico'].includes(up.output.rarity));verifyLoot(up.output);
  assert.equal(up.output.origin.rewardId,'cube/up');assert.notEqual(up.output.id,epic.original.id);assert.deepEqual(up.cube.consumed,[epic.original.id]);
  assert.throws(()=>cubeTransact({...a,...up},cmd),RangeError);assert.throws(()=>cubeTransact(a,{...cmd,seed:-1}),RangeError);
  const piece=p('fragua','casco'),s=start('guerrero',23,[piece]),t={type:'transmute',id:'change',itemId:piece.original.id,slot:'pecho',seed:3};
  const changed=cubeTransact(s,t);assert.equal(setFor(changed.output).setId,'fragua');assert.equal(changed.output.slot,'pecho');verifyLoot(changed.output);
  assert.throws(()=>cubeTransact(s,{...t,slot:'casco'}),RangeError);assert.throws(()=>cubeTransact(s,{...t,slot:'arma'}),RangeError);
  assert.throws(()=>cubeTransact({...s,economy:createEconomy()},t),RangeError);
  const distilled=cubeTransact(s,{type:'distill',id:'distill'});
  assert.deepEqual(distilled.gain,{shards:2});assert.equal(distilled.economy.stock.metal,s.economy.stock.metal-12);assert.equal(distilled.economy.stock.essence,s.economy.stock.essence-4);assert.equal(distilled.economy.stock.shards,s.economy.stock.shards+2);assert.equal(distilled.shop.wallet.gold,s.shop.wallet.gold-2000);
  assert.throws(()=>cubeTransact({...s,...distilled},{type:'distill',id:'distill'}),RangeError);
});
test('laboratorio: extracción/assign y comparación sin mutar, duplicado visible, cambio de clase, reset, transmutación',()=>{
  let s=configure(createLab(),{difficultyIndex:23});s=sampleUnique(s,'juramento');const itemId=s.shop.items.at(-1).original.id;
  s=equip(s,itemId);assert.throws(()=>quoteCube(s,{type:'extract',itemId}),RangeError);s=unequip(s,itemId);
  const before=structuredClone(s),r=useCube(s,{type:'extract',itemId});assert.deepEqual(s,before);s=r.state;
  assert.equal(s.shop.items.length,0);s=useCube(s,{type:'assign',family:'weapon',powerId:'juramento'}).state;s=setConditions(s,{area:true});
  assert.equal(stats(s).cubeEffects[0].status,'active');s=sampleUnique(s,'juramento');const worn=s.shop.items.at(-1).original.id;
  const prospective=compare(s,worn);assert.equal(prospective.after.cubeEffects[0].status,'duplicate');s=equip(s,worn);assert.deepEqual(stats(s),prospective.after);
  s=configure(s,{cls:'monje'});assert.equal(stats(s).cubeEffects[0].status,'class');
  s=configure(s,{cls:'guerrero'});s=sampleSet(s,'fragua','casco');const old=s.shop.items.at(-1).original.id;
  s=trade(s,{type:'star',itemId:old}).state;const trans=useCube(s,{type:'transmute',itemId:old,slot:'pecho'});assert.equal(setFor(trans.output).setId,'fragua');assert.equal(trans.state.economy.history.some(h=>h.itemId===old),false);
  assert.equal(cubeCatalog(createLab().cube).filter(x=>x.unlocked).length,0);
});
test('70 builds dirigidas, 210 evaluaciones; sinergias y reservas reproducibles con 102 ciclos económicos',()=>{
  const rows=builds();assert.equal(rows.length,70);
  for(const r of rows){
    assert.ok(r.budget.spent<=100);assert.equal(r.budget.spent,r.budget.uniqueSpent+r.budget.setSpent+r.budget.cubeSpent);assert.deepEqual(r.budget,r.offBudget);
    assert.ok(r.on.dps>=r.base.dps-1e-9&&r.on.health>=r.base.health-1e-9);assert.ok(r.on.dps/r.base.dps<1.2&&r.on.physicalEhp/r.base.physicalEhp<1.15&&r.on.elementalEhp/r.base.elementalEhp<1.15);
    if(r.shape==='6 set + único + Cubo'){assert.equal(r.budget.cubeSpent,0);assert.deepEqual(r.on,r.base);}
  }
  assert.deepEqual(summary(rows),summary(builds()));
  const recipes=recipeReport();assert.equal(recipes.length,102);
  for(const r of recipes){assert.ok(Object.values(r.delta).every(v=>v<0));assert.equal(r.outputSlot,r.targetSlot);assert.ok(['legendario','mítico'].includes(r.output));if(r.type==='transmute'){assert.equal(r.setId,r.inputSet);assert.notEqual(r.outputSlot,r.inputSlot);}else assert.equal(r.outputSlot,r.inputSlot);}
});

test('catálogo completo compartido entre clases, acumulación de recibos y límite de saldo',()=>{
  const entries=uniques.map(power=>u(power.id,power.cls??'guerrero','full/'+power.id));
  let s=start('guerrero',23,entries);
  for(const [i,power] of uniques.entries()){
    s={...s,context:ctx(power.cls??'guerrero')};
    s=extract(s,entries[i],i);
  }
  assert.equal(s.shop.items.length,0);assert.equal(s.cube.consumed.length,21);
  assert.equal(cubeCatalog(s.cube).filter(p=>p.unlocked).length,21);assert.equal(s.economy.receipts.length,21);
  assert.deepEqual(verifyCube(s.cube,s.shop,s.economy),s.cube);
  assert.equal(s.economy.stock.shards,100-21*3);
  const overflow={...s,economy:{...s.economy,stock:{...s.economy.stock,shards:Number.MAX_SAFE_INTEGER}}};
  const snapshot=structuredClone(overflow);
  assert.throws(()=>cubeTransact(overflow,{type:'distill',id:'overflow'}),RangeError);
  assert.deepEqual(overflow,snapshot);
});
