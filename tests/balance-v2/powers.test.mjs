import test from 'node:test';
import assert from 'node:assert/strict';
import { uniques, uniqueFor, verifyUnique, findUnique, resolvePowers, evaluatePoweredCharacter, powerConditions, powerBudget } from '../../js/balance-v2/powers.mjs';
import { generateLoot, lootContext, verifyLoot } from '../../js/balance-v2/loot.mjs';
import { createEconomy, evaluateEconomicCharacter } from '../../js/balance-v2/economy.mjs';
import { socketedItem, gem } from '../../js/balance-v2/gems.mjs';
import { classes, createLab, sampleUnique, equip, stats, compare, trade, configure } from '../../loot-lab/model.mjs';
const ctx=(cls='guerrero',over={})=>lootContext({encounterId:'power-test',rewardId:'sample',source:'normal',encounterLevel:70,playerLevel:70,cls,difficultyIndex:23,unlockedTorment:20,highestRift:100,...over});
const all=Object.fromEntries(powerConditions.map(k=>[k,true]));
const fixture=(id,cls='guerrero')=>socketedItem(findUnique(ctx(cls,{rewardId:id}),42,0,id).item);
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-9*Math.max(1,Math.abs(b)),`${a} != ${b}`);

test('catálogo de 21 únicos: cada definición es obtenible y conserva su origen',()=>{
  assert.equal(uniques.length,21);assert.equal(new Set(uniques.map(u=>u.id)).size,21);assert.equal(uniques.filter(u=>u.cls===null).length,7);
  for(const cls of classes)assert.equal(uniques.filter(u=>u.cls===cls).length,2);
  for(const u of uniques){const item=fixture(u.id,u.cls??'guerrero'),p=uniqueFor(item.original);assert.equal(p.id,u.id);assert.equal(p.slot,u.slot);assert.ok(p.value<=u.max&&p.roll>=.7);assert.deepEqual(verifyUnique(item.original,JSON.parse(JSON.stringify(p))),p);verifyLoot(item.original);assert.ok(Object.isFrozen(p));assert.throws(()=>verifyUnique(item.original,{...p,value:p.value+1}),RangeError);}
});
test('determinismo, rarezas y calidad en 24 dificultades; sin cambios del objeto',()=>{
  let count=0,eligible=0,primordial=0,ancestral=0;
  for(let d=0;d<24;d++)for(let n=0;n<300;n++){
    const o=generateLoot(ctx(classes[n%7],{difficultyIndex:d,rewardId:'matrix/'+d}),71,n),p=uniqueFor(o);assert.deepEqual(uniqueFor(JSON.parse(JSON.stringify(o))),p);
    if(['legendario','mítico'].includes(o.rarity))eligible++;else assert.equal(p,null);
    if(p){count++;assert.equal(p.itemId,o.id);if(o.quality==='primordial'){primordial++;assert.equal(p.roll,1);}else if(o.quality==='ancestral'){ancestral++;assert.ok(p.roll>=.90&&p.roll<1);}else assert.ok(p.roll>=.70&&p.roll<.90);if(p.cls)assert.equal(p.cls,o.origin.cls);}
  }
  assert.ok(primordial>0&&ancestral>0);assert.ok(Math.abs(count-.35*eligible)<5*Math.sqrt(eligible*.35*.65));
  for(let n=0;n<100;n++)assert.equal(uniqueFor(generateLoot(ctx('guerrero',{encounterLevel:19,playerLevel:19,difficultyIndex:3}),71,n)),null);
});
test('presupuesto compartido, prioridad por ranura y reserva aun sin condición',()=>{
  const equipment=['juramento','vigilia','bastion','reloj','sendero','resonancia','eclipse'].map(id=>fixture(id));const char={cls:'guerrero',level:70,equipment};
  const off=resolvePowers(char),on=resolvePowers(char,all);assert.equal(on.spent,100);assert.equal(on.modifiers.length,3);assert.equal(off.spent,on.spent);assert.equal(off.modifiers.length,1);assert.equal(on.effects.filter(p=>p.status==='budget').length,4);assert.deepEqual(resolvePowers({...char,equipment:[...equipment].reverse()},all),on);assert.equal(on.budget,powerBudget);
  assert.throws(()=>resolvePowers({...char,equipment:[equipment[0],equipment[0]]}),RangeError);
  assert.throws(()=>resolvePowers(char,{guard:1}),RangeError);assert.throws(()=>resolvePowers(char,{unknown:true}),RangeError);
});
test('poder de otra clase queda inactivo; condición activa sólo aporta una vez',()=>{
  const item=fixture('muralla'),eq=[item],char={cls:'guerrero',level:70,equipment:eq},e=createEconomy();
  const off=evaluatePoweredCharacter(char,e),on=evaluatePoweredCharacter(char,e,{guard:true}),p=uniqueFor(item.original);
  assert.equal(off.powers.effects[0].status,'condition');assert.equal(on.powers.effects[0].status,'active');close(on.stats.raw.healthPct-off.stats.raw.healthPct,p.value);assert.equal(on.stats.breakdown.filter(m=>m.category==='poder').length,1);
  const other=evaluatePoweredCharacter({...char,cls:'monje'},e,{guard:true});assert.equal(other.powers.effects[0].status,'class');assert.equal(other.powers.spent,0);assert.equal(other.stats.breakdown.filter(m=>m.category==='poder').length,0);
});
test('composición con estrellas y gemas sin alterar el presupuesto de afijos',()=>{
  const item=fixture('juramento'),o=item.original;const g=gem({id:'r',type:'rubi',kind:'ordinary',rank:10});const eq=[{...item,added:1,sockets:[g,...item.sockets]}];
  const char={cls:'guerrero',level:70,equipment:eq},e={...createEconomy(),history:[{itemId:o.id,ops:[{type:'star'},{type:'star'}]}]};
  const base=evaluateEconomicCharacter(char,e,{area:true}),powered=evaluatePoweredCharacter(char,e,{area:true,guard:true});const p=uniqueFor(o);
  close(powered.stats.raw.skillDamage-base.stats.raw.skillDamage,p.value);close(powered.stats.raw.additive,base.stats.raw.additive);close(powered.stats.derived.baseWeaponDps,base.stats.derived.baseWeaponDps);
  for(const category of ['gema','estrella','poder'])assert.equal(powered.stats.breakdown.filter(m=>m.category===category).length,1);
  verifyLoot(o);assert.throws(()=>evaluatePoweredCharacter({...char,modifiers:[{id:'poder/'+o.id,stat:'skillDamage',value:1,category:'poder',source:'fake'}]},e,{area:true}),RangeError);
});
test('muestra dirigida, comparación pura y reforja conservan identidad y poder',()=>{
  const s=createLab(),a=sampleUnique(s,'juramento');assert.deepEqual(a,sampleUnique(s,'juramento'));assert.deepEqual(a.shop.wallet,s.shop.wallet);assert.equal(a.shop.items.length,1);assert.ok(a.ordinal>s.ordinal);
  const id=a.shop.items[0].original.id,p=uniqueFor(a.shop.items[0].original),before=structuredClone(a);const comparison=compare(a,id),b=equip(a,id);assert.deepEqual(a,before);assert.deepEqual(comparison.after,stats(b));
  const c=trade(b,{type:'reforge',itemId:id}).state;assert.deepEqual(uniqueFor(c.shop.items[0].original),p);assert.equal(stats(c).powers.effects[0].id,p.id);
  assert.throws(()=>sampleUnique(s,'loto'),RangeError);assert.throws(()=>sampleUnique(configure(s,{level:19,difficultyIndex:0}),'umbral'),RangeError);assert.throws(()=>findUnique(ctx(),42,0,'umbral',8193),RangeError);
});

test('420 configuraciones pareadas reproducen 007D y acotan presupuesto y ganancia',async()=>{
  const { rows,summary }=await import('../../tools/balance-v2/powers-lab.mjs');const {loadouts}=await import('../../tools/balance-v2/loot-lab.mjs');
  const data=rows(),old=loadouts();assert.equal(data.length,420);
  for(let i=0;i<data.length;i++){const r=data[i];close(r.dps[0],old[i].dps);close(r.health[0],old[i].health);assert.ok(r.spent<=powerBudget&&r.active<=3&&r.unique>=r.active&&r.gain>=-1e-12);assert.ok(r.health[2]>=r.health[0]&&r.dps[2]>=r.dps[0]);}
  assert.deepEqual(summary(data),summary(rows()));
});
