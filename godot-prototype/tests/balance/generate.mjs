// Run from any working directory. Each line is one independently replayable case.
import * as c from '../../../js/balance-v2/core.mjs';
import * as e from '../../../js/balance-v2/encounters.mjs';
import {evaluateCalibrated,simulateRotation} from '../../../js/balance-v2/calibration.mjs';
import {mainAttribute} from '../../../js/balance-v2/character.mjs';
import {writeFileSync} from 'node:fs';

import {piece,pieceBudget,slots} from '../../../js/balance-v2/equipment.mjs';

const rows = [];
function add(op,args,expected) { rows.push(JSON.stringify({op,args,expected})); }
for(let l=1;l<=70;l++){
  add('reference_power',[l],c.referencePower(l));
  add('xp_unit',[l],c.xpUnit(l));
  if(l<70) add('level_xp',[l],c.levelXp(l));
}
for(let i=1;i<=130;i++) add('budget',[i],c.itemBudget(i));
for(let i=0;i<24;i++){
  add('difficulty',[i],c.difficulty(i));
  for(const [j,type] of e.archetypeNames.entries()){
    const l=[1,10,20,35,50,60,70][(j+i)%7];
    const mob=e.enemy(l,i,type);
    add('enemy',[l,i,type],mob);
    add('reward',[mob,70,1.25],e.encounterXp(mob,70,1.25));
    const atk={weapon:c.referencePower(l).dps,mainStat:l,additive:.2,critChance:.6,critExtra:2,hitsPerAttack:4,attacksPerSecond:3};
    const damage=e.attack(atk);
    add('attack',[atk],damage);
    add('ttk',[mob.health,damage.dps],mob.health/damage.dps);
    const def={level:l,physical:mob.damage*.7,elemental:mob.damage*.3,armor:l*10,resistance:l*5,block:.3,dodge:.25,reduction:.25,shield:50,health:c.referencePower(l).health};
    add('defense',[def],e.defense(def));
  }
}
for(const n of [0,1,99,100,101,1000000,Number.MAX_SAFE_INTEGER]){
  add('paragon_xp',[n],c.paragonXp(n));
  for(const b of ['ofensiva','defensiva','utilidad','dominio']) add('bonus',[b,n],c.paragonBonus(b,n));
}
for(const cls of Object.keys(mainAttribute)) for(const level of [1,35,70]){
  const modifiers=[{id:'test/weapon',source:'fixture',category:'test',stat:'weapon',value:20}];
  const paragon={ofensiva:100,defensiva:19,utilidad:1,dominio:400};
  const {raw,effective}=evaluateCalibrated({cls,level,modifiers,paragon},{},{baseAPS:1.4});
  add('evaluate',[cls,level,modifiers,paragon,1.4],{raw,effective});
  for (const mode of ['basic','main','mixed','multi']) add('simulate',[effective,mode,120,0.9],simulateRotation({effective},{mode}));
}
for (const slot of slots) {
  for (const rarity of ['común','poco común','épico','legendario','mítico'])
    add('piece_budget',[slot,rarity],pieceBudget(slot,rarity));
  for (const ilvl of [1,70,71,130]) {
    const item=piece({slot,ilvl,rarity:'común',id:'test',allocation:{}});
    const result=evaluateCalibrated({cls:'guerrero',level:70,equipment:[item]}, {}, {baseAPS:1.4});
    const base={weapon:0,health:0,armor:0,resistance:0};
    for (const mod of result.breakdown.filter(m=>m.source==='test')) base[mod.stat]=mod.value;
    add('base_stats',[slot,ilvl,1.4],base);
  }
}
writeFileSync(new URL('oracle.jsonl',import.meta.url),rows.join('\n')+'\n');
