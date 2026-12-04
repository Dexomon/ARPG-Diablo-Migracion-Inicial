// Oracle of complete equipped profiles. Use exact JS generator and evaluator.
import { writeFileSync } from 'node:fs';
import { bases, generateLoot, evaluateLootCharacter } from '../../js/balance-v2/loot.mjs';
const slots = ['arma','casco','pecho','guantes','botas','anillo','amuleto'];
const rows = [];
for (const cls of bases.at(-1).classes) {
  for (const [level,difficultyIndex] of [[1,0],[20,3],[70,0],[70,23]]) {
    const requests = [], equipment = [];
    const context = { encounterId: 'equipment-parity', rewardId: cls + ':' + level + ':' + difficultyIndex,
      source:'normal', cls, encounterLevel:level, playerLevel:level, difficultyIndex, unlockedTorment:20, highestRift:100 };
    for (let ordinal = 0; ordinal < 10000 && equipment.length < slots.length; ordinal++) {
      const seed = 582;
      const item = generateLoot(context,seed,ordinal);
      if (equipment.some(p=>p.slot===item.slot) || item.requiredLevel>level ||
          !bases.find(b=>b.id===item.baseId).classes.includes(cls)) continue;
      equipment.push(item);
      requests.push({context,seed,ordinal});
    }
    if (equipment.length !== 7) throw new Error('Incomplete build');
    const {raw,effective} = evaluateLootCharacter({cls,level,equipment});
    rows.push({cls,level,requests,raw,effective});
  }
}
writeFileSync(new URL('../tests/fixtures/equipment-reference.json',import.meta.url), JSON.stringify(rows)+'\n');
