import { pathToFileURL } from 'node:url';
import { mainAttribute } from '../../js/balance-v2/character.mjs';
import { enemy, defense } from '../../js/balance-v2/encounters.mjs';
import { simulateRotation } from '../../js/balance-v2/calibration.mjs';
import { bases, lootContext, generateLoot } from '../../js/balance-v2/loot.mjs';
import { socketedItem, gem, evaluateGemCharacter } from '../../js/balance-v2/gems.mjs';
const stages=[3,4,8,13,18,23], profiles=['none','natural5','offense10','defense10','mixed100','mixed100Active'];
function loadout(index,cls,run){
  const c=lootContext({encounterId:'lab',rewardId:`build/${index}/${cls}/${run}`,source:'normal',encounterLevel:70,difficultyIndex:index,cls,playerLevel:70,unlockedTorment:20,highestRift:100});
  const slots=new Map();let draws=0;
  while(slots.size<7&&draws<500){const it=generateLoot(c,20261202,draws++);if(bases.find(b=>b.id===it.baseId).classes.includes(cls)&&!slots.has(it.slot))slots.set(it.slot,it);}
  if(slots.size!==7)throw Error('Muestra incompleta');return [...slots.values()];
}
// Configuraciones contrafactuales; no representan la compra ni disponibilidad de las gemas.
function fill(items,profile){
  return items.map(original=>{
    const i=socketedItem(original), full=profile!=='none'&&profile!=='natural5', n=full?original.maxSockets:i.sockets.length;
    const sockets=Array.from({length:n},(_,j)=>{
      if(profile==='none')return null;
      const id=original.id+'/gem/'+j;
      const legend=profile.startsWith('mixed100')&&j===0?({arma:'abismo',pecho:'coloso',anillo:'pulso'})[original.slot]:null;
      if(legend)return gem({id,kind:'legendary',type:legend,rank:100});
      const defensive=profile==='defense10'||(profile.startsWith('mixed100')&&['pecho','casco'].includes(original.slot));
      const type=defensive?(['pecho','casco'].includes(original.slot)?'zafiro':'diamante'):'rubi';
      return gem({id,kind:'ordinary',type,rank:profile==='natural5'?5:10});
    });return {...i,added:n-original.naturalSockets,sockets};
  });
}
export function rows(){
  const result=[];
  for(const index of stages)for(const cls of Object.keys(mainAttribute))for(let run=0;run<10;run++){
    const items=loadout(index,cls,run), target=enemy(70,index,'normal');let base;
    for(const profile of profiles){
      const equipment=fill(items,profile), {stats}=evaluateGemCharacter({cls,level:70,equipment},{area:profile==='mixed100Active'});
      const s=stats.effective, dps=simulateRotation(stats).dps, normal=target.health/dps, elite=enemy(70,index,'élite').health/dps,boss=enemy(70,index,'jefe').health/dps;
      if(profile==='none')base=dps;
      const defenseFor=component=>defense({level:70,[component]:target.damage,armor:s.armor,resistance:s.resistance,reduction:s.reduction,block:s.block,dodge:s.dodge,health:s.health}).normalLoss;
      result.push({index,cls,run,profile,dps,health:s.health,normal,elite,boss,gain:dps/base-1,inBands:normal>=1&&normal<=3&&elite>=8&&elite<=20&&boss>=45&&boss<=120,survives:Math.max(defenseFor('physical'),defenseFor('elemental'))<s.health});
    }
  }return result;
}
const median=a=>{const s=[...a].sort((x,y)=>x-y), i=Math.floor(s.length/2);return s.length%2?s[i]:(s[i-1]+s[i])/2;};
export function summary(data=rows()){
  return stages.flatMap(index=>profiles.map(profile=>{
    const r=data.filter(x=>x.index===index&&x.profile===profile);
    return {index,profile,count:r.length,medianNormal:median(r.map(x=>x.normal)),medianGain:median(r.map(x=>x.gain)),inBands:r.filter(x=>x.inBands).length,survives:r.filter(x=>x.survives).length};
  }));
}
if(process.argv[1]&&import.meta.url===pathToFileURL(process.argv[1]).href){
  const mode=process.argv[2]??'summary';if(!['summary','rows'].includes(mode))throw RangeError('Usar summary o rows');
  process.stdout.write(JSON.stringify(mode==='summary'?summary():rows(),null,2)+'\n');
}
