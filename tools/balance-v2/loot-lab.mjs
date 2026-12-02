import { pathToFileURL } from 'node:url';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { enemy, defense } from '../../js/balance-v2/encounters.mjs';
import { simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { bases, lootContext, generateLoot, rarityProbabilities, ancestralProbability, evaluateLootCharacter, itemLevelCap } from '../../js/balance-v2/loot.mjs';
const classes=Object.keys(mainAttribute);
const context=(index,cls='guerrero',rewardId='sample',level=70)=>lootContext({encounterId:'lab',rewardId,source:'normal',encounterLevel:level,difficultyIndex:index,cls,playerLevel:level,unlockedTorment:20,highestRift:100});
export function frequencies(n=50000) {
  if(!Number.isSafeInteger(n)||n<1||n>1000000)throw new RangeError('Muestra inválida');
  return [3,8,13,23].map(index=>{
    const c=context(index), expected=rarityProbabilities(c), observed=Object.fromEntries(Object.keys(expected).map(k=>[k,0]));
    let smart=0, eligible=0, ancestral=0, ilvl=0, weapon=0, compatible=0, spent=0, affixed=0;
    const natural={arma:[0,0],pecho:[0,0,0,0]};
    for(let i=0;i<n;i++){
      const it=generateLoot(c,20261201,i); observed[it.quality==='primordial'?'primordial':it.rarity]++;
      smart+=Number(it.smart);ilvl+=it.ilvl;
      if(it.affixes.length){spent+=it.spent/it.budget;affixed++;}
      if(it.slot==='arma'){weapon++;compatible+=Number(bases.find(b=>b.id===it.baseId).classes.includes(c.cls));}
      if(Object.hasOwn(natural,it.slot))natural[it.slot][it.naturalSockets]++;
      if(it.quality!=='primordial'&&['legendario','mítico'].includes(it.rarity)){eligible++;ancestral+=Number(it.quality==='ancestral');}
    }
    return {index,n,expected,observed,smart,eligible,ancestral,expectedAncestral:ancestralProbability(c),meanItemLevel:ilvl/n,
      weapon,compatible,natural,meanSpentAmongAffixed:spent/affixed};
  });
}
export function loadouts() {
  const rows=[];
  for(const index of [3,4,8,13,18,23])for(const cls of classes)for(let run=0;run<10;run++){
    const c=context(index,cls,`build/${index}/${cls}/${run}`), slots=new Map();let draws=0;
    while(slots.size<7&&draws<500){
      const it=generateLoot(c,20261202,draws++);
      if(bases.find(b=>b.id===it.baseId).classes.includes(cls)&&!slots.has(it.slot))slots.set(it.slot,it);
    }
    if(slots.size!==7)throw Error('Muestra incompleta');
    const equipment=[...slots.values()], stats=evaluateLootCharacter({cls,level:70,equipment});
    const rot=simulateRotation(stats), target=enemy(70,index,'normal'), s=stats.effective;
    const p=defense({level:70,physical:target.damage,armor:s.armor,resistance:s.resistance,reduction:s.reduction,block:s.block,dodge:s.dodge,health:s.health});
    const e=defense({level:70,elemental:target.damage,armor:s.armor,resistance:s.resistance,reduction:s.reduction,block:s.block,dodge:s.dodge,health:s.health});
    const normal=target.health/rot.dps, elite=enemy(70,index,'élite').health/rot.dps, boss=enemy(70,index,'jefe').health/rot.dps;
    rows.push({index,cls,run,draws,cap:itemLevelCap(c),meanItemLevel:equipment.reduce((t,i)=>t+i.ilvl,0)/7,dps:rot.dps,health:s.health,normal,elite,boss,
      inBands:normal>=1&&normal<=3&&elite>=8&&elite<=20&&boss>=45&&boss<=120,survives:p.normalLoss<s.health&&e.normalLoss<s.health});
  }
  return rows;
}
export function summarize(rows=loadouts()){
  return [3,4,8,13,18,23].map(index=>{
    const r=rows.filter(x=>x.index===index), times=r.map(x=>x.normal).sort((a,b)=>a-b);
    return {index,count:r.length,medianNormal:(times[34]+times[35])/2,inBands:r.filter(x=>x.inBands).length,survives:r.filter(x=>x.survives).length};
  });
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
  const mode=process.argv[2]??'frequencies';
  const result=mode==='frequencies'?frequencies():mode==='loadouts'?loadouts():mode==='summary'?summarize():null;
  if(!result)throw new RangeError('Usar frequencies, loadouts o summary');
  process.stdout.write(JSON.stringify(result,null,2)+'\n');
}
