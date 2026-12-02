import test from 'node:test';
import assert from 'node:assert/strict';
import { generateLoot, lootContext, verifyLoot, evaluateLootCharacter } from '../../js/balance-v2/loot.mjs';
import { gem, ordinary, legendary, gemEffect, rankCost, socketedItem, verifySocketed, socketQuote, workshop, transact, evaluateGemCharacter, gemHealing } from '../../js/balance-v2/gems.mjs';
const c=lootContext({encounterId:'test',rewardId:'gems',source:'normal',encounterLevel:70,difficultyIndex:13,cls:'guerrero',playerLevel:70,unlockedTorment:20,highestRift:100});
const find=(slot,p=()=>true,ctx=c)=>{for(let i=0;i<50000;i++){const x=generateLoot(ctx,25,i);if(x.slot===slot&&p(x))return x;}throw Error('Sin pieza');};
const weapon=find('arma',x=>x.smart&&x.naturalSockets===0), chest=find('pecho',x=>x.naturalSockets===3);
const ordinaryGem=(id,type='rubi',rank=10)=>gem({id,type,rank,kind:'ordinary'});
const legendGem=(id,type='coloso',rank=0,xp=0)=>gem({id,type,rank,kind:'legendary',xp});
const state=(loose=[],items=[weapon,chest],wallet={gold:1000000,dust:1000,weapon:10,armor:10,jewelry:10,universal:10})=>workshop({items:items.map(socketedItem),loose,wallet});
const add=(s,id,method='catalyst',catalyst='weapon')=>transact(s,{id,type:'add',itemId:weapon.id,method,catalyst});
const insert=(s,item,index,gemId,id)=>transact(s,{id,type:'insert',itemId:item.id,index,gemId}).state;
const near=(a,b)=>assert.ok(Math.abs(a-b)<1e-9*Math.max(1,Math.abs(b)));

test('seis gemas ordinarias por diez rangos y tres familias, monotonía y dominios',()=>{
  assert.equal(Object.keys(ordinary).length,6);assert.equal(Object.keys(legendary).length,6);
  for(const type of Object.keys(ordinary))for(const slot of ['arma','casco','anillo'])for(let r=1;r<=10;r++){
    const x=gemEffect(ordinaryGem('g',type,r),slot);assert.ok(x.value>0);if(r>1)assert.ok(x.value>gemEffect(ordinaryGem('g',type,r-1),slot).value);
  }
  for(const r of [0,11,1.5,NaN,Infinity])assert.throws(()=>ordinaryGem('g','rubi',r),RangeError);
  assert.throws(()=>gemEffect(ordinaryGem('g'),'botas'),RangeError);
  assert.throws(()=>legendGem('g','coloso',100,1),RangeError);
});
test('costes crecientes, catalizador específico o universal, vía de materiales',()=>{
  let s=state(), old=structuredClone(s);let last=0;
  for(let n=0;n<3;n++){
    const q=socketQuote(s.items[0],'catalyst','weapon');assert.ok(q.gold>last);last=q.gold;assert.equal(q.weapon,n===2?2:1);
    const before=s;const r=add(s,'a'+n);s=r.state;assert.equal(before.wallet.gold-s.wallet.gold,q.gold);assert.equal(before.wallet.weapon-s.wallet.weapon,q.weapon);assert.deepEqual(r.cost,q);assert.equal(s.items[0].added,n+1);
  }
  assert.throws(()=>add(s,'a3'),RangeError);assert.deepEqual(s.items[0].original,weapon);assert.deepEqual(verifyLoot(s.items[0].original),weapon);
  const m=add(old,'materials','materials');assert.equal(m.cost.dust,5);assert.equal(m.state.wallet.dust,old.wallet.dust-5);
  const u=add(old,'uni','catalyst','universal');assert.equal(u.state.wallet.universal,old.wallet.universal-1);
  assert.throws(()=>add(old,'bad','catalyst','armor'),RangeError);
  assert.throws(()=>socketQuote(socketedItem(chest)),RangeError);
  assert.deepEqual(old,state());
});
test('fallos atómicos, IDs de transacción y engarce no elegible',()=>{
  const poor=state([], [weapon], {gold:1,weapon:10});const before=structuredClone(poor);
  assert.throws(()=>add(poor,'a'),RangeError);assert.deepEqual(poor,before);
  const s=add(state(),'a').state;assert.throws(()=>add(s,'a'),RangeError);
  assert.throws(()=>socketQuote(socketedItem(find('botas'))),RangeError);
  assert.throws(()=>workshop({...s,wallet:{gold:-1}}),RangeError);
});
test('insertar y retirar conserva identidad, afijos, gemas y billetera',()=>{
  const s=add(state([ordinaryGem('r')]),'add').state, filled=insert(s,weapon,0,'r','insert');
  assert.equal(filled.loose.length,0);assert.equal(filled.items[0].sockets[0].id,'r');
  assert.throws(()=>insert(filled,weapon,0,'r','duplicate'),RangeError);
  const removed=transact(filled,{id:'remove',type:'remove',itemId:weapon.id,index:0}).state;
  assert.deepEqual(removed.items,s.items);assert.deepEqual(removed.loose,s.loose);assert.deepEqual(removed.wallet,s.wallet);
  assert.deepEqual(workshop(JSON.parse(JSON.stringify(filled))),filled);
  const tampered=structuredClone(filled.items[0]);tampered.original.ilvl++;assert.throws(()=>verifySocketed(tampered),RangeError);
  assert.throws(()=>verifySocketed({...filled.items[0],added:4}),RangeError);
  assert.throws(()=>workshop({...filled,loose:[ordinaryGem('r')]}),RangeError);
});
test('combinación tres a uno, conserva recursos en fallo y tope rango diez',()=>{
  const s=state([ordinaryGem('a','rubi',9),ordinaryGem('b','rubi',9),ordinaryGem('c','rubi',9)]);
  const r=transact(s,{id:'combine',type:'combine',gemIds:['a','b','c']});assert.equal(r.state.loose.length,1);assert.equal(r.state.loose[0].rank,10);assert.equal(r.cost.gold,900);
  assert.throws(()=>transact(s,{id:'bad',type:'combine',gemIds:['a','a','c']}),RangeError);
  assert.throws(()=>transact(state([ordinaryGem('a'),ordinaryGem('b'),ordinaryGem('c')]),{id:'cap',type:'combine',gemIds:['a','b','c']}),RangeError);
});
test('legendarias: rango asintótico, condiciones explícitas y límite por pieza',()=>{
  const g=legendGem('l','depredador',50);assert.equal(gemEffect(g,'arma').value,0);near(gemEffect(g,'arma',{afterDodge:true}).value,.115);
  const a=gemEffect(legendGem('a','coloso',0),'pecho').value,b=gemEffect(legendGem('b','coloso',50),'pecho').value,d=gemEffect(legendGem('d','coloso',100),'pecho').value;
  assert.ok(b>a&&d>b&&b-a>d-b);assert.throws(()=>gemEffect(g,'arma',{afterDodge:1}),RangeError);
  let s=state([legendGem('l'),legendGem('p','pulso')]);s=insert(s,chest,0,'l','one');assert.throws(()=>insert(s,chest,1,'p','two'),RangeError);
  const low=find('pecho',x=>x.naturalSockets>0,lootContext({...c,encounterLevel:20,playerLevel:20,difficultyIndex:0}));
  assert.throws(()=>insert(state([legendGem('l')],[low]),low,0,'l','low'),RangeError);
});
test('máximo tres legendarias y tipos distintos activos; nivel 70',()=>{
  const slots=['arma','pecho','casco','anillo'], items=slots.map(slot=>find(slot,x=>x.naturalSockets>0&&(slot!=='arma'||x.smart)));
  const types=['coloso','pulso','abismo','corona'];const eq=items.map((x,i)=>{const y=socketedItem(x);return {...y,sockets:y.sockets.map((g,j)=>j===0?legendGem('l'+i,types[i]):null)};});
  const char={cls:'guerrero',level:70,equipment:eq.slice(0,3)};assert.equal(evaluateGemCharacter(char).legendaryCount,3);
  assert.throws(()=>evaluateGemCharacter({...char,equipment:eq}),RangeError);
  const duplicate=structuredClone(eq.slice(0,3));duplicate[2].sockets[0].type='coloso';assert.throws(()=>evaluateGemCharacter({...char,equipment:duplicate}),RangeError);
  assert.throws(()=>evaluateGemCharacter({...char,level:69}),RangeError);
});
test('XP legendaria determinista, rango máximo y reclamo único por fisura',()=>{
  let s=state([legendGem('l','coloso',0,19)]);const cmd={id:'xp',type:'riftXp',riftId:'r1',tier:1,inTime:true,gemId:'l'};
  const a=transact(s,cmd).state;assert.equal(a.loose[0].rank,1);assert.equal(a.loose[0].xp,12);assert.deepEqual(a,transact(s,cmd).state);
  assert.throws(()=>transact(a,{...cmd,id:'xp2'}),RangeError);
  s=state([legendGem('l','coloso',99,rankCost(99)-1)]);s=transact(s,cmd).state;assert.equal(s.loose[0].rank,100);assert.equal(s.loose[0].xp,0);
  assert.throws(()=>transact(s,{...cmd,id:'other',riftId:'r2'}),RangeError);
  const filled=insert(state([legendGem('l')]),chest,0,'l','insert');assert.equal(transact(filled,{...cmd,tier:100}).state.items[1].sockets[0].rank>0,true);
});
test('evaluación sin gemas reproduce 007D y aportes son fuentes separadas',()=>{
  const equipment=[weapon,chest], char={cls:'guerrero',level:70,equipment:equipment.map(socketedItem)};
  assert.deepEqual(evaluateGemCharacter(char).stats,evaluateLootCharacter({...char,equipment}));
  let s=add(state([ordinaryGem('r'),ordinaryGem('z','zafiro')]),'add').state;s=insert(s,weapon,0,'r','one');s=insert(s,chest,0,'z','two');
  const result=evaluateGemCharacter({...char,equipment:s.items});const old=evaluateGemCharacter(char).stats;
  near(result.stats.raw.additive-old.raw.additive,.045);near(result.stats.raw.healthPct,.03);near(result.stats.derived.maxHealth/old.derived.maxHealth,1.03);
  assert.equal(result.stats.breakdown.filter(m=>m.category==='gema').length,2);assert.deepEqual(s.items[0].original,weapon);
});
test('curación teórica acotada y rechazo de coeficiente inválido',()=>{
  const s=insert(state([ordinaryGem('a','amatista')]),chest,0,'a','insert');const r=evaluateGemCharacter({cls:'guerrero',level:70,equipment:s.items});
  near(r.healPerProc,.001);near(gemHealing(r,5,.5),r.stats.derived.maxHealth*.0025);near(gemHealing(r,1000),r.stats.derived.maxHealth*.03);
  assert.throws(()=>gemHealing(r,1,2),RangeError);assert.throws(()=>gemHealing(r,Infinity),RangeError);
});

test('laboratorio pareado: conserva tiempos de 007D sin gemas y mide seis configuraciones',async()=>{
  const {rows,summary}=await import('../../tools/balance-v2/gems-lab.mjs');
  const {loadouts}=await import('../../tools/balance-v2/loot-lab.mjs');
  const data=rows(), base=data.filter(x=>x.profile==='none'), old=loadouts();
  assert.equal(data.length,2520);assert.equal(base.length,420);
  for(let i=0;i<420;i++){near(base[i].dps,old[i].dps);near(base[i].health,old[i].health);near(base[i].normal,old[i].normal);}
  assert.ok(data.every(x=>Number.isFinite(x.dps)&&Number.isFinite(x.normal)&&x.survives));
  assert.ok(data.filter(x=>x.profile==='offense10').every(x=>x.gain>0));
  assert.deepEqual(summary(data),summary(rows()));
});
