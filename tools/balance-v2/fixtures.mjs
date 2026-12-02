import { innateAttributes, mainAttribute } from '../../js/balance-v2/character.mjs';
import { piece, pieceBudget, slots } from '../../js/balance-v2/equipment.mjs';

const stages = [
  ['inicial', 1, 0, 1, 'común'], ['campaña', 35, 1, 35, 'poco común'],
  ['básico 70', 70, 2, 70, 'épico'], ['Maestro', 70, 3, 70, 'legendario'],
  ['TV', 70, 8, 85, 'legendario'], ['TX', 70, 13, 100, 'legendario'],
  ['TXV', 70, 18, 115, 'mítico'], ['TXX', 70, 23, 130, 'mítico'],
];
// Dos destinos por ranura. En cada perfil cambia la fracción del presupuesto que recibe cada uno.
const purchases = {
  arma: ['additive', 'vit'], casco: ['main', 'resistance'], pecho: ['main', 'armor'],
  guantes: ['attacksPerSecond', 'armor'], botas: ['main', 'health'],
  anillo: ['critChance', 'vit'], amuleto: ['critExtra', 'resistance'],
};
const profiles = { ofensiva: 0.85, defensiva: 0.15, equilibrada: 0.50 };

export function* fixtures() {
  for (const cls of Object.keys(mainAttribute)) {
    for (const [stage, level, index, ilvl, rarity] of stages) {
      for (const [profile, share] of Object.entries(profiles)) {
        const equipped = stage === 'inicial' ? ['arma'] : slots;
        const equipment = equipped.map(slot => {
          const [offense, defense] = purchases[slot];
          const points = pieceBudget(slot, rarity);
          const allocation = { [offense === 'main' ? mainAttribute[cls] : offense]: points * share,
            [defense]: points * (1 - share) };
          return piece({ slot, ilvl, rarity, allocation, id: [cls, stage, profile, slot].join(':') });
        });
        yield { stage, index, profile, character: { cls, level, innate: innateAttributes(cls, level),
          equipment, passives: [], paragon: {}, modifiers: [], skill: { coefficient: 1, hitsPerAttack: 1 } } };
      }
    }
  }
}
