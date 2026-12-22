// stdout is a replayable JSONL oracle. No production module is changed.
import {bases,generateLoot,rarityProbabilities,verifyLoot} from '../../../js/balance-v2/loot.mjs';
const classes=bases.at(-1).classes;
function emit(context,seed,ordinal) {
  const item=generateLoot(context,seed,ordinal);
  verifyLoot(item);
  console.log(JSON.stringify({context,seed,ordinal,item,probabilities:rarityProbabilities(context)}));
}
console.log(JSON.stringify(bases));
const common={encounterId:'bosque/🔥"\\\n',rewardId:'premio-e\u0301\u2028',source:'normal',encounterLevel:70,
  difficultyIndex:23,playerLevel:70,unlockedTorment:20,highestRift:100,cls:'monje'};
for(const cls of classes) for(let d=0;d<24;d++) for(let i=0;i<8;i++){
  const source=['normal','élite','minijefe','jefe','contrato','alijo','fisura','fisura-extrema'][i];
  emit({...common,cls,difficultyIndex:d,source},i%2?0xffffffff:0,i===7?0xffffffff:i);
}
for(const l of [1,19,20,44,45,69,70]){
  emit({...common,encounterLevel:l,playerLevel:l,difficultyIndex:3,rewardId:'🚪'.repeat(64)},42,l);
}
for(const highestRift of [24,25]) emit({...common,highestRift,difficultyIndex:8},42,33);
const found=new Set();
for(let i=0;found.size<3&&i<10000;i++){
  const item=generateLoot(common,42,i);
  if(!found.has(item.quality)){emit(common,42,i);found.add(item.quality);}
}
if(found.size!==3)throw Error('Falta una calidad');
// Ensure the matrix is not accidentally exercising only a few slot rolls.
const seenBases=new Set(), seenSockets=new Set(), seenRarities=new Set();
for(let i=0;i<20000;i++){
  const context={...common,cls:classes[i%7]};
  const item=generateLoot(context,2026,i);
  if(!seenBases.has(item.baseId)||!seenSockets.has(item.naturalSockets)||!seenRarities.has(item.rarity)){
    emit(context,2026,i);
    seenBases.add(item.baseId);seenSockets.add(item.naturalSockets);seenRarities.add(item.rarity);
  }
  if(seenBases.size===17&&seenSockets.size===4&&seenRarities.size===5)break;
}
if(seenBases.size!==17||seenSockets.size!==4||seenRarities.size!==5)throw Error('Cobertura incompleta');
const campaign={...common,difficultyIndex:0,encounterId:'e\b\f\r\t/🪙',rewardId:'\u0001\\\\'};
delete campaign.unlockedTorment;
delete campaign.highestRift;
emit(campaign,1,0);
