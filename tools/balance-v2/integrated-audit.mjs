import { pathToFileURL } from 'node:url';
import { readFileSync } from 'node:fs';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { slots } from '../../js/balance-v2/equipment.mjs';
import { bases, generateLoot, lootContext, verifyLoot } from '../../js/balance-v2/loot.mjs';
import { gem, socketedItem, workshop, socketQuote, transact, verifySocketed, gemHealing, rankCost } from '../../js/balance-v2/gems.mjs';
import { createEconomy, economyTransact, economyQuote, incomeQuote, verifyEconomy } from '../../js/balance-v2/economy.mjs';
import { uniques, uniqueFor, findUnique, powerConditions } from '../../js/balance-v2/powers.mjs';
import { sets, setFor, findSetPiece } from '../../js/balance-v2/sets.mjs';
import { createCube, cubeCatalog, cubeFamily, cubeTransact, evaluateCubeCharacter } from '../../js/balance-v2/cube.mjs';
import { simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { defense, enemy } from '../../js/balance-v2/encounters.mjs';
import { anchors, prepareAudit, auditStats, measureStats, chooseAnchor } from '../../js/balance-v2/audit.mjs';

export const classes=Object.keys(mainAttribute);
export const profiles=['offense','balanced','defense'];
export const qualities=['ordinaria','ancestral','primordial'];
export const seeds=[20261202,20261207];
export const stages=[{index:3,quality:'ordinaria'},{index:13,quality:'ordinaria'},{index:23,quality:'ordinaria'},
  {index:13,quality:'ancestral'},{index:23,quality:'ancestral'},{index:13,quality:'primordial'},{index:23,quality:'primordial'}];
const all=Object.fromEntries(powerConditions.map(k=>[k,true]));
const flags=Object.freeze({guerrero:{area:true,guard:true},cazador:{singleTarget:true,afterDodge:true},arcanista:{alternating:true,area:true},
  'paladín':{guard:true},asesino:{afterDodge:true,singleTarget:true},nigromante:{summon:true},monje:{alternating:true,lowResource:true}});
const context=(cls,index,rewardId,source='normal')=>lootContext({encounterId:'integrated-audit',rewardId,source,encounterLevel:70,playerLevel:70,cls,difficultyIndex:index,unlockedTorment:20,highestRift:100});
const fullFunds={gold:100000000,dust:1000000,weapon:0,armor:0,jewelry:0,universal:0};
const fullStock={metal:100000,essence:100000,shards:100000};
const scoreItem=(o,cls,profile)=>{
  const a=Object.fromEntries(o.affixes.map(a=>[a.stat,a.value]));
  const off=(a[mainAttribute[cls]]??0)*.0025+(a.additive??0)+(a.critChance??0)*.7+(a.critExtra??0)*.3+(a.attacksPerSecond??0)*.7+(a.resourceCost??0)*.6;
  const def=(a.vit??0)*4+(a.health??0)+(a.armor??0)*.4+(a.resistance??0)*.5;
  return o.slot==='arma'?o.ilvl*10+off*10+def*.0001:profile==='offense'?off*10+o.ilvl*.02:profile==='defense'?def+o.ilvl*2:off*6+Math.log1p(def)*.7+o.ilvl*.08;
};
export function poolFor(cls,index,quality,seed){
  const c=context(cls,index,'pool/'+quality+'/'+index+'/'+cls),lists=Object.fromEntries(slots.map(slot=>[slot,[]]));
  let draws=0;
  // 8 ejemplares válidos por ranura; límite explícito. Retener primeras 16 para acotar búsqueda.
  for(;draws<200000&&slots.some(s=>lists[s].length<8);draws++){
    const o=generateLoot(c,seed,draws);
    if(o.quality===quality&&bases.find(b=>b.id===o.baseId).classes.includes(cls)&&lists[o.slot].length<16)lists[o.slot].push(socketedItem(o));
  }
  if(slots.some(s=>lists[s].length<8))throw new RangeError('Pool incompleto '+cls+'/'+index+'/'+quality+'/'+seed);
  return {lists,draws};
}
const layoutGem=(profile,slot)=>profile==='defense'?'diamante':profile==='balanced'?(slot==='arma'||slot==='anillo'?'rubi':'zafiro'):'rubi';
const legByProfile={
  offense:{arma:'abismo',casco:'corona',pecho:'depredador'},
  balanced:{arma:'pulso',casco:'coloso',pecho:'abismo'},
  defense:{arma:'pulso',casco:'coloso',pecho:'depredador'},
};
function maxGems(input,profile){
  const o=input.original;if(!o.maxSockets)return input;
  const gems=Array.from({length:o.maxSockets},(_,i)=>{
    const type=i===0?legByProfile[profile][o.slot]:null;
    return gem({id:'audit-gem/'+o.slot+'/'+i,kind:type?'legendary':'ordinary',type:type??layoutGem(profile,o.slot),rank:type?100:10});
  });
  return verifySocketed({...input,added:o.maxSockets-o.naturalSockets,sockets:gems});
}
function layered(equipment,profile,stars=true,gems=true,economy=createEconomy()){
  return {equipment:gems?equipment.map(i=>maxGems(i,profile)):equipment,
    economy:{...economy,history:stars?equipment.map(i=>({itemId:i.original.id,ops:Array.from({length:5},()=>({type:'star'}))})):[]}};
}
function unlock(cls,index,seed){
  const defs=uniques.filter(u=>!u.cls||u.cls===cls);
  const items=defs.map(u=>socketedItem(findUnique(context(cls,index,'cube-source/'+u.id+'/'+cls+'/'+index),seed,0,u.id).item));
  let s={shop:workshop({items,loose:[],wallet:fullFunds}),economy:createEconomy(fullStock),cube:createCube(),context:context(cls,index,'cube'),equipped:[],capacity:120};
  for(const [i,item] of items.entries())s={...s,...cubeTransact(s,{type:'extract',id:'audit-extract/'+i,itemId:item.original.id})};
  return s;
}
function score(result,index,profile){
  const e=result.stats.effective,dps=simulateRotation(result.stats).dps;
  const defensive=Math.min(...['physical','elemental'].map(type=>defense({level:70,[type]:1,armor:e.armor,resistance:e.resistance,reduction:e.reduction,block:e.block,dodge:e.dodge,health:e.health}).effectiveHealth));
  return profile==='offense'?Math.log(dps):profile==='defense'?Math.log(defensive):Math.log(dps)*.55+Math.log(defensive)*.45;
}
// Búsqueda local determinista: cada candidato evaluado usa exactamente las funciones G3.
// Dos rondas de sustitución de ranura y una ronda de familias, no óptimo global.
export function optimize(cls,index,profile,pool,library,conditions=flags[cls]){
  const lists=Object.fromEntries(slots.map(slot=>[slot,[...pool.lists[slot]].sort((a,b)=>scoreItem(b.original,cls,profile)-scoreItem(a.original,cls,profile)).slice(0,5)]));
  const initial=slots.map(slot=>lists[slot][0]);
  let equipment=initial,cube=library.cube,evaluations=0;
  const value=(eq,c)=>{
    evaluations++;
    const l=layered(eq,profile,true,true,library.economy);
    return score(evaluateCubeCharacter({cls,level:70,equipment:l.equipment},l.economy,c,conditions),index,profile);
  };
  const initialScore=value(initial,cube);let best=initialScore;
  function gearPass(){
    for(const [i,slot] of slots.entries()){
      for(const item of lists[slot]){
        if(item.original.id===equipment[i].original.id)continue;
        const next=equipment.map((o,j)=>i===j?item:o),v=value(next,cube);
        if(v>best+1e-12){equipment=next;best=v;}
      }
    }
  }
  gearPass();
  const choices=cubeCatalog(cube).filter(p=>p.unlocked);
  for(const family of ['weapon','armor','jewelry']){
    for(const p of choices.filter(p=>p.family===family)){
      const next={...cube,assigned:{...cube.assigned,[family]:p.id}},v=value(equipment,next);
      if(v>best+1e-12){cube=next;best=v;}
    }
  }
  gearPass();
  // Registrar las asignaciones elegidas por medio de la operación real, no fabricarlas.
  let assigned=library;
  for(const [family,powerId] of Object.entries(cube.assigned))if(powerId)assigned={...assigned,...cubeTransact(assigned,{type:'assign',id:'audit-assign/'+family,family,powerId})};
  return {equipment,cube:assigned.cube,economy:assigned.economy,initialScore,best,evaluations};
}
function summarizeMetrics(prepared,anchor,index,options={}){
  const stats=auditStats(prepared,anchor),m=measureStats(stats,70,index,options);
  return {...m,healingPctPerSecond:gemHealing({...prepared.result,stats},stats.effective.attacksPerSecond,.5)/stats.effective.health};
}
function reportBuild(cls,index,quality,profile,seed,opt,draws,kind='optimized'){
  const {equipment,cube,economy}=opt,make=(stars,gems,c,conditions)=>{
    const l=layered(equipment,profile,stars,gems,economy);
    return prepareAudit({cls,level:70,equipment:l.equipment},l.economy,c,conditions);
  };
  const full=make(true,true,cube,flags[cls]),bare=make(false,false,createCube(),{}),gemOnly=make(false,true,createCube(),{}),starGem=make(true,true,createCube(),{}),noCube=make(true,true,createCube(),flags[cls]),off=make(true,true,cube,{}),ceiling=make(true,true,cube,all);
  const healed=layered(equipment,profile,true,true,economy);
  healed.equipment=healed.equipment.map(i=>i.original.slot==='casco'?verifySocketed({...i,sockets:i.sockets.map((g,n)=>n===2?gem({id:g.id,kind:'ordinary',type:'amatista',rank:10}):g)}):i);
  const heal=prepareAudit({cls,level:70,equipment:healed.equipment},healed.economy,cube,flags[cls]);
  const calibration=Object.fromEntries(anchors.map(a=>[a,summarizeMetrics(full,a,index)]));
  const layer=Object.fromEntries(Object.entries({bare,gemOnly,starGem,noCube,off,full,ceiling}).map(([k,v])=>[k,summarizeMetrics(v,.50,index)]));
  return {kind,cls,index,quality,profile,seed,draws,initialScore:opt.initialScore,bestScore:opt.best,evaluations:opt.evaluations,
    equipment:layered(equipment,profile).equipment.map(i=>({original:i.original,stars:5,sockets:i.sockets,added:i.added,unique:uniqueFor(i.original)?.id??null,set:setFor(i.original)?.setId??null})),
    cube:cube.assigned,unlocked:cube.extracted.map(e=>uniqueFor(e.original).id),budget:full.result.gearBudget,offBudget:off.result.gearBudget,ceilingBudget:ceiling.result.gearBudget,
    cubeStatus:full.result.cubeEffects.map(p=>({id:p.id,status:p.status})),setStatus:full.result.sets,
    layer,calibration,healing:summarizeMetrics(heal,.50,index).healingPctPerSecond,multi:summarizeMetrics(full,.50,index,{mode:'multi'}),lowUptime:summarizeMetrics(full,.50,index,{uptime:.60})};
}
export function* buildRows({sampleSeeds=seeds,stageList=stages,classList=classes,profileList=profiles}={}){
  for(const seed of sampleSeeds)for(const cls of classList){
    const libraries=new Map();
    for(const {index,quality} of stageList){
      if(!libraries.has(index))libraries.set(index,unlock(cls,index,seed));
      const library=libraries.get(index),pool=poolFor(cls,index,quality,seed);
      for(const profile of profileList)yield reportBuild(cls,index,quality,profile,seed,optimize(cls,index,profile,pool,library),pool.draws);
    }
  }
}
export function* synergyRows(){
  // Configuraciones dirigidas de set propio, 4+2, y único+set completo; no se cuentan como optimización del pool.
  for(const cls of classes)for(const index of [13,23]){
    const seed=seeds[0],lib=unlock(cls,index,seed),own=sets.find(s=>s.cls===cls).id,profile='balanced';
    const setItem=(id,slot)=>socketedItem(findSetPiece(context(cls,index,'directed/'+id+'/'+slot),seed,0,id,slot).item);
    const arm=uniques.find(u=>u.cls===cls&&u.slot==='arma'),weapon=socketedItem(findUnique(context(cls,index,'directed/weapon'),seed,0,arm.id).item);
    const pool=poolFor(cls,index,'ordinaria',seed),other=pool.lists.arma.find(i=>!uniqueFor(i.original));if(!other)throw Error('Arma control ausente');
    let assigned=lib;
    for(const powerId of [arm.id,'vigilia','eclipse']){
      const family=cubeFamily(uniques.find(u=>u.id===powerId).slot);
      assigned={...assigned,...cubeTransact(assigned,{type:'assign',id:'directed-assign/'+family,family,powerId})};
    }
    const six=slots.slice(1).map(slot=>setItem(own,slot));
    const plain=slot=>{
      const candidate=pool.lists[slot].find(i=>!uniqueFor(i.original)&&!setFor(i.original));
      if(candidate)return candidate;
      const c=context(cls,index,'directed/plain/'+slot);
      for(let n=0;n<8192;n++){const o=generateLoot(c,seed,n);if(o.slot===slot&&!uniqueFor(o)&&!setFor(o))return socketedItem(o);}
      throw Error('Control sin identidad ausente');
    };
    for(const [kind,equipment] of [['6set+cube',[other,...six]],['4+2set+cube',[other,...six.slice(0,4),...slots.slice(5).map(slot=>setItem('viajero',slot))]],['6set+unique+cube',[weapon,...six]],['2set+unique+cube',[weapon,...six.slice(0,2),...slots.slice(3).map(slot=>plain(slot))]]]){
      yield reportBuild(cls,index,'mixed',profile,seed,{equipment,cube:assigned.cube,economy:assigned.economy,initialScore:null,best:null,evaluations:0},null,kind);
    }
  }
}
const median=xs=>{const s=[...xs].sort((a,b)=>a-b),i=Math.floor(s.length/2);return s.length%2?s[i]:(s[i-1]+s[i])/2;};
// Puerta de aceptación: matriz íntegra, piezas canónicas, capas y presupuesto común.
export function validateRows(rows,{complete=false}={}){
  const require=(ok,reason)=>{if(!ok)throw Error('Auditoría: '+reason);};
  const keys=new Set();
  for(const r of rows){
    const key=[r.kind,r.cls,r.index,r.quality,r.profile,r.seed].join('/');
    require(!keys.has(key),'fila duplicada '+key);keys.add(key);
    require(classes.includes(r.cls)&&profiles.includes(r.profile)&&seeds.includes(r.seed),'contexto');
    require(r.equipment.length===slots.length&&r.equipment.every((i,n)=>i.original.slot===slots[n]),'ranuras');
    const gemIds=new Set(),identities=new Set();
    for(const i of r.equipment){
      verifyLoot(i.original);verifySocketed({...socketedItem(i.original),added:i.added,sockets:i.sockets});
      require(bases.find(b=>b.id===i.original.baseId).classes.includes(r.cls),'clase incompatible');
      require(!identities.has(i.original.id),'objeto duplicado');identities.add(i.original.id);
      require(i.stars===5&&i.sockets.length===i.original.maxSockets,'mejoras incompletas');
      for(const g of i.sockets){
        require(g&&g.rank===(g.kind==='legendary'?100:10)&&!gemIds.has(g.id),'gema inválida');
        gemIds.add(g.id);
      }
      if(r.kind==='optimized')require(i.original.quality===r.quality,'calidad incorrecta');
    }
    require(gemIds.size===15&&r.equipment.flatMap(i=>i.sockets).filter(g=>g.kind==='legendary').length===3,'composición de gemas');
    if(r.kind==='optimized')require(r.bestScore>=r.initialScore&&r.draws<=200000&&r.evaluations>0,'búsqueda');
    const b=r.budget;
    require(b.spent===b.uniqueSpent+b.setSpent+b.cubeSpent&&b.spent<=b.budget&&b.budget===100,'presupuesto');
    for(const compare of [r.offBudget,r.ceilingBudget])require(Object.keys(b).every(k=>b[k]===compare[k]),'reserva condicional');
    for(const m of [...Object.values(r.calibration),...Object.values(r.layer),r.multi,r.lowUptime]){
      require([m.dps,m.health,m.physicalEhp,m.elementalEhp,...Object.values(m.ttk)].every(v=>Number.isFinite(v)&&v>0),'métrica no finita');
      require(Object.values(m.hits).flatMap(Object.values).every(v=>Number.isFinite(v)&&v>=0),'impacto inválido');
    }
    require(r.healing>0&&r.lowUptime.dps<r.layer.full.dps,'escenario alternativo');
  }
  if(complete){
    require(rows.length===350,'cantidad de filas');
    for(const seed of seeds)for(const cls of classes)for(const {index,quality} of stages)for(const profile of profiles)require(keys.has(['optimized',cls,index,quality,profile,seed].join('/')),'falta build');
    for(const cls of classes)for(const index of [13,23])for(const kind of ['6set+cube','4+2set+cube','6set+unique+cube','2set+unique+cube'])require(keys.has([kind,cls,index,'mixed','balanced',seeds[0]].join('/')),'falta sinergia');
  }
  return rows;
}
export function summarize(rows){
  const optimized=rows.filter(r=>r.kind==='optimized'),train=optimized.filter(r=>r.seed===seeds[0]),holdout=optimized.filter(r=>r.seed===seeds[1]);
  const chosen=chooseAnchor(train),a=chosen.anchor;
  const group=(r,anchor)=>({count:r.length,bands:r.filter(x=>x.calibration[anchor].inBands).length,fast:r.filter(x=>x.calibration[anchor].fast).length,slow:r.filter(x=>x.calibration[anchor].slow).length,
    normalSurvives:r.filter(x=>x.calibration[anchor].normalSurvives).length,bossSurvives:r.filter(x=>x.calibration[anchor].bossSurvives).length,medianNormal:median(r.map(x=>x.calibration[anchor].ttk.normal)),medianElite:median(r.map(x=>x.calibration[anchor].ttk.elite)),medianBoss:median(r.map(x=>x.calibration[anchor].ttk.boss)),
    medianDps:median(r.map(x=>x.calibration[anchor].dps)),medianHealth:median(r.map(x=>x.calibration[anchor].health)),medianPhysicalEhp:median(r.map(x=>x.calibration[anchor].physicalEhp)),medianElementalEhp:median(r.map(x=>x.calibration[anchor].elementalEhp)),maxBossHit:Math.max(...r.map(x=>Math.max(x.calibration[anchor].hits.boss.physical,x.calibration[anchor].hits.boss.elemental))),meanDistance:r.reduce((n,x)=>n+x.calibration[anchor].distance,0)/r.length});
  const byStage=stages.map(({index,quality})=>{const r=optimized.filter(x=>x.index===index&&x.quality===quality);return {index,quality,base:group(r,.50),candidate:group(r,a)};});
  const byClass=classes.map(cls=>{const r=optimized.filter(x=>x.cls===cls);return {cls,base:group(r,.50),candidate:group(r,a)};});
  const byProfile=profiles.map(profile=>{const r=optimized.filter(x=>x.profile===profile);return {profile,base:group(r,.50),candidate:group(r,a)};});
  const byQuality=qualities.map(quality=>{
    const r=optimized.filter(x=>x.quality===quality),gain=(from,to,key)=>median(r.map(x=>x.layer[to][key]/x.layer[from][key]-1));
    return {quality,count:r.length,maxDraws:Math.max(...r.map(x=>x.draws)),medianDraws:median(r.map(x=>x.draws)),optimizedImprovement: r.filter(x=>x.bestScore>x.initialScore+1e-12).length,
      gemDps:gain('bare','gemOnly','dps'),starDps:gain('gemOnly','starGem','dps'),conditionalDps:gain('starGem','noCube','dps'),cubeDps:gain('noCube','full','dps'),
      gemEhp:gain('bare','gemOnly','elementalEhp'),starEhp:gain('gemOnly','starGem','elementalEhp'),
      totalDps:gain('bare','full','dps'),totalEhp:gain('bare','full','elementalEhp'),
      minHealing:Math.min(...r.map(x=>x.healing)),maxHealing:Math.max(...r.map(x=>x.healing)),medianUptimeLoss:median(r.map(x=>1-x.lowUptime.dps/x.layer.full.dps)),medianMultiDelta:median(r.map(x=>x.multi.dps/x.layer.full.dps-1))};
  });
  const stress=optimized.filter(x=>x.index<23).map(x=>{
    const m=x.calibration[a],ratio=enemy(70,x.index+1,'normal').health/enemy(70,x.index,'normal').health,damageRatio=enemy(70,x.index+1,'normal').damage/enemy(70,x.index,'normal').damage;
    return {inBands:Object.entries(m.ttk).filter(([k])=>k!=='actBoss').every(([k,v])=>v*ratio>=({normal:1,elite:8,boss:45})[k]&&v*ratio<=({normal:3,elite:20,boss:120})[k]),normalSurvives:Math.max(m.hits.normal.physical,m.hits.normal.elemental)*damageRatio<1,bossSurvives:Math.max(m.hits.boss.physical,m.hits.boss.elemental)*damageRatio<1};
  });
  return {optimized:optimized.length,directed:rows.length-optimized.length,searchEvaluations:optimized.reduce((n,r)=>n+r.evaluations,0),calibration:chosen,train:{base:group(train,.50),candidate:group(train,a)},holdout:{base:group(holdout,.50),candidate:group(holdout,a)},byStage,byClass,byProfile,byQuality,stress:{count:stress.length,bands:stress.filter(x=>x.inBands).length,normalSurvives:stress.filter(x=>x.normalSurvives).length,bossSurvives:stress.filter(x=>x.bossSurvives).length},
    synergy:[...new Set(rows.map(r=>r.kind))].map(kind=>{const r=rows.filter(x=>x.kind===kind);return {kind,count:r.length,maxSpent:Math.max(...r.map(x=>x.budget.spent)),withCube:r.filter(x=>x.budget.cubeSpent>0).length,withSet:r.filter(x=>x.budget.setSpent>0).length,withUnique:r.filter(x=>x.budget.uniqueSpent>0).length,allThree:r.filter(x=>x.budget.uniqueSpent>0&&x.budget.setSpent>0&&x.budget.cubeSpent>0).length,maxDpsGain:Math.max(...r.map(x=>x.layer.full.dps/x.layer.bare.dps-1)),maxConditionalDpsGain:Math.max(...r.map(x=>x.layer.ceiling.dps/x.layer.off.dps-1)),maxEhpGain:Math.max(...r.map(x=>x.layer.full.elementalEhp/x.layer.bare.elementalEhp-1))};})};
}

// Proyección de ingresos: no es una simulación de recompensas por minuto real.
// Costes exactos de forja/taller sobre cada pieza, sin cobrar un segundo precio por los insumos del equipo.
const zero=()=>({gold:0,metal:0,essence:0,shards:0,dust:0});
const add=(out,values,multiplier=1)=>{for(const [k,v] of Object.entries(values)){if(!Object.hasOwn(out,k))throw Error('Moneda fuera de perfil');out[k]+=v*multiplier;}return out;};
export function gemProjection(rank,target=10,count=12){
  if(!Number.isInteger(rank)||rank<1||!Number.isInteger(target)||target>10||target<rank||!Number.isSafeInteger(count)||count<1)throw new RangeError('Rango de gemas inválido');
  let needed=count,gold=0,combinations=0;
  for(let r=target-1;r>=rank;r--){gold+=needed*100*r;combinations+=needed;needed*=3;}
  return {rank,target,count,inputs:needed,combinations,gold};
}
export function legendaryProjection(tier=100,inTime=true,count=3){
  if(!Number.isInteger(tier)||tier<1||tier>100||typeof inTime!=='boolean'||!Number.isSafeInteger(count)||count<1)throw new RangeError('Fisura inválida');
  const total=Array.from({length:100},(_,i)=>rankCost(i)).reduce((a,b)=>a+b,0),gain=Math.floor((10+tier)*(inTime?1.25:1));
  const runs=Math.ceil(total/gain);
  return {tier,inTime,count,xpPerGem:total,xpPerRift:gain,perGem:runs,totalRifts:runs*count};
}
export function projectActivities(cost,gain,seconds){
  if(!(Number.isFinite(seconds)&&seconds>0))throw new RangeError('Duración inválida');
  const ratios=Object.entries(cost).filter(([,v])=>v>0).map(([k,v])=>({k,runs:gain[k]>0?Math.ceil(v/gain[k]):null}));
  if(ratios.some(r=>r.runs===null))return {runs:null,hours:null,bottlenecks:ratios.filter(r=>r.runs===null).map(r=>r.k)};
  const runs=Math.max(0,...ratios.map(r=>r.runs));
  return {runs,hours:runs*seconds/3600,bottlenecks:ratios.filter(r=>r.runs===runs).map(r=>r.k)};
}
export function upgradeCosts(row){
  const context0=context(row.cls,row.index,'economy'),items=row.equipment.map(i=>socketedItem(i.original));
  let shop=workshop({items,loose:[],wallet:fullFunds}),economy=createEconomy(fullStock);
  const costs={stars:zero(),sockets:zero(),fabrications:zero(),extract3:zero(),extraRecipes:zero()};
  let serial=0,added=0;
  for(const item of items){
    const itemId=item.original.id;
    for(let n=0;n<5;n++){
      const command={type:'star',id:'audit-star/'+serial++,itemId};
      const r=economyTransact({shop,economy,context:context0,equipped:[],capacity:120},command);
      add(costs.stars,r.cost);shop=r.shop;economy=r.economy;
    }
    while(shop.items.find(x=>x.original.id===itemId).sockets.length<item.original.maxSockets){
      const r=transact(shop,{type:'add',id:'audit-socket/'+serial++,itemId,method:'materials'});
      add(costs.sockets,r.cost);shop=r.state;added++;
    }
  }
  for(const slot of slots)add(costs.fabrications,economyQuote(economy,shop,{type:'fabricate',slot},context0).cost);
  // Precios G3 obtenidos del sistema mediante tres extracciones y recetas canónicas.
  const lib=unlock(row.cls,row.index,row.seed);
  const candidates=lib.cube.extracted.slice(0,3).map(e=>socketedItem(e.original));
  let state={shop:workshop({items:candidates,loose:[],wallet:fullFunds}),economy:createEconomy(fullStock),cube:createCube(),equipped:[],context:context0,capacity:120};
  for(const item of candidates){
    const r=cubeTransact(state,{type:'extract',id:'audit-cost-extract/'+serial++,itemId:item.original.id});
    add(costs.extract3,r.cost);state={...state,...r};
  }
  const epic=generateLoot(context0,row.seed,0); // Se busca un épico y set de origen elegible, no se alteran metadatos.
  let asc=null,trans=null;
  for(let n=0;n<8192&&(!asc||!trans);n++){
    const o=n===0?epic:generateLoot(context0,row.seed,n);
    if(o.rarity==='épico'&&!asc&&bases.find(b=>b.id===o.baseId).classes.includes(row.cls))asc=socketedItem(o);
    if(!trans&&setFor(o))trans=socketedItem(o);
  }
  if(!asc||!trans)throw Error('Insumo de receta ausente');
  state={...state,shop:workshop({...state.shop,items:[asc,trans]})};
  for(const cmd of [{type:'ascend',itemId:asc.original.id},{type:'transmute',itemId:trans.original.id,slot:slots.slice(1).find(s=>s!==trans.original.slot)},{type:'distill'}]){
    const r=cubeTransact(state,{...cmd,id:'audit-cost-recipe/'+serial++,seed:row.seed});
    add(costs.extraRecipes,r.cost);add(costs.extraRecipes,r.gain,-1);state={...state,...r};
  }
  const bundle=zero();for(const k of ['stars','sockets','fabrications','extract3','extraRecipes'])add(bundle,costs[k]);
  const fromRank8=gemProjection(8),fromRank5=gemProjection(5),fromRank1=gemProjection(1),legendary=legendaryProjection();
  add(bundle,{gold:fromRank8.gold});
  return {costs,added,bundle,ordinary:[fromRank1,fromRank5,fromRank8],legendary};
}
export function economicRows(rows){
  return rows.filter(r=>r.kind==='optimized'&&r.profile==='balanced'&&r.seed===seeds[0]).map(row=>{
    const {ttk}=row.layer.full,upgrade=upgradeCosts(row);
    const routes=[['normal',ttk.normal+4],['élite',ttk.elite+10],['jefe',ttk.boss+30],['fisura',10*ttk.normal+3*ttk.elite+ttk.boss+90]];
    return {cls:row.cls,index:row.index,quality:row.quality,...upgrade,routes:routes.map(([source,seconds])=>{
      const gain=incomeQuote(context(row.cls,row.index,'economy/'+source,source));
      const resources=projectActivities(upgrade.bundle,gain,seconds);
      const joint=source==='fisura'&&resources.runs!==null?Math.max(resources.runs,upgrade.legendary.totalRifts):null;
      return {source,seconds,gain,resources,combinedRifts:joint,combinedHours:joint===null?null:joint*seconds/3600};
    })};
  });
}
export function economySummary(rows){
  return stages.map(({index,quality})=>{
    const r=rows.filter(x=>x.index===index&&x.quality===quality),rift=r.map(x=>x.routes.find(route=>route.source==='fisura'));
    return {index,quality,count:r.length,medianGold:median(r.map(x=>x.bundle.gold)),minRifts:Math.min(...rift.map(x=>x.combinedRifts)),maxRifts:Math.max(...rift.map(x=>x.combinedRifts)),medianHours:median(rift.map(x=>x.combinedHours)),bottlenecks:[...new Set(rift.flatMap(x=>x.resources.bottlenecks))]};
  });
}
export function campaignRows(){
  const rows=[];
  for(const seed of seeds)for(const cls of classes)for(const [level,index] of [[1,0],[20,0],[35,1],[50,2],[69,3]]){
    const c=lootContext({...context(cls,index,'campaign/'+level+'/'+cls),encounterLevel:level,playerLevel:level,unlockedTorment:0,highestRift:0});
    const equipment=[],target=level===1?['arma']:slots;
    for(const slot of target){
      const pool=[];
      for(let n=0;n<1500&&pool.length<6;n++){
        const o=generateLoot(c,seed,n);
        if(o.slot===slot&&bases.find(b=>b.id===o.baseId).classes.includes(cls))pool.push(o);
      }
      if(!pool.length)throw Error('Campaña sin base');
      pool.sort((a,b)=>scoreItem(b,cls,'balanced')-scoreItem(a,cls,'balanced'));
      equipment.push(socketedItem(pool[0]));
    }
    const prepared=prepareAudit({cls,level,equipment},createEconomy(),createCube(),{});
    rows.push({cls,level,index,seed,calibration:Object.fromEntries(anchors.map(a=>[a,measureStats(auditStats(prepared,a),level,index,level===1?{mode:'basic',uptime:1}:{})]))});
  }
  return rows;
}
export function campaignSummary(rows,anchor){
  return [...new Set(rows.map(r=>r.level))].map(level=>{
    const r=rows.filter(x=>x.level===level),metrics=a=>({bands:r.filter(x=>x.calibration[a].inBands).length,normalSurvives:r.filter(x=>x.calibration[a].normalSurvives).length,medianNormal:median(r.map(x=>x.calibration[a].ttk.normal)),maxBossHit:Math.max(...r.map(x=>Math.max(x.calibration[a].hits.boss.physical,x.calibration[a].hits.boss.elemental)))});
    return {level,count:r.length,base:metrics(.50),candidate:metrics(anchor)};
  });
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
  const mode=process.argv[2]??'summary';
  if(!['summary','rows','economy','report','campaign'].includes(mode))throw new RangeError('Usar summary, rows, economy, campaign o report');
  if(mode==='campaign'){process.stdout.write(JSON.stringify(campaignRows(),null,2)+'\n');process.exit(0);}
  const rows=validateRows(process.argv[3]?JSON.parse(readFileSync(process.argv[3],'utf8')):[...buildRows(),...synergyRows()],{complete:true});
  const economic=mode==='economy'||mode==='report'?economicRows(rows):null;
  const result=mode==='rows'?rows:mode==='summary'?summarize(rows):mode==='economy'?economic:{summary:summarize(rows),economy:economySummary(economic),economic,campaign:campaignSummary(campaignRows(),summarize(rows).calibration.anchor)};
  process.stdout.write(JSON.stringify(result,null,2)+'\n');
}
