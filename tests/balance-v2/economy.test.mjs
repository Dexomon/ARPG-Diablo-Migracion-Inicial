import test from 'node:test';
import assert from 'node:assert/strict';
import { createLab, configure, generate, fillEmpty, equip, unequip, trade, improved, quoteEconomy, stats, compare, grantGem, craft, classes, difficulties } from '../../loot-lab/model.mjs';
import { economyTransact, verifyEconomy, materialize, salvageQuote, incomeQuote } from '../../js/balance-v2/economy.mjs';
import { lootContext, verifyLoot, bases } from '../../js/balance-v2/loot.mjs';
import { compatibleAffixes } from '../../js/balance-v2/calibration.mjs';
const starter=()=>fillEmpty(generate(createLab(),30));
const ctx=(d=13,cls='guerrero',level=70)=>lootContext({encounterId:'economic-test',rewardId:'income',source:'fisura',encounterLevel:level,playerLevel:level,cls,difficultyIndex:d,unlockedTorment:20,highestRift:100});
const item=(s,slot)=>s.shop.items.find(i=>i.original.slot===slot&&s.equipped.includes(i.original.id));
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-9*Math.max(1,Math.abs(b)));

test('ingresos ligados al contexto y reclamo único, sin mutar entrada',()=>{
  const s=createLab(), context=ctx(), input={shop:s.shop,economy:s.economy,context}, cmd={type:'income',id:'a',claimId:'r'};
  const old=structuredClone(s), r=economyTransact(input,cmd), q=incomeQuote(context);
  assert.equal(r.shop.wallet.gold-s.shop.wallet.gold,q.gold);assert.equal(r.economy.stock.metal-s.economy.stock.metal,q.metal);assert.deepEqual(s,old);
  assert.throws(()=>economyTransact({...input,...r},{...cmd,id:'b'}),RangeError);assert.throws(()=>economyTransact({...input,...r},cmd),RangeError);
  assert.ok(incomeQuote(ctx(23)).gold>q.gold);assert.ok(incomeQuote(ctx(0,'guerrero',1)).gold<q.gold);
});
test('desmantelar protege equipo y gemas, recupera materiales una sola vez',()=>{
  let s=starter();const i=item(s,'arma'), id=i.original.id,q=salvageQuote(i);
  assert.throws(()=>trade(s,{type:'salvage',itemId:id}),RangeError);s=unequip(s,id);
  if(!i.sockets.length)s=craft(s,{type:'add',itemId:id}).state;
  s=grantGem(s,'ordinary','rubi',5);const g=s.shop.loose.at(-1);s=craft(s,{type:'insert',itemId:id,index:0,gemId:g.id}).state;
  assert.throws(()=>trade(s,{type:'salvage',itemId:id}),RangeError);s=craft(s,{type:'remove',itemId:id,index:0}).state;
  const r=trade(s,{type:'salvage',itemId:id});assert.deepEqual(r.gain,q);assert.equal(r.shop.wallet.gold-s.shop.wallet.gold,q.gold);assert.equal(r.shop.items.length,s.shop.items.length-1);assert.throws(()=>trade(r.state,{type:'salvage',itemId:id}),RangeError);
});
test('cinco estrellas, fuente separada y comparador con poder efectivo',()=>{
  let s=starter();const i=item(s,'arma'),id=i.original.id;const old=stats(s);let previous=0;
  for(let n=1;n<=5;n++){const q=quoteEconomy(s,{type:'star',itemId:id}).cost;assert.ok(q.gold>previous);previous=q.gold;const r=trade(s,{type:'star',itemId:id});assert.deepEqual(r.cost,q);s=r.state;assert.equal(improved(s,id).stars,n);}
  assert.throws(()=>trade(s,{type:'star',itemId:id}),RangeError);assert.ok(stats(s).dps>old.dps);near(stats(s).effective.skillDamage-old.effective.skillDamage,.025);assert.deepEqual(s.shop.items.find(x=>x.original.id===id),i);assert.deepEqual(compare(s,id).after,stats(s));
});
test('encantamiento reemplaza un solo afijo con puntos conservados y sin duplicar',()=>{
  const s=starter(),i=s.shop.items.find(i=>i.original.affixes.length>=2),id=i.original.id,m=improved(s,id),target=compatibleAffixes[i.original.slot].find(k=>!m.rolls.some(r=>r.stat===k));
  const a=trade(s,{type:'enchant',itemId:id,index:0,stat:target}).state,b=improved(a,id);assert.equal(b.locked,0);assert.equal(b.rolls[0].stat,target);near(b.piece.spent,m.piece.spent);assert.deepEqual(b.rolls.slice(1),m.rolls.slice(1));
  assert.throws(()=>trade(a,{type:'enchant',itemId:id,index:1,stat:m.rolls[0].stat}),RangeError);assert.throws(()=>trade(a,{type:'enchant',itemId:id,index:0,stat:b.rolls[1].stat}),RangeError);assert.throws(()=>trade(a,{type:'enchant',itemId:id,index:0,stat:'unknown'}),RangeError);
});
test('reforja reproducible: conserva bloqueo, estrellas, gemas, calidad y origen',()=>{
  let s=starter();const i=s.shop.items.find(i=>i.original.maxSockets&&i.original.affixes.length>=2),id=i.original.id,m=improved(s,id),target=compatibleAffixes[i.original.slot].find(k=>!m.rolls.some(r=>r.stat===k));
  s=trade(s,{type:'enchant',itemId:id,index:0,stat:target}).state;s=trade(s,{type:'star',itemId:id}).state;if(!i.sockets.length)s=craft(s,{type:'add',itemId:id}).state;
  s=grantGem(s,'ordinary','rubi',5);s=craft(s,{type:'insert',itemId:id,index:0,gemId:s.shop.loose.at(-1).id}).state;
  const r=trade(s,{type:'reforge',itemId:id}), b=improved(r.state,id);assert.deepEqual(r,trade(s,{type:'reforge',itemId:id}));assert.equal(b.stars,1);assert.deepEqual(b.rolls[0],improved(s,id).rolls[0]);assert.ok(b.piece.spent<=b.piece.budget+1e-10);assert.deepEqual(r.shop,{...s.shop,wallet:r.shop.wallet});verifyLoot(i.original);
  assert.deepEqual(verifyEconomy(JSON.parse(JSON.stringify(r.economy)),r.shop),r.economy);
});
test('fabricación dirigida y ciclos fabricar/desmantelar en 168 escenarios',()=>{
  let cycles=0;
  for(const cls of classes)for(let d=0;d<difficulties.length;d++){
    const s=configure(createLab(),{cls,difficultyIndex:d,level:70}),slot=['arma','casco','pecho','guantes','botas','anillo','amuleto'][d%7];
    const a=trade(s,{type:'fabricate',slot}),i=a.shop.items[0],q=salvageQuote(i),b=trade(a.state,{type:'salvage',itemId:i.original.id});
    assert.equal(i.original.slot,slot);assert.ok(bases.find(x=>x.id===i.original.baseId).classes.includes(cls));verifyLoot(i.original);
    for(const k of ['metal','essence','shards'])assert.ok(b.economy.stock[k]<=s.economy.stock[k]);assert.ok(b.shop.wallet.gold<s.shop.wallet.gold);assert.ok(a.cost.gold>q.gold);cycles++;
  }assert.equal(cycles,168);
});
test('fallos atómicos, desbordamiento, historial inválido y presupuesto',()=>{
  const s=starter(),i=item(s,'arma'),id=i.original.id,cmd={type:'star',id:'x',itemId:id};const poor={...s.shop,wallet:{...s.shop.wallet,gold:0}},old=structuredClone(poor);
  assert.throws(()=>economyTransact({shop:poor,economy:s.economy,context:ctx()},cmd),RangeError);assert.deepEqual(poor,old);
  const rich={...s.shop,wallet:{...s.shop.wallet,gold:Number.MAX_SAFE_INTEGER}};assert.throws(()=>economyTransact({shop:rich,economy:s.economy,context:ctx()},{type:'income',id:'x',claimId:'y'}),RangeError);
  assert.throws(()=>materialize(i,Array.from({length:6},()=>({type:'star'}))),RangeError);assert.throws(()=>materialize(i,[{type:'reforge',seed:NaN}]),RangeError);
  assert.throws(()=>verifyEconomy({...s.economy,history:[{itemId:'ghost',ops:[]}]},s.shop),RangeError);
});
