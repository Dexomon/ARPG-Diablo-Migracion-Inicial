import test from 'node:test';
import assert from 'node:assert/strict';
import { createLab, configure, generate, fillEmpty, equip, unequip, discard, stats, compare, grantGem, craft, setConditions, classes, difficulties } from '../../loot-lab/model.mjs';
import { verifyLoot } from '../../js/balance-v2/loot.mjs';
import { socketQuote } from '../../js/balance-v2/gems.mjs';
const starter=()=>fillEmpty(generate(createLab(),30));
test('las siete clases y 24 dificultades usan el contexto real y determinista',()=>{
  for(const cls of classes)for(let difficultyIndex=0;difficultyIndex<difficulties.length;difficultyIndex++){
    const s=configure(createLab(),{cls,difficultyIndex}), a=generate(s,2);assert.deepEqual(a,generate(s,2));
    for(const i of a.shop.items){assert.equal(i.original.origin.cls,cls);assert.equal(i.original.origin.difficultyIndex,difficultyIndex);verifyLoot(i.original);}
  }
});
test('cambiar escenario no modifica procedencia ni duplica IDs',()=>{
  const s=starter(), a=configure(s,{difficultyIndex:23,seed:7}), b=generate(a,10);
  assert.deepEqual(a.shop,s.shop);assert.deepEqual(b.shop.items.slice(0,30),s.shop.items);assert.equal(new Set(b.shop.items.map(i=>i.original.id)).size,40);
  assert.ok(b.shop.items.slice(30).every(i=>i.original.origin.difficultyIndex===23));
  assert.throws(()=>configure(s,{level:1}),RangeError);
  const low=configure(s,{level:1,difficultyIndex:0});assert.equal(low.equipped.length,0);assert.equal(stats(low).normal,null);assert.equal(stats(low).dps,0);
});
test('comparación pura, equipar reemplaza una ranura, desequipar y descartar',()=>{
  const s=starter(), before=structuredClone(s);let chosen;
  for(const i of s.shop.items){if(s.equipped.includes(i.original.id))continue;try{compare(s,i.original.id);chosen=i;break;}catch{}}
  assert.ok(chosen);const c=compare(s,chosen.original.id), a=equip(s,chosen.original.id);assert.deepEqual(s,before);assert.deepEqual(c.after,stats(a));
  assert.equal(a.equipped.filter(id=>a.shop.items.find(i=>i.original.id===id).original.slot===chosen.original.slot).length,1);
  assert.throws(()=>discard(a,chosen.original.id),RangeError);const b=discard(unequip(a,chosen.original.id),chosen.original.id);assert.equal(b.shop.items.length,s.shop.items.length-1);
});
test('taller real: cotización, pago, inserción, retirada y fallo atómico',()=>{
  let s=starter();const i=s.shop.items.find(i=>i.original.maxSockets>i.sockets.length), itemId=i.original.id;const q=socketQuote(i,'materials');
  s=grantGem(s,'ordinary','rubi',5);const g=s.shop.loose[0];const a=craft(s,{type:'add',itemId,method:'materials'});assert.deepEqual(a.cost,q);assert.equal(a.state.shop.wallet.gold,s.shop.wallet.gold-q.gold);
  const filled=craft(a.state,{type:'insert',itemId,index:i.sockets.length,gemId:g.id}).state;assert.equal(filled.shop.loose.length,0);assert.throws(()=>discard(filled,itemId),RangeError);
  assert.throws(()=>craft(filled,{type:'insert',itemId,index:i.sockets.length,gemId:g.id}),RangeError);
  const removed=craft(filled,{type:'remove',itemId,index:i.sockets.length}).state;assert.deepEqual(removed.shop.loose,[g]);assert.deepEqual(removed.shop.items.find(x=>x.original.id===itemId).original,i.original);
});
test('combinación, XP y condiciones se delegan al taller de 007E',()=>{
  let s=grantGem(starter(),'ordinary','rubi',5,3);s=craft(s,{type:'combine',gemIds:s.shop.loose.map(g=>g.id)}).state;assert.equal(s.shop.loose[0].rank,6);
  s=grantGem(s,'legendary','abismo',0);const g=s.shop.loose.at(-1);s=craft(s,{type:'riftXp',tier:100,inTime:true,gemId:g.id}).state;assert.ok(s.shop.loose.at(-1).rank>0);
  assert.deepEqual(setConditions(s,{area:true}).conditions,{area:true});assert.throws(()=>setConditions(s,{area:1}),RangeError);
});
test('límite de inventario y lotes, rechazo sin mutación',()=>{
  let s=createLab();for(let i=0;i<4;i++)s=generate(s,30);assert.equal(s.shop.items.length,120);assert.throws(()=>generate(s,1),RangeError);assert.throws(()=>generate(createLab(),31),RangeError);
});
