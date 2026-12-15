// Executed against the exact browser source commit; no copied formulas.
import {referencePower,difficulty,itemBudget,levelXp,paragonXp,paragonBonus} from '../../../js/balance-v2/core.mjs';
import {enemy,encounterXp,archetypeNames,attack,defense} from '../../../js/balance-v2/encounters.mjs';
import {bases,generateLoot,rarityProbabilities,ancestralProbability} from '../../../js/balance-v2/loot.mjs';
const write=(kind, data)=>console.log(JSON.stringify({kind,...data}));
write('catalog',{expected:bases});
for(let level=1;level<=70;level++){
  write('power',{level,expected:referencePower(level)});
  if(level<70)write('levelXp',{level,expected:levelXp(level)});
  for(let index=0;index<24;index++)for(const archetype of archetypeNames){
    const expected=enemy(level,index,archetype);
    const players=[level,Math.min(70,level+3),Math.min(70,level+9),Math.min(70,level+15)];
    write('enemy',{level,index,archetype,expected,players,xp:players.map(p=>encounterXp(expected,p))});
  }
  for(const scale of [0,1,4]){
    const input={level,physical:level*5+1,elemental:level*3,armor:level*scale*10,resistance:level*scale*7,
      reduction:scale*.05,block:scale*.07,dodge:scale*.05,shield:scale*level,health:level*20+130};
    write('defense',{input,expected:defense(input)});
    const offensive={weapon:level*2,flat:scale*level,coefficient:1+scale*.5,mainStat:level*10,
      additive:scale*.1,special:1+scale*.1,critChance:scale*.15,critExtra:scale*.5,attacksPerSecond:1+scale*.5,hitsPerAttack:1+scale};
    write('attack',{input:offensive,expected:attack(offensive)});
  }
}
for(let index=0;index<24;index++)write('difficulty',{index,expected:difficulty(index)});
for(let level=1;level<=130;level++)write('budget',{level,expected:itemBudget(level)});
for(const rank of [0,1,10,100,1000,10000,100000]) {
  write('paragonXp',{rank,expected:paragonXp(rank)});
  for(const category of ['ofensiva','defensiva','utilidad','dominio'])write('bonus',{rank,category,expected:paragonBonus(category,rank)});
}
const classes=['guerrero','cazador','arcanista','paladín','asesino','nigromante','monje'];
for(const cls of classes)for(const seed of [0,42,0xffffffff]){
  for(let index=0;index<24;index++)for(const level of index<4?[1,19,20,44,45,70]:[70]){
    const c={encounterId:'balance-audit',rewardId:`audit/${cls}/${seed}/${index}/${level}`,source:index>=4?'fisura-extrema':'normal',
      encounterLevel:level,playerLevel:level,difficultyIndex:index,cls,unlockedTorment:Math.max(0,index-3),highestRift:index>=8?25:0};
    // Godot's wire format also stores the allocation map. Derive it from the
    // independently generated JS affixes; compare every field, not a subset.
    const item=generateLoot(c,seed);
    const expected={...item,allocation:Object.fromEntries(item.affixes.map(a=>[a.stat,a.points]))};
    write('loot',{context:c,seed,expected,probabilities:rarityProbabilities(c),ancestral:ancestralProbability(c)});
  }
}
