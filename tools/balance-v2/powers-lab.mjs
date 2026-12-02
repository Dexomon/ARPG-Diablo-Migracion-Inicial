import { pathToFileURL } from 'node:url';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { bases, lootContext, generateLoot } from '../../js/balance-v2/loot.mjs';
import { uniqueFor, evaluatePoweredCharacter, powerConditions } from '../../js/balance-v2/powers.mjs';
import { socketedItem } from '../../js/balance-v2/gems.mjs';
import { createEconomy, evaluateEconomicCharacter } from '../../js/balance-v2/economy.mjs';
import { simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { enemy } from '../../js/balance-v2/encounters.mjs';
const classes=Object.keys(mainAttribute), stages=[3,4,8,13,18,23];
const ctx=(index,cls,rewardId)=>lootContext({encounterId:'lab',rewardId,source:'normal',encounterLevel:70,difficultyIndex:index,cls,playerLevel:70,unlockedTorment:20,highestRift:100});
export function frequencies(n=10000){
  if(!Number.isSafeInteger(n)||n<1||n>1000000)throw new RangeError('Muestra inválida');
  return [3,8,13,23].map(index=>{
    let eligible=0,unique=0,ancestral=0,primordial=0;
    const c=ctx(index,'guerrero','power-frequency/'+index);
    for(let i=0;i<n;i++){const o=generateLoot(c,20261202,i),p=uniqueFor(o);eligible+=Number(['legendario','mítico'].includes(o.rarity));if(p){unique++;ancestral+=Number(o.quality==='ancestral');primordial+=Number(o.quality==='primordial');}}
    return {index,n,eligible,unique,ancestral,primordial,conditional:unique/eligible};
  });
}
export function rows(){
  const result=[],e=createEconomy(),all=Object.fromEntries(powerConditions.map(k=>[k,true]));
  for(const index of stages)for(const cls of classes)for(let run=0;run<10;run++){
    const c=ctx(index,cls,`build/${index}/${cls}/${run}`),slots=new Map();let draws=0;
    while(slots.size<7&&draws<500){const it=generateLoot(c,20261202,draws++);if(bases.find(b=>b.id===it.baseId).classes.includes(cls)&&!slots.has(it.slot))slots.set(it.slot,socketedItem(it));}
    if(slots.size!==7)throw Error('Muestra incompleta');
    const char={cls,level:70,equipment:[...slots.values()]},base=evaluateEconomicCharacter(char,e),off=evaluatePoweredCharacter(char,e),on=evaluatePoweredCharacter(char,e,all);
    const dps=[base,off,on].map(r=>simulateRotation(r.stats).dps),health=[base,off,on].map(r=>r.stats.derived.maxHealth),target=enemy(70,index,'normal');
    result.push({index,cls,run,dps,health,ttk:dps.map(d=>target.health/d),gain:dps[2]/dps[0]-1,spent:on.powers.spent,unique:on.powers.effects.length,active:on.powers.modifiers.length});
  }return result;
}
const median=values=>{const s=[...values].sort((a,b)=>a-b),i=Math.floor(s.length/2);return s.length%2?s[i]:(s[i-1]+s[i])/2;};
export function summary(data=rows()){
  return stages.map(index=>{const r=data.filter(x=>x.index===index);return {index,count:r.length,medianTtk:[0,1,2].map(i=>median(r.map(x=>x.ttk[i]))),meanGain:r.reduce((a,x)=>a+x.gain,0)/r.length,maxGain:Math.max(...r.map(x=>x.gain)),withUnique:r.filter(x=>x.unique>0).length,active:r.filter(x=>x.active>0).length,maxSpent:Math.max(...r.map(x=>x.spent))};});
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){const mode=process.argv[2]??'summary';if(!['summary','rows','frequencies'].includes(mode))throw new RangeError('Usar summary, rows o frequencies');process.stdout.write(JSON.stringify(mode==='summary'?summary():mode==='rows'?rows():frequencies(),null,2)+'\n');}
