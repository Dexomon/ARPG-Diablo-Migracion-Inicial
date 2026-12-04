// Run from any cwd; JS modules remain the oracle, never edited by this port.
import { writeFileSync } from 'node:fs';
import { rarityProbabilities, ancestralProbability } from '../../js/balance-v2/loot.mjs';
const classes=['guerrero','cazador','arcanista','paladín','asesino','nigromante','monje'];
const cases=[];
function add(cls, level, difficultyIndex, highestRift, unlockedTorment, encounterLevel=level) {
 const context={encounterId:'fixture',rewardId:'odds',source:'jefe',encounterLevel,difficultyIndex,cls,playerLevel:level,unlockedTorment,highestRift};
 let expected=null;
 try { expected={probabilities:rarityProbabilities(context),ancestral:ancestralProbability(context)}; } catch {}
 cases.push({context,expected});
}
for (const cls of classes){
 for(const difficulty of [0,1,2,3])for(const level of [1,19,20,44,45,69,70])add(cls,level,difficulty,0,0);
 for(let d=4;d<=23;d++)for(const rift of [24,25])add(cls,70,d,rift,d-3);
 add(cls,69,4,25,1);add(cls,70,8,25,4);add(cls,70,4,25,1,69);
}
writeFileSync(new URL('../tests/fixtures/loot-odds.json',import.meta.url),JSON.stringify(cases)+'\n');
console.log(cases.length+' cases');
