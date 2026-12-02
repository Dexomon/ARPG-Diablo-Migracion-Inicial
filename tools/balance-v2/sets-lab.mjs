import { pathToFileURL } from 'node:url';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { generateLoot, lootContext } from '../../js/balance-v2/loot.mjs';
import { uniqueFor, findUnique, evaluatePoweredCharacter, powerConditions } from '../../js/balance-v2/powers.mjs';
import { sets, setFor, setSlots, findSetPiece, evaluateSetCharacter } from '../../js/balance-v2/sets.mjs';
import { createEconomy } from '../../js/balance-v2/economy.mjs';
import { socketedItem } from '../../js/balance-v2/gems.mjs';
import { simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { enemy, defense } from '../../js/balance-v2/encounters.mjs';

const classes=Object.keys(mainAttribute), all=Object.fromEntries(powerConditions.map(k=>[k,true]));
const context=(cls,d,rewardId)=>lootContext({encounterId:'sets-lab',rewardId,source:'normal',encounterLevel:70,playerLevel:70,cls,difficultyIndex:d,unlockedTorment:20,highestRift:100});
const seed=20261202;
export function frequencies(n=10000){
  if(!Number.isSafeInteger(n)||n<1||n>1000000)throw new RangeError('Muestra inválida');
  return [3,8,13,23].map(index=>{
    let eligible=0,unique=0,setEligible=0,pieces=0,classPieces=0,ancestral=0,primordial=0;
    const catalog=Object.fromEntries(sets.map(s=>[s.id,0])),contexts=classes.map(cls=>context(cls,index,'frequency/'+index+'/'+cls));
    for(let i=0;i<n;i++){
      const o=generateLoot(contexts[i%7],seed,i),p=uniqueFor(o),s=setFor(o);
      if(['legendario','mítico'].includes(o.rarity)){eligible++;if(!p&&setSlots.includes(o.slot))setEligible++;}
      if(p)unique++;
      if(s){pieces++;catalog[s.setId]++;classPieces+=Number(!!s.cls);ancestral+=Number(o.quality==='ancestral');primordial+=Number(o.quality==='primordial');}
    }
    return {index,n,eligible,unique,setEligible,pieces,classPieces,ancestral,primordial,catalog,conditional:pieces/setEligible};
  });
}
const getSet=(cls,index,id,slot)=>socketedItem(findSetPiece(context(cls,index,'set/'+id+'/'+slot),seed,0,id,slot).item);
const getUnique=(cls,index,id)=>socketedItem(findUnique(context(cls,index,'unique/'+id),seed,0,id).item);
const weapons={guerrero:'juramento',cazador:'lucero',arcanista:'constelacion','paladín':'aurora',asesino:'velo',nigromante:'cenotafio',monje:'loto'};
function measure(char,index,shape){
  const economy=createEconomy(),base=evaluatePoweredCharacter(char,economy,all),off=evaluateSetCharacter(char,economy),on=evaluateSetCharacter(char,economy,all);
  const values=r=>{
    const e=r.stats.effective,dps=simulateRotation(r.stats).dps,foe=enemy(70,index,'normal');
    const ehp=type=>defense({level:70,[type]:foe.damage,armor:e.armor,resistance:e.resistance,reduction:e.reduction,block:e.block,dodge:e.dodge,health:e.health}).effectiveHealth;
    return {dps,health:e.health,physicalEhp:ehp('physical'),elementalEhp:ehp('elemental'),ttk:foe.health/dps};
  };
  return {cls:char.cls,index,shape,groups:on.sets.map(g=>({id:g.id,pieces:g.pieces,status:g.bonuses.map(b=>b.status)})),
    budget:on.gearBudget,offBudget:off.gearBudget,base:values(base),off:values(off),on:values(on)};
}
export function builds(){
  const rows=[];
  for(const index of [13,23])for(const cls of classes){
    const weapon=getUnique(cls,index,weapons[cls]),own=sets.find(s=>s.cls===cls);
    for(const s of sets.filter(s=>!s.cls||s.cls===cls)){
      const equipment=[weapon,...setSlots.map(slot=>getSet(cls,index,s.id,slot))];
      rows.push(measure({cls,level:70,equipment},index,'6+arma única'));
      // Mismas piezas de set que la build completa; sustituir dos por únicos.
      const mixed=[weapon,...equipment.slice(1,5),getUnique(cls,index,'resonancia'),getUnique(cls,index,'eclipse')];
      rows.push(measure({cls,level:70,equipment:mixed},index,'4+3 únicos'));
    }
    const groups=[own.id,'viajero','astros'];
    rows.push(measure({cls,level:70,equipment:[weapon,...setSlots.map((slot,i)=>getSet(cls,index,groups[Math.floor(i/2)],slot))]},index,'2+2+2+arma única'));
  }
  return rows;
}
export function summary(rows=builds()){
  return [...new Set(rows.map(r=>r.shape))].map(shape=>{
    const group=rows.filter(r=>r.shape===shape), gains=group.map(r=>r.on.dps/r.base.dps-1);
    return {shape,count:group.length,minSpent:Math.min(...group.map(r=>r.budget.spent)),maxSpent:Math.max(...group.map(r=>r.budget.spent)),
      active:group.reduce((n,r)=>n+r.groups.flatMap(g=>g.status).filter(s=>s==='active').length,0),
      blocked:group.reduce((n,r)=>n+r.groups.flatMap(g=>g.status).filter(s=>s==='budget').length,0),
      meanDpsGain:gains.reduce((a,b)=>a+b,0)/gains.length,maxDpsGain:Math.max(...gains),
      maxPhysicalGain:Math.max(...group.map(r=>r.on.physicalEhp/r.base.physicalEhp-1)),maxElementalGain:Math.max(...group.map(r=>r.on.elementalEhp/r.base.elementalEhp-1))};
  });
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
  const mode=process.argv[2]??'summary';
  if(!['summary','builds','frequencies'].includes(mode))throw new RangeError('Usar summary, builds o frequencies');
  process.stdout.write(JSON.stringify(mode==='summary'?summary():mode==='builds'?builds():frequencies(),null,2)+'\n');
}
