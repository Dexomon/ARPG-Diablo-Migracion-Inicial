// Candidato aislado de auditoría 007H: no modifica los evaluadores publicados.
import { candidate, evaluateCalibrated, simulateRotation } from './calibration.mjs';
import { materialize, historyFor } from './economy.mjs';
import { evaluateCubeCharacter } from './cube.mjs';
import { enemy, defense } from './encounters.mjs';
export const auditVersion='2.0-007H.1';
// Recomendación experimental para nivel 70; nunca cambia el candidato histórico ni el motor.
export const auditCandidate=Object.freeze({weaponAnchor:.55,level:70});
export const anchors=Object.freeze([.40,.45,.50,.55,.60,.65]);
export const bands=Object.freeze({normal:Object.freeze([1,3]),elite:Object.freeze([8,20]),boss:Object.freeze([45,120])});
const check=(ok,msg)=>{if(!ok)throw new RangeError(msg);};

// Reconstruye desde fuentes ya validadas. Aplicar un ancla alternativa sólo a DPS base de arma.
// No acepta aportes arbitrarios del cliente: las fixtures de auditoría contienen equipo y Paragon.
export function prepareAudit(character,economy,cube,conditions={}){
  check(!character.modifiers?.length&&!character.passives?.length&&!character.innate,'Auditoría: personaje sin aportes externos');
  const result=evaluateCubeCharacter(character,economy,cube,conditions);
  const equipment=(character.equipment??[]).map(i=>materialize(i,historyFor(economy,i.original.id)).piece);
  const modifiers=result.stats.breakdown.filter(m=>['gema','estrella','poder','set','cubo'].includes(m.category));
  return {result,character:{cls:character.cls,level:character.level,paragon:character.paragon??{},equipment,modifiers},
    baseAPS:character.equipment?.find(i=>i.original.slot==='arma')?.original.baseAPS??1};
}
export function auditStats(prepared,anchor=candidate.weaponAnchor){
  check(anchors.includes(anchor),'Ancla fuera de matriz');
  return evaluateCalibrated(prepared.character,{weaponAnchor:anchor},{baseAPS:prepared.baseAPS});
}
export function evaluateAuditCandidate(prepared){
  return auditStats(prepared,prepared.character.level===auditCandidate.level?auditCandidate.weaponAnchor:candidate.weaponAnchor);
}
export function measureStats(stats,level,index,options={}){
  const {mode='mixed',uptime=.90,seconds=120}=options,s=stats.effective;
  const rotation=simulateRotation(stats,{mode,uptime,seconds}),dps=rotation.dps;
  check(dps>0,'Auditoría requiere arma y DPS positivo');
  const targets=Object.fromEntries([['normal','normal'],['elite','élite'],['boss','jefe'],['actBoss','jefe de acto']].map(([k,name])=>[k,enemy(level,index,name)]));
  const ttk=Object.fromEntries(Object.entries(targets).map(([k,t])=>[k,t.health/dps]));
  const params={level,armor:s.armor,resistance:s.resistance,reduction:s.reduction,block:s.block,dodge:s.dodge,health:s.health};
  const hits=Object.fromEntries(Object.entries(targets).map(([k,t])=>{
    const physical=defense({...params,physical:t.damage}),elemental=defense({...params,elemental:t.damage});
    return [k,{physical:physical.normalLoss/s.health,elemental:elemental.normalLoss/s.health,physicalExpected:physical.expectedLoss/s.health,elementalExpected:elemental.expectedLoss/s.health}];
  }));
  const ehp=type=>defense({...params,[type]:targets.normal.damage}).effectiveHealth;
  const inBands=Object.entries(bands).every(([k,[lo,hi]])=>ttk[k]>=lo&&ttk[k]<=hi);
  const fast=Object.entries(bands).some(([k,[lo]])=>ttk[k]<lo),slow=Object.entries(bands).some(([k,[,hi]])=>ttk[k]>hi);
  const distance=Object.entries(bands).reduce((total,[k,[lo,hi]])=>{
    const ratio=ttk[k]<lo?lo/ttk[k]:ttk[k]>hi?ttk[k]/hi:1;return total+Math.log(ratio)**2;
  },0);
  return {dps,health:s.health,physicalEhp:ehp('physical'),elementalEhp:ehp('elemental'),ttk,hits,inBands,fast,slow,distance,
    normalSurvives:Math.max(hits.normal.physical,hits.normal.elemental)<1,bossSurvives:Math.max(hits.boss.physical,hits.boss.elemental)<1,
    healingPctPerSecond:null,rotation:{basicUses:rotation.basicUses,mainUses:rotation.mainUses,idle:rotation.idle},caps:Object.fromEntries(Object.entries(stats.raw).filter(([k,v])=>s[k]<v&&k!=='health').map(([k,v])=>[k,{raw:v,effective:s[k]}]))};
}
// Se calibra sólo potencia base del arma. Desempate por cercanía al valor vigente.
export function chooseAnchor(rows){
  check(Array.isArray(rows)&&rows.length>0,'Matriz de calibración vacía');
  const scores=anchors.map(anchor=>{
    const metrics=rows.map(r=>r.calibration[anchor]);
    check(metrics.every(m=>m&&Number.isFinite(m.distance)),'Matriz de calibración incompleta');
    return {anchor,distance:metrics.reduce((n,m)=>n+m.distance,0)/metrics.length,inBands:metrics.filter(m=>m.inBands).length,fast:metrics.filter(m=>m.fast).length,slow:metrics.filter(m=>m.slow).length,count:metrics.length};
  });
  return {anchor:[...scores].sort((a,b)=>a.distance-b.distance||Math.abs(a.anchor-.50)-Math.abs(b.anchor-.50)||a.anchor-b.anchor)[0].anchor,scores};
}
