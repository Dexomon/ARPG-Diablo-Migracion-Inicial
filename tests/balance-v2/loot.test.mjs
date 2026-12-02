import test from 'node:test';
import assert from 'node:assert/strict';
import { bases, lootContext, rarityProbabilities, ancestralProbability, itemLevelCap, generateLoot, verifyLoot, evaluateLootCharacter } from '../../js/balance-v2/loot.mjs';
import { compatibleAffixes, evaluateCalibrated } from '../../js/balance-v2/calibration.mjs';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { verifyPiece } from '../../js/balance-v2/equipment.mjs';
import { skillDamage, syntheticSkills } from '../../js/balance-v2/calibration.mjs';
const context = (over={}) => lootContext({encounterId:'e',rewardId:'r',source:'normal',encounterLevel:70,difficultyIndex:13,cls:'guerrero',playerLevel:70,unlockedTorment:20,highestRift:100,...over});
const close=(a,b)=>assert.ok(Math.abs(a-b)<=1e-9*Math.max(1,Math.abs(b)),`${a} != ${b}`);
const sample=(c,predicate)=>{for(let i=0;i<50000;i++){const item=generateLoot(c,42,i);if(predicate(item))return item;}throw Error('Sin muestra');};

test('catálogo de once armas y seis bases de otras ranuras',()=>{
  assert.equal(bases.length,17); assert.equal(bases.filter(b=>b.slot==='arma').length,11);
  assert.equal(new Set(bases.map(b=>b.id)).size,17);
  for(const cls of Object.keys(mainAttribute))assert.ok(bases.some(b=>b.slot==='arma'&&b.classes.includes(cls)));
  assert.ok(Object.isFrozen(bases[0].classes));
});
test('tablas y elegibilidad en las 24 dificultades, sin peso perdido',()=>{
  for(let d=0;d<24;d++){
    const c=context({difficultyIndex:d}), p=rarityProbabilities(c);
    close(Object.values(p).reduce((a,b)=>a+b,0),1);
    assert.equal(itemLevelCap(c),70+3*Math.max(0,d-3));
    assert.equal(p.primordial===0,d<8);
  }
  for(const [d,p] of [[3,0],[8,.001],[13,.002],[23,.004]])close(rarityProbabilities(context({difficultyIndex:d})).primordial,p);
  close(ancestralProbability(context({difficultyIndex:4})),.1);
  close(ancestralProbability(context({difficultyIndex:23})),.175);
  assert.equal(ancestralProbability(context({difficultyIndex:3})),0);
  assert.equal(rarityProbabilities(context({highestRift:24})).primordial,0);
  for(const L of [1,19,20,44,45,69]){
    const c=context({difficultyIndex:3,encounterLevel:L,playerLevel:L});
    const p=rarityProbabilities(c);assert.equal(p.legendario===0,L<20);assert.equal(p.mítico===0,L<45);
    assert.equal(p.primordial,0);assert.equal(itemLevelCap(c),L);
  }
});
test('contexto congelado y recompensa independiente de cambios posteriores',()=>{
  const input={...context({difficultyIndex:0})}, c=lootContext(input);
  const item=generateLoot(c,42,1);input.difficultyIndex=23;input.highestRift=0;
  assert.deepEqual(generateLoot(c,42,1),item);assert.ok(Object.isFrozen(item.origin));
  assert.equal(item.origin.difficultyIndex,0); assert.ok(item.ilvl<=70);
  assert.equal(generateLoot(c,43,1).id,item.id); // el identificador es del premio, no del azar
  assert.notEqual(generateLoot(c,42,2).id,item.id);
  assert.notEqual(generateLoot(context({rewardId:'r2'}),42,1).id,item.id);
});
test('matriz de 24 dificultades por siete clases: presupuestos, tiradas y compatibilidad',()=>{
  for(const cls of Object.keys(mainAttribute))for(let d=0;d<24;d++){
    const c=context({cls,difficultyIndex:d});
    for(let i=0;i<80;i++){
      const it=generateLoot(c,73,i);verifyPiece(it);assert.ok(it.spent<=it.budget+1e-10);
      assert.ok(it.ilvl<=itemLevelCap(c)&&it.ilvl>=itemLevelCap(c)-4);
      assert.equal(new Set(it.affixes.map(a=>a.stat)).size,it.affixes.length);
      for(const [j,a] of it.affixes.entries()){
        const r=it.rolls[j];assert.ok(compatibleAffixes[it.slot].includes(a.stat));
        close(a.points,r.maxPoints*(.5+.5*r.roll));assert.equal(a.stat,r.stat);
        if(it.quality==='primordial')assert.equal(r.roll,1);
        else if(it.quality==='ancestral')assert.ok(r.roll>=.75&&r.roll<.99);
        else assert.ok(r.roll>=.35&&r.roll<.90);
      }
      if(it.smart){assert.ok(bases.find(b=>b.id===it.baseId).classes.includes(cls));assert.ok(it.affixes.every(a=>!['str','dex','int'].includes(a.stat)||a.stat===mainAttribute[cls]));}
      assert.ok(it.naturalSockets<=({pecho:3,arma:1,casco:1,anillo:1,amuleto:1,guantes:0,botas:0})[it.slot]);
      assert.equal(it.sockets.length,it.naturalSockets);assert.ok(it.sockets.every(s=>s===null));
      assert.equal(it.maxSockets,['guantes','botas'].includes(it.slot)?0:3);
    }
  }
});
test('primordial conserva rareza base, ancestral no añade multiplicador',()=>{
  const c=context({difficultyIndex:23}), p=sample(c,i=>i.quality==='primordial'), a=sample(c,i=>i.quality==='ancestral');
  assert.ok(['legendario','mítico'].includes(p.rarity));assert.equal(p.displayRarity,'Primordial Divino');close(p.spent,p.budget);
  assert.ok(a.spent<a.budget);assert.equal(a.displayRarity,a.rarity);verifyPiece(p);verifyPiece(a);
  assert.equal(p.baseWeaponDps,p.slot==='arma'?.5*20*1.065**69*1.075**(p.ilvl-70):0);
});
test('JSON reversible y rechazo de alteraciones de afijos, procedencia o engarces',()=>{
  const c=context(), item=sample(c,i=>i.affixes.length>0);
  const parsed=JSON.parse(JSON.stringify(item));assert.deepEqual(verifyLoot(parsed),item);
  assert.ok(Object.isFrozen(item.affixes[0]));assert.ok(Object.isFrozen(item.sockets));
  for(const mutate of [x=>x.affixes[0].value+=1,x=>x.ilvl++,x=>x.origin.seed++,x=>x.sockets.push(null),x=>x.quality='primordial',x=>x.baseAPS=3]){
    const copy=structuredClone(item);mutate(copy);assert.throws(()=>verifyLoot(copy),RangeError);
  }
});
test('el adaptador consume exactamente el evaluador calibrado con APS de la base',()=>{
  const c=context(), weapon=sample(c,i=>i.slot==='arma'&&i.smart);
  const char={cls:c.cls,level:70,equipment:[weapon]}, before=structuredClone(char);
  const result=evaluateLootCharacter(char);assert.deepEqual(result,evaluateCalibrated(char,{}, {baseAPS:weapon.baseAPS}));
  close(result.derived.baseWeaponDps,weapon.baseWeaponDps);
  assert.ok(skillDamage(result,syntheticSkills.basic).dps>0);assert.deepEqual(char,before);
  assert.throws(()=>evaluateLootCharacter({...char,level:69}),RangeError);
  assert.throws(()=>evaluateLootCharacter({...char,cls:'monje'}),RangeError);
  assert.throws(()=>evaluateLootCharacter({...char,equipment:[weapon,weapon]}),RangeError);
});
test('rechazo de contexto, semillas, ordinales y dominios inválidos',()=>{
  for(const over of [{cls:'constructor'},{source:'otra'},{encounterId:''},{difficultyIndex:24},{unlockedTorment:9},{encounterLevel:69},{playerLevel:71},{highestRift:101}])assert.throws(()=>context(over),RangeError);
  for(const bad of [NaN,Infinity,-1,1.5,'1',2**32]){
    assert.throws(()=>generateLoot(context(),bad),RangeError);
    assert.throws(()=>generateLoot(context(),1,bad),RangeError);
  }
});
test('campaña: nivel de origen y requisito de equipo, no techo global ni Paragon',()=>{
  const c=context({encounterLevel:10,playerLevel:70,difficultyIndex:3});
  for(let i=0;i<500;i++){
    const it=generateLoot(c,42,i);assert.ok(it.ilvl<=10&&it.requiredLevel<=10);
    assert.ok(!['legendario','mítico'].includes(it.rarity));assert.equal(it.quality,'ordinaria');
    assert.deepEqual(generateLoot({...c,paragon:3000},42,i),it);
  }
});
test('distribución de rareza, modo inteligente y ancestrales en muestra fija',()=>{
  const c=context({difficultyIndex:23}), n=40000, expected=rarityProbabilities(c);let smart=0,ancestral=0,eligible=0;
  const observed=Object.fromEntries(Object.keys(expected).map(k=>[k,0]));
  for(let i=0;i<n;i++){
    const it=generateLoot(c,1907,i);observed[it.quality==='primordial'?'primordial':it.rarity]++;
    smart+=Number(it.smart);if(it.quality!=='primordial'&&['legendario','mítico'].includes(it.rarity)){eligible++;ancestral+=Number(it.quality==='ancestral');}
  }
  const check=(actual,total,p)=>assert.ok(Math.abs(actual-total*p)<=5*Math.sqrt(total*p*(1-p))+1,`${actual} vs ${total*p}`);
  for(const [name,p] of Object.entries(expected))check(observed[name],n,p);
  check(smart,n,.8);check(ancestral,eligible,ancestralProbability(c));
});
