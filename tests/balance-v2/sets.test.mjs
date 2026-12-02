import test from 'node:test';
import assert from 'node:assert/strict';
import { sets, setChance, setSlots, setFor, verifySet, findSetPiece, resolveGearPowers, evaluateSetCharacter } from '../../js/balance-v2/sets.mjs';
import { uniqueFor, findUnique, evaluatePoweredCharacter, powerConditions, powerBudget } from '../../js/balance-v2/powers.mjs';
import { generateLoot, lootContext, verifyLoot } from '../../js/balance-v2/loot.mjs';
import { socketedItem, gem } from '../../js/balance-v2/gems.mjs';
import { createEconomy } from '../../js/balance-v2/economy.mjs';
import { classes, createLab, configure, sampleSet, equip, unequip, compare, stats, trade, grantGem, craft } from '../../loot-lab/model.mjs';
import { builds, summary, frequencies } from '../../tools/balance-v2/sets-lab.mjs';
const ctx=(cls='guerrero',over={})=>lootContext({encounterId:'set-test',rewardId:'sample',source:'normal',encounterLevel:70,playerLevel:70,cls,difficultyIndex:23,unlockedTorment:20,highestRift:100,...over});
const all=Object.fromEntries(powerConditions.map(k=>[k,true]));
const set=(id,slot,cls='guerrero')=>socketedItem(findSetPiece(ctx(cls,{rewardId:id+'/'+slot}),42,0,id,slot).item);
const unique=(id,cls='guerrero')=>socketedItem(findUnique(ctx(cls,{rewardId:id}),42,0,id).item);
const char=equipment=>({cls:'guerrero',level:70,equipment});
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-9*Math.max(1,Math.abs(b)),a+' != '+b);

test('10 sets originales; 60 piezas distintas obtenibles, seis ranuras y tres umbrales canónicos',()=>{
  assert.equal(sets.length,10);assert.equal(new Set(sets.map(s=>s.id)).size,10);
  assert.equal(sets.filter(s=>s.cls===null).length,3);
  for(const cls of classes)assert.equal(sets.filter(s=>s.cls===cls).length,1);
  for(const s of sets){
    assert.deepEqual(s.slots,setSlots);assert.deepEqual(s.bonuses.map(b=>[b.pieces,b.cost]),[[2,15],[4,20],[6,25]]);
    assert.ok(Object.isFrozen(s)&&Object.isFrozen(s.bonuses)&&s.bonuses.every(b=>Object.isFrozen(b)));
    for(const slot of setSlots){
      const o=set(s.id,slot,s.cls??'guerrero').original,p=setFor(o);
      assert.equal(p.setId,s.id);assert.equal(p.slot,slot);assert.equal(p.cls,s.cls);assert.equal(uniqueFor(o),null);assert.equal(p.itemId,o.id);
      assert.deepEqual(verifySet(o,JSON.parse(JSON.stringify(p))),p);assert.ok(Object.isFrozen(p));assert.deepEqual(verifyLoot(o),o);
      for(const forged of [{...p,setId:'fake'},{...p,slot:'arma'},{...p,bonus:100},{...p,cls:undefined},null])assert.throws(()=>verifySet(o,forged),RangeError);
    }
  }
});
test('generación reproducible y disjunta en 24 dificultades y siete clases; sin set prematuro',()=>{
  let eligible=0,count=0,classCount=0,ancestral=0,primordial=0;
  for(let d=0;d<24;d++)for(let i=0;i<700;i++){
    const o=generateLoot(ctx(classes[i%7],{difficultyIndex:d,rewardId:'matrix/'+d}),73,i),p=setFor(o),u=uniqueFor(o);
    assert.deepEqual(setFor(JSON.parse(JSON.stringify(o))),p);
    if(d>=3&&setSlots.includes(o.slot)&&['legendario','mítico'].includes(o.rarity)&&!u)eligible++;else assert.equal(p,null);
    if(p){count++;assert.equal(u,null);if(p.cls){classCount++;assert.equal(p.cls,o.origin.cls);}ancestral+=Number(o.quality==='ancestral');primordial+=Number(o.quality==='primordial');}
  }
  assert.ok(ancestral>0&&primordial>0);
  assert.ok(Math.abs(count-setChance*eligible)<5*Math.sqrt(eligible*setChance*(1-setChance)));
  assert.ok(Math.abs(classCount-.55*count)<5*Math.sqrt(count*.55*.45));
  for(const level of [19,45,69])for(let i=0;i<200;i++)assert.equal(setFor(generateLoot(ctx('guerrero',{encounterLevel:level,playerLevel:level,difficultyIndex:3}),73,i)),null);
  assert.throws(()=>setFor({...set('fragua','casco').original,ilvl:1}),RangeError);
});
test('umbrales acumulativos exactos, no duplicación, condición y pérdida al desequipar',()=>{
  const equipment=setSlots.map(slot=>set('fragua',slot));
  for(let n=1;n<=6;n++){
    const c=char(equipment.slice(0,n)),on=resolveGearPowers(c,all),off=resolveGearPowers(c);
    assert.equal(on.sets[0].pieces,n);assert.equal(on.spent,n<2?0:n<4?15:n<6?35:60);
    assert.equal(on.modifiers.length,Math.floor(n/2));assert.equal(off.spent,on.spent);assert.equal(off.modifiers.length,n<2?0:1);
    assert.deepEqual(resolveGearPowers(char([...c.equipment].reverse()),all),on);
  }
  assert.throws(()=>resolveGearPowers(char([equipment[0],equipment[0]]),all),RangeError);
  const other=resolveGearPowers({...char(equipment),cls:'monje'},all);
  assert.equal(other.sets[0].pieces,0);assert.equal(other.sets[0].equipped,6);assert.equal(other.spent,0);assert.ok(other.sets[0].bonuses.every(b=>b.status==='class'));
  const universal=setSlots.map(slot=>set('viajero',slot));
  for(const cls of classes)assert.equal(resolveGearPowers({...char(universal),cls},all).spent,60);
});
test('100 puntos conjuntos: build completa con único, bloqueo parcial, bloqueo total y tres sets de 2',()=>{
  const full=setSlots.map(slot=>set('fragua',slot)),weapon=unique('juramento');
  const on=resolveGearPowers(char([weapon,...full]),all),off=resolveGearPowers(char([weapon,...full]));
  assert.equal(on.spent,powerBudget);assert.equal(off.spent,powerBudget);assert.equal(on.setSpent,60);assert.equal(on.powers.spent,40);
  assert.equal(on.modifiers.length,4);assert.equal(off.modifiers.length,1);
  const blocked=resolveGearPowers(char([weapon,...full.slice(0,4),unique('resonancia'),unique('eclipse')]),all);
  assert.equal(blocked.spent,100);assert.equal(blocked.setSpent,0);assert.deepEqual(blocked.sets[0].bonuses.map(b=>b.status),['budget','budget','pieces']);
  const partial=resolveGearPowers(char([weapon,...full.slice(0,4),unique('resonancia')]),all);
  assert.equal(partial.spent,85);assert.deepEqual(partial.sets[0].bonuses.map(b=>b.status),['active','budget','pieces']);
  const split=resolveGearPowers(char([weapon,...setSlots.map((slot,i)=>set(['fragua','viajero','astros'][Math.floor(i/2)],slot))]),all);
  assert.equal(split.spent,85);assert.equal(split.sets.length,3);assert.ok(split.sets.every(g=>g.pieces===2&&g.bonuses[0].status==='active'));
});
test('sinergias suman una vez, preservan caps y evaluador 007G1 sin sets; rechazan aportes falsificados',()=>{
  const e=createEconomy(),weapon=unique('juramento'),equipment=[weapon,...setSlots.map(slot=>set('fragua',slot))],c=char(equipment);
  const base=evaluatePoweredCharacter(c,e,all),bon=evaluateSetCharacter(c,e,all),off=evaluateSetCharacter(c,e);
  close(bon.stats.raw.skillDamage-base.stats.raw.skillDamage,.17);
  close(bon.stats.raw.healthPct-base.stats.raw.healthPct,.04);
  assert.equal(bon.stats.derived.baseWeaponDps,base.stats.derived.baseWeaponDps);
  assert.equal(bon.stats.breakdown.filter(m=>m.category==='set').length,3);assert.equal(off.stats.breakdown.filter(m=>m.category==='set').length,1);
  assert.deepEqual(evaluateSetCharacter(char([weapon]),e,all).stats,evaluatePoweredCharacter(char([weapon]),e,all).stats);
  for(const category of ['set','poder','custom'])for(const field of ['modifiers','passives']){
    assert.throws(()=>evaluateSetCharacter({...c,[field]:[{id:'set/fake/6',category,stat:'healthPct',source:'fake',value:1}]},e,all),RangeError);
  }
  assert.throws(()=>resolveGearPowers(c,{guard:'true'}),RangeError);
  const pal=sets.find(s=>s.cls==='paladín'),ce={cls:'paladín',level:70,equipment:setSlots.map(slot=>set(pal.id,slot,'paladín')),modifiers:[{id:'limit',stat:'reduction',value:.25,category:'test',source:'cap'}]};
  assert.equal(evaluateSetCharacter(ce,e,all).stats.effective.reduction,.25);
});
test('muestra de laboratorio, comparación y taller conservan identidad; incompatibilidad y fallos atómicos',()=>{
  const s=configure(createLab(),{difficultyIndex:23}),a=sampleSet(s,'fragua','casco');
  assert.deepEqual(a,sampleSet(s,'fragua','casco'));assert.deepEqual(a.shop.wallet,s.shop.wallet);assert.ok(a.ordinal>s.ordinal);
  const id=a.shop.items[0].original.id,p=setFor(a.shop.items[0].original);
  let b=equip(a,id);b=sampleSet(b,'fragua','pecho');
  const second=b.shop.items.at(-1).original.id,before=structuredClone(b),proposal=compare(b,second);
  assert.deepEqual(b,before);b=equip(b,second);assert.deepEqual(stats(b),proposal.after);assert.equal(stats(b).sets[0].pieces,2);
  const prior=stats(b).gearBudget;
  b=trade(b,{type:'star',itemId:id}).state;b=trade(b,{type:'reforge',itemId:id}).state;
  b=grantGem(b,'ordinary','rubi',5);const item=b.shop.items.find(i=>i.original.id===id);
  if(!item.sockets.length)b=craft(b,{type:'add',itemId:id,method:'materials'}).state;
  b=craft(b,{type:'insert',itemId:id,index:0,gemId:b.shop.loose[0].id}).state;
  assert.deepEqual(setFor(b.shop.items.find(i=>i.original.id===id).original),p);assert.deepEqual(stats(b).gearBudget,prior);
  for(const category of ['set','estrella','gema'])assert.equal(stats(b).breakdown.filter(m=>m.category===category).length,1);
  assert.equal(stats(unequip(b,second)).gearBudget.setSpent,0);
  assert.equal(stats(configure(b,{cls:'monje'})).sets[0].pieces,0);
  assert.throws(()=>sampleSet(s,'equilibrio','casco'),RangeError);assert.throws(()=>sampleSet(s,'fragua','arma'),RangeError);
  assert.throws(()=>sampleSet(configure(s,{level:69,difficultyIndex:3}),'fragua','casco'),RangeError);
  assert.throws(()=>sampleSet(configure(s,{difficultyIndex:2}),'fragua','casco'),RangeError);
  assert.throws(()=>findSetPiece(ctx(),42,0,'fragua','casco',8193),RangeError);
});
test('126 builds dirigidas de siete clases y dos dificultades: presupuesto, condiciones y ganancias acotadas',()=>{
  const rows=builds();assert.equal(rows.length,126);
  for(const r of rows){
    assert.ok(r.budget.spent<=100);assert.deepEqual(r.budget,r.offBudget);
    assert.equal(r.budget.spent,r.budget.setSpent+r.budget.uniqueSpent);
    assert.ok(r.on.dps>=r.base.dps-1e-9&&r.on.health>=r.base.health-1e-9);
    assert.ok(r.on.dps/r.base.dps<1.35&&r.on.physicalEhp/r.base.physicalEhp<1.25&&r.on.elementalEhp/r.base.elementalEhp<1.25);
    if(r.shape==='6+arma única'){assert.equal(r.budget.spent,100);assert.deepEqual(r.groups[0].status,['active','active','active']);}
    if(r.shape==='4+3 únicos'){assert.equal(r.budget.setSpent,0);assert.deepEqual(r.on,r.base);}
  }
  assert.deepEqual(summary(rows),summary(builds()));
  const f=frequencies(5000);for(const r of f)assert.ok(Math.abs(r.pieces-setChance*r.setEligible)<5*Math.sqrt(r.setEligible*setChance*(1-setChance)));
});

test('build completa combina único, set, gema y estrella sin doble escalado; valida equipo directo',()=>{
  const weapon=unique('juramento'),original=weapon.original,g=gem({id:'g-full',type:'rubi',kind:'ordinary',rank:10});
  const socketed={...weapon,added:1,sockets:[g,...weapon.sockets]};
  const equipment=[socketed,...setSlots.map(slot=>set('fragua',slot))],c=char(equipment);
  const e={...createEconomy(),history:[{itemId:original.id,ops:[{type:'star'}]}]};
  const r=evaluateSetCharacter(c,e,all),base=evaluatePoweredCharacter(c,e,all);
  assert.deepEqual(r.gearBudget,{spent:100,budget:100,setSpent:60,uniqueSpent:40});
  for(const [category,n] of [['poder',1],['set',3],['gema',1],['estrella',1]])assert.equal(r.stats.breakdown.filter(m=>m.category===category).length,n);
  close(r.stats.raw.skillDamage-base.stats.raw.skillDamage,.17);
  assert.equal(r.stats.derived.baseWeaponDps,base.stats.derived.baseWeaponDps);
  assert.throws(()=>resolveGearPowers({...c,level:1},all),RangeError);
  assert.throws(()=>resolveGearPowers({...c,cls:'monje'},all),RangeError);
  const a=generateLoot(ctx(),1,0);let other;
  for(let seed=2;seed<100;seed++){const o=generateLoot(ctx(),seed,0);if(o.slot!==a.slot){other=o;break;}}
  assert.ok(other);assert.equal(a.id,other.id);
  assert.throws(()=>resolveGearPowers(char([socketedItem(a),socketedItem(other)]),all),RangeError);
});
