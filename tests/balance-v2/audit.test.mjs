import test from 'node:test';
import assert from 'node:assert/strict';
import { anchors, bands, prepareAudit, auditStats, measureStats, chooseAnchor, auditCandidate, evaluateAuditCandidate } from '../../js/balance-v2/audit.mjs';
import { createCube, evaluateCubeCharacter } from '../../js/balance-v2/cube.mjs';
import { createEconomy, economyTransact } from '../../js/balance-v2/economy.mjs';
import { generateLoot, verifyLoot } from '../../js/balance-v2/loot.mjs';
import { socketedItem, workshop, verifySocketed, transact, gem } from '../../js/balance-v2/gems.mjs';
import { slots } from '../../js/balance-v2/equipment.mjs';
import { ctx, ordinary, unique, setPiece, start } from '../../tools/balance-v2/cube-lab.mjs';
import { cubeTransact } from '../../js/balance-v2/cube.mjs';
import { buildRows, validateRows, campaignRows, campaignSummary, gemProjection, legendaryProjection, projectActivities, upgradeCosts } from '../../tools/balance-v2/integrated-audit.mjs';
const close=(a,b)=>assert.ok(Math.abs(a-b)<1e-9*Math.max(1,Math.abs(a),Math.abs(b)),a+' != '+b);
test('control G3 reconstruido: contribuciones, gemas y estrellas; candidato sólo modifica ancla',()=>{
  const weapon=ordinary('guerrero',23,'arma','audit-weapon'),source=unique('guerrero',23,'juramento','audit-source');
  let state=start('guerrero',23,[source]);
  state={...state,...cubeTransact(state,{type:'extract',id:'extract',itemId:source.original.id})};
  state={...state,...cubeTransact(state,{type:'assign',id:'assign',family:'weapon',powerId:'juramento'})};
  const equipment=[verifySocketed({...weapon,added:3-weapon.original.naturalSockets,sockets:[gem({id:'test1',type:'rubi',kind:'ordinary',rank:10}),gem({id:'test2',type:'abismo',kind:'legendary',rank:100}),null]}),
    ...slots.slice(1).map(slot=>setPiece('guerrero',23,'fragua',slot,'audit-set/'+slot))];
  const economy={...state.economy,history:equipment.map(i=>({itemId:i.original.id,ops:[{type:'star'}]}))};
  const character={cls:'guerrero',level:70,equipment,paragon:{ofensiva:100}},conditions={area:true,guard:true};
  const prepared=prepareAudit(character,economy,state.cube,conditions),control=evaluateCubeCharacter(character,economy,state.cube,conditions),baseline=auditStats(prepared);
  assert.deepEqual(baseline.raw,control.stats.raw);assert.deepEqual(baseline.effective,control.stats.effective);
  assert.deepEqual(baseline.breakdown,control.stats.breakdown);
  assert.equal(prepared.result.gearBudget.spent,100);
  for(const anchor of anchors){
    const candidate=auditStats(prepared,anchor),m=measureStats(candidate,70,23),b=measureStats(baseline,70,23);
    close(m.dps/b.dps,anchor/.5);close(m.physicalEhp,b.physicalEhp);close(m.elementalEhp,b.elementalEhp);
    for(const k of Object.keys(bands))close(m.ttk[k]/b.ttk[k],.5/anchor);
    assert.equal(m.normalSurvives,b.normalSurvives);
  }
  assert.throws(()=>auditStats(prepared,1),RangeError);
  assert.deepEqual(evaluateAuditCandidate(prepared),auditStats(prepared,auditCandidate.weaponAnchor));
  const early=prepareAudit({cls:'guerrero',level:69,equipment:[]},createEconomy(),createCube(),{});
  assert.deepEqual(evaluateAuditCandidate(early),auditStats(early,.5));
});
test('optimización determinista de pool primordial: siete ranuras, IDs y calidad canónicos, reserva invariada',()=>{
  const params={sampleSeeds:[20261202],classList:['guerrero'],stageList:[{index:13,quality:'primordial'}],profileList:['offense','balanced','defense']};
  const rows=[...buildRows(params)],again=[...buildRows(params)];
  assert.equal(rows.length,3);assert.deepEqual(rows,again);assert.equal(validateRows(rows),rows);
  assert.throws(()=>validateRows([...rows,rows[0]]),/duplicada/);
  assert.throws(()=>validateRows(rows,{complete:true}),/cantidad/);
  assert.throws(()=>validateRows([{...rows[0],budget:{...rows[0].budget,spent:101}}]),/presupuesto/);
  for(const r of rows){
    assert.ok(r.draws<=200000&&r.bestScore>=r.initialScore&&r.evaluations>0);assert.equal(r.equipment.length,7);
    assert.deepEqual(r.equipment.map(i=>i.original.slot),slots);
    for(const {original} of r.equipment){assert.equal(original.quality,'primordial');verifyLoot(original);}
    assert.equal(r.budget.spent,r.budget.uniqueSpent+r.budget.setSpent+r.budget.cubeSpent);assert.ok(r.budget.spent<=100);
    assert.deepEqual(r.budget,r.offBudget);assert.deepEqual(r.budget,r.ceilingBudget);
    assert.ok(r.layer.full.dps>=r.layer.bare.dps);assert.ok(r.layer.full.health>=r.layer.bare.health);
    assert.ok(r.lowUptime.dps<r.layer.full.dps);assert.ok(r.healing>0&&r.healing<=.03);
    for(const a of anchors){assert.ok(Number.isFinite(r.calibration[a].dps));assert.ok(r.calibration[a].physicalEhp>0);}
  }
  const costs=upgradeCosts(rows[1]);assert.equal(costs.costs.stars.metal,315);assert.equal(costs.costs.stars.essence,105);
  assert.ok(costs.added<=15&&costs.bundle.gold>0);assert.equal(costs.costs.fabrications.shards,14);
});
test('objetivo TTK: selección por distancia logarítmica sin usar holdout',()=>{
  const row={calibration:Object.fromEntries(anchors.map(a=>[a,{distance:(a-.55)**2,inBands:a===.55,fast:a>.55,slow:a<.55}]))};
  assert.equal(chooseAnchor([row]).anchor,.55);
  assert.throws(()=>chooseAnchor([]),RangeError);assert.throws(()=>chooseAnchor([{calibration:{}}]),RangeError);
});
test('economía por actividades: recursos faltantes no producen horas ficticias; cuello de botella exacto',()=>{
  assert.deepEqual(projectActivities({gold:100,metal:3},{gold:25,metal:4},60),{runs:4,hours:4/60,bottlenecks:['gold']});
  assert.deepEqual(projectActivities({gold:100,shards:1},{gold:25,shards:0},60),{runs:null,hours:null,bottlenecks:['shards']});
  const s={shop:workshop({items:[],loose:[],wallet:{}}),economy:createEconomy(),context:{...ctx('guerrero',23),source:'fisura'},equipped:[]};
  const r=economyTransact(s,{type:'income',id:'income',claimId:'claim'});
  assert.equal(projectActivities({gold:r.shop.wallet.gold*3,metal:r.economy.stock.metal*2},r.gain,60).runs,3);
});
test('proyecciones de gemas coinciden con combinación real y XP de fisura hasta rango 100',()=>{
  const estimate=gemProjection(8,10,1);assert.deepEqual(estimate,{rank:8,target:10,count:1,inputs:9,combinations:4,gold:3300});
  let shop=workshop({items:[],wallet:{gold:estimate.gold},loose:Array.from({length:9},(_,i)=>gem({id:'g'+i,type:'rubi',kind:'ordinary',rank:8}))});
  for(let i=0;i<3;i++)shop=transact(shop,{type:'combine',id:'combine'+i,gemIds:shop.loose.filter(g=>g.rank===8).slice(0,3).map(g=>g.id)}).state;
  shop=transact(shop,{type:'combine',id:'final',gemIds:shop.loose.map(g=>g.id)}).state;
  assert.equal(shop.loose[0].rank,10);assert.equal(shop.wallet.gold,0);
  const p=legendaryProjection(100,true,1);
  shop=workshop({items:[],wallet:{},loose:[gem({id:'leg',type:'abismo',kind:'legendary',rank:0})]});
  for(let i=0;i<p.perGem;i++){assert.ok(shop.loose[0].rank<100);shop=transact(shop,{type:'riftXp',id:'xp'+i,riftId:'rift'+i,tier:100,inTime:true,gemId:'leg'}).state;}
  assert.equal(shop.loose[0].rank,100);assert.equal(p.xpPerGem,11900);
});

test('control campaña: dos semillas y siete clases en cinco niveles, ancla no generalizable',()=>{
  const rows=campaignRows();assert.equal(rows.length,70);
  assert.equal(new Set(rows.map(r=>[r.cls,r.level,r.seed].join('/'))).size,70);
  const summary=campaignSummary(rows,auditCandidate.weaponAnchor);
  assert.equal(summary.length,5);assert.ok(summary.every(r=>r.count===14&&r.base.normalSurvives===14));
  const mid=summary.find(r=>r.level===20);assert.ok(mid.candidate.bands<mid.base.bands);
});
